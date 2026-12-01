<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class MoneyRequestResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'requester_user_id' => $this->requester_user_id,
            'payer_user_id' => $this->payer_user_id,
            'requester' => $this->whenLoaded('requesterUser', fn () => [
                'id' => $this->requesterUser->id,
                'name' => $this->requesterUser->name,
                'email' => $this->requesterUser->email,
            ]),
            'payer' => $this->whenLoaded('payerUser', fn () => [
                'id' => $this->payerUser->id,
                'name' => $this->payerUser->name,
                'email' => $this->payerUser->email,
            ]),
            'amount' => $this->amount,
            'formatted_amount' => $this->formatted_amount,
            'note' => $this->note,
            'status' => $this->status,
            'expires_at' => $this->expires_at?->toIso8601String(),
            'transaction_id' => $this->transaction_id,
            'responded_at' => $this->responded_at?->toIso8601String(),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
