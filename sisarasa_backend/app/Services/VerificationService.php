<?php

namespace App\Services;

use App\Models\User;
use App\Models\VerificationCode;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Validation\ValidationException;

/** Kode OTP 6 digit untuk verifikasi email, nomor HP, dan reset password. */
class VerificationService
{
    /**
     * Buat & kirim kode baru. Mengembalikan kode mentah HANYA kalau
     * sisarasa.otp.show_demo_code aktif (development), selain itu null.
     */
    public function send(User $user, string $type, string $target): ?string
    {
        $cooldown = (int) config('sisarasa.otp.resend_cooldown_seconds');

        $last = VerificationCode::where('user_id', $user->id)->where('type', $type)->latest('id')->first();
        if ($last && $last->created_at->gt(now()->subSeconds($cooldown))) {
            $wait = $cooldown - (int) $last->created_at->diffInSeconds(now(), true);
            abort(429, 'Please wait '.max(1, $wait).' seconds before requesting a new code.');
        }

        // Kode lama tidak berlaku lagi.
        VerificationCode::where('user_id', $user->id)->where('type', $type)->whereNull('consumed_at')
            ->update(['consumed_at' => now()]);

        $code = (string) random_int(100000, 999999);

        VerificationCode::create([
            'user_id' => $user->id,
            'type' => $type,
            'target' => $target,
            'code_hash' => Hash::make($code),
            'expires_at' => now()->addMinutes((int) config('sisarasa.otp.ttl_minutes')),
        ]);

        $this->deliver($type, $target, $code);

        return config('sisarasa.otp.show_demo_code') ? $code : null;
    }

    /** Periksa kode. Melempar ValidationException kalau salah / kedaluwarsa. */
    public function verify(User $user, string $type, string $target, string $code): void
    {
        $record = VerificationCode::where('user_id', $user->id)
            ->where('type', $type)
            ->where('target', $target)
            ->whereNull('consumed_at')
            ->latest('id')
            ->first();

        if (! $record || $record->expires_at->isPast()) {
            throw ValidationException::withMessages(['code' => ['The code has expired. Request a new one.']]);
        }

        if ($record->attempts >= (int) config('sisarasa.otp.max_attempts')) {
            throw ValidationException::withMessages(['code' => ['Too many wrong attempts. Request a new code.']]);
        }

        if (! Hash::check($code, $record->code_hash)) {
            $record->increment('attempts');
            throw ValidationException::withMessages(['code' => ['Incorrect code.']]);
        }

        $record->update(['consumed_at' => now()]);
    }

    private function deliver(string $type, string $target, string $code): void
    {
        $minutes = config('sisarasa.otp.ttl_minutes');

        if ($type === 'password_reset') {
            Mail::raw(
                "Your SisaRasa password reset code is {$code}. It expires in {$minutes} minutes.\n\nIf you did not ask to reset your password, ignore this email; your password stays the same.",
                fn ($m) => $m->to($target)->subject('Reset your SisaRasa password')
            );

            return;
        }

        if ($type === 'email') {
            Mail::raw(
                "Your SisaRasa verification code is {$code}. It expires in {$minutes} minutes.\n\nIf you did not request this, ignore this email.",
                fn ($m) => $m->to($target)->subject('Your SisaRasa verification code')
            );

            return;
        }

        // TODO: sambungkan ke penyedia SMS/WhatsApp (Zenziva, Twilio, dsb.).
        // Sementara kode hanya ditulis ke storage/logs/laravel.log supaya bisa dites di Laragon.
        Log::info("[SisaRasa SMS] to {$target}: kode verifikasi {$code}");
    }
}
