<?php

namespace App\Models;

use Carbon\Carbon;
use Carbon\CarbonInterface;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Order extends Model
{
    public const PAID = 'paid';
    public const COMPLETED = 'completed';
    public const EXPIRED = 'expired';
    public const CANCELLED = 'cancelled';

    /** Pesanan aktif boleh dibatalkan dalam 10 menit pertama setelah dibayar. */
    public const CANCEL_WINDOW_MINUTES = 10;

    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'reviewed' => 'boolean',
            'pickup_deadline' => 'datetime',
            'completed_at' => 'datetime',
            'cancelled_at' => 'datetime',
            'qty' => 'integer',
            'total' => 'integer',
            'unit_price' => 'integer',
            'normal_price' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function store(): BelongsTo
    {
        return $this->belongsTo(Store::class)->withTrashed();
    }

    public function package(): BelongsTo
    {
        return $this->belongsTo(FoodPackage::class, 'package_id')->withTrashed();
    }

    public function payment(): BelongsTo
    {
        return $this->belongsTo(Payment::class);
    }

    public function review(): HasOne
    {
        return $this->hasOne(Review::class);
    }

    /**
     * Batas akhir pengambilan: jam akhir pickup pada hari pemesanan
     * (kalau memesan setelah jam itu, dihitung hari berikutnya).
     */
    public static function computeDeadline(CarbonInterface $createdAt, string $pickupEnd): Carbon
    {
        [$h, $m] = array_map('intval', explode(':', substr($pickupEnd, 0, 5)));
        $deadline = Carbon::instance($createdAt)->setTime($h, $m, 0);

        if (! $deadline->greaterThan($createdAt)) {
            $deadline->addDay();
        }

        return $deadline;
    }

    /** Waktu jendela pickup dibuka pada hari batas pengambilan. */
    public function pickupWindowStart(): Carbon
    {
        [$h, $m] = array_map('intval', explode(':', substr((string) $this->pickup_start, 0, 5)));

        return $this->pickup_deadline->copy()->setTime($h, $m, 0);
    }

    public function isOverdue(): bool
    {
        return now()->greaterThan($this->pickup_deadline);
    }

    public function canCancel(): bool
    {
        return $this->status === self::PAID
            && $this->created_at->greaterThanOrEqualTo(now()->subMinutes(self::CANCEL_WINDOW_MINUTES));
    }
}
