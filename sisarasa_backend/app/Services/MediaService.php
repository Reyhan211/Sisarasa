<?php

namespace App\Services;

use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

/** Menyimpan gambar di database (tabel media). Referensinya berbentuk "db:{id}". */
class MediaService
{
    public function store(UploadedFile $file): string
    {
        $id = DB::table('media')->insertGetId([
            'mime' => $file->getMimeType() ?: 'application/octet-stream',
            'size' => (int) $file->getSize(),
            'data' => file_get_contents($file->getRealPath()),
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        return 'db:'.$id;
    }

    /** Hapus gambar lama (baik yang di database maupun file lama di disk). */
    public function delete(?string $ref): void
    {
        if (blank($ref) || str_starts_with($ref, 'http')) {
            return;
        }

        if (str_starts_with($ref, 'db:')) {
            DB::table('media')->where('id', (int) substr($ref, 3))->delete();

            return;
        }

        Storage::disk('public')->delete($ref);
    }
}
