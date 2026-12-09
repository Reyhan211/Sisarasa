<?php

use App\Http\Controllers\Api\Admin\VendorApplicationController as AdminVendorApplicationController;
use App\Http\Controllers\Api\AddressController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CatalogController;
use App\Http\Controllers\Api\CheckoutController;
use App\Http\Controllers\Api\FavoriteController;
use App\Http\Controllers\Api\MediaController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\OrderController;
use App\Http\Controllers\Api\PasswordController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\ReviewController;
use App\Http\Controllers\Api\SettingsController;
use App\Http\Controllers\Api\StoreReportController;
use App\Http\Controllers\Api\Vendor\ApplicationController as VendorApplicationController;
use App\Http\Controllers\Api\Vendor\EarningsController as VendorEarningsController;
use App\Http\Controllers\Api\Vendor\OrderController as VendorOrderController;
use App\Http\Controllers\Api\Vendor\PackageController as VendorPackageController;
use App\Http\Controllers\Api\Vendor\ReviewController as VendorReviewController;
use App\Http\Controllers\Api\Vendor\StoreController as VendorStoreController;
use App\Http\Middleware\EnsureAdmin;
use App\Http\Middleware\EnsureVendor;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| SisaRasa REST API  —  base URL: http://sisarasa-api.test/api/v1
|--------------------------------------------------------------------------
*/

Route::get('/ping', fn () => response()->json(['app' => 'SisaRasa', 'status' => 'ok', 'time' => now()->toIso8601String()]));

