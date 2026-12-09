<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Coupon extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'is_active' => 'boolean',
            'starts_at' => 'datetime',
            'expires_at' => 'datetime',
        ];
    }

    public static function findByCode(string $code): ?self
    {
        return static::where('code', strtoupper(trim($code)))->first();
    }

    /** Alasan kupon tidak bisa dipakai, atau null kalau valid. */
    public function invalidReason(int $subtotal): ?string
    {
        if (! $this->is_active) {
            return 'Invalid coupon code';
        }
        if ($this->starts_at && $this->starts_at->isFuture()) {
            return 'This coupon is not active yet';
        }
        if ($this->expires_at && $this->expires_at->isPast()) {
            return 'This coupon has expired';
        }
        if ($this->usage_limit !== null && $this->used_count >= $this->usage_limit) {
            return 'This coupon has reached its usage limit';
        }
        if ($subtotal < $this->min_subtotal) {
            return 'Minimum purchase for this coupon is Rp '.number_format($this->min_subtotal, 0, ',', '.');
        }

        return null;
    }

    public function discountFor(int $subtotal): int
    {
        $amount = $this->type === 'percent'
            ? (int) round($subtotal * $this->value / 100)
            : $this->value;

        if ($this->max_discount !== null) {
            $amount = min($amount, $this->max_discount);
        }

        return max(0, min($amount, $subtotal));
    }
}
