<?php

namespace App\Services\Auth;

use Firebase\JWT\JWT;
use Firebase\JWT\Key;

class JwtService
{
    public function encode(array $claims): string
    {
        $now = now()->timestamp;

        $payload = array_merge([
            'iss' => config('app.url'),
            'iat' => $now,
            'exp' => $now + (int) env('JWT_TTL', 86400),
        ], $claims);

        return JWT::encode($payload, $this->secret(), 'HS256');
    }

    /**
     * @return array<string, mixed>
     */
    public function decode(string $token): array
    {
        return (array) JWT::decode($token, new Key($this->secret(), 'HS256'));
    }

    private function secret(): string
    {
        return (string) (env('JWT_SECRET') ?: config('app.key'));
    }
}