Route::prefix('v1')->group(function () {

    // ---------- Auth (publik, dibatasi laju) ----------
    Route::prefix('auth')->group(function () {
        Route::post('register', [AuthController::class, 'register'])->middleware('throttle:10,1');
        Route::post('login', [AuthController::class, 'login'])->middleware('throttle:10,1');
        Route::post('password/forgot', [PasswordController::class, 'forgot'])->middleware('throttle:6,1');
        Route::post('password/reset', [PasswordController::class, 'reset'])->middleware('throttle:10,1');
        Route::post('email/send-code', [AuthController::class, 'sendEmailCode'])->middleware('throttle:6,1');
        Route::post('email/verify', [AuthController::class, 'verifyEmail'])->middleware('throttle:10,1');
    });

    // ---------- Katalog (publik; token opsional) ----------
    Route::get('media/{id}', [MediaController::class, 'show'])->whereNumber('id');
    Route::get('categories', [CatalogController::class, 'categories']);
    Route::get('stores', [CatalogController::class, 'stores']);
    Route::get('stores/{store}', [CatalogController::class, 'show'])->whereNumber('store');
    Route::get('stores/{store}/reviews', [CatalogController::class, 'reviews'])->whereNumber('store');

    // ---------- Perlu login ----------
    Route::middleware('auth:sanctum')->group(function () {

        Route::post('auth/logout', [AuthController::class, 'logout']);
        Route::get('auth/me', [AuthController::class, 'me']);

        // Profil & akun
        Route::get('profile', [ProfileController::class, 'show']);
        Route::put('profile', [ProfileController::class, 'update']);
        Route::post('profile/phone/send-code', [ProfileController::class, 'sendPhoneCode'])->middleware('throttle:6,1');
        Route::post('profile/phone/verify', [ProfileController::class, 'verifyPhone'])->middleware('throttle:10,1');
        Route::put('profile/password', [PasswordController::class, 'change'])->middleware('throttle:6,1');
        Route::get('profile/export', [ProfileController::class, 'export']);
        Route::delete('profile', [ProfileController::class, 'destroy']);

        // Pengaturan & alamat
        Route::get('settings', [SettingsController::class, 'show']);
        Route::put('settings', [SettingsController::class, 'update']);
        Route::get('addresses', [AddressController::class, 'index']);
        Route::post('addresses', [AddressController::class, 'store']);
        Route::delete('addresses/{address}', [AddressController::class, 'destroy']);
        Route::put('addresses/{address}/default', [AddressController::class, 'setDefault']);

        // Favorit
        Route::get('favorites', [FavoriteController::class, 'index']);
        Route::post('favorites/{store}/toggle', [FavoriteController::class, 'toggle']);
        Route::delete('favorites/{store}', [FavoriteController::class, 'destroy']);

        // Checkout & pesanan
        Route::post('checkout/quote', [CheckoutController::class, 'quote']);
        Route::post('coupons/validate', [CheckoutController::class, 'validateCoupon']);
        Route::post('checkout', [CheckoutController::class, 'checkout'])->middleware('throttle:20,1');
        Route::get('orders', [OrderController::class, 'index']);
        Route::get('orders/{order}', [OrderController::class, 'show']);
        Route::post('orders/{order}/cancel', [OrderController::class, 'cancel']);
        Route::post('orders/{order}/report', [OrderController::class, 'report']);
        Route::post('orders/{order}/review', [ReviewController::class, 'store']);

        // Ulasan milik sendiri & laporan toko
        Route::put('reviews/{review}', [ReviewController::class, 'update']);
        Route::delete('reviews/{review}', [ReviewController::class, 'destroy']);
        Route::post('stores/{store}/report', [StoreReportController::class, 'store']);

        // Notifikasi
        Route::get('notifications', [NotificationController::class, 'index']);
        Route::post('notifications/read-all', [NotificationController::class, 'markAllRead']);
        Route::post('notifications/{id}/read', [NotificationController::class, 'markRead']);
        Route::delete('notifications', [NotificationController::class, 'clear']);
        Route::delete('notifications/{id}', [NotificationController::class, 'destroy']);

        // ---------- Penjual ----------
        Route::prefix('vendor')->group(function () {
            Route::get('application', [VendorApplicationController::class, 'show']);
            Route::post('application', [VendorApplicationController::class, 'store'])->middleware('throttle:5,1');

            Route::middleware(EnsureVendor::class)->group(function () {
                Route::get('store', [VendorStoreController::class, 'show']);
                Route::post('store', [VendorStoreController::class, 'update']);       // POST karena bisa upload foto (multipart)
                Route::put('store/hours', [VendorStoreController::class, 'hours']);

                Route::get('packages', [VendorPackageController::class, 'index']);
                Route::post('packages', [VendorPackageController::class, 'store']);
                Route::post('packages/{package}', [VendorPackageController::class, 'update']); // POST agar bisa multipart
                Route::put('packages/{package}/stock', [VendorPackageController::class, 'setStock']);
                Route::delete('packages/{package}', [VendorPackageController::class, 'destroy']);

                Route::get('orders', [VendorOrderController::class, 'index']);
                Route::post('orders/complete', [VendorOrderController::class, 'complete']);
                Route::post('orders/{order}/reject', [VendorOrderController::class, 'reject']);

                Route::get('earnings', [VendorEarningsController::class, 'show']);
                Route::get('payouts', [VendorEarningsController::class, 'payouts']);
                Route::post('withdraw', [VendorEarningsController::class, 'withdraw'])->middleware('throttle:10,1');

                Route::get('reviews', [VendorReviewController::class, 'index']);
                Route::put('reviews/{review}/reply', [VendorReviewController::class, 'reply']);
                Route::delete('reviews/{review}/reply', [VendorReviewController::class, 'deleteReply']);
            });
        });

        // ---------- Admin (tim verifikasi) ----------
        Route::prefix('admin')->middleware(EnsureAdmin::class)->group(function () {
            Route::get('vendor-applications', [AdminVendorApplicationController::class, 'index']);
            Route::get('vendor-applications/{application}', [AdminVendorApplicationController::class, 'show']);
            Route::get('vendor-applications/{application}/documents/{type}', [AdminVendorApplicationController::class, 'document']);
            Route::post('vendor-applications/{application}/approve', [AdminVendorApplicationController::class, 'approve']);
            Route::post('vendor-applications/{application}/reject', [AdminVendorApplicationController::class, 'reject']);
        });
    });
});
