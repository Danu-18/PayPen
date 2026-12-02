<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class TransferRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    protected function prepareForValidation(): void
    {
        if (! $this->filled('recipient') && $this->filled('recipient_email')) {
            $this->merge([
                'recipient' => $this->input('recipient_email'),
            ]);
        }
    }

    public function rules(): array
    {
        return [
            'recipient' => ['required', 'string', 'max:255'],
            'amount' => ['required', 'integer', 'min:100'],
            'mpin' => ['required', 'string', 'size:4', 'regex:/^[0-9]{4}$/'],
            'note' => ['nullable', 'string', 'max:255'],
        ];
    }

    public function messages(): array
    {
        return [
            'recipient.required' => 'Recipient email address or Wallet ID is required.',
            'amount.min' => 'The minimum transfer amount is 1.00 PKR (100 Paisa).',
            'mpin.required' => '4-digit MPIN is required to authorize transfers.',
            'mpin.regex' => 'MPIN must consist of exactly 4 numeric digits.',
        ];
    }
}
