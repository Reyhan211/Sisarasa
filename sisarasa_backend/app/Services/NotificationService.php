<?php

namespace App\Services;

use App\Models\AppNotification;
use App\Models\User;

class NotificationService
{
    /**
     * Simpan notifikasi untuk pengguna, hanya kalau kanalnya aktif di pengaturannya
     * (sama seperti NotificationsNotifier.add di aplikasi). Kanal "vendor" selalu aktif.
     */
    public function notify(
        ?User $user,
        string $channel,
        string $title,
        string $body,
        ?int $orderId = null,
        ?string $route = null,
    ): ?AppNotification {
        if (! $user) {
            return null;
        }

        if ($channel !== 'vendor' && ! $user->ensureSettings()->channelEnabled($channel)) {
            return null;
        }

        return AppNotification::create([
            'user_id' => $user->id,
            'channel' => $channel,
            'title' => $title,
            'body' => $body,
            'order_id' => $orderId,
            'route' => $route,
        ]);
    }
}
