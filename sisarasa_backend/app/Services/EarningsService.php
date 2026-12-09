<?php

namespace App\Services;

use App\Models\Order;
use App\Models\Store;
use App\Models\VendorPayout;
use Carbon\Carbon;

/** Port dari computeEarnings() di vendor_state.dart. */
class EarningsService
{
    public function withdrawn(Store $store): int
    {
        return (int) VendorPayout::where('store_id', $store->id)->where('status', '!=', 'failed')->sum('amount');
    }

    public function compute(Store $store): array
    {
        $rate = (float) config('sisarasa.platform_fee_rate');
        $fee = fn (int $amount) => (int) round($amount * $rate);

        $paidOut = [Order::COMPLETED, Order::EXPIRED]; // selesai + tidak diambil = dibayarkan ke penjual

        $orders = Order::where('store_id', $store->id);

        $gross = (int) (clone $orders)->whereIn('status', $paidOut)->sum('total');
        $heldGross = (int) (clone $orders)->where('status', Order::PAID)->sum('total');
        $meals = (int) (clone $orders)->where('status', Order::COMPLETED)->sum('qty');
        $noShows = (int) (clone $orders)->where('status', Order::EXPIRED)->count();
        $savings = (int) (clone $orders)->where('status', Order::COMPLETED)
            ->selectRaw('coalesce(sum((normal_price - unit_price) * qty), 0) as s')->value('s');

        // Penjualan kotor 7 hari terakhir, terlama -> hari ini.
        $today = Carbon::today();
        $byDay = (clone $orders)->whereIn('status', $paidOut)
            ->where('created_at', '>=', $today->copy()->subDays(6))
            ->selectRaw('date(created_at) as d, sum(total) as t')
            ->groupBy('d')->pluck('t', 'd');

        $last7 = [];
        for ($i = 6; $i >= 0; $i--) {
            $last7[] = (int) ($byDay[$today->copy()->subDays($i)->toDateString()] ?? 0);
        }

        $net = $gross - $fee($gross);
        $withdrawn = $this->withdrawn($store);

        return [
            'gross' => $gross,
            'fee' => $fee($gross),
            'net' => $net,
            'held' => $heldGross - $fee($heldGross),
            'withdrawn' => $withdrawn,
            'available' => $net - $withdrawn,
            'meals_rescued' => $meals,
            'no_shows' => $noShows,
            'customer_savings' => $savings,
            'last_7_days' => $last7,
            'co2_kg' => round($meals * (float) config('sisarasa.co2_per_meal_kg'), 1),
        ];
    }
}
