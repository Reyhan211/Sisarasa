<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    // Kolom `type` berupa ENUM('email','phone'); kode reset password butuh nilai sendiri
    // supaya tidak bercampur dengan kode verifikasi email (cooldown & masa berlaku terpisah).
    public function up(): void
    {
        DB::statement("ALTER TABLE verification_codes MODIFY type ENUM('email','phone','password_reset') NOT NULL");
    }

    public function down(): void
    {
        DB::table('verification_codes')->where('type', 'password_reset')->delete();
        DB::statement("ALTER TABLE verification_codes MODIFY type ENUM('email','phone') NOT NULL");
    }
};
