<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Order\StoreOrderRequest;
use App\Models\Order;
use App\Models\User;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Filesystem\FilesystemAdapter;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Throwable;

class OrderController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $perPage = min($request->integer('per_page', 15), 100);

        $orders = Order::query()
            ->with(['creator:id,name,email', 'assignee:id,name,email'])
            ->when($user->role === User::ROLE_SALES, fn(Builder $query) => $query->where('created_by', $user->id))
            ->when($request->filled('status'), fn(Builder $query) => $query->where('status', $request->string('status')))
            ->latest()
            ->paginate($perPage);

        return response()->json($orders);
    }

    public function show(Request $request, Order $order): JsonResponse
    {
        $user = $request->user();

        abort_if($user->role === User::ROLE_SALES && $order->created_by !== $user->id, 403, 'Forbidden.');

        $order->load(['creator:id,name,email', 'assignee:id,name,email']);

        return response()->json(['data' => $order]);
    }

    public function store(StoreOrderRequest $request): JsonResponse
    {
        $user = $request->user();
        $idempotencyKey = (string) ($request->header('X-Idempotency-Key') ?: $request->input('idempotency_key') ?: Str::uuid());

        $existingOrder = Order::query()
            ->where('created_by', $user->id)
            ->where('idempotency_key', $idempotencyKey)
            ->first();

        if ($existingOrder) {
            return response()->json(['data' => $existingOrder], 200);
        }

        $disk = config('filesystems.default');
        $file = $request->file('image');
        $path = 'orders/' . now()->format('Y/m') . '/' . $idempotencyKey . '.' . $file->getClientOriginalExtension();
        /** @var FilesystemAdapter $storage */
        $storage = Storage::disk($disk);

        try {
            $storage->put($path, file_get_contents($file->getRealPath()), [
                'visibility' => 'public',
                'ContentType' => $file->getMimeType(),
            ]);

            $imageUrl = $storage->url($path);

            $order = DB::transaction(function () use ($request, $user, $path, $imageUrl, $idempotencyKey) {
                return Order::query()->create([
                    'created_by' => $user->id,
                    'assigned_to' => $request->input('assigned_to'),
                    'latitude' => $request->input('latitude'),
                    'longitude' => $request->input('longitude'),
                    'image_url' => $imageUrl,
                    'image_path' => $path,
                    'status' => $request->input('status') ?: ($request->filled('assigned_to') ? Order::STATUS_ASSIGNED : Order::STATUS_PENDING),
                    'amount' => $request->input('amount'),
                    'idempotency_key' => $idempotencyKey,
                ]);
            }, 3);
        } catch (Throwable $throwable) {
            Log::error('Order creation failed.', [
                'user_id' => $user->id,
                'idempotency_key' => $idempotencyKey,
                'error' => $throwable->getMessage(),
            ]);

            if ($storage->exists($path)) {
                $storage->delete($path);
            }

            throw $throwable;
        }

        return response()->json(['data' => $order->load(['creator:id,name,email', 'assignee:id,name,email'])], 201);
    }
}
