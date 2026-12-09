<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ReviewResource;
use App\Http\Resources\StoreResource;
use App\Models\Category;
use App\Models\Store;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/** Endpoint publik untuk pelanggan: kategori, daftar toko, detail toko, ulasan. */
class CatalogController extends Controller
{
    public function categories(): JsonResponse
    {
        return response()->json([
            'data' => Category::orderBy('sort_order')->orderBy('id')->get(['id', 'name', 'emoji']),
        ]);
    }

    /**
     * Daftar toko dengan pencarian, filter, dan urutan seperti StoreFilter / StoreSection di aplikasi.
     * Kirim lat & lng supaya `distance_km` dihitung server.
     */
    public function stores(Request $request): JsonResponse
    {
        $v = $request->validate([
            'q' => ['nullable', 'string', 'max:100'],
            'categories' => ['nullable', 'array'],
            'categories.*' => ['string', 'max:50'],
            'section' => ['nullable', 'in:nearby,ending_soon,best_deals,top_rated'],
            'sort' => ['nullable', 'in:nearest,biggest_discount,top_rated,lowest_price'],
            'max_price' => ['nullable', 'integer', 'min:0'],
            'min_rating' => ['nullable', 'numeric', 'min:0', 'max:5'],
            'max_distance' => ['nullable', 'numeric', 'min:0'],
            'only_available' => ['nullable', 'in:0,1,true,false'],
            'lat' => ['nullable', 'numeric', 'between:-90,90', 'required_with:lng'],
            'lng' => ['nullable', 'numeric', 'between:-180,180', 'required_with:lat'],
            'diets' => ['nullable', 'array'],
            'diets.*' => ['string', 'max:30'],
            'apply_preferences' => ['nullable', 'in:0,1,true,false'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
        ]);

        $user = $this->optionalUser($request);
        $lat = isset($v['lat']) ? (float) $v['lat'] : null;
        $lng = isset($v['lng']) ? (float) $v['lng'] : null;

        $diets = $v['diets'] ?? [];
        $maxDistance = isset($v['max_distance']) ? (float) $v['max_distance'] : 0.0;

        // Pakai radius & preferensi makanan dari pengaturan pengguna (opsional).
        if ($user && $request->boolean('apply_preferences')) {
            $settings = $user->ensureSettings();
            $diets = array_values(array_unique(array_merge($diets, $settings->diets ?? [])));
            if ($lat !== null && ($maxDistance <= 0 || $settings->radius_km < $maxDistance)) {
                $maxDistance = (float) $settings->radius_km;
            }
        }

        $query = Store::visible()->withListingStats($lat, $lng)->with('category');

        if (filled($v['q'] ?? null)) {
            $like = '%'.str_replace(['%', '_'], ['\%', '\_'], trim($v['q'])).'%';
            $query->where(fn ($q) => $q->where('name', 'like', $like)
                ->orWhereHas('category', fn ($c) => $c->where('name', 'like', $like)));
        }
        if (! empty($v['categories'])) {
            $query->whereHas('category', fn ($c) => $c->whereIn('name', $v['categories']));
        }
        if (! empty($v['max_price'])) {
            $query->whereHas('packages', fn ($p) => $p->where('promo_price', '<=', (int) $v['max_price']));
        }
        if (! empty($v['min_rating'])) {
            $query->where('rating', '>=', (float) $v['min_rating']);
        }
        if ($request->boolean('only_available') || ($v['section'] ?? null) === 'ending_soon') {
            $query->whereHas('packages', fn ($p) => $p->where('stock', '>', 0));
        }
        foreach ($diets as $diet) {
            $query->whereJsonContains('diets', $diet);
        }
        if ($lat !== null && $maxDistance > 0) {
            $query->havingRaw('distance_km <= ?', [$maxDistance]);
        }

        $this->applyOrder($query, $v['section'] ?? null, $v['sort'] ?? null, $lat !== null);

        $this->shareFavorites($request, $user);

        return StoreResource::collection($query->paginate((int) ($v['per_page'] ?? 50))->withQueryString())
            ->response();
    }

    public function show(Request $request, Store $store): JsonResponse
    {
        $user = $this->optionalUser($request);
        $this->shareFavorites($request, $user);

        $store->load([
            'category',
            'hours',
            'packages' => fn ($q) => $q->orderBy('id'),
            'reviews' => fn ($q) => $q->limit(50),
        ]);

        return response()->json(['data' => (new StoreResource($store))->resolve($request)]);
    }

    public function reviews(Request $request, Store $store): JsonResponse
    {
        $this->optionalUser($request);

        return ReviewResource::collection(
            $store->reviews()->paginate((int) $request->integer('per_page', 20))
        )->response();
    }

    private function applyOrder($query, ?string $section, ?string $sort, bool $hasLocation): void
    {
        $key = $section ? match ($section) {
            'nearby' => 'nearest',
            'ending_soon' => 'ending_soon',
            'best_deals' => 'biggest_discount',
            'top_rated' => 'top_rated',
        } : ($sort ?? 'nearest');

        match ($key) {
            'nearest' => $hasLocation ? $query->orderBy('distance_km') : $query->orderBy('name'),
            'ending_soon' => $query->orderBy('earliest_pickup_end'),
            'biggest_discount' => $query->orderByDesc('max_discount'),
            'top_rated' => $query->orderByDesc('rating')->orderByDesc('review_count'),
            'lowest_price' => $query->orderBy('lowest_price'),
        };

        $query->orderBy('stores.id');
    }
}
