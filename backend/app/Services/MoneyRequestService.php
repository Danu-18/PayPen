<?php

namespace App\Services;

use App\Exceptions\FintechException;
use App\Models\MoneyRequest;
use App\Models\Transaction;
use App\Models\User;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class MoneyRequestService
{
    public function __construct(
        protected TransferService $transferService
    ) {}

    /**
     * Create a new Request-to-Pay money request to another user by email.
     */
    public function create(User $requester, string $payerEmail, int $amountMinor, ?string $note = null): MoneyRequest
    {
        if ($amountMinor <= 0) {
            throw ValidationException::withMessages([
                'amount' => ['Requested amount must be greater than zero.'],
            ]);
        }

        $normalizedEmail = strtolower(trim($payerEmail));
        $payer = User::where('email', $normalizedEmail)->first();

        if (! $payer || $payer->role !== 'user' || ! $payer->wallet()->exists()) {
            throw ValidationException::withMessages([
                'payer_email' => ['No active PayPen customer found with that email address.'],
            ]);
        }

        if ((int) $payer->id === (int) $requester->id) {
            throw ValidationException::withMessages([
                'payer_email' => ['You cannot send a money request to yourself.'],
            ]);
        }

        $moneyRequest = MoneyRequest::create([
            'requester_user_id' => $requester->id,
            'payer_user_id' => $payer->id,
            'amount' => $amountMinor,
            'note' => $note ? trim($note) : null,
            'status' => 'pending',
            'expires_at' => now()->addHours(48),
        ]);

        AuditLogService::record(
            action: 'money_request_created',
            actorUserId: $requester->id,
            targetType: MoneyRequest::class,
            targetId: $moneyRequest->id,
            newValues: [
                'payer_user_id' => $payer->id,
                'amount' => $amountMinor,
                'note' => $moneyRequest->note,
                'expires_at' => $moneyRequest->expires_at->toIso8601String(),
            ]
        );

        return $moneyRequest->load(['requesterUser', 'payerUser']);
    }

    /**
     * Expire overdue pending requests and return incoming & outgoing collections.
     *
     * @return array{incoming: Collection, outgoing: Collection, pending_incoming_count: int}
     */
    public function listForUser(User $user): array
    {
        // Auto-mark any past expires_at pending requests involving this user as expired
        MoneyRequest::where('status', 'pending')
            ->where('expires_at', '<=', now())
            ->where(function ($q) use ($user) {
                $q->where('payer_user_id', $user->id)
                    ->orWhere('requester_user_id', $user->id);
            })
            ->update(['status' => 'expired']);

        $incoming = MoneyRequest::with(['requesterUser', 'payerUser'])
            ->where('payer_user_id', $user->id)
            ->orderByRaw("CASE WHEN status = 'pending' THEN 0 ELSE 1 END")
            ->orderByDesc('created_at')
            ->get();

        $outgoing = MoneyRequest::with(['requesterUser', 'payerUser'])
            ->where('requester_user_id', $user->id)
            ->orderByRaw("CASE WHEN status = 'pending' THEN 0 ELSE 1 END")
            ->orderByDesc('created_at')
            ->get();

        $pendingIncomingCount = $incoming->where('status', 'pending')->count();

        return [
            'incoming' => $incoming,
            'outgoing' => $outgoing,
            'pending_incoming_count' => $pendingIncomingCount,
        ];
    }

    /**
     * Accept a money request as the payer, atomically executing TransferService and linking transaction_id.
     *
     * @return array{money_request: MoneyRequest, transaction: Transaction}
     */
    public function accept(User $payer, MoneyRequest $moneyRequest, string $mpin): array
    {
        return DB::transaction(function () use ($payer, $moneyRequest, $mpin) {
            /** @var MoneyRequest $lockedRequest */
            $lockedRequest = MoneyRequest::with(['requesterUser', 'payerUser'])
                ->where('id', $moneyRequest->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($lockedRequest->status !== 'pending') {
                throw new FintechException(
                    message: "This money request cannot be accepted because its status is '{$lockedRequest->status}'.",
                    errorCode: 'MONEY_REQUEST_NOT_PENDING',
                    statusCode: 422
                );
            }

            if ($lockedRequest->expires_at->isPast()) {
                $lockedRequest->update(['status' => 'expired']);
                throw new FintechException(
                    message: 'This money request has expired.',
                    errorCode: 'MONEY_REQUEST_EXPIRED',
                    statusCode: 422
                );
            }

            $requester = $lockedRequest->requesterUser;

            // Execute transfer atomically via TransferService
            $tx = $this->transferService->transfer(
                sender: $payer,
                recipientIdentifier: $requester->email,
                amountMinor: (int) $lockedRequest->amount,
                mpin: $mpin,
                note: $lockedRequest->note,
                recipientEmail: $requester->email,
                transactionType: 'money_request'
            );

            $lockedRequest->update([
                'status' => 'accepted',
                'transaction_id' => $tx->id,
                'responded_at' => now(),
            ]);

            AuditLogService::record(
                action: 'money_request_accepted',
                actorUserId: $payer->id,
                targetType: MoneyRequest::class,
                targetId: $lockedRequest->id,
                oldValues: ['status' => 'pending'],
                newValues: [
                    'status' => 'accepted',
                    'transaction_id' => $tx->id,
                    'amount' => $lockedRequest->amount,
                ]
            );

            return [
                'money_request' => $lockedRequest->fresh(['requesterUser', 'payerUser']),
                'transaction' => $tx->fresh(['ledgerEntries']),
            ];
        }, 3);
    }

    /**
     * Reject a money request (payer only).
     */
    public function reject(User $payer, MoneyRequest $moneyRequest): MoneyRequest
    {
        return DB::transaction(function () use ($payer, $moneyRequest) {
            $lockedRequest = MoneyRequest::where('id', $moneyRequest->id)->lockForUpdate()->firstOrFail();

            if ($lockedRequest->status !== 'pending') {
                throw new FintechException(
                    message: "This money request cannot be rejected because its status is '{$lockedRequest->status}'.",
                    errorCode: 'MONEY_REQUEST_NOT_PENDING',
                    statusCode: 422
                );
            }

            if ($lockedRequest->expires_at->isPast()) {
                $lockedRequest->update(['status' => 'expired']);
                throw new FintechException(
                    message: 'This money request has already expired.',
                    errorCode: 'MONEY_REQUEST_EXPIRED',
                    statusCode: 422
                );
            }

            $lockedRequest->update([
                'status' => 'rejected',
                'responded_at' => now(),
            ]);

            AuditLogService::record(
                action: 'money_request_rejected',
                actorUserId: $payer->id,
                targetType: MoneyRequest::class,
                targetId: $lockedRequest->id,
                oldValues: ['status' => 'pending'],
                newValues: ['status' => 'rejected']
            );

            return $lockedRequest->fresh(['requesterUser', 'payerUser']);
        }, 3);
    }

    /**
     * Cancel a money request (requester only).
     */
    public function cancel(User $requester, MoneyRequest $moneyRequest): MoneyRequest
    {
        return DB::transaction(function () use ($requester, $moneyRequest) {
            $lockedRequest = MoneyRequest::where('id', $moneyRequest->id)->lockForUpdate()->firstOrFail();

            if ($lockedRequest->status !== 'pending') {
                throw new FintechException(
                    message: "This money request cannot be cancelled because its status is '{$lockedRequest->status}'.",
                    errorCode: 'MONEY_REQUEST_NOT_PENDING',
                    statusCode: 422
                );
            }

            if ($lockedRequest->expires_at->isPast()) {
                $lockedRequest->update(['status' => 'expired']);
                throw new FintechException(
                    message: 'This money request has already expired.',
                    errorCode: 'MONEY_REQUEST_EXPIRED',
                    statusCode: 422
                );
            }

            $lockedRequest->update([
                'status' => 'cancelled',
                'responded_at' => now(),
            ]);

            AuditLogService::record(
                action: 'money_request_cancelled',
                actorUserId: $requester->id,
                targetType: MoneyRequest::class,
                targetId: $lockedRequest->id,
                oldValues: ['status' => 'pending'],
                newValues: ['status' => 'cancelled']
            );

            return $lockedRequest->fresh(['requesterUser', 'payerUser']);
        }, 3);
    }
}
