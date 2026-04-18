<?php

use App\Http\Controllers\Api\AnalyticsController;
use App\Http\Controllers\Api\AssignedOrderController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\OrderController;
use App\Http\Controllers\Api\UserController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->middleware('throttle:api')->group(function (): void {
    Route::post('/auth/login', [AuthController::class, 'login']);

    Route::middleware('auth.jwt')->group(function (): void {
        Route::get('/auth/me', [AuthController::class, 'me']);
        Route::post('/auth/logout', [AuthController::class, 'logout']);

        Route::get('/orders', [OrderController::class, 'index'])->middleware('role:admin,sales');
        Route::post('/orders', [OrderController::class, 'store'])->middleware('role:admin,sales');
        Route::get('/orders/{order}', [OrderController::class, 'show'])->middleware('role:admin,sales');

        Route::get('/assigned-orders', [AssignedOrderController::class, 'index'])->middleware('role:delivery');
        Route::patch('/assigned-orders/{order}/status', [AssignedOrderController::class, 'updateStatus'])->middleware('role:delivery');

        Route::get('/analytics', [AnalyticsController::class, 'index'])->middleware('role:admin');

        Route::apiResource('users', UserController::class)
            ->only(['index', 'store', 'show', 'update'])
            ->middleware('role:admin');
    });
});
