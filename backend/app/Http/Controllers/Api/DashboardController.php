<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\AudioAsset;
use App\Models\ConversionJob;
use App\Models\UploadJob;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    /**
     * Get home dashboard summary statistics and recent items.
     */
    public function stats(Request $request): JsonResponse
    {
        $user = $request->user();

        $totalAudio = AudioAsset::where('user_id', $user->id)->count();
        $convertedCount = ConversionJob::where('user_id', $user->id)
            ->where('status', 'completed')
            ->count();
        $uploadedCount = UploadJob::where('user_id', $user->id)
            ->where('status', 'completed')
            ->count();

        $recentTracks = AudioAsset::with(['audioFile', 'category'])
            ->where('user_id', $user->id)
            ->orderBy('created_at', 'desc')
            ->limit(5)
            ->get()
            ->map(function ($asset) use ($user) {
                $data = $asset->toArray();
                $data['is_favorite'] = $asset->favorites()->where('user_id', $user->id)->exists();
                $data['audio_url'] = url("/api/audios/{$asset->id}/stream");
                return $data;
            });

        $recentActivities = ActivityLog::where('user_id', $user->id)
            ->orderBy('created_at', 'desc')
            ->limit(6)
            ->get();

        return response()->json([
            'overview' => [
                'total_audio' => $totalAudio,
                'converted_count' => $convertedCount,
                'uploaded_count' => $uploadedCount,
                'upload_quota_used' => $uploadedCount,
                'upload_quota_limit' => 20,
                'upload_quota_remaining' => max(0, 20 - $uploadedCount),
            ],
            'recent_tracks' => $recentTracks,
            'recent_activities' => $recentActivities,
        ]);
    }
}
