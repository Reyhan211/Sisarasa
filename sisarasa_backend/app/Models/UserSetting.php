<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class UserSetting extends Model
{
    protected $primaryKey = 'user_id';

    public $incrementing = false;

    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'notifications' => 'array',
            'diets' => 'array',
            'radius_km' => 'float',
        ];
    }

    public static function defaults(): array
    {
        return [
            'notifications' => [
                'orders' => true,
                'pickup' => true,
                'nearby' => true,
                'promo' => false,
                'email' => false,
            ],
            'radius_km' => 5,
            'diets' => [],
            'language' => 'English',
            'default_payment' => 'GoPay',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function channelEnabled(string $channel): bool
    {
        return (bool) ($this->notifications[$channel] ?? true);
    }
}
