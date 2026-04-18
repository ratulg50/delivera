<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\LoginRequest;
use App\Models\User;
use App\Services\Auth\JwtService;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function __construct(private readonly JwtService $jwtService) {}

    public function login(LoginRequest $request): JsonResponse
    {
        $user = User::query()->where('email', $request->string('email'))->first();

        if (! $user || ! Hash::check($request->string('password'), $user->password)) {
            return response()->json(['message' => 'Invalid credentials.'], 422);
        }

        $token = $this->jwtService->encode([
            'sub' => $user->id,
            'role' => $user->role,
            'email' => $user->email,
        ]);

        return response()->json([
            'token' => $token,
            'expires_in' => (int) env('JWT_TTL', 86400),
            'user' => $user->only(['id', 'name', 'email', 'role']),
        ]);
    }

    public function me(): JsonResponse
    {
        return response()->json([
            'user' => request()->user()?->only(['id', 'name', 'email', 'role']),
        ]);
    }

    public function logout(): JsonResponse
    {
        return response()->json([
            'message' => 'Client-side logout completed.',
        ]);
    }
}
