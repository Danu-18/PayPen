<?php

namespace App\Services;

use App\Exceptions\InsufficientFundsException;
use App\Exceptions\MonthlyReceiveLimitExceededException;
use App\Exceptions\WalletFrozenException;
use App\Models\LedgerEntry;
use App\Models\SystemSetting;
use App\Models\Transaction;
use App\Models\Wallet;
use Illuminate\Support\Facades\DB;
use LogicException;

class LedgerService
{
    public const DEFAULT_MONTHLY_RECEIVE_LIMIT_MINOR = 40000000; // PKR 400,000.00

    public const MONTHLY_RECEIVE_TX_TYPES = [
        'deposit',
        'p2p_transfer',
        'money_request',
    ];

    /**
     * Compute the user's current calendar-month incoming total directly from immutable ledger_entries.
     */
    public function getMonthlyReceivedMinor(int $walletId): int
    {
        return (int) LedgerEntry::query()
            ->join('transactions', 'ledger_entries.transaction_id', '=', 'transactions.id')
            ->where('ledger_entries.wallet_id', $walletId)
            ->where('ledger_entries.entry_type', 'CREDIT')
            ->where('transactions.status', 'completed')
            ->whereIn('transactions.type', self::MONTHLY_RECEIVE_TX_TYPES)
            ->where('ledger_entries.created_at', '>=', now()->startOfMonth())
            ->sum('ledger_entries.amount');
    }

    /**
     * Return monthly incoming limit telemetry for a wallet.
     *
     * @return array{used_minor: int, limit_minor: int, remaining_minor: int, percentage_used: float, resets_at: string}
     */
    public function getMonthlyReceiveLimitSummary(Wallet $wallet): array
    {
        $limitMinor = (int) SystemSetting::getValue(
            'monthly_receive_limit_minor',
            self::DEFAULT_MONTHLY_RECEIVE_LIMIT_MINOR
        );
        $usedMinor = $this->getMonthlyReceivedMinor($wallet->id);
        $remainingMinor = max(0, $limitMinor - $usedMinor);
        $percentageUsed = $limitMinor > 0
            ? round(min(100, ($usedMinor / $limitMinor) * 100), 2)
            : 100.0;

        $resetsAt = now()->addMonthNoOverflow()->startOfMonth()->toIso8601String();

        return [
            'used_minor' => $usedMinor,
            'limit_minor' => $limitMinor,
            'remaining_minor' => $remainingMinor,
            'percentage_used' => $percentageUsed,
            'resets_at' => $resetsAt,
        ];
    }

