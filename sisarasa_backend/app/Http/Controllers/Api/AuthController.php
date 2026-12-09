<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Services\VerificationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function __construct(private VerificationService $verification)
    {
    }

    /** Daftar akun baru. Kode verifikasi dikirim ke email; token diberikan setelah email terverifikasi. */
    public function register(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'min:2', 'max:100'],
            'email' => ['required', 'email:rfc', 'max:150'],
            'password' => ['required', 'string', 'min:8', 'max:100', 'confirmed'],
        ]);

        $existing = User::where('email', $data['email'])->first();

        if ($existing && $existing->email_verified_at) {
            throw ValidationException::withMessages(['email' => ['The email has already been taken.']]);
        }

        if ($existing) {
            // Pernah mendaftar tapi belum verifikasi: perbarui data & kirim kode baru
            // (bukan terkunci "email sudah dipakai"). Aman karena akun belum bisa dipakai tanpa kode.
            $existing->forceFill(['name' => $data['name'], 'password' => $data['password']])->save();
            $user = $existing;
        } else {
            $user = User::create($data);
        }

        // Baris pengaturan bawaan langsung dibuat, jadi akun baru punya data default sendiri di database.
        $user->ensureSettings();

        $demo = null;
        try {
            $demo = $this->verification->send($user, 'email', $user->email);
        } catch (\Symfony\Component\HttpKernel\Exception\HttpException) {
            // masih dalam masa tunggu kirim ulang; kode sebelumnya tetap berlaku
        }

        return response()->json([
            'message' => 'Account created. Enter the code we sent to your email.',
            'email' => $user->email,
            'demo_code' => $demo,
        ], 201);
    }

    /** Kirim ulang kode verifikasi email. */
    public function sendEmailCode(Request $request): JsonResponse
    {
        $data = $request->validate(['email' => ['required', 'email']]);

        $user = User::where('email', $data['email'])->whereNull('email_verified_at')->first();
        $demo = $user ? $this->verification->send($user, 'email', $user->email) : null;

        // Respons sama walau email tidak ada, supaya tidak bisa dipakai menebak akun.
        return response()->json([
            'message' => 'If the account exists, a new code was sent.',
            'demo_code' => $demo,
        ]);
    }

    public function verifyEmail(Request $request): JsonResponse
    {
        $data = $request->validate([
            'email' => ['required', 'email'],
            'code' => ['required', 'digits:6'],
        ]);

        $user = User::where('email', $data['email'])->first();
        if (! $user) {
            throw ValidationException::withMessages(['code' => ['Incorrect code.']]);
        }

        $this->verification->verify($user, 'email', $user->email, $data['code']);
        $user->forceFill(['email_verified_at' => now()])->save();

        return $this->tokenResponse($user, false);
    }

    public function login(Request $request): JsonResponse
    {
        $data = $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
            'remember' => ['sometimes', 'boolean'],
        ]);

        $user = User::where('email', $data['email'])->first();

        if (! $user || ! Hash::check($data['password'], $user->password)) {
            throw ValidationException::withMessages(['email' => ['Email or password is incorrect.']]);
        }

        if (! $user->email_verified_at) {
            $demo = null;
            try {
                $demo = $this->verification->send($user, 'email', $user->email);
            } catch (\Symfony\Component\HttpKernel\Exception\HttpException) {
                // masih dalam masa tunggu kirim ulang; kode sebelumnya tetap berlaku
            }

            return response()->json([
                'message' => 'Please verify your email first.',
                'code' => 'EMAIL_UNVERIFIED',
                'email' => $user->email,
                'demo_code' => $demo,
            ], 403);
        }

        return $this->tokenResponse($user, (bool) ($data['remember'] ?? false));
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json(['message' => 'Signed out.']);
    }

    public function me(Request $request): JsonResponse
    {
        return response()->json(['data' => new UserResource($request->user())]);
    }

    private function tokenResponse(User $user, bool $remember): JsonResponse
    {
        $days = config($remember ? 'sisarasa.token_days_remember' : 'sisarasa.token_days');
        $token = $user->createToken('mobile', ['*'], now()->addDays($days));

        return response()->json([
            'token' => $token->plainTextToken,
            'token_type' => 'Bearer',
            'expires_at' => $token->accessToken->expires_at?->toIso8601String(),
            'data' => new UserResource($user),
        ]);
    }
}
