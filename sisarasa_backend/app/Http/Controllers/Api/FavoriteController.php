<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\StoreResource;
use App\Models\Store;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class FavoriteController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $stores = $request->user()->favoriteStores()->with('category')
            ->withListingStats()->orderByPivot('created_at', 'desc')->get();

        $request->attributes->set('favorite_ids', $stores->pluck('id')->map(fn ($i) => (int) $i)->all());

        return StoreResource::collection($stores)->response();
    }

    /** Tambah/hapus dari favorit (toggle), seperti FavoritesNotifier.toggle. */
    public function toggle(Request $request, Store $store): JsonResponse
    {
        $result = $request->user()->favoriteStores()->toggle($store->id);

        return response()->json(['store_id' => $store->id, 'is_favorite' => count($result['attached']) > 0]);
    }

    public function destroy(Request $request, Store $store): JsonResponse
    {
        $request->user()->favoriteStores()->detach($store->id);

        return response()->json(['store_id' => $store->id, 'is_favorite' => false]);
    }
}
