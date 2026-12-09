<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class VendorApplicationResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'status' => $this->status,
            'rejection_reason' => $this->rejection_reason,
            'store_name' => $this->store_name,
            'category' => $this->category?->name,
            'address' => $this->address,
            'phone' => $this->phone,
            'description' => $this->description,
            'diets' => $this->diets ?? [],
            'verification' => [
                'owner_name' => $this->owner_name,
                'nik_masked' => $this->maskedNik(),
                'nib' => $this->nib,
                'npwp' => $this->npwp,
                'food_permit' => $this->food_permit,
                'halal_cert' => $this->halal_cert,
                'bank_name' => $this->bank_name,
                'account_masked' => $this->maskedAccount(),
                'account_holder' => $this->account_holder,
            ],
            'submitted_at' => $this->created_at?->toIso8601String(),
            'reviewed_at' => $this->reviewed_at?->toIso8601String(),
        ];
    }
}
