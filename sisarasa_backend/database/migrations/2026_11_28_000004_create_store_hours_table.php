<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Jam buka per hari. Hari yang tidak ada barisnya berarti tutup.
        Schema::create('store_hours', function (Blueprint $table) {
            $table->id();
            $table->foreignId('store_id')->constrained()->cascadeOnDelete();
            $table->unsignedTinyInteger('weekday'); // 1 = Senin ... 7 = Minggu
            $table->time('open_time');
            $table->time('close_time');
            $table->unique(['store_id', 'weekday']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('store_hours');
    }
};
