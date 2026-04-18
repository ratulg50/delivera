<?php

namespace App\Providers;

use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        RateLimiter::for('api', function (Request $request) {
            $identifier = optional($request->user())->id ?: $request->ip();

            return [
                Limit::perMinute(120)->by($identifier),
                Limit::perMinute(20)->by($request->ip())->response(fn() => response()->json([
                    'message' => 'Too many requests.',
                ], 429)),
            ];
        });
    }
}
