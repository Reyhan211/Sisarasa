<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PackageResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $start = $this->pickupStartHm();
        $end = $this->pickupEndHm();

        return [
            'id' => $this->id,
            'store_id' => $this->store_id,
            'name' => $this->name,
            'contents' => $this->contents,
            'normal_price' => $this->normal_price,
            'promo_price' => $this->promo_price,
            'discount_percent' => $this->discount_percent,
            'stock' => $this->stock,
            'pickup_start' => $start,
            'pickup_end' => $end,
            'pickup_label' => "{$start} - {$end}",
            'daily' => $this->is_daily,
            'base_stock' => $this->base_stock,
            'photo_url' => $this->photo_url,
            'enforce_window' => $this->enforce_window,
            'orderable' => $this->isOrderable(now()),
        ];
    }
}
