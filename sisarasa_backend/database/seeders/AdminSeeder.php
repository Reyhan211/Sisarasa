<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;

class AdminSeeder extends Seeder
{
    public function run(): void
    {
        // Ganti lewat .env (ADMIN_EMAIL / ADMIN_PASSWORD), terutama di server production!
        $user = User::firstOrNew(['email' => env('ADMIN_EMAIL', 'admin@sisarasa.test')]);
        $user->name = 'SisaRasa Admin';
        $user->password = env('ADMIN_PASSWORD', 'ChangeMe123!');
        $user->email_verified_at = now();
        $user->is_admin = true;
        $user->save();
    }
}
