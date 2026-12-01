<?php

namespace App\Exceptions;

class MonthlyReceiveLimitExceededException extends FintechException
{
    public function __construct(string $message = 'Monthly incoming limit exceeded.')
    {
        parent::__construct($message, 'MONTHLY_RECEIVE_LIMIT_EXCEEDED', 422);
    }
}
