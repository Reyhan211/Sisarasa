<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $store = $this->store;
        $pkg = $this->package;
        $start = substr((string) $this->pickup_start, 0, 5);
        $end = substr((string) $this->pickup_end, 0, 5);

        return [
            'id' => $this->id,
            'code' => $this->code,
            'status' => $this->status,
            'qty' => $this->qty,
            'unit_price' => $this->unit_price,
            'normal_price' => $this->normal_price,
            'total' => $this->total,
            'payment_method' => $this->payment_method,
            'customer_name' => $this->customer_name,
            'reviewed' => $this->reviewed,
            'created_at' => $this->created_at?->toIso8601String(),
            'pickup_deadline' => $this->pickup_deadline?->toIso8601String(),
            'pickup_window_start' => $this->pickupWindowStart()->toIso8601String(),
            'is_overdue' => $this->status === 'paid' && $this->isOverdue(),
            'can_cancel' => $this->canCancel(),
            'cancelled_by' => $this->cancelled_by,
            'store' => $store ? [
                'id' => $store->id,
                'name' => $store->name,
                'address' => $store->address,
                'emoji' => $store->emoji,
                'color' => $store->color,
                'lat' => $store->lat,
                'lng' => $store->lng,
                'phone' => $store->phone,
                'photo_url' => $store->photo_url,
            ] : null,
            'package' => [
                'id' => $this->package_id,
                'name' => $this->package_name,
                'contents' => $pkg?->contents,
                'normal_price' => $this->normal_price,
                'promo_price' => $this->unit_price,
                'pickup_start' => $start,
                'pickup_end' => $end,
                'pickup_label' => "{$start} - {$end}",
            ],
        ];
    }
}
