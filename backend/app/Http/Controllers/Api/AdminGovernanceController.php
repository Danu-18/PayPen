<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\TransactionResource;
use App\Http\Resources\WalletResource;
use App\Models\AuditLog;
use App\Models\Transaction;
use App\Models\User;
use App\Models\Wallet;
use App\Services\AdminGovernanceService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AdminGovernanceController extends Controller
{
    public function __construct(
        protected AdminGovernanceService $governanceService
    ) {}

    /**
     * List customer users with wallet balances, status (active/frozen), and search filter.
     */
    public function users(Request $request): JsonResponse
    {
        $query = User::with('wallet')
            ->where('role', 'user')
            ->orderByDesc('created_at');

        if ($request->filled('search')) {
            $term = '%' . strtolower(trim((string) $request->input('search'))) . '%';
            $query->where(function ($q) use ($term) {
                $q->whereRaw('LOWER(name) LIKE ?', [$term])
                    ->orWhereRaw('LOWER(email) LIKE ?', [$term])
                    ->orWhereHas('wallet', function ($wq) use ($term) {
                        $wq->whereRaw('LOWER(wallet_code) LIKE ?', [$term]);
                    });
            });
        }

        if ($request->filled('status') && in_array($request->input('status'), ['active', 'frozen'], true)) {
            $status = $request->input('status');
            $query->whereHas('wallet', fn ($wq) => $wq->where('status', $status));
        }

        $users = $query->paginate(15);

        return response()->json([
            'users' => $users->getCollection()->map(fn (User $u) => [
                'id' => $u->id,
                'name' => $u->name,
                'email' => $u->email,
                'role' => $u->role,
                'is_email_verified' => $u->is_email_verified,
                'has_mpin' => $u->has_mpin,
                'is_active' => (bool) $u->is_active,
                'created_at' => $u->created_at?->toIso8601String(),
                'wallet' => $u->wallet ? new WalletResource($u->wallet) : null,
            ]),
            'pagination' => [
                'current_page' => $users->currentPage(),
                'last_page' => $users->lastPage(),
                'per_page' => $users->perPage(),
                'total' => $users->total(),
            ],
        ]);
    }

    /**
     * Toggle wallet status between active and frozen with mandatory reason (logged in audit_logs).
     */
    public function updateWalletStatus(Request $request, int $id): JsonResponse
    {
        $validated = $request->validate([
            'status' => ['required', 'string', 'in:active,frozen'],
            'reason' => ['required', 'string', 'min:3', 'max:500'],
        ]);

        $wallet = Wallet::findOrFail($id);

        $updated = $this->governanceService->updateWalletStatus(
            admin: $request->user(),
            wallet: $wallet,
            newStatus: $validated['status'],
            reason: $validated['reason']
        );

        return response()->json([
            'message' => $updated->status === 'frozen'
                ? "Wallet {$updated->wallet_code} has been frozen."
                : "Wallet {$updated->wallet_code} has been reactivated.",
            'wallet' => new WalletResource($updated),
        ]);
    }

    /**
     * List all platform transactions for admin inspection & reversal operations.
     */
    public function transactions(Request $request): JsonResponse
    {
        $query = Transaction::with(['initiatedByUser', 'ledgerEntries'])
            ->orderByDesc('created_at')
            ->orderByDesc('id');

        if ($request->filled('search')) {
            $term = '%' . strtolower(trim((string) $request->input('search'))) . '%';
            $query->where(function ($q) use ($term) {
                $q->whereRaw('LOWER(reference_id) LIKE ?', [$term])
                    ->orWhereRaw('LOWER(description) LIKE ?', [$term])
                    ->orWhereHas('initiatedByUser', function ($uq) use ($term) {
                        $uq->whereRaw('LOWER(name) LIKE ?', [$term])
                            ->orWhereRaw('LOWER(email) LIKE ?', [$term]);
                    });
            });
        }

        if ($request->filled('type') && $request->input('type') !== 'all') {
            $query->where('type', $request->input('type'));
        }

        if ($request->filled('status') && $request->input('status') !== 'all') {
            $query->where('status', $request->input('status'));
        }

        $transactions = $query->paginate(15);

        return response()->json([
            'transactions' => TransactionResource::collection($transactions),
            'pagination' => [
                'current_page' => $transactions->currentPage(),
                'last_page' => $transactions->lastPage(),
                'per_page' => $transactions->perPage(),
                'total' => $transactions->total(),
            ],
        ]);
    }

    /**
     * List transactions flagged for risk review.
     */
    public function riskAlerts(Request $request): JsonResponse
    {
        $alerts = Transaction::with(['initiatedByUser', 'ledgerEntries'])
            ->where('flagged_for_review', true)
            ->orderByDesc('created_at')
            ->paginate(15);

        return response()->json([
            'alerts' => TransactionResource::collection($alerts),
            'pagination' => [
                'current_page' => $alerts->currentPage(),
                'last_page' => $alerts->lastPage(),
                'per_page' => $alerts->perPage(),
                'total' => $alerts->total(),
            ],
        ]);
    }

    /**
     * Dismiss a flagged risk alert (logged in audit_logs).
     */
    public function dismissRiskAlert(Request $request, int $id): JsonResponse
    {
        $validated = $request->validate([
            'reason' => ['nullable', 'string', 'max:500'],
        ]);

        $transaction = Transaction::findOrFail($id);

        $updated = $this->governanceService->dismissRiskAlert(
            admin: $request->user(),
            transaction: $transaction,
            reason: $validated['reason'] ?? null
        );

        return response()->json([
            'message' => 'Risk alert dismissed successfully.',
            'transaction' => new TransactionResource($updated),
        ]);
    }

    /**
     * Reverse a completed transaction with mandatory reason.
     */
    public function reverseTransaction(Request $request, int $id): JsonResponse
    {
        $validated = $request->validate([
            'reason' => ['required', 'string', 'min:3', 'max:500'],
        ]);

        $result = $this->governanceService->reverseTransaction(
            admin: $request->user(),
            transactionId: $id,
            reason: $validated['reason']
        );

        return response()->json([
            'message' => 'Transaction reversed successfully. Offsetting ledger entries posted.',
            'original_transaction' => new TransactionResource($result['original']),
            'reversal_transaction' => new TransactionResource($result['reversal']),
        ], 201);
    }

    /**
     * Get configurable system settings.
     */
    public function getSettings(): JsonResponse
    {
        return response()->json([
            'settings' => $this->governanceService->getSettings(),
        ]);
    }

    /**
     * Update configurable system settings (logged in audit_logs).
     */
    public function updateSettings(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'fee_percentage' => ['sometimes', 'numeric', 'min:0', 'max:25'],
            'max_single_transfer_minor' => ['sometimes', 'integer', 'min:100'],
            'daily_transfer_limit_minor' => ['sometimes', 'integer', 'min:100'],
            'fraud_flag_threshold_minor' => ['sometimes', 'integer', 'min:100'],
            'monthly_receive_limit_minor' => ['sometimes', 'integer', 'min:100'],
        ]);

        $settings = $this->governanceService->updateSettings($request->user(), $validated);

        return response()->json([
            'message' => 'System settings updated successfully.',
            'settings' => $settings,
        ]);
    }

    /**
     * Paginated read-only immutable audit log viewer.
     */
    public function auditLogs(Request $request): JsonResponse
    {
        $query = AuditLog::with('actorUser')
            ->orderByDesc('created_at')
            ->orderByDesc('id');

        if ($request->filled('action') && $request->input('action') !== 'all') {
            $query->where('action', $request->input('action'));
        }

        $logs = $query->paginate(20);

        return response()->json([
            'audit_logs' => $logs->getCollection()->map(fn (AuditLog $log) => [
                'id' => $log->id,
                'action' => $log->action,
                'actor' => $log->actorUser ? [
                    'id' => $log->actorUser->id,
                    'name' => $log->actorUser->name,
                    'email' => $log->actorUser->email,
                    'role' => $log->actorUser->role,
                ] : null,
                'target_type' => $log->target_type ? class_basename($log->target_type) : null,
                'target_id' => $log->target_id,
                'old_values' => $log->old_values,
                'new_values' => $log->new_values,
                'ip_address' => $log->ip_address,
                'created_at' => $log->created_at?->toIso8601String(),
            ]),
            'pagination' => [
                'current_page' => $logs->currentPage(),
                'last_page' => $logs->lastPage(),
                'per_page' => $logs->perPage(),
                'total' => $logs->total(),
            ],
        ]);
    }
}
