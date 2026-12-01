<?php

use App\Http\Controllers\Api\AdminGovernanceController;
use App\Http\Controllers\Api\AdminReconciliationController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BillPaymentController;
use App\Http\Controllers\Api\DepositController;
use App\Http\Controllers\Api\MoneyRequestController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\TransactionController;
use App\Http\Controllers\Api\TransferController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes - PayPen Fintech System (Sprint 1, 2 & 3)
|--------------------------------------------------------------------------
*/

// Public Authentication Endpoints
Route::prefix('auth')->group(function () {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);

    // Signed Email Verification Link (named route for Laravel notifications)
    Route::get('/email/verify/{id}/{hash}', [AuthController::class, 'verifyEmail'])
        ->name('verification.verify');

    // Resend Email Verification
    Route::post('/email/resend', [AuthController::class, 'resendVerification']);

    // Password Reset (SCRUM-16)
    Route::post('/forgot-password', [AuthController::class, 'forgotPassword']);
    Route::post('/reset-password', [AuthController::class, 'resetPassword']);
});

// Authenticated Routes
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/auth/logout', [AuthController::class, 'logout']);

    // Verified Email Protected Wallet & Profile Endpoints
    Route::middleware('verified.api')->group(function () {
        Route::get('/profile', [ProfileController::class, 'show']);
        Route::post('/profile/mpin', [ProfileController::class, 'updateMpin']);

        // Utility Bills Lookup & Sandbox Demo List
        Route::get('/bills', [BillPaymentController::class, 'index']);
        Route::get('/bills/lookup', [BillPaymentController::class, 'lookup']);

        // Money Requests (Request-to-Pay)
        Route::get('/money-requests', [MoneyRequestController::class, 'index']);
        Route::post('/money-requests', [MoneyRequestController::class, 'store']);
        Route::post('/money-requests/{id}/reject', [MoneyRequestController::class, 'reject']);
        Route::post('/money-requests/{id}/cancel', [MoneyRequestController::class, 'cancel']);

        // Financial Operations (Protected by Idempotency & Concurrency Locks)
        Route::middleware('idempotent')->group(function () {
            // Simulated Card Deposit (SCRUM-18)
            Route::post('/deposits', [DepositController::class, 'store']);

            // P2P Transfer with 1.5% fee routing & MPIN check (SCRUM-11, 19, 20, 21)
            Route::post('/transfers', [TransferController::class, 'store']);

            // Utility Bill Payment (atomic bill + wallet lock + MPIN)
            Route::post('/bills/{id}/pay', [BillPaymentController::class, 'pay']);

            // Money Request Accept (payer policy + MPIN + TransferService)
            Route::post('/money-requests/{id}/accept', [MoneyRequestController::class, 'accept']);
        });

        // Transaction History & CSV Export (SCRUM-12, 22, 23, 24)
        Route::get('/transactions', [TransactionController::class, 'index']);
        Route::get('/transactions/export', [TransactionController::class, 'export']);

        // Admin-only Liquidity Audit & Operational Governance
        Route::middleware('admin')->prefix('admin')->group(function () {
            Route::get('/reconciliation', [AdminReconciliationController::class, 'index']);
            Route::get('/users', [AdminGovernanceController::class, 'users']);
            Route::patch('/wallets/{id}/status', [AdminGovernanceController::class, 'updateWalletStatus']);
            Route::get('/transactions', [AdminGovernanceController::class, 'transactions']);
            Route::post('/transactions/{id}/reverse', [AdminGovernanceController::class, 'reverseTransaction']);
            Route::get('/risk-alerts', [AdminGovernanceController::class, 'riskAlerts']);
            Route::post('/risk-alerts/{id}/dismiss', [AdminGovernanceController::class, 'dismissRiskAlert']);
            Route::get('/settings', [AdminGovernanceController::class, 'getSettings']);
            Route::patch('/settings', [AdminGovernanceController::class, 'updateSettings']);
            Route::get('/audit-logs', [AdminGovernanceController::class, 'auditLogs']);
        });
    });
});
