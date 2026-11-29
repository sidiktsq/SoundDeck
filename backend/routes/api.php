<?php

use App\Http\Controllers\Api\ActivityController;
use App\Http\Controllers\Api\AudioFileController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\ConversionController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\FavoriteController;
use App\Http\Controllers\Api\UploadController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
| Prefix: /api
*/

// Public Authentication Routes
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::post('/auth/google', [AuthController::class, 'googleLogin']);
Route::get('/auth/google/redirect', [AuthController::class, 'redirectToGoogle']);
Route::get('/auth/google/callback', [AuthController::class, 'handleGoogleCallback']);
Route::get('/auth/google/check', [AuthController::class, 'checkGoogleAuth']);

// Audio Streaming & Downloads (Accessible with or without bearer in header)
Route::get('/audios/{id}/stream', [AudioFileController::class, 'stream']);
Route::get('/audios/{id}/download', [AudioFileController::class, 'download']);
Route::get('/conversions/{id}/download', [ConversionController::class, 'download']);

// Protected Routes
Route::middleware('auth:sanctum')->group(function () {
    // Auth & User Profile
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [AuthController::class, 'user']);
    Route::put('/user', [AuthController::class, 'updateProfile']);

    // Dashboard Overview
    Route::get('/dashboard/stats', [DashboardController::class, 'stats']);

    // Categories
    Route::get('/categories', [CategoryController::class, 'index']);

    // Audio Files & Library
    Route::get('/audios', [AudioFileController::class, 'index']);
    Route::post('/audios', [AudioFileController::class, 'store']);
    Route::get('/audios/{id}', [AudioFileController::class, 'show']);
    Route::delete('/audios/{id}', [AudioFileController::class, 'destroy']);

    // Audio Converter
    Route::get('/conversions', [ConversionController::class, 'index']);
    Route::post('/conversions', [ConversionController::class, 'store']);
    Route::get('/conversions/{id}', [ConversionController::class, 'show']);

    // Upload Manager (Roblox Cloud Ingestion)
    Route::get('/uploads', [UploadController::class, 'index']);
    Route::post('/uploads', [UploadController::class, 'store']);
    Route::get('/uploads/{id}', [UploadController::class, 'show']);

    // Favorites
    Route::get('/favorites', [FavoriteController::class, 'index']);
    Route::post('/favorites', [FavoriteController::class, 'store']);
    Route::delete('/favorites/{id}', [FavoriteController::class, 'destroy']);

    // Activities & Audit Log
    Route::get('/activities', [ActivityController::class, 'index']);
});
