<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class UserController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $users = User::query()
            ->when($request->filled('role'), fn($query) => $query->where('role', $request->string('role')->toString()))
            ->latest()
            ->paginate(min($request->integer('per_page', 15), 100));

        return response()->json($users);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255', 'unique:users,email'],
            'password' => ['required', 'string', 'min:8'],
            'role' => ['required', Rule::in([User::ROLE_ADMIN, User::ROLE_SALES, User::ROLE_DELIVERY])],
        ]);

        $user = User::query()->create($validated);

        return response()->json(['data' => $user->only(['id', 'name', 'email', 'role'])], 201);
    }

    public function show(User $user): JsonResponse
    {
        return response()->json(['data' => $user->only(['id', 'name', 'email', 'role', 'created_at'])]);
    }

    public function update(Request $request, User $user): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['sometimes', 'string', 'max:255'],
            'email' => ['sometimes', 'email', 'max:255', Rule::unique('users', 'email')->ignore($user->id)],
            'password' => ['sometimes', 'string', 'min:8'],
            'role' => ['sometimes', Rule::in([User::ROLE_ADMIN, User::ROLE_SALES, User::ROLE_DELIVERY])],
        ]);

        $user->update($validated);

        return response()->json(['data' => $user->only(['id', 'name', 'email', 'role'])]);
    }
}
