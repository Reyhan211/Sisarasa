<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\PaymentResource;
use App\Models\FoodPackage;
use App\Services\OrderService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CheckoutController extends Controller
{
    public function __construct(private OrderService $orders)
    {
    }

    /** Ringkasan harga keranjang + pratinjau kupon (tanpa membuat pesanan). */
    public function quote(Request $request): JsonResponse
    {
        $data = $request->validate([
            'items' => ['required', 'array', 'min:1', 'max:20'],
            'items.*.package_id' => ['required', 'integer', 'distinct'],
            'items.*.qty' => ['required', 'integer', 'min:1', 'max:'.config('sisarasa.max_qty_per_package')],
            'coupon_code' => ['nullable', 'string', 'max:30'],
        ]);

        $packages = FoodPackage::whereIn('id', collect($data['items'])->pluck('package_id'))->get()->keyBy('id');

        $subtotal = 0;
        foreach ($data['items'] as $item) {
            $pkg = $packages->get($item['package_id']);
            abort_unless($pkg, 422, 'One of the packages is no longer available.');
            $subtotal += $pkg->promo_price * $item['qty'];
        }

        $coupon = filled($data['coupon_code'] ?? null)
            ? $this->orders->previewCoupon($data['coupon_code'], $subtotal)
            : null;

        $discount = $coupon['discount'] ?? 0;
        $fee = (int) config('sisarasa.service_fee');

        return response()->json(['data' => [
            'subtotal' => $subtotal,
            'service_fee' => $fee,
            'discount' => $discount,
            'total' => max(0, $subtotal + $fee - $discount),
            'coupon' => $coupon,
            'payment_methods' => config('sisarasa.payment_methods'),
        ]]);
    }

    public function validateCoupon(Request $request): JsonResponse
    {
        $data = $request->validate([
            'code' => ['required', 'string', 'max:30'],
            'subtotal' => ['required', 'integer', 'min:0'],
        ]);

        return response()->json(['data' => $this->orders->previewCoupon($data['code'], (int) $data['subtotal'])]);
    }

    /** Bayar keranjang. Membuat satu pesanan per paket dan mengurangi stok. */
    public function checkout(Request $request): JsonResponse
    {
        $data = $request->validate([
            'items' => ['required', 'array', 'min:1', 'max:20'],
            'items.*.package_id' => ['required', 'integer', 'distinct'],
            'items.*.qty' => ['required', 'integer', 'min:1', 'max:'.config('sisarasa.max_qty_per_package')],
            'payment_method' => ['required', 'in:'.implode(',', config('sisarasa.payment_methods'))],
            'coupon_code' => ['nullable', 'string', 'max:30'],
        ]);

        $payment = $this->orders->checkout(
            $request->user(),
            $data['items'],
            $data['payment_method'],
            $data['coupon_code'] ?? null,
        );

        return response()->json(['data' => (new PaymentResource($payment))->resolve($request)], 201);
    }
}
