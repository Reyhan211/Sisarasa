<?php

namespace App\Services;

use App\Models\Payment;

/**
 * Kontrak gateway pembayaran. Saat ini hanya ada FakePaymentGateway (development).
 * Untuk Midtrans Snap: buat MidtransPaymentGateway yang memanggil Snap API di charge(),
 * lalu buat pesanan setelah webhook "settlement" diterima.
 */
interface PaymentGateway
{
    /** @return array{status: string, reference: ?string, payload: array} status: paid|pending|failed */
    public function charge(Payment $payment): array;
}
