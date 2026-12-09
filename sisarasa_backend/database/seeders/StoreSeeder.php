<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Store;
use Illuminate\Database\Seeder;

/** Data toko contoh = mockStores() di lib/data/mock_data.dart. */
class StoreSeeder extends Seeder
{
    public function run(): void
    {
        $categoryIds = Category::pluck('id', 'name');

        $stores = [
            [
                'name' => 'Roti Kita Bakery', 'category' => 'Bread', 'phone' => '081234500001',
                'address' => 'Jl. Raya Gubeng No. 12, Surabaya', 'emoji' => '🥐', 'color' => 0xFFFDE68A,
                'lat' => -7.2650, 'lng' => 112.7480, 'diets' => ['Halal', 'Vegetarian'],
                'packages' => [
                    ['Mixed Bread Pack', '4 assorted breads (sweet & savory)', 30000, 12000, 5, '19:00', '21:00'],
                    ['Donut Pack', '6 donuts with assorted toppings', 36000, 15000, 3, '19:00', '21:00'],
                ],
                'reviews' => [['Dina', 5, 'The bread was still soft and the portion was big!'], ['Raka', 4, 'Super cheap and easy to pick up.']],
            ],
            [
                'name' => 'Kopi Senja Cafe', 'category' => 'Drinks', 'phone' => '081234500002',
                'address' => 'Jl. Biliton No. 7, Surabaya', 'emoji' => '☕', 'color' => 0xFFFBCFE8,
                'lat' => -7.2700, 'lng' => 112.7560, 'diets' => ['Halal', 'Vegetarian', 'No seafood'],
                'packages' => [['Drinks & Pastry Pack', '2 iced drinks + 2 pastries', 55000, 22000, 4, '20:00', '22:00']],
                'reviews' => [['Sari', 5, 'Tasty and still fresh.']],
            ],
            [
                'name' => 'Warung Nasi Bu Tini', 'category' => 'Rice', 'phone' => '081234500003',
                'address' => 'Jl. Kertajaya No. 45, Surabaya', 'emoji' => '🍛', 'color' => 0xFFBBF7D0,
                'lat' => -7.2600, 'lng' => 112.7600, 'diets' => ['Halal'],
                'packages' => [['Budget Rice Meal', 'Rice + 2 side dishes + vegetables', 25000, 7500, 8, '20:30', '21:30']],
                'reviews' => [['Budi', 5, 'Filling portion, student-friendly price!']],
            ],
            [
                'name' => 'Sweet Crumb Patisserie', 'category' => 'Cakes', 'phone' => '081234500004',
                'address' => 'Jl. Dharmahusada No. 3, Surabaya', 'emoji' => '🍰', 'color' => 0xFFFECACA,
                'lat' => -7.2800, 'lng' => 112.7450, 'diets' => ['Halal', 'Vegetarian', 'No seafood'],
                'packages' => [['Cake Slice Pack', "3 slices of the store's choice", 60000, 25000, 2, '18:30', '20:00']],
                'reviews' => [['Maya', 4, 'Beautiful and delicious cakes.']],
            ],
            [
                'name' => 'Mie Pak Eko', 'category' => 'Noodles', 'phone' => '081234500005',
                'address' => 'Jl. Manyar No. 21, Surabaya', 'emoji' => '🍜', 'color' => 0xFFBAE6FD,
                'lat' => -7.2500, 'lng' => 112.7400, 'diets' => ['Halal'],
                'packages' => [['Chicken Noodle Pack', '2 servings of chicken noodles + dumplings', 32000, 14000, 0, '21:00', '22:00']],
                'reviews' => [['Andi', 4, 'Great, but it sells out fast.']],
            ],
            [
                'name' => 'Burger Corner', 'category' => 'Fast Food', 'phone' => '081234500006',
                'address' => 'Jl. Mulyorejo No. 18, Surabaya', 'emoji' => '🍔', 'color' => 0xFFFED7AA,
                'lat' => -7.2750, 'lng' => 112.7650, 'diets' => ['Halal'],
                'packages' => [['Burger Combo', '2 burgers + fries', 48000, 19000, 6, '21:00', '22:30']],
                'reviews' => [['Fikri', 4, 'Hot and juicy, great deal.']],
            ],
            [
                'name' => 'Green Bowl Salad', 'category' => 'Healthy', 'phone' => '081234500007',
                'address' => 'Jl. Raya Darmo No. 55, Surabaya', 'emoji' => '🥗', 'color' => 0xFFD9F99D,
                'lat' => -7.2900, 'lng' => 112.7380,
                'diets' => ['Halal', 'Vegetarian', 'Vegan', 'No seafood', 'No dairy', 'Low sugar'],
                'packages' => [['Fresh Salad Bowl', '2 salad bowls with dressing', 45000, 15000, 4, '19:30', '21:00']],
                'reviews' => [['Lisa', 5, 'Fresh and filling.']],
            ],
            [
                'name' => 'Cemilan Mbak Rina', 'category' => 'Snacks', 'phone' => '081234500008',
                'address' => 'Jl. Ngagel Jaya No. 9, Surabaya', 'emoji' => '🍿', 'color' => 0xFFE9D5FF,
                'lat' => -7.2850, 'lng' => 112.7500, 'diets' => ['Halal', 'Vegetarian', 'No seafood'],
                'packages' => [['Snack Box', 'Assorted fried snacks & rice cakes', 20000, 8000, 7, '20:00', '21:30']],
                'reviews' => [['Tono', 4, 'Cheap and tasty.']],
            ],
        ];

        foreach ($stores as $s) {
            $store = Store::updateOrCreate(
                ['name' => $s['name']],
                [
                    'category_id' => $categoryIds[$s['category']],
                    'phone' => $s['phone'],
                    'address' => $s['address'],
                    'emoji' => $s['emoji'],
                    'color' => $s['color'],
                    'lat' => $s['lat'],
                    'lng' => $s['lng'],
                    'diets' => $s['diets'],
                    'is_open' => true,
                ]
            );

            if ($store->packages()->count() === 0) {
                foreach ($s['packages'] as [$name, $contents, $normal, $promo, $stock, $start, $end]) {
                    $store->packages()->create([
                        'name' => $name, 'contents' => $contents,
                        'normal_price' => $normal, 'promo_price' => $promo,
                        'stock' => $stock, 'base_stock' => $stock,
                        'pickup_start' => $start, 'pickup_end' => $end,
                        'is_daily' => true,            // data contoh: stok kembali penuh tiap hari
                        'enforce_window' => false,     // seperti data contoh di aplikasi
                    ]);
                }
            }

            if ($store->reviews()->count() === 0) {
                foreach ($s['reviews'] as [$name, $rating, $comment]) {
                    $store->reviews()->create(['name' => $name, 'rating' => $rating, 'comment' => $comment]);
                }
                $store->recalculateRating();
            }
        }
    }
}
