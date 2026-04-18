<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

class AnalyticsController extends Controller
{
    public function index(): JsonResponse
    {
        $totals = Order::query()
            ->selectRaw('COUNT(*) as total_orders')
            ->selectRaw('COALESCE(SUM(amount), 0) as total_revenue')
            ->first();

        $ordersByStatus = Order::query()
            ->select('status')
            ->selectRaw('COUNT(*) as total')
            ->groupBy('status')
            ->orderBy('status')
            ->get();

        $salesPerformance = User::query()
            ->where('role', User::ROLE_SALES)
            ->leftJoin('orders', 'orders.created_by', '=', 'users.id')
            ->groupBy('users.id', 'users.name')
            ->select('users.id', 'users.name')
            ->selectRaw('COUNT(orders.id) as total_orders')
            ->selectRaw('COALESCE(SUM(orders.amount), 0) as total_revenue')
            ->orderByDesc('total_revenue')
            ->get();

        $deliveryPerformance = User::query()
            ->where('role', User::ROLE_DELIVERY)
            ->leftJoin('orders', 'orders.assigned_to', '=', 'users.id')
            ->groupBy('users.id', 'users.name')
            ->select('users.id', 'users.name')
            ->selectRaw('COUNT(orders.id) as assigned_orders')
            ->selectRaw("SUM(CASE WHEN orders.status = 'delivered' THEN 1 ELSE 0 END) as delivered_orders")
            ->orderByDesc('delivered_orders')
            ->get();

        $dailyTrend = Order::query()
            ->selectRaw('DATE(created_at) as label')
            ->selectRaw('COUNT(*) as orders')
            ->selectRaw('COALESCE(SUM(amount), 0) as revenue')
            ->where('created_at', '>=', now()->subDays(14)->startOfDay())
            ->groupBy(DB::raw('DATE(created_at)'))
            ->orderBy('label')
            ->get();

        return response()->json([
            'total_orders' => (int) ($totals->total_orders ?? 0),
            'total_revenue' => (float) ($totals->total_revenue ?? 0),
            'orders_by_status' => $ordersByStatus,
            'sales_performance' => $salesPerformance,
            'delivery_performance' => $deliveryPerformance,
            'daily_trend' => $dailyTrend,
        ]);
    }
}
