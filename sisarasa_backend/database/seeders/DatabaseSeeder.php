<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->call([
            CategorySeeder::class,
            CouponSeeder::class,
            AdminSeeder::class,
            StoreSeeder::class,
        ]);

        // Akun pelanggan contoh hanya untuk lingkungan lokal.
        if (app()->environment('local')) {
            $this->call(DemoUserSeeder::class);
        }
    }
}
