<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Category extends Model
{
    protected $guarded = [];

    /** Warna kartu bawaan per kategori (ARGB int), sama dengan _categoryColors di aplikasi. */
    public static function colorFor(?string $name): int
    {
        return [
            'Bread' => 0xFFFDE68A,
            'Drinks' => 0xFFBFDBFE,
            'Rice' => 0xFFFED7AA,
            'Cakes' => 0xFFFBCFE8,
            'Noodles' => 0xFFFEF3C7,
            'Fast Food' => 0xFFFECACA,
            'Healthy' => 0xFFBBF7D0,
            'Snacks' => 0xFFDDD6FE,
        ][$name] ?? 0xFFD1FAE5;
    }

    public function stores(): HasMany
    {
        return $this->hasMany(Store::class);
    }
}
