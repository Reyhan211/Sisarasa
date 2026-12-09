<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('reviews', function (Blueprint $table) {
            $table->id();
            $table->foreignId('store_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete();
            $table->foreignId('order_id')->nullable()->unique()->constrained()->nullOnDelete(); // satu ulasan per pesanan
            $table->string('name', 100);                          // nama yang ditampilkan
            $table->unsignedTinyInteger('rating');                // 1..5
            $table->string('comment', 500)->default('');
            $table->json('tags')->nullable();
            $table->text('reply')->nullable();                    // balasan pemilik toko
            $table->timestamp('reply_at')->nullable();
            $table->timestamps();

            $table->index(['store_id', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('reviews');
    }
};
