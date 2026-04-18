<?php

namespace Database\Seeders;

use App\Models\Order;
use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        $admin = User::factory()->create([
            'name' => 'Test User',
            'email' => 'test@example.com',
            'role' => User::ROLE_ADMIN,
        ]);

        $salesUsers = User::factory(3)->create([
            'role' => User::ROLE_SALES,
        ]);

        $deliveryUsers = User::factory(3)->create([
            'role' => User::ROLE_DELIVERY,
        ]);

        Order::factory(12)->create()->each(function (Order $order) use ($salesUsers, $deliveryUsers): void {
            $assignedUser = fake()->boolean(70) ? $deliveryUsers->random() : null;

            $order->update([
                'created_by' => $salesUsers->random()->id,
                'assigned_to' => $assignedUser?->id,
                'status' => $assignedUser
                    ? fake()->randomElement([Order::STATUS_ASSIGNED, Order::STATUS_DELIVERED])
                    : Order::STATUS_PENDING,
            ]);
        });

        $admin->createdOrders()->saveMany(Order::factory(2)->make());
    }
}
