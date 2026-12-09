<?php

namespace App\Console\Commands;

use App\Services\OrderService;
use Illuminate\Console\Command;

class ExpireOrders extends Command
{
    protected $signature = 'orders:expire';

    protected $description = 'Ubah pesanan aktif yang lewat batas pengambilan menjadi expired';

    public function handle(OrderService $orders): int
    {
        $count = $orders->expireOverdue();
        $this->info("Expired {$count} order(s).");

        return self::SUCCESS;
    }
}
