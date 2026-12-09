<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class SettingsResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'notifications' => $this->notifications,
            'radius_km' => $this->radius_km,
            'diets' => $this->diets ?? [],
            'language' => $this->language,
            'default_payment' => $this->default_payment,
            'default_address_id' => $this->default_address_id,
        ];
    }
}
