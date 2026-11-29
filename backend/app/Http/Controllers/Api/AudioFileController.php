<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\AudioAsset;
use App\Models\AudioFile;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\BinaryFileResponse;

class AudioFileController extends Controller
{
    /**
     * List user audio assets.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $query = AudioAsset::with(['audioFile', 'category'])
            ->where('user_id', $user->id);

        if ($request->filled('search')) {
            $search = $request->query('search');
            $query->where(function ($q) use ($search) {
                $q->where('title', 'like', "%{$search}%")
                  ->orWhere('description', 'like', "%{$search}%")
                  ->orWhere('roblox_asset_id', 'like', "%{$search}%");
            });
        }

        if ($request->filled('category_id') && $request->query('category_id') !== 'all') {
            $query->where('category_id', $request->query('category_id'));
        }

        if ($request->boolean('favorites_only')) {
            $query->whereHas('favorites', function ($q) use ($user) {
                $q->where('user_id', $user->id);
            });
        }

        $sort = $request->query('sort', 'latest');
        if ($sort === 'title') {
            $query->orderBy('title', 'asc');
        } elseif ($sort === 'oldest') {
            $query->orderBy('created_at', 'asc');
        } else {
            $query->orderBy('created_at', 'desc');
        }

        $assets = $query->get()->map(function ($asset) use ($user) {
            $isFav = $asset->favorites()->where('user_id', $user->id)->exists();
            $data = $asset->toArray();
            $data['is_favorite'] = $isFav;
            if ($asset->audioFile) {
                $data['audio_url'] = url("/api/audios/{$asset->id}/stream");
            }
            return $data;
        });

        return response()->json([
            'data' => $assets,
            'total' => $assets->count(),
        ]);
    }

    /**
     * Upload and store audio file.
     */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $request->validate([
            'audio' => 'required|file|max:51200', // max 50MB
            'title' => 'nullable|string|max:255',
            'category_id' => 'nullable|exists:categories,id',
            'description' => 'nullable|string',
            'roblox_asset_id' => 'nullable|string|max:100',
        ]);

        $file = $request->file('audio');
        $originalName = $file->getClientOriginalName();
        $mimeType = $file->getClientMimeType() ?: 'audio/mpeg';
        $fileSize = $file->getSize();

        // Store file in local storage under private/audios
        $storedPath = $file->store('audios', 'public');

        // Estimate duration based on size or fallback
        $durationSeconds = round(max(3.0, min(360.0, $fileSize / (192 * 1024 / 8))), 2);

        $audioFile = AudioFile::create([
            'user_id' => $user->id,
            'original_name' => $originalName,
            'storage_path' => $storedPath,
            'mime_type' => $mimeType,
            'file_size' => $fileSize,
            'duration' => $durationSeconds,
            'permission_confirmed_at' => now(),
        ]);

        $title = $request->input('title') ?: pathinfo($originalName, PATHINFO_FILENAME);

        $audioAsset = AudioAsset::create([
            'user_id' => $user->id,
            'audio_file_id' => $audioFile->id,
            'category_id' => $request->input('category_id'),
            'title' => $title,
            'description' => $request->input('description'),
            'roblox_asset_id' => $request->input('roblox_asset_id'),
            'permission_status' => 'verified',
        ]);

        ActivityLog::log($user->id, 'audio_uploaded', "Uploaded audio file '{$title}' ({$originalName})");

        $audioAsset->load(['audioFile', 'category']);
        $assetData = $audioAsset->toArray();
        $assetData['is_favorite'] = false;
        $assetData['audio_url'] = url("/api/audios/{$audioAsset->id}/stream");

        return response()->json([
            'message' => 'Audio file uploaded and asset created successfully',
            'data' => $assetData,
        ], 201);
    }

    /**
     * Show single audio asset detail.
     */
    public function show(Request $request, int $id): JsonResponse
    {
        $user = $request->user();

        $asset = AudioAsset::with(['audioFile', 'category'])
            ->where('user_id', $user->id)
            ->findOrFail($id);

        $data = $asset->toArray();
        $data['is_favorite'] = $asset->favorites()->where('user_id', $user->id)->exists();
        if ($asset->audioFile) {
            $data['audio_url'] = url("/api/audios/{$asset->id}/stream");
        }

        return response()->json([
            'data' => $data,
        ]);
    }

    /**
     * Delete an audio asset.
     */
    public function destroy(Request $request, int $id): JsonResponse
    {
        $user = $request->user();

        $asset = AudioAsset::with('audioFile')
            ->where('user_id', $user->id)
            ->findOrFail($id);

        $title = $asset->title;

        if ($asset->audioFile) {
            Storage::disk('public')->delete($asset->audioFile->storage_path);
            $asset->audioFile->delete();
        }

        $asset->delete();

        ActivityLog::log($user->id, 'audio_deleted', "Deleted audio asset '{$title}'");

        return response()->json([
            'message' => 'Audio asset and file deleted successfully',
        ]);
    }

    /**
     * Stream or download audio.
     */
    public function stream(Request $request, int $id): BinaryFileResponse|JsonResponse
    {
        $asset = AudioAsset::with('audioFile')->findOrFail($id);

        if (! $asset->audioFile) {
            return response()->json(['error' => 'Audio file not found'], 404);
        }

        $path = Storage::disk('public')->path($asset->audioFile->storage_path);

        if (! file_exists($path)) {
            return response()->json(['error' => 'Audio file does not exist on disk'], 404);
        }

        return response()->file($path, [
            'Content-Type' => $asset->audioFile->mime_type,
            'Accept-Ranges' => 'bytes',
        ]);
    }

    /**
     * Download audio file as attachment.
     */
    public function download(Request $request, int $id): BinaryFileResponse|JsonResponse
    {
        $asset = AudioAsset::with('audioFile')->findOrFail($id);

        if (! $asset->audioFile) {
            return response()->json(['error' => 'Audio file not found'], 404);
        }

        $path = Storage::disk('public')->path($asset->audioFile->storage_path);

        if (! file_exists($path)) {
            return response()->json(['error' => 'Audio file does not exist on disk'], 404);
        }

        $downloadName = $asset->audioFile->original_name ?: "audio_{$asset->id}." . pathinfo($path, PATHINFO_EXTENSION);

        return response()->download($path, $downloadName, [
            'Content-Type' => $asset->audioFile->mime_type,
        ]);
    }
}
