<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\SettingsResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class SettingsController extends Controller
{
    public function show(Request $request): JsonResponse
    {
        return response()->json(['data' => new SettingsResource($request->user()->ensureSettings())]);
    }

    public function update(Request $request): JsonResponse
    {
        $data = $request->validate([
            'notifications' => ['sometimes', 'array'],
            'notifications.orders' => ['sometimes', 'boolean'],
            'notifications.pickup' => ['sometimes', 'boolean'],
            'notifications.nearby' => ['sometimes', 'boolean'],
            'notifications.promo' => ['sometimes', 'boolean'],
            'notifications.email' => ['sometimes', 'boolean'],
            'radius_km' => ['sometimes', 'numeric', 'min:1', 'max:50'],
            'diets' => ['sometimes', 'array'],
            'diets.*' => ['string', 'max:30'],
            'language' => ['sometimes', 'string', 'max:20'],
            'default_payment' => ['sometimes', 'in:'.implode(',', config('sisarasa.payment_methods'))],
            'default_address_id' => ['sometimes', 'nullable', 'integer'],
        ]);

        $settings = $request->user()->ensureSettings();

        if (isset($data['notifications'])) {
            $data['notifications'] = array_merge($settings->notifications, $data['notifications']);
        }

        if (array_key_exists('default_address_id', $data) && $data['default_address_id'] !== null) {
            abort_unless(
                $request->user()->addresses()->whereKey($data['default_address_id'])->exists(),
                422,
                'Address not found.'
            );
        }

        $settings->update($data);

        return response()->json(['data' => new SettingsResource($settings->fresh())]);
    }
}
