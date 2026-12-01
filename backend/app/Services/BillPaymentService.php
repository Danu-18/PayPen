<?php

namespace App\Services;

use App\Exceptions\FintechException;
use App\Exceptions\InsufficientFundsException;
use App\Exceptions\WalletFrozenException;
use App\Models\Transaction;
use App\Models\User;
use App\Models\UtilityBill;
use App\Models\Wallet;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use InvalidArgumentException;

class BillPaymentService
{
    public function __construct(
        protected LedgerService $ledgerService,
        protected MpinVerificationService $mpinService
    ) {}

    /**
     * Look up a utility bill by category and consumer number.
     */
    public function lookup(string $category, string $consumerNumber): UtilityBill
    {
        $normalizedConsumer = strtoupper(trim($consumerNumber));

        $bill = UtilityBill::with('billerWallet')
            ->where('category', $category)
            ->whereRaw('UPPER(consumer_number) = ?', [$normalizedConsumer])
            ->orderByDesc('billing_month')
            ->orderByDesc('id')
            ->first();

        if (! $bill) {
            throw new ModelNotFoundException('No utility bill found for the given category and consumer number.');
        }

        return $bill;
    }

    /**
     * Pay a utility bill atomically, locking both the utility_bills row and wallets.
     *
     * @return array{bill: UtilityBill, transaction: Transaction}
     *
     * @throws WalletFrozenException
     * @throws InsufficientFundsException
     * @throws FintechException
     */
    public function payBill(User $user, int $billId, string $mpin): array
    {
        // 1. Verify user wallet status before locking
        $userWallet = $user->wallet()->first();
        if (! $userWallet) {
            throw new InvalidArgumentException('User does not have an active digital wallet.');
        }

        if ($userWallet->status === 'frozen') {
            throw new WalletFrozenException('Your digital wallet is frozen. Bill payments are disabled.');
        }

        // 2. Verify MPIN authorization
        $this->mpinService->verify($user, $mpin);

        // 3. Atomic transaction locking both utility_bills row AND involved wallets
        return DB::transaction(function () use ($user, $userWallet, $billId) {
            $bill = UtilityBill::where('id', $billId)
                ->lockForUpdate()
                ->first();

            if (! $bill) {
                throw new ModelNotFoundException('Utility bill not found.');
            }

            if ($bill->status === 'paid') {
                throw new FintechException(
                    message: "Utility bill {$bill->consumer_number} ({$bill->billing_month}) has already been paid.",
                    errorCode: 'BILL_ALREADY_PAID',
                    statusCode: 422
                );
            }

            $billerWallet = Wallet::findOrFail($bill->biller_wallet_id);

            // Create pending transaction
            $tx = Transaction::create([
                'reference_id' => Str::uuid()->toString(),
                'initiated_by_user_id' => $user->id,
                'type' => 'bill_payment',
                'amount' => $bill->amount,
                'fee' => 0,
                'status' => 'pending',
                'description' => "Bill Payment: {$bill->biller_name} ({$bill->consumer_number})",
                'metadata' => [
                    'bill_id' => $bill->id,
                    'biller_name' => $bill->biller_name,
                    'biller_wallet_code' => $billerWallet->wallet_code,
                    'category' => $bill->category,
                    'consumer_number' => $bill->consumer_number,
                    'billing_month' => $bill->billing_month,
                    'due_date' => $bill->due_date?->toDateString(),
                ],
                'flagged_for_review' => false,
            ]);

            // Debit user wallet, credit biller wallet atomically (acquires wallet locks inside same transaction)
            $this->ledgerService->postEntries($tx, [
                [
                    'wallet_id' => $userWallet->id,
                    'entry_type' => 'DEBIT',
                    'amount' => $bill->amount,
                ],
                [
                    'wallet_id' => $billerWallet->id,
                    'entry_type' => 'CREDIT',
                    'amount' => $bill->amount,
                ],
            ]);

            // Mark transaction completed & bill paid
            $tx->update(['status' => 'completed']);

            $bill->update([
                'status' => 'paid',
                'paid_by_user_id' => $user->id,
                'transaction_id' => $tx->id,
                'paid_at' => now(),
            ]);

            AuditLogService::record(
                action: 'bill_payment_completed',
                actorUserId: $user->id,
                targetType: UtilityBill::class,
                targetId: $bill->id,
                oldValues: ['status' => 'unpaid'],
                newValues: [
                    'status' => 'paid',
                    'amount' => $bill->amount,
                    'biller_name' => $bill->biller_name,
                    'consumer_number' => $bill->consumer_number,
                    'transaction_id' => $tx->id,
                ]
            );

            return [
                'bill' => $bill->fresh(['billerWallet']),
                'transaction' => $tx->fresh(['ledgerEntries']),
            ];
        }, 3);
    }
}
