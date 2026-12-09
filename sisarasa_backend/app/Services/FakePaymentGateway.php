<?php

namespace App\Services;

use App\Models\Payment;

/** Menganggap semua pembayaran langsung lunas. HANYA untuk development. */
class FakePaymentGateway implements PaymentGateway
{
    public function charge(Payment $payment): array
    {
        return [
            'status' => 'paid',
            'reference' => 'FAKE-'.$payment->reference,
            'payload' => ['driver' => 'fake'],
        ];
    }
}
