<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    /**
     * Register a new user.
     */
    public function register(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:8',
            'roblox_username' => 'nullable|string|max:100',
        ]);

        $user = User::create([
            'name' => $validated['name'],
            'email' => $validated['email'],
            'password' => Hash::make($validated['password']),
            'roblox_username' => $validated['roblox_username'] ?? null,
            'avatar' => null,
        ]);

        $token = $user->createToken('sounddeck-mobile')->plainTextToken;

        ActivityLog::log($user->id, 'auth_register', 'User registered new account');

        return response()->json([
            'message' => 'Registration successful',
            'token' => $token,
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'roblox_username' => $user->roblox_username,
                'avatar' => $user->avatar,
            ],
        ], 201);
    }

    /**
     * User login.
     */
    public function login(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => 'required|string|email',
            'password' => 'required|string',
        ]);

        $user = User::where('email', $validated['email'])->first();

        if (! $user || ! Hash::check($validated['password'], $user->password)) {
            throw ValidationException::withMessages([
                'email' => ['Invalid email or password credentials provided.'],
            ]);
        }

        $token = $user->createToken('sounddeck-mobile')->plainTextToken;

        ActivityLog::log($user->id, 'auth_login', 'User logged into SoundDeck');

        return response()->json([
            'message' => 'Login successful',
            'token' => $token,
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'roblox_username' => $user->roblox_username,
                'avatar' => $user->avatar,
            ],
        ]);
    }

    /**
     * Google OAuth / SSO Login.
     */
    public function googleLogin(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => 'required|string|email',
            'name' => 'required|string|max:255',
            'google_id' => 'nullable|string|max:255',
            'avatar' => 'nullable|string',
            'id_token' => 'nullable|string',
        ]);

        $user = null;
        if (!empty($validated['google_id'])) {
            $user = User::where('google_id', $validated['google_id'])->first();
        }
        if (!$user) {
            $user = User::where('email', $validated['email'])->first();
        }

        if ($user) {
            $user->update([
                'google_id' => $validated['google_id'] ?? $user->google_id,
                'avatar' => $validated['avatar'] ?? $user->avatar,
            ]);
        } else {
            $user = User::create([
                'name' => $validated['name'],
                'email' => $validated['email'],
                'google_id' => $validated['google_id'] ?? null,
                'avatar' => $validated['avatar'] ?? null,
                'password' => null,
            ]);
        }

        $token = $user->createToken('sounddeck-mobile')->plainTextToken;
        ActivityLog::log($user->id, 'auth_google_login', 'User logged in via Google SSO');

        return response()->json([
            'message' => 'Google login successful',
            'token' => $token,
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'roblox_username' => $user->roblox_username,
                'avatar' => $user->avatar,
            ],
        ]);
    }

    /**
     * Redirect to Google OAuth page.
     */
    public function redirectToGoogle(Request $request)
    {
        $clientId = config('services.google.client_id');
        $redirectUri = config('services.google.redirect');
        
        $returnTo = $request->query('return_to', 'http://localhost:50380');
        $state = base64_encode(json_encode(['return_to' => $returnTo, 'rand' => Str::random(16)]));

        $query = http_build_query([
            'client_id' => $clientId,
            'redirect_uri' => $redirectUri,
            'response_type' => 'code',
            'scope' => 'openid email profile',
            'state' => $state,
            'prompt' => 'select_account',
        ]);

        return redirect("https://accounts.google.com/o/oauth2/v2/auth?{$query}");
    }

    /**
     * Google OAuth Callback from Google Servers.
     */
    public function handleGoogleCallback(Request $request)
    {
        $code = $request->query('code');
        if (!$code) {
            return response('<h3>Error: Google authorization code missing.</h3>', 400);
        }

        $clientId = config('services.google.client_id');
        $clientSecret = config('services.google.client_secret');
        $redirectUri = config('services.google.redirect');

        // Extract return_to from state
        $stateRaw = $request->query('state');
        $returnTo = 'http://localhost:50380';
        if ($stateRaw) {
            $decoded = json_decode(base64_decode($stateRaw), true);
            if (!empty($decoded['return_to'])) {
                $returnTo = rtrim($decoded['return_to'], '/');
            }
        }

        // Exchange code for token
        $response = Http::asForm()->post('https://oauth2.googleapis.com/token', [
            'code' => $code,
            'client_id' => $clientId,
            'client_secret' => $clientSecret,
            'redirect_uri' => $redirectUri,
            'grant_type' => 'authorization_code',
        ]);

        if (!$response->successful()) {
            return response('<h3>Google Authentication Failed: ' . htmlspecialchars($response->body()) . '</h3>', 400);
        }

        $tokenData = $response->json();
        $accessToken = $tokenData['access_token'] ?? null;

        $userResponse = Http::withToken($accessToken)->get('https://www.googleapis.com/oauth2/v3/userinfo');
        if (!$userResponse->successful()) {
            return response('<h3>Failed to retrieve Google profile.</h3>', 400);
        }

        $googleUser = $userResponse->json();
        $email = $googleUser['email'];
        $name = $googleUser['name'] ?? explode('@', $email)[0];
        $googleId = $googleUser['sub'] ?? null;
        $avatar = $googleUser['picture'] ?? null;

        $user = User::where('google_id', $googleId)->orWhere('email', $email)->first();
        if ($user) {
            $user->update([
                'google_id' => $googleId ?? $user->google_id,
                'avatar' => $avatar ?? $user->avatar,
            ]);
        } else {
            $user = User::create([
                'name' => $name,
                'email' => $email,
                'google_id' => $googleId,
                'avatar' => $avatar,
                'password' => null,
            ]);
        }

        $token = $user->createToken('sounddeck-mobile')->plainTextToken;
        ActivityLog::log($user->id, 'auth_google_login', 'User logged in via Google OAuth web');

        // Store latest session token in cache for quick handoff to polling clients
        Cache::put('google_oauth_latest', [
            'token' => $token,
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'roblox_username' => $user->roblox_username,
                'avatar' => $user->avatar,
            ],
        ], 300);

        // If return_to is a web app origin, redirect back with token
        if (!empty($returnTo) && !str_contains($returnTo, 'localhost:50380') && (str_starts_with($returnTo, 'http://') || str_starts_with($returnTo, 'https://'))) {
            return redirect("{$returnTo}/#/login?google_token={$token}");
        }

        // Beautiful mobile success landing page
        return response(<<<HTML
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SoundDeck - Login Berhasil</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@600;700;800&family=Inter:wght@400;500&display=swap" rel="stylesheet">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(135deg, #F5F3FF 0%, #EDE9FE 50%, #DDD6FE 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }
        .card {
            background: rgba(255, 255, 255, 0.9);
            backdrop-filter: blur(20px);
            border: 1px solid rgba(255, 255, 255, 0.8);
            border-radius: 28px;
            padding: 36px 28px;
            text-align: center;
            max-width: 380px;
            width: 100%;
            box-shadow: 0 20px 40px rgba(89, 74, 187, 0.12);
        }
        .icon {
            width: 72px;
            height: 72px;
            background: #ECFDF5;
            color: #10B981;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 36px;
            margin: 0 auto 20px;
        }
        h2 {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 22px;
            font-weight: 700;
            color: #1E1B4B;
            margin-bottom: 8px;
        }
        p {
            font-size: 14px;
            color: #6B7280;
            line-height: 1.5;
            margin-bottom: 24px;
        }
        .btn {
            display: inline-block;
            background: #594ABB;
            color: #ffffff;
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-weight: 700;
            font-size: 15px;
            padding: 14px 28px;
            border-radius: 20px;
            text-decoration: none;
            box-shadow: 0 8px 16px rgba(89, 74, 187, 0.3);
            cursor: pointer;
        }
    </style>
</head>
<body>
    <div class="card">
        <div class="icon">✓</div>
        <h2>Login Berhasil!</h2>
        <p>Akun Google Anda (<strong>{$email}</strong>) telah terhubung. Silakan kembali ke aplikasi <strong>SoundDeck</strong> di HP Anda.</p>
        <a class="btn" href="javascript:window.close()">Tutup & Kembali</a>
    </div>
</body>
</html>
HTML
        , 200)->header('Content-Type', 'text/html');
    }

    /**
     * Poll / Check latest Google OAuth token.
     */
    public function checkGoogleAuth(): JsonResponse
    {
        $data = Cache::pull('google_oauth_latest');
        if ($data) {
            return response()->json([
                'success' => true,
                'token' => $data['token'],
                'user' => $data['user'],
            ]);
        }
        return response()->json(['success' => false, 'message' => 'No active OAuth session'], 404);
    }

    /**
     * User logout.
     */
    public function logout(Request $request): JsonResponse
    {
        $user = $request->user();
        if ($user) {
            $user->currentAccessToken()->delete();
            ActivityLog::log($user->id, 'auth_logout', 'User logged out');
        }

        return response()->json([
            'message' => 'Successfully logged out',
        ]);
    }

    /**
     * Get authenticated user profile.
     */
    public function user(Request $request): JsonResponse
    {
        $user = $request->user();

        $totalAudio = $user->audioAssets()->count();
        $convertedCount = $user->conversionJobs()->where('status', 'completed')->count();
        $uploadedCount = $user->uploadJobs()->where('status', 'completed')->count();
        $favoritesCount = $user->favorites()->count();

        return response()->json([
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'roblox_username' => $user->roblox_username,
                'avatar' => $user->avatar,
                'stats' => [
                    'total_audio' => $totalAudio,
                    'converted_count' => $convertedCount,
                    'uploaded_count' => $uploadedCount,
                    'favorites_count' => $favoritesCount,
                ],
            ],
        ]);
    }

    /**
     * Update user profile.
     */
    public function updateProfile(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'name' => 'sometimes|string|max:255',
            'roblox_username' => 'nullable|string|max:100',
            'avatar' => 'nullable|string|max:255',
        ]);

        $user->update($validated);

        ActivityLog::log($user->id, 'profile_updated', 'Profile details updated');

        return response()->json([
            'message' => 'Profile updated successfully',
            'user' => $user,
        ]);
    }
}
