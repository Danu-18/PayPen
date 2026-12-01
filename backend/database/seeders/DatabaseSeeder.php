<?php

namespace Database\Seeders;

use App\Models\User;
use App\Services\DepositService;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        $this->call([
            SystemWalletSeeder::class,
        ]);

        // Seed 2 demo customer accounts pre-funded via DepositService (zero ledger drift)
        $depositService = app(DepositService::class);

        $demoCustomers = [
            [
                'email' => 'alice@paypen.test',
                'name' => 'Alice Khan',
                'password' => 'Password@123',
                'mpin' => '1234',
                'initial_deposit_minor' => 2500000, // PKR 25,000.00
            ],
            [
                'email' => 'bob@paypen.test',
                'name' => 'Bob Ahmed',
                'password' => 'Password@123',
                'mpin' => '5678',
                'initial_deposit_minor' => 1000000, // PKR 10,000.00
            ],
        ];

        foreach ($demoCustomers as $customer) {
            $user = User::firstOrCreate(
                ['email' => $customer['email']],
                [
                    'name' => $customer['name'],
                    'password' => Hash::make($customer['password']),
                    'role' => 'user',
                    'email_verified_at' => now(),
                    'mpin_hash' => Hash::make($customer['mpin']),
                    'is_active' => true,
                ]
            );

            $wallet = $user->wallet()->first();
            if ($wallet && $wallet->balance === 0 && $wallet->ledgerEntries()->count() === 0) {
                $depositService->deposit($user, $customer['initial_deposit_minor'], [
                    'card_number' => '4242424242424242',
                    'exp_month' => '12',
                    'exp_year' => '2028',
                    'cvc' => '123',
                ]);
            }
        }
    }
}
