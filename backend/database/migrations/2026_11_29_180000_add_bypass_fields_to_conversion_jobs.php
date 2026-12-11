<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('conversion_jobs', function (Blueprint $table) {
            $table->decimal('speed_factor', 5, 2)->nullable()->after('output_path');
            $table->decimal('original_duration', 10, 2)->nullable()->after('speed_factor');
            $table->decimal('bypass_duration', 10, 2)->nullable()->after('original_duration');
            $table->unsignedBigInteger('output_file_size')->nullable()->after('bypass_duration');
            $table->unsignedInteger('sample_rate')->nullable()->after('output_file_size');
            $table->decimal('playback_speed_normal', 5, 2)->nullable()->after('sample_rate');
            $table->decimal('playback_speed_upbeat', 5, 2)->nullable()->after('playback_speed_normal');
        });
    }

    public function down(): void
    {
        Schema::table('conversion_jobs', function (Blueprint $table) {
            $table->dropColumn([
                'speed_factor',
                'original_duration',
                'bypass_duration',
                'output_file_size',
                'sample_rate',
                'playback_speed_normal',
                'playback_speed_upbeat',
            ]);
        });
    }
};
