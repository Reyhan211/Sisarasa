<?php

namespace App\Models;

use App\Support\Validators;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class VendorApplication extends Model
{
    protected $guarded = [];

    /** Data sensitif tidak pernah ikut ke JSON. */
    protected $hidden = ['nik', 'account_number', 'ktp_path', 'selfie_path', 'storefront_path'];

    protected function casts(): array
    {
        return [
            'nik' => 'encrypted',
            'account_number' => 'encrypted',
            'diets' => 'array',
            'reviewed_at' => 'datetime',
            'lat' => 'float',
            'lng' => 'float',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    public function maskedNik(): string
    {
        return Validators::maskNik((string) $this->nik);
    }

    public function maskedAccount(): string
    {
        return Validators::maskAccount((string) $this->account_number);
    }
}
