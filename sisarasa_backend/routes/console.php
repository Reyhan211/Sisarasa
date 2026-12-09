<?php

use App\Console\Commands\ExpireOrders;
use App\Console\Commands\ResetDailyPackages;
use Illuminate\Support\Facades\Schedule;

// Di Laragon jalankan: php artisan schedule:work
Schedule::command(ExpireOrders::class)->everyMinute()->withoutOverlapping();
Schedule::command(ResetDailyPackages::class)->dailyAt('00:00');
Schedule::command('sanctum:prune-expired --hours=24')->daily();
