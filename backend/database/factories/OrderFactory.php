<?php

namespace Database\Factories;

use App\Models\Order;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Order>
 */
class OrderFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'created_by' => User::factory(),
            'assigned_to' => null,
            'latitude' => fake()->latitude(),
            'longitude' => fake()->longitude(),
            'image_url' => fake()->imageUrl(1200, 900, 'deliveries', true),
            'image_path' => 'orders/' . fake()->uuid() . '.jpg',
            'status' => Order::STATUS_PENDING,
            'amount' => fake()->randomFloat(2, 50, 1500),
            'idempotency_key' => fake()->uuid(),
        ];
    }
}
