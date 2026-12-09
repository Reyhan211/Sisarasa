<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ReviewResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $me = $request->user()?->id;

        return [
            'id' => $this->id,
            'store_id' => $this->store_id,
            'order_id' => $this->order_id,
            'name' => $this->name,
            'rating' => $this->rating,
            'comment' => $this->comment,
            'tags' => $this->tags ?? [],
            'date' => $this->created_at?->toIso8601String(),
            'mine' => $me !== null && $this->user_id === $me,
            'reply' => $this->reply,
            'reply_date' => $this->reply_at?->toIso8601String(),
        ];
    }
}
