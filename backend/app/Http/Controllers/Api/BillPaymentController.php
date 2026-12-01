<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\TransactionResource;
use App\Http\Resources\UtilityBillResource;
use App\Http\Resources\WalletResource;
use App\Models\UtilityBill;
use App\Services\BillPaymentService;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class BillPaymentController extends Controller
{
    public function __construct(
        protected BillPaymentService $billPaymentService
    ) {}

    /**
     * List available sandbox demo bills for reference drawer.
     */
    public function index(Request $request): JsonResponse
    {
        $query = UtilityBill::with('billerWallet')->orderBy('category')->orderBy('consumer_number');

        if ($request->filled('category')) {
            $query->where('category', $request->input('category'));
        }

        return response()->json([
            'bills' => UtilityBillResource::collection($query->get()),
        ]);
    }

    /**
     * Look up a utility bill by category and consumer_number.
     */
    public function lookup(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'category' => ['required', 'string', 'in:electricity,gas,internet,mobile_topup'],
            'consumer_number' => ['required', 'string', 'max:64'],
        ]);

        try {
            $bill = $this->billPaymentService->lookup(
                $validated['category'],
                $validated['consumer_number']
            );
        } catch (ModelNotFoundException) {
            return response()->json([
                'message' => 'No utility bill found matching that category and consumer number.',
                'code' => 'BILL_NOT_FOUND',
            ], 404);
        }

        return response()->json([
            'bill' => new UtilityBillResource($bill),
        ]);
    }

    /**
     * Pay a utility bill atomically with MPIN + Idempotency-Key.
     */
    public function pay(Request $request, int $id): JsonResponse
    {
        $validated = $request->validate([
            'mpin' => ['required', 'digits:4'],
        ]);

        try {
            $result = $this->billPaymentService->payBill(
                user: $request->user(),
                billId: $id,
                mpin: (string) $validated['mpin']
            );
        } catch (ModelNotFoundException) {
            return response()->json([
                'message' => 'Utility bill not found.',
                'code' => 'BILL_NOT_FOUND',
            ], 404);
        }

        return response()->json([
            'message' => 'Utility bill paid successfully.',
            'bill' => new UtilityBillResource($result['bill']),
            'transaction' => new TransactionResource($result['transaction']),
            'wallet' => new WalletResource($request->user()->wallet()->first()),
        ], 201);
    }
}
