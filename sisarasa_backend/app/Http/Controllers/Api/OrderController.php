<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\OrderResource;
use App\Models\Order;
use App\Models\Report;
use App\Services\OrderService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class OrderController extends Controller
{
    public function __construct(private OrderService $orders)
    {
    }

    public function index(Request $request): JsonResponse
    {
        $request->validate([
            'status' => ['nullable', 'in:paid,completed,expired,cancelled'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
        ]);

        $query = Order::with(['store', 'package'])
            ->where('user_id', $request->user()->id)
            ->latest('id');

        if ($request->filled('status')) {
            $query->where('status', $request->input('status'));
        }

        return OrderResource::collection($query->paginate((int) $request->integer('per_page', 20)))->response();
    }

    public function show(Request $request, Order $order): JsonResponse
    {
        $this->authorizeOwner($request, $order);

        return response()->json(['data' => (new OrderResource($order->load(['store', 'package'])))->resolve($request)]);
    }

    public function cancel(Request $request, Order $order): JsonResponse
    {
        $this->authorizeOwner($request, $order);

        $order = $this->orders->cancelByCustomer($order);

        return response()->json(['data' => (new OrderResource($order))->resolve($request)]);
    }

    /** Laporkan masalah pada pesanan (setara report_sheet.dart). */
    public function report(Request $request, Order $order): JsonResponse
    {
        $this->authorizeOwner($request, $order);

        $data = $request->validate([
            'reason' => ['required', 'string', 'in:'.implode(',', config('sisarasa.order_report_reasons'))],
            'message' => ['nullable', 'string', 'max:1000'],
        ]);

        Report::create([
            'user_id' => $request->user()->id,
            'type' => 'order',
            'order_id' => $order->id,
            'store_id' => $order->store_id,
            'reason' => $data['reason'],
            'message' => $data['message'] ?? null,
        ]);

        return response()->json(['message' => 'Report received. Our team will look into it.'], 201);
    }

    private function authorizeOwner(Request $request, Order $order): void
    {
        abort_unless($order->user_id === $request->user()->id, 404);
    }
}