    /**
     * Post a balanced set of debit and credit ledger entries atomically.
     *
     * @param Transaction $tx
     * @param array<int, array{wallet_id: int, entry_type: string, amount: int}> $entries
     * @return array<int, LedgerEntry>
     *
     * @throws LogicException
     * @throws WalletFrozenException
     * @throws InsufficientFundsException
     * @throws MonthlyReceiveLimitExceededException
     */
    public function postEntries(Transaction $tx, array $entries): array
    {
        if (empty($entries)) {
            throw new LogicException('Ledger entries cannot be empty.');
        }

        // 1. Validate SUM(DEBIT) === SUM(CREDIT) before performing any write operations
        $totalDebit = 0;
        $totalCredit = 0;

        foreach ($entries as $entry) {
            $amount = (int) $entry['amount'];
            if ($amount <= 0) {
                throw new LogicException("Ledger entry amount must be a positive integer minor unit, got {$amount}.");
            }

            $type = strtoupper((string) $entry['entry_type']);
            if ($type === 'DEBIT') {
                $totalDebit += $amount;
            } elseif ($type === 'CREDIT') {
                $totalCredit += $amount;
            } else {
                throw new LogicException("Invalid ledger entry type: {$type}. Must be DEBIT or CREDIT.");
            }
        }

        if ($totalDebit !== $totalCredit) {
            throw new LogicException(
                "Double-entry bookkeeping mismatch: Total DEBIT ({$totalDebit}) does not equal Total CREDIT ({$totalCredit})."
            );
        }

        // 2. Extract unique wallet IDs and sort in ascending order to prevent deadlocks
        $walletIds = array_values(array_unique(array_map('intval', array_column($entries, 'wallet_id'))));
        sort($walletIds);

        // 3. Execute inside DB::transaction with up to 3 automatic deadlock retries
        return DB::transaction(function () use ($tx, $entries, $walletIds) {
            // Lock all involved wallets in deterministic ascending order
            $wallets = Wallet::whereIn('id', $walletIds)
                ->orderBy('id')
                ->lockForUpdate()
                ->get()
                ->keyBy('id');

            // Verify all wallets exist
            foreach ($walletIds as $id) {
                if (! $wallets->has($id)) {
                    throw new LogicException("Wallet ID {$id} not found during ledger execution.");
                }
            }

            // 3b. Enforce NayaPay-style Monthly Incoming Limit for non-reversal CREDITs to user wallets
            if ($tx->type !== 'reversal') {
                $monthlyLimitMinor = (int) SystemSetting::getValue(
                    'monthly_receive_limit_minor',
                    self::DEFAULT_MONTHLY_RECEIVE_LIMIT_MINOR
                );
                $pendingCreditsByWallet = [];

                foreach ($entries as $entry) {
                    $walletId = (int) $entry['wallet_id'];
                    $amount = (int) $entry['amount'];
                    $entryType = strtoupper((string) $entry['entry_type']);

                    /** @var Wallet $wallet */
                    $wallet = $wallets->get($walletId);

                    if ($entryType === 'CREDIT' && $wallet->type === 'user') {
                        $currentMonthReceived = $this->getMonthlyReceivedMinor($wallet->id)
                            + ($pendingCreditsByWallet[$wallet->id] ?? 0);

                        if (($currentMonthReceived + $amount) > $monthlyLimitMinor) {
                            $authUserId = auth()->id();
                            $isOwnWallet = $authUserId !== null
                                ? ((int) $wallet->user_id === (int) $authUserId)
                                : ((int) $wallet->user_id === (int) $tx->initiated_by_user_id);

                            if ($isOwnWallet) {
                                $remainingMinor = max(0, $monthlyLimitMinor - $currentMonthReceived);
                                $formattedLimit = number_format($monthlyLimitMinor / 100, 2);
                                $formattedRemaining = number_format($remainingMinor / 100, 2);

                                throw new MonthlyReceiveLimitExceededException(
                                    "Monthly incoming limit of PKR {$formattedLimit} exceeded. Your remaining monthly allowance is PKR {$formattedRemaining}."
                                );
                            }

                            // Privacy rule: never leak another user's exact remaining monthly allowance
                            throw new MonthlyReceiveLimitExceededException(
                                'Recipient has reached their monthly incoming limit.'
                            );
                        }

                        $pendingCreditsByWallet[$wallet->id] = ($pendingCreditsByWallet[$wallet->id] ?? 0) + $amount;
                    }
                }
            }

            $createdEntries = [];

            // Process each entry in sequence, tracking running balances
            foreach ($entries as $entry) {
                $walletId = (int) $entry['wallet_id'];
                $amount = (int) $entry['amount'];
                $entryType = strtoupper((string) $entry['entry_type']);

                /** @var Wallet $wallet */
                $wallet = $wallets->get($walletId);

                // Check wallet status (allow admin reversals to unwind transactions even if wallet was frozen)
                if ($wallet->status === 'frozen' && $tx->type !== 'reversal') {
                    throw new WalletFrozenException(
                        "Wallet {$wallet->wallet_code} is currently frozen. No ledger movements permitted."
                    );
                }

                // Check sufficient balance for user wallets on DEBIT
                if ($entryType === 'DEBIT' && $wallet->type === 'user') {
                    if ($wallet->balance < $amount) {
                        throw new InsufficientFundsException(
                            "Insufficient balance in wallet {$wallet->wallet_code}. Available: " .
                            number_format($wallet->balance / 100, 2) . " PKR, Required: " .
                            number_format($amount / 100, 2) . " PKR."
                        );
                    }
                }

                // Calculate balance_after
                // Credit increases balance, Debit decreases balance
                $newBalance = $entryType === 'CREDIT'
                    ? $wallet->balance + $amount
                    : $wallet->balance - $amount;

                // Create immutable ledger entry
                $ledgerEntry = LedgerEntry::create([
                    'transaction_id' => $tx->id,
                    'wallet_id' => $wallet->id,
                    'entry_type' => $entryType,
                    'amount' => $amount,
                    'balance_after' => $newBalance,
                    'created_at' => now(),
                ]);

                // Update cached balance on wallet model and in memory collection
                $wallet->balance = $newBalance;
                $wallet->save();

                $createdEntries[] = $ledgerEntry;
            }

            return $createdEntries;
        }, 3);
    }
}
