<?php

namespace Database\Seeders;

use App\Models\Coupon;
use Illuminate\Database\Seeder;

class CouponSeeder extends Seeder
{
    public function run(): void
    {
        // Sama dengan kupon contoh di checkout_screen.dart
        Coupon::updateOrCreate(['code' => 'SISA10'], ['type' => 'percent', 'value' => 10, 'is_active' => true]);
        Coupon::updateOrCreate(['code' => 'HEMAT5K'], ['type' => 'fixed', 'value' => 5000, 'is_active' => true]);
    }
}
