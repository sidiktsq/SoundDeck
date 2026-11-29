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

        // Seamless redirect to Flutter Web app
        return redirect("{$returnTo}/#/login?google_token={$token}");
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
