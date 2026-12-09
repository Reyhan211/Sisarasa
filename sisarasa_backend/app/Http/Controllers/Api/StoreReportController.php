<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Report;
use App\Models\Store;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class StoreReportController extends Controller
{
    /** Laporkan toko (setara store_report_sheet.dart). */
    public function store(Request $request, Store $store): JsonResponse
    {
        $data = $request->validate([
            'reason' => ['required', 'string', 'in:'.implode(',', config('sisarasa.store_report_reasons'))],
            'message' => ['nullable', 'string', 'max:1000'],
        ]);

        Report::create([
            'user_id' => $request->user()->id,
            'type' => 'store',
            'store_id' => $store->id,
            'reason' => $data['reason'],
            'message' => $data['message'] ?? null,
        ]);

        return response()->json(['message' => 'Store report received. Thank you for keeping SisaRasa safe.'], 201);
    }
}
