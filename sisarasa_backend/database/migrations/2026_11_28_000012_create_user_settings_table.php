<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('user_settings', function (Blueprint $table) {
            $table->foreignId('user_id')->primary()->constrained()->cascadeOnDelete();
            $table->json('notifications');                        // {"orders":true,"pickup":true,"nearby":true,"promo":false,"email":false}
            $table->decimal('radius_km', 4, 1)->default(5);
            $table->json('diets')->nullable();
            $table->string('language', 20)->default('English');
            $table->string('default_payment', 20)->default('GoPay');
            $table->unsignedBigInteger('default_address_id')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('user_settings');
    }
};
