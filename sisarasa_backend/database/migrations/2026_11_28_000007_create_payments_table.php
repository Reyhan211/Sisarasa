<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Satu pembayaran (checkout) bisa berisi beberapa pesanan (satu per paket di keranjang).
        Schema::create('payments', function (Blueprint $table) {
            $table->id();
            $table->string('reference', 40)->unique();           // dipakai sebagai order_id di Midtrans
            $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete();
            $table->string('method', 20);                         // GoPay | OVO | DANA | QRIS
            $table->unsignedInteger('subtotal');
            $table->unsignedInteger('service_fee')->default(0);
            $table->unsignedInteger('discount')->default(0);
            $table->unsignedInteger('total');
            $table->string('coupon_code', 30)->nullable();
            $table->enum('status', ['pending', 'paid', 'failed', 'refunded'])->default('pending');
            $table->string('gateway', 20)->default('fake');       // fake | midtrans
            $table->string('gateway_ref')->nullable();            // transaction_id dari gateway
            $table->string('snap_token')->nullable();
            $table->json('gateway_payload')->nullable();
            $table->timestamp('paid_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('payments');
    }
};
