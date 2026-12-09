<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\NotificationResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        return NotificationResource::collection(
            $user->appNotifications()->latest('id')->paginate((int) $request->integer('per_page', 30))
        )->additional(['unread_count' => $user->appNotifications()->whereNull('read_at')->count()])
            ->response();
    }

    public function markRead(Request $request, int $id): JsonResponse
    {
        $request->user()->appNotifications()->whereKey($id)->whereNull('read_at')->update(['read_at' => now()]);

        return response()->json(['message' => 'Marked as read.']);
    }

    public function markAllRead(Request $request): JsonResponse
    {
        $request->user()->appNotifications()->whereNull('read_at')->update(['read_at' => now()]);

        return response()->json(['message' => 'All notifications marked as read.']);
    }

    public function destroy(Request $request, int $id): JsonResponse
    {
        $request->user()->appNotifications()->whereKey($id)->delete();

        return response()->json(['message' => 'Notification removed.']);
    }

    public function clear(Request $request): JsonResponse
    {
        $request->user()->appNotifications()->delete();

        return response()->json(['message' => 'Notifications cleared.']);
    }
}
