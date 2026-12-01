<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\MoneyRequestResource;
use App\Http\Resources\TransactionResource;
use App\Http\Resources\WalletResource;
use App\Models\MoneyRequest;
use App\Services\MoneyRequestService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class MoneyRequestController extends Controller
{
    public function __construct(
        protected MoneyRequestService $moneyRequestService
    ) {}

    /**
     * List incoming and outgoing money requests (auto-expiring overdue requests).
     */
    public function index(Request $request): JsonResponse
    {
        $data = $this->moneyRequestService->listForUser($request->user());

        return response()->json([
            'incoming' => MoneyRequestResource::collection($data['incoming']),
            'outgoing' => MoneyRequestResource::collection($data['outgoing']),
            'pending_incoming_count' => $data['pending_incoming_count'],
        ]);
    }

    /**
     * Create a new money request to another user by email.
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'payer_email' => ['required', 'email'],
            'amount' => ['required', 'integer', 'min:1'],
            'note' => ['nullable', 'string', 'max:255'],
        ]);

        $moneyRequest = $this->moneyRequestService->create(
            requester: $request->user(),
            payerEmail: (string) $validated['payer_email'],
            amountMinor: (int) $validated['amount'],
            note: $validated['note'] ?? null
        );

        return response()->json([
            'message' => 'Money request sent successfully.',
            'money_request' => new MoneyRequestResource($moneyRequest),
        ], 201);
    }

    /**
     * Accept a money request (strictly payer_user_id via Policy) with MPIN + Idempotency-Key.
     */
    public function accept(Request $request, int $id): JsonResponse
    {
        $moneyRequest = MoneyRequest::findOrFail($id);

        if (Gate::forUser($request->user())->denies('accept', $moneyRequest)) {
            return response()->json([
                'message' => 'You are not authorized to accept this money request.',
                'code' => 'FORBIDDEN',
            ], 403);
        }

        $validated = $request->validate([
            'mpin' => ['required', 'digits:4'],
        ]);

        $result = $this->moneyRequestService->accept(
            payer: $request->user(),
            moneyRequest: $moneyRequest,
            mpin: (string) $validated['mpin']
        );

        return response()->json([
            'message' => 'Money request accepted and funds transferred successfully.',
            'money_request' => new MoneyRequestResource($result['money_request']),
            'transaction' => new TransactionResource($result['transaction']),
            'wallet' => new WalletResource($request->user()->wallet()->first()),
        ], 200);
    }

    /**
     * Reject a money request (payer only).
     */
    public function reject(Request $request, int $id): JsonResponse
    {
        $moneyRequest = MoneyRequest::findOrFail($id);

        if (Gate::forUser($request->user())->denies('reject', $moneyRequest)) {
            return response()->json([
                'message' => 'You are not authorized to reject this money request.',
                'code' => 'FORBIDDEN',
            ], 403);
        }

        $updated = $this->moneyRequestService->reject($request->user(), $moneyRequest);

        return response()->json([
            'message' => 'Money request rejected.',
            'money_request' => new MoneyRequestResource($updated),
        ]);
    }

    /**
     * Cancel a money request (requester only).
     */
    public function cancel(Request $request, int $id): JsonResponse
    {
        $moneyRequest = MoneyRequest::findOrFail($id);

        if (Gate::forUser($request->user())->denies('cancel', $moneyRequest)) {
            return response()->json([
                'message' => 'You are not authorized to cancel this money request.',
                'code' => 'FORBIDDEN',
            ], 403);
        }

        $updated = $this->moneyRequestService->cancel($request->user(), $moneyRequest);

        return response()->json([
            'message' => 'Money request cancelled.',
            'money_request' => new MoneyRequestResource($updated),
        ]);
    }
}
