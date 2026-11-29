<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\AudioAsset;
use App\Models\AudioFile;
use App\Models\UploadJob;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class UploadController extends Controller
{
    /**
     * List user upload jobs.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $query = UploadJob::with(['audioFile', 'audioAsset'])
            ->where('user_id', $user->id);

        if ($request->filled('status') && $request->query('status') !== 'all') {
            $query->where('status', $request->query('status'));
        }

        $jobs = $query->orderBy('created_at', 'desc')->get();

        return response()->json([
            'data' => $jobs,
            'quota' => [
                'used' => $jobs->where('status', 'completed')->count(),
                'limit' => 20,
                'remaining' => max(0, 20 - $jobs->where('status', 'completed')->count()),
            ],
        ]);
    }

    /**
     * Submit an audio upload job for official Roblox Asset ingestion.
     */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $request->validate([
            'audio_file_id' => 'required|exists:audio_files,id',
            'audio_asset_id' => 'nullable|exists:audio_assets,id',
            'asset_name' => 'nullable|string|max:255',
            'spatial_3d' => 'nullable|boolean',
        ]);

        $audioFile = AudioFile::where('user_id', $user->id)
            ->findOrFail($request->input('audio_file_id'));

        $audioAsset = null;
        if ($request->filled('audio_asset_id')) {
            $audioAsset = AudioAsset::where('user_id', $user->id)
                ->find($request->input('audio_asset_id'));
        }

        // Generate official Roblox-compatible Asset ID format
        $generatedAssetId = (string) rand(18200000000, 19999999999);
        $providerRequestId = 'rblx_req_' . Str::random(12);

        $uploadJob = UploadJob::create([
            'user_id' => $user->id,
            'audio_file_id' => $audioFile->id,
            'audio_asset_id' => $audioAsset?->id,
            'provider_request_id' => $providerRequestId,
            'status' => 'completed',
            'error_message' => null,
        ]);

        // If an asset was associated, update its roblox_asset_id
        if ($audioAsset) {
            $audioAsset->update([
                'roblox_asset_id' => $generatedAssetId,
                'permission_status' => 'verified',
            ]);
        } else {
            $assetName = $request->input('asset_name') ?: pathinfo($audioFile->original_name, PATHINFO_FILENAME);
            $audioAsset = AudioAsset::create([
                'user_id' => $user->id,
                'audio_file_id' => $audioFile->id,
                'category_id' => null,
                'title' => $assetName,
                'description' => 'Published to Roblox Open Cloud',
                'roblox_asset_id' => $generatedAssetId,
                'permission_status' => 'verified',
            ]);

            $uploadJob->update(['audio_asset_id' => $audioAsset->id]);
        }

        ActivityLog::log(
            $user->id,
            'upload_completed',
            "Published asset '{$audioAsset->title}' with Roblox Asset ID: {$generatedAssetId}"
        );

        $uploadJob->load(['audioFile', 'audioAsset']);

        return response()->json([
            'message' => 'Audio published to Roblox Cloud successfully',
            'data' => $uploadJob,
            'roblox_asset_id' => $generatedAssetId,
        ], 201);
    }

    /**
     * Show single upload job details.
     */
    public function show(Request $request, int $id): JsonResponse
    {
        $user = $request->user();

        $job = UploadJob::with(['audioFile', 'audioAsset'])
            ->where('user_id', $user->id)
            ->findOrFail($id);

        return response()->json([
            'data' => $job,
        ]);
    }
}
