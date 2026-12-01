<?php

namespace App\Policies;

use App\Models\MoneyRequest;
use App\Models\User;

class MoneyRequestPolicy
{
    /**
     * Only the designated payer can accept a money request.
     */
    public function accept(User $user, MoneyRequest $moneyRequest): bool
    {
        return (int) $moneyRequest->payer_user_id === (int) $user->id;
    }

    /**
     * Only the designated payer can reject a money request.
     */
    public function reject(User $user, MoneyRequest $moneyRequest): bool
    {
        return (int) $moneyRequest->payer_user_id === (int) $user->id;
    }

    /**
     * Only the requester can cancel a money request.
     */
    public function cancel(User $user, MoneyRequest $moneyRequest): bool
    {
        return (int) $moneyRequest->requester_user_id === (int) $user->id;
    }
}
