<?php

namespace App\Http\Middleware;

use App\Models\User;
use App\Services\Auth\JwtService;
use Closure;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;
use Throwable;

class AuthenticateJwt
{
    public function __construct(private readonly JwtService $jwtService) {}

    public function handle(Request $request, Closure $next): Response
    {
        $token = $request->bearerToken();

        if (! $token) {
            return new JsonResponse(['message' => 'Unauthenticated.'], 401);
        }

        try {
            $payload = $this->jwtService->decode($token);
            $user = User::query()->find($payload['sub'] ?? null);
        } catch (Throwable) {
            return new JsonResponse(['message' => 'Invalid or expired token.'], 401);
        }

        if (! $user) {
            return new JsonResponse(['message' => 'User not found.'], 401);
        }

        $request->setUserResolver(fn(): User => $user);

        return $next($request);
    }
}
