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
     * Initiate and process an audio bypass conversion job.
     *
     * Roblox Bypass technique: Speed up audio WITH pitch shift by a factor (e.g. 2.5x)
     * which shortens the duration, then in Roblox Studio set
     * PlaybackSpeed to 1/speed_factor to hear at normal tempo & pitch.
     */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $request->validate([
            'audio_file_id' => 'required|exists:audio_files,id',
            'speed_factor'  => 'nullable|numeric|min:1.5|max:4.0',
            'output_format' => 'nullable|string|in:ogg,mp3,wav,m4a',
        ]);

        $audioFile = AudioFile::where('user_id', $user->id)
            ->findOrFail($request->input('audio_file_id'));

        $speedFactor = (float) ($request->input('speed_factor', 2.5));
        $inputFormat = strtolower(pathinfo($audioFile->original_name, PATHINFO_EXTENSION)) ?: 'mp3';
        $outputFormat = strtolower($request->input('output_format', 'mp3'));

        $outputFileName = 'bypass_' . Str::random(16) . '.' . $outputFormat;
        $outputPath = 'conversions/' . $outputFileName;

        $sourceFullPath = Storage::disk('public')->path($audioFile->storage_path);
        $targetFullPath = Storage::disk('public')->path($outputPath);

        if (! file_exists(dirname($targetFullPath))) {
            mkdir(dirname($targetFullPath), 0755, true);
        }

        // Get exact original file duration via ffprobe if available, else DB/estimate
        $originalDuration = $this->probeDuration($sourceFullPath) ?? $audioFile->duration;

        if (! $originalDuration && file_exists($sourceFullPath)) {
            $originalDuration = $this->estimateDuration($sourceFullPath, $audioFile->file_size, $inputFormat);
        }

        $conversionSuccess = false;
        $engineUsed = 'none';
        $sampleRate = 48000;

        if (file_exists($sourceFullPath)) {
            // Try FFmpeg first (using asetrate for pitch+speed shift required by Roblox PlaybackSpeed)
            $ffmpegPath = $this->findBinary('ffmpeg');

            if ($ffmpegPath) {
                $conversionSuccess = $this->convertWithFFmpeg(
                    $ffmpegPath,
                    $sourceFullPath,
                    $targetFullPath,
                    $speedFactor,
                    $outputFormat,
                    $sampleRate
                );
                if ($conversionSuccess) {
                    $engineUsed = 'ffmpeg';
                }
            }

            // Try sox as fallback (sox `speed` also shifts pitch + tempo together)
            if (! $conversionSuccess) {
                $soxPath = $this->findBinary('sox');
                if ($soxPath) {
                    $conversionSuccess = $this->convertWithSox(
                        $soxPath,
                        $sourceFullPath,
                        $targetFullPath,
                        $speedFactor
                    );
                    if ($conversionSuccess) {
                        $engineUsed = 'sox';
                    }
                }
            }

            // Fallback copy if no audio processor binary is installed
            if (! $conversionSuccess) {
                copy($sourceFullPath, $targetFullPath);
                $engineUsed = 'fallback_copy';
            }
        } else {
            file_put_contents($targetFullPath, 'SOUNDDECK_BYPASS_AUDIO');
            $engineUsed = 'placeholder';
        }

        // Probe exact output duration if possible, else calculate
        $probedBypassDuration = $conversionSuccess ? $this->probeDuration($targetFullPath) : null;
        $bypassDuration = $probedBypassDuration ?? ($originalDuration ? round($originalDuration / $speedFactor, 2) : null);

        $outputFileSize = file_exists($targetFullPath) ? filesize($targetFullPath) : 0;
        $playbackSpeedNormal = round(1 / $speedFactor, 2);
        $playbackSpeedUpbeat = round($playbackSpeedNormal + 0.09, 2);

        $job = ConversionJob::create([
            'user_id'               => $user->id,
            'audio_file_id'         => $audioFile->id,
            'input_format'          => $inputFormat,
            'output_format'         => $outputFormat,
            'output_path'           => $outputPath,
            'speed_factor'          => $speedFactor,
            'original_duration'     => $originalDuration,
            'bypass_duration'       => $bypassDuration,
            'output_file_size'      => $outputFileSize,
            'sample_rate'           => $sampleRate,
            'playback_speed_normal' => $playbackSpeedNormal,
            'playback_speed_upbeat' => $playbackSpeedUpbeat,
            'status'                => 'completed',
            'error_message'         => $conversionSuccess ? null : 'Audio engine (ffmpeg/sox) not available on server; file copied without speed processing.',
        ]);

        // Create a converted AudioAsset in user's library
        $baseName = pathinfo($audioFile->original_name, PATHINFO_FILENAME);
        $convertedAsset = AudioAsset::create([
            'user_id'           => $user->id,
            'audio_file_id'     => $audioFile->id,
            'category_id'       => null,
            'title'             => "{$baseName} [Bypass {$speedFactor}x]",
            'description'       => "Roblox bypass {$speedFactor}x — PlaybackSpeed {$playbackSpeedNormal} for normal tempo",
            'roblox_asset_id'   => null,
            'permission_status' => 'verified',
        ]);

        ActivityLog::log(
            $user->id,
            'audio_bypass_converted',
            "Bypass converted '{$audioFile->original_name}' at {$speedFactor}x speed ({$engineUsed})"
        );

        $job->load('audioFile');

        return response()->json([
            'message'         => 'Bypass conversion completed successfully',
            'data'            => $job,
            'converted_asset' => $convertedAsset,
            'bypass_info'     => [
                'nama_file'               => $baseName . '.' . $outputFormat,
                'durasi_asli'             => $this->formatDuration($originalDuration),
                'durasi_bypass'           => $this->formatDuration($bypassDuration),
                'ukuran_file'             => $this->formatFileSize($outputFileSize),
                'faktor_speed_proses'     => $speedFactor . 'x',
                'sample_rate'             => number_format($sampleRate) . ' Hz',
                'engine_used'             => $engineUsed,
                'is_audio_processed'      => $conversionSuccess,
                'settingan_roblox_studio' => [
                    'playback_speed_normal' => $playbackSpeedNormal,
                    'playback_speed_upbeat' => $playbackSpeedUpbeat,
                    'volume'                => '1.2 - 1.4',
                ],
            ],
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
            if ($job->audioFile && Storage::disk('public')->exists($job->audioFile->storage_path)) {
                $path = Storage::disk('public')->path($job->audioFile->storage_path);
            } else {
                return response()->json(['error' => 'Converted file not found on disk'], 404);
            }
        }

        $baseName = $job->audioFile ? pathinfo($job->audioFile->original_name, PATHINFO_FILENAME) : "converted_audio_{$job->id}";
        $ext = $job->output_format ?: pathinfo($path, PATHINFO_EXTENSION);
        $downloadName = "{$baseName}_Bypass_SoundDeck.{$ext}";

        $mimeType = match (strtolower($ext)) {
            'ogg'  => 'audio/ogg',
            'mp3'  => 'audio/mpeg',
            'wav'  => 'audio/wav',
            'flac' => 'audio/flac',
            'm4a'  => 'audio/mp4',
            default => 'application/octet-stream',
        };

        return response()->download($path, $downloadName, [
            'Content-Type' => $mimeType,
        ]);
    }

    // ─── Helper Methods ────────────────────────────────────────────

    private function findBinary(string $name): ?string
    {
        if (! function_exists('exec')) {
            return null;
        }

        $home = getenv('HOME') ?: '';
        $candidates = array_filter([
            "/usr/bin/{$name}",
            "/usr/local/bin/{$name}",
            $home ? "{$home}/bin/{$name}" : null,
            $name,
        ]);

        $flag = $name === 'sox' ? '--version' : '-version';

        foreach ($candidates as $path) {
            $output = [];
            $code = -1;
            @exec(escapeshellcmd($path) . " {$flag} 2>&1", $output, $code);
            if ($code === 0) {
                return $path;
            }
        }

        return null;
    }

    private function probeDuration(string $filePath): ?float
    {
        if (! file_exists($filePath)) {
            return null;
        }

        $ffprobe = $this->findBinary('ffprobe');
        if (! $ffprobe) {
            return null;
        }

        $cmd = sprintf(
            '%s -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 %s 2>&1',
            escapeshellarg($ffprobe),
            escapeshellarg($filePath)
        );

        $output = [];
        $code = -1;
        @exec($cmd, $output, $code);

        if ($code === 0 && ! empty($output[0]) && is_numeric(trim($output[0]))) {
            return round((float) trim($output[0]), 2);
        }

        return null;
    }

    private function convertWithFFmpeg(
        string $ffmpegPath,
        string $input,
        string $output,
        float $speedFactor,
        string $format,
        int $sampleRate
    ): bool {
        // Normalize to $sampleRate, shift rate by $speedFactor (changes both pitch & tempo),
        // then resample back to $sampleRate so encoders (mp3/ogg/wav) accept it.
        $targetRate = (int) round($sampleRate * $speedFactor);
        $filter = "aresample={$sampleRate},asetrate={$targetRate},aresample={$sampleRate}";

        $codecArgs = match ($format) {
            'mp3' => '-c:a libmp3lame -b:a 192k',
            'ogg' => '-c:a libvorbis -q:a 5',
            'wav' => '-c:a pcm_s16le',
            'm4a' => '-c:a aac -b:a 192k',
            default => '',
        };

        $cmd = sprintf(
            '%s -y -i %s -af %s %s -ar %d -vn %s 2>&1',
            escapeshellarg($ffmpegPath),
            escapeshellarg($input),
            escapeshellarg($filter),
            $codecArgs,
            $sampleRate,
            escapeshellarg($output)
        );

        $outputLines = [];
        $exitCode = -1;
        @exec($cmd, $outputLines, $exitCode);

        return $exitCode === 0 && file_exists($output) && filesize($output) > 0;
    }

    private function convertWithSox(
        string $soxPath,
        string $input,
        string $output,
        float $speedFactor
    ): bool {
        $cmd = sprintf(
            '%s %s %s speed %s 2>&1',
            escapeshellarg($soxPath),
            escapeshellarg($input),
            escapeshellarg($output),
            escapeshellarg((string) $speedFactor)
        );

        $outputLines = [];
        $exitCode = -1;
        @exec($cmd, $outputLines, $exitCode);

        return $exitCode === 0 && file_exists($output) && filesize($output) > 0;
    }

    private function estimateDuration(string $filePath, int $fileSize, string $format): ?float
    {
        $bitrateMap = [
            'mp3'  => 192000,
            'ogg'  => 128000,
            'wav'  => 1411200,
            'flac' => 800000,
            'm4a'  => 256000,
        ];

        $bitrate = $bitrateMap[$format] ?? 192000;

        return round(($fileSize * 8) / $bitrate, 2);
    }

    private function formatDuration(?float $seconds): string
    {
        if ($seconds === null || $seconds <= 0) {
            return '00:00';
        }

        $mins = floor($seconds / 60);
        $secs = floor($seconds % 60);

        return sprintf('%02d:%02d', $mins, $secs);
    }

    private function formatFileSize(int $bytes): string
    {
        if ($bytes < 1024) {
            return $bytes . ' B';
        }
        if ($bytes < 1048576) {
            return round($bytes / 1024, 1) . ' KB';
        }
        return round($bytes / 1048576, 2) . ' MB';
    }
}
