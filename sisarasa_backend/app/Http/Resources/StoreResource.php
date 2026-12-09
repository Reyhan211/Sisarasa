<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class StoreResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $me = $request->user()?->id;
        $favoriteIds = $request->attributes->get('favorite_ids');

        $data = [
            'id' => $this->id,
            'name' => $this->name,
            'category' => $this->category?->name,
            'category_emoji' => $this->category?->emoji,
            'address' => $this->address,
            'phone' => $this->phone,
            'description' => $this->description,
            'emoji' => $this->emoji,
            'color' => $this->color,
            'photo_url' => $this->photo_url,
            'rating' => $this->rating,
            'review_count' => $this->review_count,
            'lat' => $this->lat,
            'lng' => $this->lng,
            'diets' => $this->diets ?? [],
            'open' => $this->is_open,
            'is_vendor_store' => $this->user_id !== null,
            'is_mine' => $me !== null && $this->user_id === $me,
        ];

        // Statistik daftar (hanya ada di endpoint daftar toko).
        if (isset($this->resource->distance_km)) {
            $data['distance_km'] = (float) $this->resource->distance_km;
        }
        if (isset($this->resource->total_stock)) {
            $data['total_stock'] = (int) $this->resource->total_stock;
            $data['lowest_price'] = $this->resource->lowest_price !== null ? (int) $this->resource->lowest_price : null;
            $data['max_discount'] = $this->resource->max_discount !== null ? (int) $this->resource->max_discount : null;
            $data['earliest_pickup_end'] = $this->resource->earliest_pickup_end !== null
                ? substr((string) $this->resource->earliest_pickup_end, 0, 5) : null;
        }

        if (is_array($favoriteIds)) {
            $data['is_favorite'] = in_array((int) $this->id, $favoriteIds, true);
        }

        // Jam buka: {"1":"08:00–21:00", ...}; hari yang tidak ada = tutup.
        if ($this->relationLoaded('hours')) {
            $data['hours'] = $this->hours->mapWithKeys(fn ($h) => [
                $h->weekday => substr($h->open_time, 0, 5).'–'.substr($h->close_time, 0, 5),
            ])->all() ?: (object) [];
        }

        if ($this->relationLoaded('packages')) {
            $data['packages'] = PackageResource::collection($this->packages)->resolve($request);
        }

        if ($this->relationLoaded('reviews')) {
            $data['reviews'] = ReviewResource::collection($this->reviews)->resolve($request);
        }

        return $data;
    }
}
