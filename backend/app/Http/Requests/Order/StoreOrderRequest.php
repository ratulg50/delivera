<?php

namespace App\Http\Requests\Order;

use App\Models\Order;
use App\Models\User;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreOrderRequest extends FormRequest
{
    public function authorize(): bool
    {
        return in_array($this->user()?->role, [User::ROLE_ADMIN, User::ROLE_SALES], true);
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'assigned_to' => ['nullable', 'integer', Rule::exists('users', 'id')->where('role', User::ROLE_DELIVERY)],
            'latitude' => ['required', 'numeric', 'between:-90,90'],
            'longitude' => ['required', 'numeric', 'between:-180,180'],
            'image' => ['required', 'file', 'mimes:jpg,jpeg,png', 'max:1024'],
            'amount' => ['required', 'numeric', 'min:0'],
            'status' => ['nullable', Rule::in([
                Order::STATUS_PENDING,
                Order::STATUS_ASSIGNED,
                Order::STATUS_DELIVERED,
            ])],
            'idempotency_key' => ['nullable', 'uuid'],
        ];
    }
}
