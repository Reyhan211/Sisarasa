<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('orders', function (Blueprint $table) {
            $table->id();
            $table->string('code', 20)->nullable()->unique();     // SR-1001, ditunjukkan sebagai QR ke penjual
            $table->foreignId('payment_id')->nullable()->constrained()->nullOnDelete();
            $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete();
            $table->string('customer_name', 100);                 // snapshot, tetap ada walau akun dihapus
            $table->foreignId('store_id')->constrained()->restrictOnDelete();
            $table->foreignId('package_id')->constrained('food_packages')->restrictOnDelete();

            // Snapshot supaya riwayat tidak berubah ketika penjual mengubah paket.
            $table->string('package_name', 120);
            $table->unsignedInteger('normal_price');
            $table->unsignedInteger('unit_price');
            $table->unsignedTinyInteger('qty');
            $table->unsignedInteger('total');                     // unit_price * qty
            $table->time('pickup_start');
            $table->time('pickup_end');

            $table->string('payment_method', 20);
            $table->enum('status', ['paid', 'completed', 'expired', 'cancelled'])->default('paid');
            $table->boolean('reviewed')->default(false);
            $table->timestamp('pickup_deadline');
            $table->timestamp('completed_at')->nullable();
            $table->timestamp('cancelled_at')->nullable();
            $table->enum('cancelled_by', ['customer', 'store'])->nullable();
            $table->timestamps();

            $table->index(['user_id', 'status']);
            $table->index(['store_id', 'status']);
            $table->index(['status', 'pickup_deadline']);        // untuk job pesanan kedaluwarsa
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('orders');
    }
};
