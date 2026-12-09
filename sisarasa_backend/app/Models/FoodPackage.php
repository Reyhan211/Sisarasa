<?php

namespace App\Models;

use Carbon\CarbonInterface;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class FoodPackage extends Model
{
    use SoftDeletes;

    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'is_daily' => 'boolean',
            'enforce_window' => 'boolean',
            'normal_price' => 'integer',
            'promo_price' => 'integer',
            'stock' => 'integer',
            'base_stock' => 'integer',
        ];
    }

    public function store(): BelongsTo
    {
        return $this->belongsTo(Store::class)->withTrashed();
    }

    public function getDiscountPercentAttribute(): int
    {
        return $this->normal_price > 0
            ? (int) round((1 - $this->promo_price / $this->normal_price) * 100)
            : 0;
    }

    public function getPhotoUrlAttribute(): ?string
    {
        return Store::publicUrl($this->photo);
    }

    /** "19:00:00" -> "19:00" */
    public function pickupStartHm(): string
    {
        return substr((string) $this->pickup_start, 0, 5);
    }

    public function pickupEndHm(): string
    {
        return substr((string) $this->pickup_end, 0, 5);
    }

    public function pickupEndMinutes(): int
    {
        [$h, $m] = array_map('intval', explode(':', $this->pickupEndHm()));

        return $h * 60 + $m;
    }

    /** Jam pickup hari ini sudah lewat (hanya berlaku kalau enforce_window). */
    public function windowEnded(CarbonInterface $now): bool
    {
        return $this->enforce_window && ($now->hour * 60 + $now->minute) >= $this->pickupEndMinutes();
    }

    /** Masih bisa dipesan: ada stok dan jam pickup belum berakhir. */
    public function isOrderable(CarbonInterface $now): bool
    {
        return $this->stock > 0 && ! $this->windowEnded($now);
    }
}
