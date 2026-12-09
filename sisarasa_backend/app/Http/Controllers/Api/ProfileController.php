<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\Order;
use App\Models\VendorPayout;
use App\Services\EarningsService;
use App\Services\VerificationService;
use App\Support\Validators;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class ProfileController extends Controller
{
    public function __construct(private VerificationService $verification)
    {
    }

    public function show(Request $request): JsonResponse
    {
        return response()->json(['data' => new UserResource($request->user())]);
    }

    /** Ubah nama, email, dan nomor HP. Mengganti nomor HP/email membuatnya perlu diverifikasi ulang. */
    public function update(Request $request): JsonResponse
    {
        $user = $request->user();

        $data = $request->validate([
            'name' => ['required', 'string', 'min:2', 'max:100'],
            'email' => ['required', 'email:rfc', 'max:150', Rule::unique('users', 'email')->ignore($user->id)],
            'phone' => ['nullable', 'string', 'max:20'],
        ]);

        $phone = filled($data['phone'] ?? null) ? $data['phone'] : null;
        if ($phone !== null) {
            if (! Validators::isValidPhone($phone)) {
                throw ValidationException::withMessages(['phone' => ['Enter a valid Indonesian mobile number.']]);
            }
            $phone = Validators::normalizePhone($phone);

            if (\App\Models\User::where('phone', $phone)->whereKeyNot($user->id)->exists()) {
                throw ValidationException::withMessages(['phone' => ['This phone number is already used by another account.']]);
            }
        }

        $user->name = $data['name'];

        $emailChanged = strcasecmp($user->email, $data['email']) !== 0;
        if ($emailChanged) {
            $user->email = $data['email'];
            $user->email_verified_at = null; // harus verifikasi ulang di login berikutnya
        }

        if ($phone !== $user->phone) {
            $user->phone = $phone;
            $user->phone_verified_at = null;
        }

        $user->save();

        if ($emailChanged) {
            try {
                $this->verification->send($user, 'email', $user->email);
            } catch (\Symfony\Component\HttpKernel\Exception\HttpException) {
            }
        }

        return response()->json([
            'data' => new UserResource($user->fresh()),
            'email_verification_required' => $emailChanged,
            'phone_verification_required' => $user->phone !== null && $user->phone_verified_at === null,
        ]);
    }

    public function sendPhoneCode(Request $request): JsonResponse
    {
        $user = $request->user();

        if (blank($user->phone)) {
            throw ValidationException::withMessages(['phone' => ['Add a phone number to your profile first.']]);
        }

        $demo = $this->verification->send($user, 'phone', $user->phone);

        return response()->json(['message' => 'Verification code sent.', 'demo_code' => $demo]);
    }

    public function verifyPhone(Request $request): JsonResponse
    {
        $data = $request->validate(['code' => ['required', 'digits:6']]);
        $user = $request->user();

        if (blank($user->phone)) {
            throw ValidationException::withMessages(['phone' => ['Add a phone number to your profile first.']]);
        }

        $this->verification->verify($user, 'phone', $user->phone, $data['code']);
        $user->forceFill(['phone_verified_at' => now()])->save();

        return response()->json(['data' => new UserResource($user->fresh())]);
    }

    /** Salinan semua data pengguna (setara exportMyData di aplikasi). */
    public function export(Request $request): JsonResponse
    {
        $user = $request->user()->load(['addresses', 'favoriteStores', 'vendorApplication.category', 'store']);
        $settings = $user->ensureSettings();

        $orders = Order::with(['store', 'package'])->where('user_id', $user->id)->latest()->get();
        $reviews = \App\Models\Review::with('store')->where('user_id', $user->id)->latest()->get();

        return response()->json([
            'exported_at' => now()->toIso8601String(),
            'profile' => [
                'name' => $user->name,
                'email' => $user->email,
                'phone' => $user->phone,
                'phone_verified' => $user->phone_verified_at !== null,
            ],
            'addresses' => $user->addresses->map(fn ($a) => ['label' => $a->label, 'detail' => $a->detail]),
            'preferences' => [
                'dietary' => $settings->diets ?? [],
                'search_radius_km' => $settings->radius_km,
                'language' => $settings->language,
                'default_payment' => $settings->default_payment,
                'notifications' => $settings->notifications,
            ],
            'favorites' => $user->favoriteStores->pluck('id'),
            'orders' => $orders->map(fn ($o) => [
                'code' => $o->code,
                'store' => $o->store?->name,
                'package' => $o->package_name,
                'quantity' => $o->qty,
                'total' => $o->total,
                'payment_method' => $o->payment_method,
                'status' => $o->status,
                'created_at' => $o->created_at->toIso8601String(),
            ]),
            'reviews' => $reviews->map(fn ($r) => [
                'store' => $r->store?->name,
                'rating' => $r->rating,
                'comment' => $r->comment,
                'date' => $r->created_at->toIso8601String(),
            ]),
            'vendor' => $user->vendorApplication ? [
                'status' => $user->vendorStatus(),
                'store_name' => $user->vendorApplication->store_name,
                'category' => $user->vendorApplication->category?->name,
                'nik' => $user->vendorApplication->maskedNik(),
                'account' => $user->vendorApplication->maskedAccount(),
            ] : null,
        ]);
    }

    /**
     * Hapus akun permanen. Ditolak kalau masih ada pesanan aktif atau saldo penjual
     * (sama dengan deletionBlockersFor di aplikasi). Wajib kirim password & confirm=DELETE.
     */
    public function destroy(Request $request, EarningsService $earnings): JsonResponse
    {
        $request->validate([
            'password' => ['required', 'string'],
            'confirm' => ['required', 'in:DELETE'],
        ]);

        $user = $request->user();

        if (! Hash::check($request->input('password'), $user->password)) {
            throw ValidationException::withMessages(['password' => ['Password is incorrect.']]);
        }

        $blockers = [];
        $mine = Order::where('user_id', $user->id)->where('status', Order::PAID)->count();
        if ($mine > 0) {
            $blockers[] = "You still have {$mine} active order(s). Collect or cancel them first.";
        }

        $store = $user->store;
        if ($store) {
            $incoming = Order::where('store_id', $store->id)->where('status', Order::PAID)->count();
            if ($incoming > 0) {
                $blockers[] = "Your store still has {$incoming} active order(s).";
            }
            $available = $earnings->compute($store)['available'];
            if ($available > 0) {
                $blockers[] = 'Withdraw your remaining balance of Rp '.number_format($available, 0, ',', '.').' first.';
            }
        }

        if ($blockers) {
            return response()->json([
                'message' => "You can't delete your account yet.",
                'blockers' => $blockers,
            ], 409);
        }

        DB::transaction(function () use ($user, $store) {
            if ($store) {
                $store->packages()->delete();
                $store->delete(); // soft delete: pesanan lama tetap punya referensi
            }

            foreach (['ktp_path', 'selfie_path', 'storefront_path'] as $col) {
                if ($path = $user->vendorApplication?->{$col}) {
                    Storage::disk('local')->delete($path);
                }
            }

            // Ulasan dihapus dan rating toko dihitung ulang.
            $reviewedStores = \App\Models\Review::where('user_id', $user->id)->pluck('store_id')->unique();
            \App\Models\Review::where('user_id', $user->id)->delete();
            \App\Models\Store::whereIn('id', $reviewedStores)->get()->each->recalculateRating();

            // Riwayat pesanan dianonimkan; favorit, alamat, notifikasi, dsb. ikut terhapus (cascade).
            Order::where('user_id', $user->id)->update(['customer_name' => 'Deleted user']);
            $user->tokens()->delete();
            $user->delete();
        });

        return response()->json(['message' => 'Your account has been deleted.']);
    }
}
