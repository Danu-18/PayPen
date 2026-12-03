<?php

namespace App\Services;

use App\Exceptions\FintechException;
use App\Models\SystemSetting;
use App\Models\Transaction;
use App\Models\User;
use App\Models\UtilityBill;
use App\Models\Wallet;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class AdminGovernanceService
{
    public const CONFIGURABLE_SETTINGS = [
        'fee_percentage',
        'max_single_transfer_minor',
        'daily_transfer_limit_minor',
        'fraud_flag_threshold_minor',
        'monthly_receive_limit_minor',
    ];

    public function __construct(
        protected LedgerService $ledgerService
    ) {}

    /**
     * Toggle a user wallet's status between active and frozen with a mandatory reason.
     */
    public function updateWalletStatus(User $admin, Wallet $wallet, string $newStatus, string $reason): Wallet
    {
        if ($wallet->type !== 'user') {
            throw new FintechException(
                message: 'System and biller wallets cannot be frozen or unfrozen.',
                errorCode: 'SYSTEM_WALLET_PROTECTED',
                statusCode: 422
            );
        }

        $oldStatus = $wallet->status;
        $wallet->status = $newStatus;
        $wallet->save();

        AuditLogService::record(
            action: $newStatus === 'frozen' ? 'wallet_frozen' : 'wallet_unfrozen',
            actorUserId: $admin->id,
            targetType: Wallet::class,
            targetId: $wallet->id,
            oldValues: [
                'status' => $oldStatus,
            ],
            newValues: [
                'status' => $newStatus,
                'reason' => trim($reason),
                'wallet_code' => $wallet->wallet_code,
                'user_id' => $wallet->user_id,
            ]
        );

        return $wallet->fresh('user');
    }

    /**
     * Dismiss a flagged risk alert on a transaction.
     */
    public function dismissRiskAlert(User $admin, Transaction $transaction, ?string $reason = null): Transaction
    {
        if (! $transaction->flagged_for_review) {
            throw new FintechException(
                message: 'This transaction is not currently flagged for review.',
                errorCode: 'NOT_FLAGGED',
                statusCode: 422
            );
        }

        $oldFlagReason = $transaction->flag_reason;

        $transaction->update([
            'flagged_for_review' => false,
            'metadata' => array_merge($transaction->metadata ?? [], [
                'risk_alert_dismissed_by' => $admin->email,
                'risk_alert_dismissed_at' => now()->toIso8601String(),
                'risk_alert_dismiss_reason' => $reason ? trim($reason) : 'Reviewed and cleared by administrator.',
            ]),
        ]);

        AuditLogService::record(
            action: 'risk_alert_dismissed',
            actorUserId: $admin->id,
            targetType: Transaction::class,
            targetId: $transaction->id,
            oldValues: [
                'flagged_for_review' => true,
                'flag_reason' => $oldFlagReason,
            ],
            newValues: [
                'flagged_for_review' => false,
                'reason' => $reason ? trim($reason) : 'Reviewed and cleared by administrator.',
            ]
        );

        return $transaction->fresh(['initiatedByUser', 'ledgerEntries']);
    }

    /**
     * Reverse a completed transaction by creating a NEW reversal transaction with exact opposite
     * DEBIT/CREDIT entries via LedgerService (never mutating ledger_entries).
     *
     * @return array{original: Transaction, reversal: Transaction}
     */
    public function reverseTransaction(User $admin, int $transactionId, string $reason): array
    {
        return DB::transaction(function () use ($admin, $transactionId, $reason) {
            /** @var Transaction $original */
            $original = Transaction::with('ledgerEntries')
                ->where('id', $transactionId)
                ->lockForUpdate()
                ->firstOrFail();

            if ($original->type === 'reversal') {
                throw new FintechException(
                    message: 'A reversal transaction cannot itself be reversed.',
                    errorCode: 'CANNOT_REVERSE_REVERSAL',
                    statusCode: 422
                );
            }

            if ($original->status === 'reversed' || $original->reversalTransactions()->exists()) {
                throw new FintechException(
                    message: 'This transaction has already been reversed.',
                    errorCode: 'ALREADY_REVERSED',
                    statusCode: 422
                );
            }

            if ($original->status !== 'completed') {
                throw new FintechException(
                    message: "Only completed transactions can be reversed (current status: {$original->status}).",
                    errorCode: 'TRANSACTION_NOT_REVERSIBLE',
                    statusCode: 422
                );
            }

            if ($original->ledgerEntries->isEmpty()) {
                throw new FintechException(
                    message: 'Original transaction has no ledger entries to offset.',
                    errorCode: 'NO_LEDGER_ENTRIES',
                    statusCode: 422
                );
            }

            // Lock linked utility bill ahead of wallet locks (matching BillPaymentService lock order)
            $linkedBill = null;
            if ($original->type === 'bill_payment') {
                $linkedBill = UtilityBill::where('transaction_id', $original->id)
                    ->lockForUpdate()
                    ->first();
            }

            // Create NEW reversal transaction
            $reversalTx = Transaction::create([
                'reference_id' => Str::uuid()->toString(),
                'initiated_by_user_id' => $admin->id,
                'type' => 'reversal',
                'amount' => $original->amount,
                'fee' => $original->fee,
                'status' => 'pending',
                'description' => "Reversal of {$original->reference_id}",
                'metadata' => [
                    'reason' => trim($reason),
                    'original_transaction_id' => $original->id,
                    'original_reference_id' => $original->reference_id,
                    'original_type' => $original->type,
                    'reversed_by_admin_id' => $admin->id,
                    'reversed_by_admin_email' => $admin->email,
                ],
                'flagged_for_review' => false,
                'reversed_transaction_id' => $original->id,
            ]);

            // Build exact opposite DEBIT/CREDIT entries (returns principal + fee cleanly)
            $offsetEntries = [];
            foreach ($original->ledgerEntries as $entry) {
                $offsetEntries[] = [
                    'wallet_id' => $entry->wallet_id,
                    'entry_type' => $entry->entry_type === 'DEBIT' ? 'CREDIT' : 'DEBIT',
                    'amount' => (int) $entry->amount,
                ];
            }

            // Post offsetting immutable ledger entries atomically
            $this->ledgerService->postEntries($reversalTx, $offsetEntries);

            // Finalize statuses
            $reversalTx->update(['status' => 'completed']);
            $original->update([
                'status' => 'reversed',
                'flagged_for_review' => false,
            ]);

            // Reset linked utility bill back to unpaid so it can be paid again cleanly
            if ($linkedBill) {
                $linkedBill->update([
                    'status' => 'unpaid',
                    'paid_by_user_id' => null,
                    'transaction_id' => null,
                    'paid_at' => null,
                ]);
            }

            AuditLogService::record(
                action: 'transaction_reversed',
                actorUserId: $admin->id,
                targetType: Transaction::class,
                targetId: $original->id,
                oldValues: [
                    'status' => 'completed',
                ],
                newValues: [
                    'status' => 'reversed',
                    'reversal_transaction_id' => $reversalTx->id,
                    'reversal_reference_id' => $reversalTx->reference_id,
                    'amount' => $original->amount,
                    'fee' => $original->fee,
                    'reason' => trim($reason),
                ]
            );

            return [
                'original' => $original->fresh(['initiatedByUser', 'ledgerEntries']),
                'reversal' => $reversalTx->fresh(['initiatedByUser', 'ledgerEntries']),
            ];
        }, 3);
    }

    /**
     * Update configurable system settings and log old/new values in audit_logs.
     *
     * @param array<string, mixed> $updates
     * @return array<string, string>
     */
    public function updateSettings(User $admin, array $updates): array
    {
        $oldValues = [];
        $newValues = [];

        foreach (self::CONFIGURABLE_SETTINGS as $key) {
            if (array_key_exists($key, $updates) && $updates[$key] !== null) {
                $existing = SystemSetting::find($key);
                $oldVal = $existing ? (string) $existing->value : null;
                $newVal = (string) $updates[$key];

                if ($oldVal !== $newVal) {
                    $oldValues[$key] = $oldVal;
                    $newValues[$key] = $newVal;

                    SystemSetting::updateOrCreate(
                        ['key' => $key],
                        [
                            'value' => $newVal,
                            'updated_at' => now(),
                        ]
                    );
                }
            }
        }

        if (! empty($newValues)) {
            AuditLogService::record(
                action: 'system_settings_updated',
                actorUserId: $admin->id,
                targetType: SystemSetting::class,
                targetId: null,
                oldValues: $oldValues,
                newValues: $newValues
            );
        }

        return $this->getSettings();
    }

    /**
     * Retrieve current configurable system settings.
     *
     * @return array<string, string>
     */
    public function getSettings(): array
    {
        $defaults = [
            'fee_percentage' => '1.5',
            'max_single_transfer_minor' => '5000000',
            'daily_transfer_limit_minor' => '10000000',
            'fraud_flag_threshold_minor' => '2500000',
            'monthly_receive_limit_minor' => (string) LedgerService::DEFAULT_MONTHLY_RECEIVE_LIMIT_MINOR,
        ];

        $stored = SystemSetting::whereIn('key', self::CONFIGURABLE_SETTINGS)
            ->pluck('value', 'key')
            ->toArray();

        $result = [];
        foreach (self::CONFIGURABLE_SETTINGS as $key) {
            $result[$key] = isset($stored[$key]) ? (string) $stored[$key] : $defaults[$key];
        }

        return $result;
    }
}
