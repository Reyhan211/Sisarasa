<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;

class DemoUserSeeder extends Seeder
{
    public function run(): void
    {
        $user = User::firstOrNew(['email' => 'user@email.com']);
        $user->name = 'SisaRasa User';
        $user->password = 'Password123';
        $user->phone = '081234567890';
        $user->email_verified_at = now();
        $user->phone_verified_at = now();
        $user->save();

        $settings = $user->ensureSettings();

        if ($user->addresses()->count() === 0) {
            $user->addresses()->create(['label' => 'Home', 'detail' => 'Gubeng, Surabaya']);
            $user->addresses()->create(['label' => 'Campus', 'detail' => 'Kampus C Unair, Mulyorejo, Surabaya']);
        }

        if (!$settings->default_address_id) {
            $settings->update(['default_address_id' => $user->addresses()->orderBy('id')->value('id')]);
        }
    }
}