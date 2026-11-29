<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class AudioFile extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'original_name',
        'storage_path',
        'mime_type',
        'file_size',
        'duration',
        'permission_confirmed_at',
    ];

    protected $casts = [
        'duration' => 'float',
        'file_size' => 'integer',
        'permission_confirmed_at' => 'datetime',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function audioAssets(): HasMany
    {
        return $this->hasMany(AudioAsset::class);
    }

    public function conversionJobs(): HasMany
    {
        return $this->hasMany(ConversionJob::class);
    }

    public function uploadJobs(): HasMany
    {
        return $this->hasMany(UploadJob::class);
    }
}
