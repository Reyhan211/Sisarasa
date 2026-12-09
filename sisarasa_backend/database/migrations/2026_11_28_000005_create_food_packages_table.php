<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('food_packages', function (Blueprint $table) {
            $table->id();
            $table->foreignId('store_id')->constrained()->cascadeOnDelete();
            $table->string('name', 120);
            $table->string('contents', 255);
            $table->unsignedInteger('normal_price');
            $table->unsignedInteger('promo_price');
            $table->unsignedInteger('stock')->default(0);
            $table->time('pickup_start');
            $table->time('pickup_end');
            $table->boolean('is_daily')->default(false);      // stok kembali ke base_stock tiap hari
            $table->unsignedInteger('base_stock')->default(0);
            $table->string('photo')->nullable();
            $table->boolean('enforce_window')->default(false); // tidak bisa dipesan setelah pickup_end
            $table->timestamps();
            $table->softDeletes(); // pesanan lama tetap menunjuk ke paket yang sudah dihapus

            $table->index(['store_id', 'stock']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('food_packages');
    }
};
