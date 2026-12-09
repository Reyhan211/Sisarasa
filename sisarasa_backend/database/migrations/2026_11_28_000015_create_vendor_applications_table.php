<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('vendor_applications', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->unique()->constrained()->cascadeOnDelete(); // satu akun = satu pendaftaran
            $table->enum('status', ['pending', 'approved', 'rejected'])->default('pending');
            $table->text('rejection_reason')->nullable();

            // Data toko
            $table->string('store_name', 120);
            $table->foreignId('category_id')->constrained()->restrictOnDelete();
            $table->string('address', 255);
            $table->decimal('lat', 10, 7)->nullable();
            $table->decimal('lng', 10, 7)->nullable();
            $table->string('phone', 20);
            $table->string('description', 200)->nullable();
            $table->json('diets')->nullable();

            // Verifikasi identitas & legalitas
            $table->string('owner_name', 120);                    // sesuai KTP
            $table->text('nik');                                  // terenkripsi (cast "encrypted")
            $table->string('nik_hash', 64)->index();              // HMAC untuk cek satu NIK tidak dipakai banyak akun
            $table->string('ktp_path');                           // disk privat
            $table->string('selfie_path');                        // disk privat
            $table->string('nib', 20);
            $table->string('npwp', 20)->nullable();
            $table->string('food_permit', 60)->nullable();        // PIRT / izin edar
            $table->string('halal_cert', 60)->nullable();         // wajib bila diets memuat Halal
            $table->string('storefront_path');                    // disk privat
            $table->string('bank_name', 30);
            $table->text('account_number');                       // terenkripsi
            $table->string('account_holder', 120);              // harus sama dengan nama KTP

            $table->foreignId('reviewed_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('reviewed_at')->nullable();
            $table->timestamps();

            $table->index('status');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('vendor_applications');
    }
};
