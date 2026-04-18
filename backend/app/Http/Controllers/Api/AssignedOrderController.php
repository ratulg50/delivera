<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Order\UpdateOrderStatusRequest;
use App\Models\Order;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AssignedOrderController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $orders = Order::query()
            ->with(['creator:id,name,email'])
            ->where('assigned_to', $request->user()->id)
            ->latest()
            ->paginate(min($request->integer('per_page', 15), 100));

        return response()->json($orders);
    }

    public function updateStatus(UpdateOrderStatusRequest $request, Order $order): JsonResponse
    {
        abort_if($order->assigned_to !== $request->user()->id, 403, 'Forbidden.');

        $order->update([
            'status' => $request->string('status')->toString(),
        ]);

        return response()->json(['data' => $order->fresh()]);
    }
}
