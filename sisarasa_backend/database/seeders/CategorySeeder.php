<?php

namespace Database\Seeders;

use App\Models\Category;
use Illuminate\Database\Seeder;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            ['Bread', '🍞'], ['Drinks', '🥤'], ['Rice', '🍚'], ['Cakes', '🍰'],
            ['Noodles', '🍜'], ['Fast Food', '🍔'], ['Healthy', '🥗'], ['Snacks', '🍿'],
        ];

        foreach ($categories as $i => [$name, $emoji]) {
            Category::updateOrCreate(['name' => $name], ['emoji' => $emoji, 'sort_order' => $i]);
        }
    }
}
