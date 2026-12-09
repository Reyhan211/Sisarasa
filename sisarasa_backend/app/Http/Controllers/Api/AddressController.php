<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Address;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AddressController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $default = $request->user()->ensureSettings()->default_address_id;

        return response()->json([
            'data' => $request->user()->addresses()->orderBy('id')->get()->map(fn ($a) => $this->format($a, $default)),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'label' => ['required', 'string', 'max:40'],
            'detail' => ['required', 'string', 'max:255'],
            'lat' => ['nullable', 'numeric', 'between:-90,90'],
            'lng' => ['nullable', 'numeric', 'between:-180,180'],
        ]);

        $user = $request->user();
        $address = $user->addresses()->create($data);

        // Alamat pertama otomatis jadi alamat utama.
        $settings = $user->ensureSettings();
        if (! $settings->default_address_id) {
            $settings->update(['default_address_id' => $address->id]);
        }

        return response()->json(['data' => $this->format($address, $settings->fresh()->default_address_id)], 201);
    }

    public function destroy(Request $request, Address $address): JsonResponse
    {
        abort_unless($address->user_id === $request->user()->id, 404);

        $address->delete();

        // Kalau yang dihapus alamat utama, pindahkan ke alamat pertama yang tersisa.
        $settings = $request->user()->ensureSettings();
        if ((int) $settings->default_address_id === $address->id) {
            $settings->update(['default_address_id' => $request->user()->addresses()->orderBy('id')->value('id')]);
        }

        return response()->json(['message' => 'Address removed.']);
    }

    public function setDefault(Request $request, Address $address): JsonResponse
    {
        abort_unless($address->user_id === $request->user()->id, 404);

        $request->user()->ensureSettings()->update(['default_address_id' => $address->id]);

        return response()->json(['data' => $this->format($address, $address->id)]);
    }

    private function format(Address $a, $defaultId): array
    {
        return [
            'id' => $a->id,
            'label' => $a->label,
            'detail' => $a->detail,
            'lat' => $a->lat,
            'lng' => $a->lng,
            'is_default' => $defaultId !== null && (int) $defaultId === $a->id,
        ];
    }
}
