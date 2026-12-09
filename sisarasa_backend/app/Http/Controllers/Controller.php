<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;

abstract class Controller
{
    /**
     * Endpoint publik yang tetap mengenali pengguna kalau token dikirim
     * (untuk menandai favorit / ulasan milik sendiri).
     */
    protected function optionalUser(Request $request): ?User
    {
        $user = $request->user('sanctum');
        $request->setUserResolver(fn () => $user);

        return $user;
    }

    protected function shareFavorites(Request $request, ?User $user): void
    {
        if ($user) {
            $request->attributes->set(
                'favorite_ids',
                $user->favoriteStores()->pluck('stores.id')->map(fn ($i) => (int) $i)->all()
            );
        }
    }
}
