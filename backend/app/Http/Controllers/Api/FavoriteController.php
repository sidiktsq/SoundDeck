<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\AudioAsset;
use App\Models\Favorite;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class FavoriteController extends Controller
{
    /**
     * List user's favorite audio assets.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $favorites = Favorite::with(['audioAsset.audioFile', 'audioAsset.category'])
            ->where('user_id', $user->id)
            ->orderBy('created_at', 'desc')
            ->get()
            ->map(function ($fav) {
                $asset = $fav->audioAsset;
                if (! $asset) {
                    return null;
                }
                $data = $asset->toArray();
                $data['is_favorite'] = true;
                $data['favorite_id'] = $fav->id;
                $data['audio_url'] = url("/api/audios/{$asset->id}/stream");
                return $data;
            })
            ->filter()
            ->values();

        return response()->json([
            'data' => $favorites,
        ]);
    }

    /**
     * Add an audio asset to favorites.
     */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $request->validate([
            'audio_asset_id' => 'required|exists:audio_assets,id',
        ]);

        $assetId = $request->input('audio_asset_id');

        $favorite = Favorite::firstOrCreate([
            'user_id' => $user->id,
            'audio_asset_id' => $assetId,
        ]);

        $asset = AudioAsset::find($assetId);
        ActivityLog::log($user->id, 'favorite_added', "Favorited '{$asset?->title}'");

        return response()->json([
            'message' => 'Audio added to favorites',
            'data' => $favorite,
        ], 201);
    }

    /**
     * Remove an audio asset from favorites.
     */
    public function destroy(Request $request, int $id): JsonResponse
    {
        $user = $request->user();

        // Support either favorite ID or audio_asset_id
        $favorite = Favorite::where('user_id', $user->id)
            ->where(function ($q) use ($id) {
                $q->where('id', $id)
                  ->orWhere('audio_asset_id', $id);
            })
            ->firstOrFail();

        $assetTitle = $favorite->audioAsset?->title;
        $favorite->delete();

        ActivityLog::log($user->id, 'favorite_removed', "Removed '{$assetTitle}' from favorites");

        return response()->json([
            'message' => 'Removed from favorites',
        ]);
    }
}
