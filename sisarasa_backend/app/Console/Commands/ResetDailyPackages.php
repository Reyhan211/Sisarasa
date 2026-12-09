<?php

namespace App\Console\Commands;

use App\Services\OrderService;
use Illuminate\Console\Command;

class ResetDailyPackages extends Command
{
    protected $signature = 'packages:reset-daily';

    protected $description = 'Kembalikan stok semua paket harian ke stok awal';

    public function handle(OrderService $orders): int
    {
        $count = $orders->resetDailyStock();
        $this->info("Reset stock for {$count} daily package(s).");

        return self::SUCCESS;
    }
}
