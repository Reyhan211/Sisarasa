<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class NotificationResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'channel' => $this->channel,
            'title' => $this->title,
            'body' => $this->body,
            'time' => $this->created_at?->toIso8601String(),
            'read' => $this->read_at !== null,
            'order_id' => $this->order_id,
            'route' => $this->route,
        ];
    }
}
