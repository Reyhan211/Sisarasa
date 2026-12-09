<?php

return [
    // Biaya layanan per checkout (Rp) dan potongan platform dari penjualan penjual.
    'service_fee' => 1000,
    'platform_fee_rate' => 0.10,
    'min_withdrawal' => 50000,
    'co2_per_meal_kg' => 2.5,
    'max_qty_per_package' => 5,

    'payment_methods' => ['GoPay', 'OVO', 'DANA', 'QRIS'],

    // fake = langsung dianggap lunas (untuk pengembangan). Ganti saat Midtrans sudah dipasang.
    'payment_driver' => env('PAYMENT_DRIVER', 'fake'),

    // Kode OTP
    'otp' => [
        'ttl_minutes' => 10,
        'max_attempts' => 5,
        'resend_cooldown_seconds' => 30,
        // true = kode OTP ikut dikirim di respons API (HANYA untuk development, mirip kShowDemoCode di Flutter).
        'show_demo_code' => (bool) env('OTP_SHOW_DEMO_CODE', false),
    ],

    // Masa berlaku token login (hari)
    'token_days' => 1,
    'token_days_remember' => 30,

    'vendor_diets' => ['Halal', 'Vegetarian', 'Vegan', 'No seafood', 'No nuts', 'No dairy', 'Low sugar'],
    'banks' => ['BCA', 'BRI', 'BNI', 'Mandiri', 'BSI', 'CIMB Niaga', 'Permata', 'Bank Jago', 'SeaBank'],

    'review_tags' => ['Fresh', 'Big portion', 'Easy pickup', 'Good value', 'Friendly staff', 'On time'],

    'order_report_reasons' => [
        'The store was closed',
        'Items were missing or wrong',
        'Food quality problem',
        'Pickup took too long',
        'Something else',
    ],
    'store_report_reasons' => [
        'This store seems fake or does not exist',
        'The store asked me to pay outside the app',
        'The food was not as described',
        'The food was unsafe or spoiled',
        'Something else',
    ],
];
