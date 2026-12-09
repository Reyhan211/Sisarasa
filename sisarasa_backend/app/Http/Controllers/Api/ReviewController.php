<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ReviewResource;
use App\Models\Order;
use App\Models\Review;
use App\Services\NotificationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/** Ulasan pelanggan. Satu pesanan selesai = satu ulasan. */
class ReviewController extends Controller
{
    public function store(Request $request, Order $order, NotificationService $notifications): JsonResponse
    {
        abort_unless($order->user_id === $request->user()->id, 404);

        if ($order->status !== Order::COMPLETED) {
            throw ValidationException::withMessages(['order' => ['You can review an order after you collect it.']]);
        }
        if ($order->reviewed || $order->review()->exists()) {
            throw ValidationException::withMessages(['order' => ['You already reviewed this order.']]);
        }

        $data = $this->validated($request);

        $review = DB::transaction(function () use ($request, $order, $data) {
            $review = Review::create($data + [
                'store_id' => $order->store_id,
                'user_id' => $request->user()->id,
                'order_id' => $order->id,
                'name' => $request->user()->name,
            ]);
            $order->update(['reviewed' => true]);
            $order->store->recalculateRating();

            return $review;
        });

        $notifications->notify($order->store->owner, 'vendor', 'New review: '.str_repeat('★', $review->rating),
            $review->comment !== '' ? $review->comment : 'A customer rated your store.', $order->id, '/vendor');

        return response()->json(['data' => (new ReviewResource($review))->resolve($request)], 201);
    }

    public function update(Request $request, Review $review): JsonResponse
    {
        abort_unless($review->user_id === $request->user()->id, 404);

        DB::transaction(function () use ($request, $review) {
            $review->update($this->validated($request));
            $review->store->recalculateRating();
        });

        return response()->json(['data' => (new ReviewResource($review->fresh()))->resolve($request)]);
    }

    public function destroy(Request $request, Review $review): JsonResponse
    {
        abort_unless($review->user_id === $request->user()->id, 404);

        DB::transaction(function () use ($review) {
            $store = $review->store;
            if ($review->order_id) {
                Order::whereKey($review->order_id)->update(['reviewed' => false]);
            }
            $review->delete();
            $store->recalculateRating();
        });

        return response()->json(['message' => 'Review deleted.']);
    }

    private function validated(Request $request): array
    {
        $data = $request->validate([
            'rating' => ['required', 'integer', 'between:1,5'],
            'comment' => ['nullable', 'string', 'max:500'],
            'tags' => ['nullable', 'array', 'max:6'],
            'tags.*' => ['string', 'in:'.implode(',', config('sisarasa.review_tags'))],
        ]);

        return [
            'rating' => $data['rating'],
            'comment' => trim($data['comment'] ?? ''),
            'tags' => array_values(array_unique($data['tags'] ?? [])),
        ];
    }
}
