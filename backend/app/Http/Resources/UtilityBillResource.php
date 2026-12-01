<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UtilityBillResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'biller_wallet_id' => $this->biller_wallet_id,
            'biller_name' => $this->biller_name,
            'biller_wallet_code' => $this->whenLoaded('billerWallet', fn () => $this->billerWallet?->wallet_code),
            'category' => $this->category,
            'consumer_number' => $this->consumer_number,
            'billing_month' => $this->billing_month,
            'amount' => $this->amount,
            'formatted_amount' => $this->formatted_amount,
            'due_date' => $this->due_date?->toDateString(),
            'status' => $this->status,
            'paid_by_user_id' => $this->paid_by_user_id,
            'transaction_id' => $this->transaction_id,
            'paid_at' => $this->paid_at?->toIso8601String(),
        ];
    }
}
