<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('stores', function (Blueprint $table) {
            $table->id();
            // Pemilik toko. Null untuk toko contoh / toko milik platform.
            $table->foreignId('user_id')->nullable()->unique()->constrained()->nullOnDelete(); // satu akun = satu toko
            $table->foreignId('category_id')->constrained()->restrictOnDelete();
            $table->string('name', 120);
            $table->text('description')->nullable();
            $table->string('address', 255);
            $table->string('phone', 20)->nullable();
            $table->string('emoji', 8)->default('🍽️');
            $table->unsignedBigInteger('color')->default(4291951333); // ARGB int, mis. 0xFFD1FAE5
            $table->string('photo')->nullable();
            $table->decimal('lat', 10, 7);
            $table->decimal('lng', 10, 7);
            $table->decimal('rating', 2, 1)->default(0);
            $table->unsignedInteger('rating_sum')->default(0);
            $table->unsignedInteger('review_count')->default(0);
            $table->json('diets')->nullable(); // ["Halal","Vegetarian",...]
            $table->boolean('is_open')->default(true);
            $table->timestamps();
            $table->softDeletes();

            $table->index(['is_open', 'category_id']);
            $table->index(['lat', 'lng']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('stores');
    }
};
