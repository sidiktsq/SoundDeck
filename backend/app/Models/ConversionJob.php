<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ConversionJob extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'audio_file_id',
        'input_format',
        'output_format',
        'output_path',
        'speed_factor',
        'original_duration',
        'bypass_duration',
        'output_file_size',
        'sample_rate',
        'playback_speed_normal',
        'playback_speed_upbeat',
        'status',
        'error_message',
    ];

    protected $casts = [
        'speed_factor' => 'float',
        'original_duration' => 'float',
        'bypass_duration' => 'float',
        'output_file_size' => 'integer',
        'sample_rate' => 'integer',
        'playback_speed_normal' => 'float',
        'playback_speed_upbeat' => 'float',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function audioFile(): BelongsTo
    {
        return $this->belongsTo(AudioFile::class);
    }
}
