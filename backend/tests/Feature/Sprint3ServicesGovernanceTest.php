<?php

namespace Tests\Feature;

use App\Models\AuditLog;
use App\Models\LedgerEntry;
use App\Models\MoneyRequest;
use App\Models\SystemSetting;
use App\Models\Transaction;
use App\Models\User;
use App\Models\UtilityBill;
use App\Models\Wallet;
use App\Services\DepositService;
use App\Services\LedgerService;
use Carbon\Carbon;
use Database\Seeders\DatabaseSeeder;
use Database\Seeders\SystemWalletSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class Sprint3ServicesGovernanceTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(SystemWalletSeeder::class);
    }

    protected function createVerifiedUser(string $email, string $mpin = '1234', int $initialDepositMinor = 0): User
    {
        $user = User::factory()->create([
            'email' => $email,
            'role' => 'user',
            'email_verified_at' => now(),
            'mpin_hash' => Hash::make($mpin),
            'is_active' => true,
        ]);

        if ($initialDepositMinor > 0) {
            app(DepositService::class)->deposit($user, $initialDepositMinor, [
                'card_number' => '4242424242424242',
                'exp_month' => '12',
                'exp_year' => '2028',
                'cvc' => '123',
            ]);
        }

        return $user->fresh('wallet');
    }

    public function test_bill_payment_succeeds_once_and_rejects_duplicate_payment_with_422(): void
    {
        $user = $this->createVerifiedUser('billpayer@paypen.test', '1234', 3000000); // PKR 30,000
        Sanctum::actingAs($user);

        // Lookup seeded K-Electric bill KE-1001 (PKR 12,500 = 1,250,000 minor)
        $lookup = $this->getJson('/api/bills/lookup?category=electricity&consumer_number=KE-1001');
        $lookup->assertStatus(200)
            ->assertJsonPath('bill.consumer_number', 'KE-1001')
            ->assertJsonPath('bill.status', 'unpaid')
            ->assertJsonPath('bill.amount', 1250000);

        $billId = $lookup->json('bill.id');
        $billerWalletId = $lookup->json('bill.biller_wallet_id');

        // Pay once
        $pay1 = $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson("/api/bills/{$billId}/pay", ['mpin' => '1234']);

        $pay1->assertStatus(201)
            ->assertJsonPath('bill.status', 'paid');

        $this->assertEquals(1750000, $user->wallet->fresh()->balance);
        $this->assertEquals(1250000, Wallet::find($billerWalletId)->balance);
        $this->assertEquals(0, (int) Wallet::sum('balance'));

        // Duplicate payment with a new Idempotency-Key must be rejected with 422
        $pay2 = $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson("/api/bills/{$billId}/pay", ['mpin' => '1234']);

        $pay2->assertStatus(422)
            ->assertJsonPath('code', 'BILL_ALREADY_PAID');

        // Balances unchanged
        $this->assertEquals(1750000, $user->wallet->fresh()->balance);
        $this->assertEquals(1250000, Wallet::find($billerWalletId)->balance);
    }

    public function test_money_request_unauthorized_accept_blocked_403_and_authorized_accept_transfers_atomically(): void
    {
        $requester = $this->createVerifiedUser('req@paypen.test', '1111', 500000);
        $payer = $this->createVerifiedUser('payer@paypen.test', '2222', 2000000); // PKR 20,000
        $intruder = $this->createVerifiedUser('intruder@paypen.test', '3333', 2000000);

        // Requester creates money request for PKR 5,000 (500,000 minor)
        Sanctum::actingAs($requester);
        $createRes = $this->postJson('/api/money-requests', [
            'payer_email' => $payer->email,
            'amount' => 500000,
            'note' => 'Dinner split',
        ]);
        $createRes->assertStatus(201)
            ->assertJsonPath('money_request.status', 'pending');

        $requestId = $createRes->json('money_request.id');

        // Self-request is rejected with 422
        $this->postJson('/api/money-requests', [
            'payer_email' => $requester->email,
            'amount' => 100000,
        ])->assertStatus(422);

        // Unauthorized intruder cannot accept (403)
        Sanctum::actingAs($intruder);
        $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson("/api/money-requests/{$requestId}/accept", ['mpin' => '3333'])
            ->assertStatus(403);

        // Requester cannot accept their own request (403)
        Sanctum::actingAs($requester);
        $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson("/api/money-requests/{$requestId}/accept", ['mpin' => '1111'])
            ->assertStatus(403);

        // Authorized payer accepts with MPIN -> transfers funds + 1.5% fee atomically
        Sanctum::actingAs($payer);
        $acceptRes = $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson("/api/money-requests/{$requestId}/accept", ['mpin' => '2222']);

        $acceptRes->assertStatus(200)
            ->assertJsonPath('money_request.status', 'accepted');

        $mr = MoneyRequest::find($requestId);
        $this->assertNotNull($mr->transaction_id);
        $this->assertEquals('accepted', $mr->status);

        // 500,000 * 1.5% = 7,500 fee; payer debited 507,500; requester credited 500,000
        $this->assertEquals(2000000 - 507500, $payer->wallet->fresh()->balance);
        $this->assertEquals(500000 + 500000, $requester->wallet->fresh()->balance);
        $this->assertEquals(0, (int) Wallet::sum('balance'));
    }

    public function test_frozen_wallet_cannot_transfer_or_pay_bills_and_returns_403(): void
    {
        $admin = User::where('email', 'admin@paypen.test')->firstOrFail();
        $sender = $this->createVerifiedUser('frozen@paypen.test', '1234', 2000000);
        $recipient = $this->createVerifiedUser('active@paypen.test', '5678', 0);

        // Admin freezes sender's wallet with mandatory reason
        Sanctum::actingAs($admin);
        $this->patchJson("/api/admin/wallets/{$sender->wallet->id}/status", [
            'status' => 'frozen',
            'reason' => 'Suspicious activity detected during KYC check',
        ])->assertStatus(200)
            ->assertJsonPath('wallet.status', 'frozen');

        // Frozen wallet cannot execute P2P transfer (403)
        Sanctum::actingAs($sender);
        $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson('/api/transfers', [
                'recipient' => $recipient->email,
                'amount' => 100000,
                'mpin' => '1234',
            ])->assertStatus(403)
            ->assertJsonPath('code', 'WALLET_FROZEN');

        // Frozen wallet cannot pay utility bill (403)
        $bill = UtilityBill::where('consumer_number', 'JAZZ-4001')->firstOrFail();
        $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson("/api/bills/{$bill->id}/pay", ['mpin' => '1234'])
            ->assertStatus(403)
            ->assertJsonPath('code', 'WALLET_FROZEN');
    }

    public function test_admin_reversal_creates_offsetting_entries_preserves_originals_and_maintains_zero_sum(): void
    {
        $admin = User::where('email', 'admin@paypen.test')->firstOrFail();
        $sender = $this->createVerifiedUser('rev_sender@paypen.test', '1234', 2000000); // PKR 20,000
        $recipient = $this->createVerifiedUser('rev_recipient@paypen.test', '5678', 0);

        // Execute P2P transfer of PKR 10,000 (1,000,000 minor + 15,000 fee)
        Sanctum::actingAs($sender);
        $transferRes = $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson('/api/transfers', [
                'recipient' => $recipient->email,
                'amount' => 1000000,
                'mpin' => '1234',
            ]);
        $transferRes->assertStatus(201);
        $originalTxId = $transferRes->json('transaction.id');

        $originalEntryIds = LedgerEntry::where('transaction_id', $originalTxId)->pluck('id')->all();
        $this->assertCount(3, $originalEntryIds); // sender debit, recipient credit, revenue credit

        // Admin reverses transaction with mandatory reason
        Sanctum::actingAs($admin);
        $revRes = $this->postJson("/api/admin/transactions/{$originalTxId}/reverse", [
            'reason' => 'Verified customer dispute and chargeback approval',
        ]);
        $revRes->assertStatus(201)
            ->assertJsonPath('original_transaction.status', 'reversed')
            ->assertJsonPath('reversal_transaction.type', 'reversal')
            ->assertJsonPath('reversal_transaction.reversed_transaction_id', $originalTxId);

        $reversalTxId = $revRes->json('reversal_transaction.id');

        // Original ledger entries are completely intact
        $this->assertEquals(3, LedgerEntry::whereIn('id', $originalEntryIds)->count());

        // Offsetting ledger entries created on reversal transaction
        $this->assertEquals(3, LedgerEntry::where('transaction_id', $reversalTxId)->count());

        // Balances fully restored (principal + fee returned to sender, recipient & revenue zeroed)
        $this->assertEquals(2000000, $sender->wallet->fresh()->balance);
        $this->assertEquals(0, $recipient->wallet->fresh()->balance);
        $this->assertEquals(0, Wallet::where('wallet_code', 'PP-SYS-REVENUE')->first()->balance);
        $this->assertEquals(0, (int) Wallet::sum('balance'));

        // Reversing again must fail with 422
        $this->postJson("/api/admin/transactions/{$originalTxId}/reverse", [
            'reason' => 'Second reversal attempt',
        ])->assertStatus(422)
            ->assertJsonPath('code', 'ALREADY_REVERSED');
    }

    public function test_admin_audit_logs_record_freeze_reversal_and_settings_changes(): void
    {
        $admin = User::where('email', 'admin@paypen.test')->firstOrFail();
        $user = $this->createVerifiedUser('audit_user@paypen.test', '1234', 1000000);
        $depositTx = Transaction::where('initiated_by_user_id', $user->id)->where('type', 'deposit')->firstOrFail();

        Sanctum::actingAs($admin);

        // 1. Freeze wallet
        $this->patchJson("/api/admin/wallets/{$user->wallet->id}/status", [
            'status' => 'frozen',
            'reason' => 'Compliance review',
        ])->assertStatus(200);

        // 2. Reverse deposit
        $this->postJson("/api/admin/transactions/{$depositTx->id}/reverse", [
            'reason' => 'Bank recall',
        ])->assertStatus(201);

        // 3. Update settings (including monthly_receive_limit_minor)
        $this->patchJson('/api/admin/settings', [
            'fee_percentage' => 2.0,
            'monthly_receive_limit_minor' => 50000000,
        ])->assertStatus(200)
            ->assertJsonPath('settings.fee_percentage', '2')
            ->assertJsonPath('settings.monthly_receive_limit_minor', '50000000');

        // Verify audit logs endpoint returns all 3 governance actions
        $logsRes = $this->getJson('/api/admin/audit-logs');
        $logsRes->assertStatus(200);

        $actions = AuditLog::where('actor_user_id', $admin->id)->pluck('action')->all();
        $this->assertContains('wallet_frozen', $actions);
        $this->assertContains('transaction_reversed', $actions);
        $this->assertContains('system_settings_updated', $actions);
    }

    public function test_monthly_receive_limit_accumulates_deposits_and_p2p_and_blocks_over_400k_with_422(): void
    {
        // Raise single/daily send limits so we can test the 400k monthly receive cap cleanly
        SystemSetting::updateOrCreate(['key' => 'max_single_transfer_minor'], ['value' => '50000000', 'updated_at' => now()]);
        SystemSetting::updateOrCreate(['key' => 'daily_transfer_limit_minor'], ['value' => '50000000', 'updated_at' => now()]);

        $receiver = $this->createVerifiedUser('capped@paypen.test', '1234', 35000000); // PKR 350,000 deposit
        $sender = $this->createVerifiedUser('richsender@paypen.test', '5678', 10000000); // PKR 100,000

        // Receiver gets PKR 40,000 P2P transfer -> total received = PKR 390,000 (allowed)
        Sanctum::actingAs($sender);
        $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson('/api/transfers', [
                'recipient' => $receiver->email,
                'amount' => 4000000, // PKR 40,000
                'mpin' => '5678',
            ])->assertStatus(201);

        $this->assertEquals(39000000, $receiver->wallet->fresh()->balance);

        // Verify profile telemetry for receiver
        Sanctum::actingAs($receiver);
        $this->getJson('/api/profile')
            ->assertStatus(200)
            ->assertJsonPath('monthly_receive_limit.used_minor', 39000000)
            ->assertJsonPath('monthly_receive_limit.limit_minor', 40000000)
            ->assertJsonPath('monthly_receive_limit.remaining_minor', 1000000);

        // Self-deposit of PKR 15,000 (pushes to 405k > 400k) fails 422 and mentions remaining allowance
        $depositFail = $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson('/api/deposits', [
                'amount' => 1500000,
                'card_number' => '4242424242424242',
                'exp_month' => '12',
                'exp_year' => '2028',
                'cvc' => '123',
            ]);
        $depositFail->assertStatus(422)
            ->assertJsonPath('code', 'MONTHLY_RECEIVE_LIMIT_EXCEEDED');
        $this->assertStringContainsString('10,000.00', $depositFail->json('message'));

        // P2P transfer from sender of PKR 15,000 (pushes to 405k > 400k) fails 422 with privacy-preserving message
        $senderBalBefore = $sender->wallet->fresh()->balance;
        $receiverBalBefore = $receiver->wallet->fresh()->balance;

        Sanctum::actingAs($sender);
        $transferFail = $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson('/api/transfers', [
                'recipient' => $receiver->email,
                'amount' => 1500000,
                'mpin' => '5678',
            ]);
        $transferFail->assertStatus(422)
            ->assertJsonPath('code', 'MONTHLY_RECEIVE_LIMIT_EXCEEDED')
            ->assertJsonPath('message', 'Recipient has reached their monthly incoming limit.');

        // Zero balance modification on failure
        $this->assertEquals($senderBalBefore, $sender->wallet->fresh()->balance);
        $this->assertEquals($receiverBalBefore, $receiver->wallet->fresh()->balance);
        $this->assertEquals(0, (int) Wallet::sum('balance'));
    }

    public function test_previous_month_transactions_do_not_count_against_current_month_400k_limit(): void
    {
        $user = $this->createVerifiedUser('reset_user@paypen.test', '1234', 39000000); // PKR 390,000

        // Backdate the deposit transaction & its ledger entries to the previous calendar month
        $lastMonth = Carbon::now()->subMonthNoOverflow()->startOfMonth()->addDays(5);
        DB::table('transactions')
            ->where('initiated_by_user_id', $user->id)
            ->update(['created_at' => $lastMonth, 'updated_at' => $lastMonth]);
        DB::table('ledger_entries')
            ->where('wallet_id', $user->wallet->id)
            ->update(['created_at' => $lastMonth]);

        // Current month received should now be 0, so a fresh PKR 400,000 deposit succeeds!
        Sanctum::actingAs($user);
        $this->getJson('/api/profile')
            ->assertStatus(200)
            ->assertJsonPath('monthly_receive_limit.used_minor', 0)
            ->assertJsonPath('monthly_receive_limit.remaining_minor', 40000000);

        $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson('/api/deposits', [
                'amount' => 40000000, // Full PKR 400,000 in current month
                'card_number' => '4242424242424242',
                'exp_month' => '12',
                'exp_year' => '2028',
                'cvc' => '123',
            ])->assertStatus(201);

        $this->assertEquals(79000000, $user->wallet->fresh()->balance);
    }

    public function test_admin_reversal_crediting_user_at_100_percent_monthly_limit_succeeds(): void
    {
        $admin = User::where('email', 'admin@paypen.test')->firstOrFail();
        $sender = $this->createVerifiedUser('maxed@paypen.test', '1234', 40000000); // At 100% of 400k limit
        $recipient = $this->createVerifiedUser('other@paypen.test', '5678', 0);

        // Sender transfers PKR 5,000 to recipient
        Sanctum::actingAs($sender);
        $txRes = $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson('/api/transfers', [
                'recipient' => $recipient->email,
                'amount' => 500000,
                'mpin' => '1234',
            ])->assertStatus(201);

        $txId = $txRes->json('transaction.id');

        // Admin reverses the transfer -> credits sender back while sender is already at 100% monthly receive limit
        Sanctum::actingAs($admin);
        $this->postJson("/api/admin/transactions/{$txId}/reverse", [
            'reason' => 'Refund to user at 100% monthly limit',
        ])->assertStatus(201);

        $this->assertEquals(40000000, $sender->wallet->fresh()->balance);
        $this->assertEquals(0, (int) Wallet::sum('balance'));
    }

    public function test_biller_and_system_revenue_wallets_are_never_blocked_by_400k_cap(): void
    {
        $ledger = app(LedgerService::class);
        $clearingWallet = Wallet::where('wallet_code', 'PP-SYS-CLEARING')->firstOrFail();
        $billerWallet = Wallet::where('wallet_code', 'PP-BILL-KE')->firstOrFail();
        $revenueWallet = Wallet::where('wallet_code', 'PP-SYS-REVENUE')->firstOrFail();
        $admin = User::where('email', 'admin@paypen.test')->firstOrFail();

        // Credit PKR 500,000 (50,000,000 minor > 400k cap) directly to biller and revenue wallets
        $tx = Transaction::create([
            'reference_id' => Str::uuid()->toString(),
            'initiated_by_user_id' => $admin->id,
            'type' => 'bill_payment',
            'amount' => 100000000,
            'fee' => 0,
            'status' => 'pending',
            'description' => 'High-volume biller & revenue test',
        ]);

        $ledger->postEntries($tx, [
            ['wallet_id' => $clearingWallet->id, 'entry_type' => 'DEBIT', 'amount' => 100000000],
            ['wallet_id' => $billerWallet->id, 'entry_type' => 'CREDIT', 'amount' => 50000000],
            ['wallet_id' => $revenueWallet->id, 'entry_type' => 'CREDIT', 'amount' => 50000000],
        ]);
        $tx->update(['status' => 'completed']);

        $this->assertEquals(50000000, $billerWallet->fresh()->balance);
        $this->assertEquals(50000000, $revenueWallet->fresh()->balance);
        $this->assertEquals(0, (int) Wallet::sum('balance'));
    }

    public function test_database_seeder_provisions_demo_customers_with_zero_ledger_drift(): void
    {
        $this->seed(DatabaseSeeder::class);

        $alice = User::where('email', 'alice@paypen.test')->with('wallet')->firstOrFail();
        $bob = User::where('email', 'bob@paypen.test')->with('wallet')->firstOrFail();

        $this->assertEquals(2500000, $alice->wallet->balance); // PKR 25,000
        $this->assertEquals(1000000, $bob->wallet->balance);   // PKR 10,000
        $this->assertEquals(0, (int) Wallet::sum('balance'));
    }

    public function test_accepted_money_request_counts_toward_daily_limit_and_velocity_flagging(): void
    {
        // Set daily limit to PKR 5,000 (500,000 minor) and high fraud threshold so only velocity triggers flagging
        SystemSetting::updateOrCreate(['key' => 'daily_transfer_limit_minor'], ['value' => '500000', 'updated_at' => now()]);
        SystemSetting::updateOrCreate(['key' => 'fraud_flag_threshold_minor'], ['value' => '5000000', 'updated_at' => now()]);

        $requester = $this->createVerifiedUser('mr_req@paypen.test', '1111', 0);
        $payer = $this->createVerifiedUser('mr_payer@paypen.test', '2222', 2000000); // PKR 20,000

        // Requester sends 4 small money requests of PKR 1,000 each (total PKR 4,000 <= 5,000 daily limit)
        $requestIds = [];
        Sanctum::actingAs($requester);
        for ($i = 0; $i < 4; $i++) {
            $res = $this->postJson('/api/money-requests', [
                'payer_email' => $payer->email,
                'amount' => 100000, // PKR 1,000
                'note' => "Split #{$i}",
            ])->assertStatus(201);
            $requestIds[] = $res->json('money_request.id');
        }

        // Payer accepts all 4 within 2 minutes: 4th acceptance must trigger rapid-velocity fraud flag
        Sanctum::actingAs($payer);
        $fourthTxId = null;
        foreach ($requestIds as $idx => $reqId) {
            $acceptRes = $this->withHeader('Idempotency-Key', Str::uuid()->toString())
                ->postJson("/api/money-requests/{$reqId}/accept", ['mpin' => '2222'])
                ->assertStatus(200);

            if ($idx === 3) {
                $fourthTxId = $acceptRes->json('transaction.id');
            }
        }

        $fourthTx = Transaction::findOrFail($fourthTxId);
        $this->assertTrue((bool) $fourthTx->flagged_for_review);
        $this->assertStringContainsString('velocity', strtolower((string) $fourthTx->flag_reason));

        // Payer has now sent PKR 4,000 today via money_requests; a PKR 1,500 P2P transfer exceeds PKR 5,000 daily limit
        $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson('/api/transfers', [
                'recipient' => $requester->email,
                'amount' => 150000, // PKR 1,500 -> 4,000 + 1,500 > 5,000
                'mpin' => '2222',
            ])->assertStatus(422)
            ->assertJsonValidationErrors(['amount']);
    }

    public function test_reversing_bill_payment_resets_utility_bill_to_unpaid_and_keeps_zero_sum(): void
    {
        $admin = User::where('email', 'admin@paypen.test')->firstOrFail();
        $user = $this->createVerifiedUser('billrev@paypen.test', '1234', 2000000); // PKR 20,000

        $bill = UtilityBill::where('consumer_number', 'SSGC-2001')->firstOrFail(); // PKR 3,200 (320,000 minor)
        $billerWalletId = $bill->biller_wallet_id;

        // Pay utility bill
        Sanctum::actingAs($user);
        $payRes = $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson("/api/bills/{$bill->id}/pay", ['mpin' => '1234'])
            ->assertStatus(201);

        $txId = $payRes->json('transaction.id');
        $bill->refresh();
        $this->assertEquals('paid', $bill->status);
        $this->assertEquals($user->id, $bill->paid_by_user_id);
        $this->assertEquals($txId, $bill->transaction_id);
        $this->assertNotNull($bill->paid_at);

        // Admin reverses the bill_payment transaction
        Sanctum::actingAs($admin);
        $this->postJson("/api/admin/transactions/{$txId}/reverse", [
            'reason' => 'Duplicate utility payment dispute resolved',
        ])->assertStatus(201)
            ->assertJsonPath('original_transaction.status', 'reversed');

        // Utility bill is cleanly reset to unpaid and wallet balances restored with zero drift
        $bill->refresh();
        $this->assertEquals('unpaid', $bill->status);
        $this->assertNull($bill->paid_by_user_id);
        $this->assertNull($bill->transaction_id);
        $this->assertNull($bill->paid_at);
        $this->assertEquals(2000000, $user->wallet->fresh()->balance);
        $this->assertEquals(0, Wallet::find($billerWalletId)->balance);
        $this->assertEquals(0, (int) Wallet::sum('balance'));
    }

    public function test_admin_reconciliation_returns_accurate_total_biller_settlements_minor(): void
    {
        $admin = User::where('email', 'admin@paypen.test')->firstOrFail();
        $user = $this->createVerifiedUser('recon_bill@paypen.test', '1234', 3000000); // PKR 30,000

        $keBill = UtilityBill::where('consumer_number', 'KE-1001')->firstOrFail();     // 1,250,000 minor
        $jazzBill = UtilityBill::where('consumer_number', 'JAZZ-4001')->firstOrFail(); // 100,000 minor

        Sanctum::actingAs($user);
        $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson("/api/bills/{$keBill->id}/pay", ['mpin' => '1234'])
            ->assertStatus(201);
        $this->withHeader('Idempotency-Key', Str::uuid()->toString())
            ->postJson("/api/bills/{$jazzBill->id}/pay", ['mpin' => '1234'])
            ->assertStatus(201);

        // Admin reconciliation reports exact biller settlement total (1,350,000 minor = PKR 13,500.00)
        Sanctum::actingAs($admin);
        $recon = $this->getJson('/api/admin/reconciliation')->assertStatus(200);

        $recon->assertJsonPath('status', 'balanced')
            ->assertJsonPath('data.is_balanced', true)
            ->assertJsonPath('data.global_drift', 0)
            ->assertJsonPath('data.circulating_user_funds', 1650000)
            ->assertJsonPath('data.total_biller_settlements_minor', 1350000)
            ->assertJsonPath('data.formatted_biller_settlements', '13,500.00')
            ->assertJsonPath('data.platform_fee_revenue', 0)
            ->assertJsonPath('data.total_deposits', 3000000);

        // Verify exact accounting identity: User Funds + Biller Settlements + Fee Revenue === Total Deposits
        $data = $recon->json('data');
        $this->assertEquals(
            $data['total_deposits'],
            $data['circulating_user_funds'] + $data['total_biller_settlements_minor'] + $data['platform_fee_revenue']
        );
    }
}
