<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Services\VerificationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use Laravel\Sanctum\PersonalAccessToken;
use Symfony\Component\HttpKernel\Exception\HttpException;

/** Lupa password (kode 6 digit lewat email) dan ganti password. */
class PasswordController extends Controller
{
    public function __construct(private VerificationService $verification)
    {
    }

    /** Kirim kode reset ke email. Respons selalu sama supaya tidak bisa dipakai menebak akun. */
    public function forgot(Request $request): JsonResponse
    {
        $data = $request->validate(['email' => ['required', 'email']]);

        $demo = null;
        $user = User::where('email', $data['email'])->first();

        if ($user) {
            try {
                $demo = $this->verification->send($user, 'password_reset', $user->email);
            } catch (HttpException $e) {
                // Masih masa tunggu kirim ulang: kode sebelumnya tetap berlaku. Jangan bocorkan lewat 429.
                if ($e->getStatusCode() !== 429) {
                    throw $e;
                }
            }
        }

        return response()->json([
            'message' => 'If an account with that email exists, we sent a 6-digit code.',
            'demo_code' => $demo,
        ]);
    }

    /** Pasang password baru memakai kode dari email. Semua sesi login lama dicabut. */
    public function reset(Request $request): JsonResponse
    {
        $data = $request->validate([
            'email' => ['required', 'email'],
            'code' => ['required', 'digits:6'],
            'password' => ['required', 'string', 'min:8', 'max:100', 'confirmed'],
        ]);

        $user = User::where('email', $data['email'])->first();
        if (! $user) {
            throw ValidationException::withMessages(['code' => ['Incorrect code.']]);
        }

        $this->verification->verify($user, 'password_reset', $user->email, $data['code']);

        $user->forceFill([
            'password' => $data['password'],
            // Bisa membaca email ini = pemilik email, jadi email otomatis terverifikasi.
            'email_verified_at' => $user->email_verified_at ?? now(),
        ]);
        if (array_key_exists('has_password', $user->getAttributes())) {
            $user->has_password = true; // akun login sosial kini punya password
        }
        $user->save();

        $user->tokens()->delete();

        return response()->json(['message' => 'Password updated. Please sign in with your new password.']);
    }

    /** Ganti password saat sudah login. Sesi lain dicabut, sesi ini tetap aktif. */
    public function change(Request $request): JsonResponse
    {
        $user = $request->user();

        // Akun login sosial (has_password = false) belum punya password, jadi tidak perlu yang lama.
        $needsCurrent = $user->has_password !== false;

        $data = $request->validate([
            'current_password' => [Rule::requiredIf($needsCurrent), 'nullable', 'string'],
            'password' => ['required', 'string', 'min:8', 'max:100', 'confirmed'],
        ]);

        if ($needsCurrent) {
            if (! Hash::check((string) $data['current_password'], $user->password)) {
                throw ValidationException::withMessages(['current_password' => ['The current password is incorrect.']]);
            }
            if (Hash::check($data['password'], $user->password)) {
                throw ValidationException::withMessages(['password' => ['Choose a password different from the current one.']]);
            }
        }

        $user->forceFill(['password' => $data['password']]);
        if (array_key_exists('has_password', $user->getAttributes())) {
            $user->has_password = true;
        }
        $user->save();

        $current = $user->currentAccessToken();
        $others = $user->tokens();
        if ($current instanceof PersonalAccessToken) {
            $others->where('id', '!=', $current->id);
        }
        $others->delete();

        return response()->json(['message' => 'Password changed.']);
    }
}
