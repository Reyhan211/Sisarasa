<?php

namespace App\Services;

use App\Models\Coupon;
use App\Models\FoodPackage;
use App\Models\Order;
use App\Models\Payment;
use App\Models\Store;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class OrderService
{
    public function __construct(private NotificationService $notifications)
    {
    }

    private function gateway(): PaymentGateway
    {
        return match (config('sisarasa.payment_driver')) {
            'fake' => new FakePaymentGateway(),
            default => throw new \RuntimeException('Payment driver "'.config('sisarasa.payment_driver').'" is not installed.'),
        };
    }

    /** Hitung diskon kupon untuk pratinjau di layar checkout. */
    public function previewCoupon(string $code, int $subtotal): array
    {
        $coupon = Coupon::findByCode($code);
        $reason = $coupon ? $coupon->invalidReason($subtotal) : 'Invalid coupon code';

        return [
            'valid' => $reason === null,
            'message' => $reason,
            'code' => $coupon?->code,
            'discount' => $reason === null ? $coupon->discountFor($subtotal) : 0,
        ];
    }

    /**
     * Checkout keranjang: kunci baris paket, cek stok & jam pickup, hitung total,
     * bayar lewat gateway, lalu buat satu pesanan per paket.
     *
     * @param  array<int, array{package_id:int, qty:int}>  $items
     */
    public function checkout(User $user, array $items, string $method, ?string $couponCode = null): Payment
    {
        if (! $user->canOrder()) {
            abort(403, 'Verify your phone number before placing an order.');
        }

        $wanted = collect($items)->groupBy('package_id')->map(fn ($g) => (int) $g->sum('qty'));

        return DB::transaction(function () use ($user, $wanted, $method, $couponCode) {
            $now = now();
            $packages = FoodPackage::with('store')
                ->whereIn('id', $wanted->keys())
                ->orderBy('id')
                ->lockForUpdate()
                ->get()
                ->keyBy('id');

            $max = (int) config('sisarasa.max_qty_per_package');
            $lines = [];
            $subtotal = 0;

            foreach ($wanted as $packageId => $qty) {
                $pkg = $packages->get($packageId);

                if (! $pkg || ! $pkg->store || ! $pkg->store->is_open || $pkg->store->trashed()) {
                    $this->fail('items', 'One of the packages is no longer available.');
                }
                if ($pkg->store->user_id === $user->id) {
                    $this->fail('items', 'You cannot order from your own store.');
                }
                if ($qty < 1 || $qty > $max) {
                    $this->fail('items', "You can order at most {$max} of each package.");
                }
                if (! $pkg->isOrderable($now)) {
                    $this->fail('items', "{$pkg->name} is no longer available.");
                }
                if ($pkg->stock < $qty) {
                    $this->fail('items', "Only {$pkg->stock} left of {$pkg->name}.");
                }

                $subtotal += $pkg->promo_price * $qty;
                $lines[] = [$pkg, $qty];
            }

            $discount = 0;
            $coupon = null;
            if (filled($couponCode)) {
                $coupon = Coupon::where('code', strtoupper(trim($couponCode)))->lockForUpdate()->first();
                $reason = $coupon ? $coupon->invalidReason($subtotal) : 'Invalid coupon code';
                if ($reason) {
                    $this->fail('coupon_code', $reason);
                }
                $discount = $coupon->discountFor($subtotal);
            }

            $fee = (int) config('sisarasa.service_fee');

            $payment = Payment::create([
                'reference' => 'SRPAY-'.strtoupper(Str::random(12)),
                'user_id' => $user->id,
                'method' => $method,
                'subtotal' => $subtotal,
                'service_fee' => $fee,
                'discount' => $discount,
                'total' => max(0, $subtotal + $fee - $discount),
                'coupon_code' => $coupon?->code,
                'status' => 'pending',
                'gateway' => config('sisarasa.payment_driver'),
            ]);

            $result = $this->gateway()->charge($payment);
            if ($result['status'] !== 'paid') {
                $payment->update(['status' => $result['status'], 'gateway_payload' => $result['payload']]);
                $this->fail('payment', 'Payment was not completed.');
            }

            $payment->update([
                'status' => 'paid',
                'paid_at' => $now,
                'gateway_ref' => $result['reference'],
                'gateway_payload' => $result['payload'],
            ]);

            $coupon?->increment('used_count');

            foreach ($lines as [$pkg, $qty]) {
                $pkg->decrement('stock', $qty);

                $order = Order::create([
                    'payment_id' => $payment->id,
                    'user_id' => $user->id,
                    'customer_name' => $user->name,
                    'store_id' => $pkg->store_id,
                    'package_id' => $pkg->id,
                    'package_name' => $pkg->name,
                    'normal_price' => $pkg->normal_price,
                    'unit_price' => $pkg->promo_price,
                    'qty' => $qty,
                    'total' => $pkg->promo_price * $qty,
                    'pickup_start' => $pkg->pickup_start,
                    'pickup_end' => $pkg->pickup_end,
                    'payment_method' => $method,
                    'status' => Order::PAID,
                    'pickup_deadline' => Order::computeDeadline($now, (string) $pkg->pickup_end),
                ]);
                $order->update(['code' => 'SR-'.(1000 + $order->id)]);

                $label = $pkg->pickupStartHm().' - '.$pkg->pickupEndHm();
                $this->notifications->notify($user, 'orders', 'Order confirmed',
                    "{$order->code}: {$pkg->name} ×{$qty} from {$pkg->store->name} is ready for pickup.", $order->id);
                $this->notifications->notify($user, 'pickup', 'Pickup reminder',
                    "Collect your order at {$pkg->store->name} between {$label}.", $order->id);
                $this->notifications->notify($pkg->store->owner, 'vendor', "New order from {$user->name}",
                    "{$pkg->name} ×{$qty} · pickup {$label}", $order->id, '/vendor');
            }

            return $payment->load(['orders.store', 'orders.package']);
        });
    }

    /** Pelanggan membatalkan pesanan (hanya dalam jendela 10 menit). */
    public function cancelByCustomer(Order $order): Order
    {
        return DB::transaction(function () use ($order) {
            $order = Order::lockForUpdate()->findOrFail($order->id);

            if (! $order->canCancel()) {
                $this->fail('order', 'This order can no longer be cancelled.');
            }

            $this->cancel($order, 'customer');
            $this->notifications->notify($order->user, 'orders', 'Order cancelled',
                "{$order->code} was cancelled. Your payment will be refunded to {$order->payment_method}.", $order->id);
            $this->notifications->notify($order->store->owner, 'vendor', 'Order cancelled by the customer',
                "{$order->code} was cancelled by {$order->customer_name}.", $order->id, '/vendor');

            return $order->fresh(['store', 'package']);
        });
    }

    /** Penjual menolak/membatalkan pesanan aktif. Stok dikembalikan. */
    public function rejectByStore(Order $order): Order
    {
        return DB::transaction(function () use ($order) {
            $order = Order::lockForUpdate()->findOrFail($order->id);

            if ($order->status !== Order::PAID) {
                $this->fail('order', 'Only active orders can be rejected.');
            }

            $this->cancel($order, 'store');
            $this->notifications->notify($order->user, 'orders', 'Order cancelled by the store',
                "{$order->store->name} could not fulfil {$order->code}. Your payment will be refunded to {$order->payment_method}.", $order->id);

            return $order->fresh(['store', 'package']);
        });
    }

    /** Penjual menandai pesanan sudah diambil dengan memasukkan/memindai kode pesanan. */
    public function completeByCode(Store $store, string $code): Order
    {
        return DB::transaction(function () use ($store, $code) {
            $order = Order::where('store_id', $store->id)
                ->where('code', strtoupper(trim($code)))
                ->lockForUpdate()
                ->first();

            if (! $order) {
                $this->fail('code', 'Order code not found for this store.');
            }
            if ($order->status === Order::COMPLETED) {
                $this->fail('code', 'This order was already collected.');
            }
            if ($order->status !== Order::PAID) {
                $this->fail('code', 'This order is '.$order->status.' and cannot be completed.');
            }
            if ($order->isOverdue()) {
                $this->expire($order);
                $this->fail('code', 'This order has expired.');
            }

            $order->update(['status' => Order::COMPLETED, 'completed_at' => now()]);
            $this->notifications->notify($order->user, 'orders', 'Order completed',
                "Enjoy your food from {$store->name}! Tell others how it was.", $order->id);

            return $order->fresh(['store', 'package']);
        });
    }

    /** Pesanan aktif yang lewat batas pengambilan menjadi "expired". Dipanggil scheduler tiap menit. */
    public function expireOverdue(): int
    {
        $count = 0;

        Order::with(['store.owner', 'user'])
            ->where('status', Order::PAID)
            ->where('pickup_deadline', '<', now())
            ->chunkById(100, function ($orders) use (&$count) {
                foreach ($orders as $order) {
                    DB::transaction(function () use ($order, &$count) {
                        $locked = Order::lockForUpdate()->find($order->id);
                        if ($locked && $locked->status === Order::PAID) {
                            $this->expire($locked);
                            $count++;
                        }
                    });
                }
            });

        return $count;
    }

    /** Kembalikan stok semua paket harian ke jumlah awalnya. */
    public function resetDailyStock(): int
    {
        return FoodPackage::where('is_daily', true)->update(['stock' => DB::raw('base_stock')]);
    }

    // ------------------------------------------------------------------

    private function expire(Order $order): void
    {
        $order->update(['status' => Order::EXPIRED]);

        $this->notifications->notify($order->user, 'orders', 'Order expired',
            "{$order->code} was not picked up in time.", $order->id);
        $this->notifications->notify($order->store?->owner, 'vendor', 'Order not picked up',
            "{$order->code} was not collected in time. You will still be paid for it.", $order->id, '/vendor');
    }

    private function cancel(Order $order, string $by): void
    {
        $order->update([
            'status' => Order::CANCELLED,
            'cancelled_at' => now(),
            'cancelled_by' => $by,
        ]);

        FoodPackage::withTrashed()->whereKey($order->package_id)->increment('stock', $order->qty);

        // Kalau semua pesanan dalam satu pembayaran dibatalkan, tandai pembayaran sebagai refunded.
        if ($order->payment_id) {
            $active = Order::where('payment_id', $order->payment_id)->where('status', '!=', Order::CANCELLED)->exists();
            if (! $active) {
                Payment::whereKey($order->payment_id)->update(['status' => 'refunded']);
            }
        }
    }

    private function fail(string $field, string $message): never
    {
        throw ValidationException::withMessages([$field => [$message]]);
    }
}
