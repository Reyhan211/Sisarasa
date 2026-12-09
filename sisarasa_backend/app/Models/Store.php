<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class Store extends Model
{
    use SoftDeletes;

    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'diets' => 'array',
            'is_open' => 'boolean',
            'lat' => 'float',
            'lng' => 'float',
            'rating' => 'float',
            'color' => 'integer',
        ];
    }

    public function owner(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    public function hours(): HasMany
    {
        return $this->hasMany(StoreHour::class)->orderBy('weekday');
    }

    public function packages(): HasMany
    {
        return $this->hasMany(FoodPackage::class);
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(Review::class)->latest();
    }

    public function orders(): HasMany
    {
        return $this->hasMany(Order::class);
    }

    public function getPhotoUrlAttribute(): ?string
    {
        return self::publicUrl($this->photo);
    }

    public static function publicUrl(?string $path): ?string
    {
        if (blank($path)) {
            return null;
        }

        if (str_starts_with($path, 'http')) {
            return $path;
        }

        if (str_starts_with($path, 'db:')) {
            return url('/api/v1/media/'.substr($path, 3));
        }

        return Storage::disk('public')->url($path);
    }

    /** Toko yang tampil ke pelanggan: buka dan punya minimal satu paket. */
    public function scopeVisible(Builder $query): Builder
    {
        return $query->where('is_open', true)->whereHas('packages');
    }

    /**
     * Tambahkan kolom `distance_km` (rumus Haversine, MySQL) dan statistik paket
     * yang dipakai untuk filter/urutan di halaman Home.
     */
    public function scopeWithListingStats(Builder $query, ?float $lat = null, ?float $lng = null): Builder
    {
        $query->select('stores.*')
            ->selectSub(
                'select coalesce(sum(stock), 0) from food_packages where store_id = stores.id and deleted_at is null',
                'total_stock'
            )
            ->selectSub(
                'select min(promo_price) from food_packages where store_id = stores.id and deleted_at is null',
                'lowest_price'
            )
            ->selectSub(
                'select max(round((1 - promo_price / normal_price) * 100)) from food_packages where store_id = stores.id and deleted_at is null',
                'max_discount'
            )
            ->selectSub(
                'select min(pickup_end) from food_packages where store_id = stores.id and deleted_at is null',
                'earliest_pickup_end'
            );

        if ($lat !== null && $lng !== null) {
            $query->selectRaw(
                'round(6371 * acos(least(1, greatest(-1,
                    cos(radians(?)) * cos(radians(stores.lat)) * cos(radians(stores.lng) - radians(?))
                    + sin(radians(?)) * sin(radians(stores.lat))
                ))), 1) as distance_km',
                [$lat, $lng, $lat]
            );
        }

        return $query;
    }

    /** Hitung ulang rating dari jumlah bintang agar selalu konsisten. */
    public function recalculateRating(): void
    {
        $agg = DB::table('reviews')->where('store_id', $this->id)
            ->selectRaw('count(*) as c, coalesce(sum(rating), 0) as s')->first();

        $this->forceFill([
            'review_count' => (int) $agg->c,
            'rating_sum' => (int) $agg->s,
            'rating' => $agg->c > 0 ? round($agg->s / $agg->c, 1) : 0,
        ])->save();
    }
}
