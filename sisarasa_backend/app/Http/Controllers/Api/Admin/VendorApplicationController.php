<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\VendorApplicationResource;
use App\Models\Category;
use App\Models\Store;
use App\Models\VendorApplication;
use App\Services\NotificationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

/**
 * Tim verifikasi: setujui / tolak pendaftaran penjual.
 * (Di aplikasi Flutter ini hanya tombol demo; di sini pekerjaan sungguhannya.)
 */
class VendorApplicationController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $request->validate(['status' => ['nullable', 'in:pending,approved,rejected']]);

        $apps = VendorApplication::with(['user:id,name,email,phone', 'category'])
            ->where('status', $request->input('status', 'pending'))
            ->oldest()
            ->paginate((int) $request->integer('per_page', 20));

        return VendorApplicationResource::collection($apps)->response();
    }

    /** Detail lengkap untuk verifikator, termasuk NIK dan rekening (tidak disamarkan). */
    public function show(Request $request, VendorApplication $application): JsonResponse
    {
        $application->load(['user:id,name,email,phone', 'category']);

        return response()->json(['data' => (new VendorApplicationResource($application))->resolve($request) + [
            'user' => $application->user,
            'nik' => $application->nik,
            'account_number' => $application->account_number,
            'documents' => [
                'ktp' => url("/api/v1/admin/vendor-applications/{$application->id}/documents/ktp"),
                'selfie' => url("/api/v1/admin/vendor-applications/{$application->id}/documents/selfie"),
                'storefront' => url("/api/v1/admin/vendor-applications/{$application->id}/documents/storefront"),
            ],
        ]]);
    }

    /** Menampilkan foto dokumen dari disk privat (butuh token admin). */
    public function document(VendorApplication $application, string $type): StreamedResponse
    {
        $path = match ($type) {
            'ktp' => $application->ktp_path,
            'selfie' => $application->selfie_path,
            'storefront' => $application->storefront_path,
            default => abort(404),
        };

        abort_unless($path && Storage::disk('local')->exists($path), 404);

        return Storage::disk('local')->response($path);
    }

    public function approve(Request $request, VendorApplication $application, NotificationService $notifications): JsonResponse
    {
        DB::transaction(function () use ($request, $application, $notifications) {
            $app = VendorApplication::lockForUpdate()->findOrFail($application->id);
            abort_if($app->status !== 'pending', 409, 'This application is not pending.');

            $category = Category::findOrFail($app->category_id);

            Store::create([
                'user_id' => $app->user_id,
                'category_id' => $category->id,
                'name' => $app->store_name,
                'description' => $app->description,
                'address' => $app->address,
                'phone' => $app->phone,
                'emoji' => $category->emoji,
                'color' => Category::colorFor($category->name),
                'lat' => $app->lat ?? -7.2690,   // TODO: pastikan penjual memilih titik lokasi (map picker)
                'lng' => $app->lng ?? 112.7540,
                'diets' => $app->diets ?? [],
                'is_open' => true,
            ]);

            $app->update([
                'status' => 'approved',
                'rejection_reason' => null,
                'reviewed_by' => $request->user()->id,
                'reviewed_at' => now(),
            ]);

            $notifications->notify($app->user, 'orders', 'Your store is verified and live!',
                "{$app->store_name} is approved. Add your first package to start selling.", null, '/vendor');
        });

        return response()->json(['message' => 'Application approved. The store is now live.']);
    }

    public function reject(Request $request, VendorApplication $application, NotificationService $notifications): JsonResponse
    {
        $data = $request->validate(['reason' => ['required', 'string', 'min:5', 'max:500']]);

        DB::transaction(function () use ($request, $application, $data, $notifications) {
            $app = VendorApplication::lockForUpdate()->findOrFail($application->id);
            abort_if($app->status !== 'pending', 409, 'This application is not pending.');

            $app->update([
                'status' => 'rejected',
                'rejection_reason' => $data['reason'],
                'reviewed_by' => $request->user()->id,
                'reviewed_at' => now(),
            ]);

            $notifications->notify($app->user, 'orders', 'Your vendor application needs changes', $data['reason']);
        });

        return response()->json(['message' => 'Application rejected. The vendor can fix it and resubmit.']);
    }
}
