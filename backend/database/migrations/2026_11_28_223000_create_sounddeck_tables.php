<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        // 1. Update users table with avatar & roblox_username
        Schema::table('users', function (Blueprint $table) {
            $table->string('avatar')->nullable()->after('password');
            $table->string('roblox_username')->nullable()->after('avatar');
        });

        // 2. Categories
        Schema::create('categories', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);
            $table->text('description')->nullable();
            $table->timestamps();
        });

        // 3. Audio Files
        Schema::create('audio_files', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('original_name');
            $table->string('storage_path');
            $table->string('mime_type', 100);
            $table->unsignedBigInteger('file_size');
            $table->decimal('duration', 10, 2)->nullable();
            $table->timestamp('permission_confirmed_at')->nullable();
            $table->timestamps();
        });

        // 4. Audio Assets
        Schema::create('audio_assets', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('audio_file_id')->nullable()->constrained('audio_files')->nullOnDelete();
            $table->foreignId('category_id')->nullable()->constrained('categories')->nullOnDelete();
            $table->string('title');
            $table->text('description')->nullable();
            $table->string('roblox_asset_id', 100)->nullable();
            $table->string('permission_status', 50)->default('self_owned');
            $table->timestamps();
        });

        // 5. Conversion Jobs
        Schema::create('conversion_jobs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('audio_file_id')->constrained('audio_files')->cascadeOnDelete();
            $table->string('input_format', 20);
            $table->string('output_format', 20);
            $table->string('output_path')->nullable();
            $table->string('status', 30)->default('pending');
            $table->text('error_message')->nullable();
            $table->timestamps();
        });

        // 6. Upload Jobs
        Schema::create('upload_jobs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('audio_file_id')->constrained('audio_files')->cascadeOnDelete();
            $table->foreignId('audio_asset_id')->nullable()->constrained('audio_assets')->nullOnDelete();
            $table->string('provider_request_id')->nullable();
            $table->string('status', 30)->default('pending');
            $table->text('error_message')->nullable();
            $table->timestamps();
        });

        // 7. Favorites
        Schema::create('favorites', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('audio_asset_id')->constrained('audio_assets')->cascadeOnDelete();
            $table->timestamp('created_at')->useCurrent();

            $table->unique(['user_id', 'audio_asset_id']);
        });

        // 8. Activity Logs
        Schema::create('activity_logs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('action', 100);
            $table->text('description')->nullable();
            $table->timestamp('created_at')->useCurrent();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('activity_logs');
        Schema::dropIfExists('favorites');
        Schema::dropIfExists('upload_jobs');
        Schema::dropIfExists('conversion_jobs');
        Schema::dropIfExists('audio_assets');
        Schema::dropIfExists('audio_files');
        Schema::dropIfExists('categories');

        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['avatar', 'roblox_username']);
        });
    }
};
