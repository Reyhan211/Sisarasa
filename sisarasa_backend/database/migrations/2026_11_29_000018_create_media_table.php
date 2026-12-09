<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Gambar toko & paket disimpan sebagai BLOB. Kolom photo di stores / food_packages berisi "db:{id}".
        Schema::create('media', function (Blueprint $table) {
            $table->id();
            $table->string('mime', 50);
            $table->unsignedInteger('size');
            $table->timestamps();
        });

        // binary() di MySQL hanya BLOB (64 KB); ubah ke LONGBLOB (hingga 4 GB).
        if (in_array(DB::getDriverName(), ['mysql', 'mariadb'], true)) {
            DB::statement('ALTER TABLE media ADD data LONGBLOB NOT NULL AFTER size');
        } else {
            Schema::table('media', fn (Blueprint $table) => $table->binary('data'));
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('media');
    }
};
