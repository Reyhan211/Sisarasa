<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PaymentResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'reference' => $this->reference,
            'method' => $this->method,
            'subtotal' => $this->subtotal,
            'service_fee' => $this->service_fee,
            'discount' => $this->discount,
            'total' => $this->total,
            'coupon_code' => $this->coupon_code,
            'status' => $this->status,
            'paid_at' => $this->paid_at?->toIso8601String(),
            'orders' => OrderResource::collection($this->whenLoaded('orders'))->resolve($request),
        ];
    }
}
