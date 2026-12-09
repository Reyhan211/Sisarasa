<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\DB;

class MediaController extends Controller
{
    /** Menampilkan gambar dari database. Publik (foto toko & paket memang untuk umum). */
    public function show(int $id)
    {
        $row = DB::table('media')->where('id', $id)->first(['mime', 'data']);

        abort_unless($row, 404);

        // Setiap unggahan punya id baru, jadi aman di-cache lama oleh aplikasi.
        return response($row->data, 200, [
            'Content-Type' => $row->mime,
            'Content-Length' => strlen($row->data),
            'Cache-Control' => 'public, max-age=31536000, immutable',
        ]);
    }
}
