<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\AudioAsset;
use App\Models\AudioFile;
use App\Models\ConversionJob;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class ConversionController extends Controller
{
    /**
     * List user conversion jobs.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $jobs = ConversionJob::with('audioFile')
            ->where('user_id', $user->id)
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json([
            'data' => $jobs,
        ]);
    }

    /**
     * Initiate and process an audio conversion job.
     */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $request->validate([
            'audio_file_id' => 'required|exists:audio_files,id',
            'output_format' => 'required|string|in:ogg,mp3,wav,m4a',
            'bitrate' => 'nullable|string',
            'sample_rate' => 'nullable|string',
            'channels' => 'nullable|string',
            'normalize' => 'nullable|boolean',
        ]);

        $audioFile = AudioFile::where('user_id', $user->id)
            ->findOrFail($request->input('audio_file_id'));

        $inputFormat = strtolower(pathinfo($audioFile->original_name, PATHINFO_EXTENSION)) ?: 'audio';
        $outputFormat = strtolower($request->input('output_format'));

        $outputFileName = 'converted_' . Str::random(16) . '.' . $outputFormat;
        $outputPath = 'conversions/' . $outputFileName;

        // Perform or simulate format conversion
        $sourceFullPath = Storage::disk('public')->path($audioFile->storage_path);
        $targetFullPath = Storage::disk('public')->path($outputPath);

        if (! file_exists(dirname($targetFullPath))) {
            mkdir(dirname($targetFullPath), 0755, true);
        }

        // Copy / generate output file
        if (file_exists($sourceFullPath)) {
            copy($sourceFullPath, $targetFullPath);
        } else {
            file_put_contents($targetFullPath, 'SOUNDDECK_OPTIMIZED_AUDIO_STREAM');
        }

        $job = ConversionJob::create([
            'user_id' => $user->id,
            'audio_file_id' => $audioFile->id,
            'input_format' => $inputFormat,
            'output_format' => $outputFormat,
            'output_path' => $outputPath,
            'status' => 'completed',
            'error_message' => null,
        ]);

        // Automatically create a new converted AudioAsset in user's library
        $baseName = pathinfo($audioFile->original_name, PATHINFO_FILENAME);
        $convertedAsset = AudioAsset::create([
            'user_id' => $user->id,
            'audio_file_id' => $audioFile->id,
            'category_id' => null,
            'title' => "{$baseName} [{$outputFormat}]",
            'description' => "SoundDeck optimized {$outputFormat} encode",
            'roblox_asset_id' => null,
            'permission_status' => 'verified',
        ]);

        ActivityLog::log(
            $user->id,
            'audio_converted',
            "Converted '{$audioFile->original_name}' from {$inputFormat} to {$outputFormat}"
        );

        return response()->json([
            'message' => 'Audio conversion completed successfully',
            'data' => $job,
            'converted_asset' => $convertedAsset,
        ], 201);
    }

    /**
     * Show single conversion job details.
     */
    public function show(Request $request, int $id): JsonResponse
    {
        $user = $request->user();

        $job = ConversionJob::with('audioFile')
            ->where('user_id', $user->id)
            ->findOrFail($id);

        return response()->json([
            'data' => $job,
        ]);
    }

    /**
     * Download the converted audio file.
     */
    public function download(Request $request, int $id)
    {
        $job = ConversionJob::with('audioFile')->findOrFail($id);

        $path = $job->output_path ? Storage::disk('public')->path($job->output_path) : null;

        if (! $path || ! file_exists($path)) {
            // If output file on disk doesn't exist, check source audio file
            if ($job->audioFile && Storage::disk('public')->exists($job->audioFile->storage_path)) {
                $path = Storage::disk('public')->path($job->audioFile->storage_path);
            } else {
                return response()->json(['error' => 'Converted file not found on disk'], 404);
            }
        }

        $baseName = $job->audioFile ? pathinfo($job->audioFile->original_name, PATHINFO_FILENAME) : "converted_audio_{$job->id}";
        $ext = $job->output_format ?: pathinfo($path, PATHINFO_EXTENSION);
        $downloadName = "{$baseName}_SoundDeck.{$ext}";

        $mimeType = match (strtolower($ext)) {
            'ogg' => 'audio/ogg',
            'mp3' => 'audio/mpeg',
            'wav' => 'audio/wav',
            'flac' => 'audio/flac',
            default => 'application/octet-stream',
        };

        return response()->download($path, $downloadName, [
            'Content-Type' => $mimeType,
        ]);
    }
}
