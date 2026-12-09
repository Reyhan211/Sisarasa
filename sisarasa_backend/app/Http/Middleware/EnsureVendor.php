<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Hanya penjual yang pendaftarannya sudah disetujui (punya toko). */
class EnsureVendor
{
    public function handle(Request $request, Closure $next): Response
    {
        $store = $request->user()?->store;

        abort_unless($store, 403, 'Your vendor account is not approved yet.');

        $request->attributes->set('store', $store);

        return $next($request);
    }
}
