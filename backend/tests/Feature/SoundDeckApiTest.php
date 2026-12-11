<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class SoundDeckApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Category::create(['name' => 'Sound FX', 'description' => 'SFX']);
        Category::create(['name' => 'Background Music (BGM)', 'description' => 'OST']);
    }

    public function test_user_can_register_and_receive_token(): void
    {
        $response = $this->postJson('/api/register', [
            'name' => 'Developer Test',
            'email' => 'dev@sounddeck.com',
            'password' => 'password123',
            'roblox_username' => 'TestRobloxDev',
        ]);

        $response->assertStatus(201)
            ->assertJsonStructure(['token', 'user' => ['id', 'name', 'email', 'roblox_username']]);

        $this->assertDatabaseHas('users', ['email' => 'dev@sounddeck.com']);
        $this->assertDatabaseHas('activity_logs', ['action' => 'auth_register']);
    }

    public function test_user_can_login(): void
    {
        $user = User::factory()->create([
            'email' => 'login@sounddeck.com',
            'password' => bcrypt('password123'),
        ]);

        $response = $this->postJson('/api/login', [
            'email' => 'login@sounddeck.com',
            'password' => 'password123',
        ]);

        $response->assertStatus(200)
            ->assertJsonStructure(['token', 'user']);
    }

    public function test_user_can_login_with_google(): void
    {
        $response = $this->postJson('/api/auth/google', [
            'name' => 'Google Creator',
            'email' => 'google.creator@gmail.com',
            'google_id' => 'google_sub_1234567890',
            'avatar' => 'https://lh3.googleusercontent.com/a/avatar.png',
        ]);

        $response->assertStatus(200)
            ->assertJsonStructure(['token', 'user' => ['id', 'name', 'email', 'avatar']]);

        $this->assertDatabaseHas('users', [
            'email' => 'google.creator@gmail.com',
            'google_id' => 'google_sub_1234567890',
        ]);
        $this->assertDatabaseHas('activity_logs', ['action' => 'auth_google_login']);
    }

    public function test_audio_upload_conversion_and_roblox_upload_flow(): void
    {
        Storage::fake('public');

        $user = User::factory()->create();
        $token = $user->createToken('test-token')->plainTextToken;
        $headers = ['Authorization' => "Bearer {$token}"];

        // 1. Upload audio
        $fakeAudio = UploadedFile::fake()->create('laser_blast.wav', 1024, 'audio/wav');
        $uploadResp = $this->withHeaders($headers)->postJson('/api/audios', [
            'audio' => $fakeAudio,
            'title' => 'Laser Blast SFX',
            'category_id' => Category::first()->id,
            'description' => 'Futuristic plasma laser sound effect',
        ]);

        $uploadResp->assertStatus(201);
        $assetData = $uploadResp->json('data');
        $audioFileId = $assetData['audio_file_id'];
        $assetId = $assetData['id'];

        $this->assertDatabaseHas('audio_files', ['id' => $audioFileId]);
        $this->assertDatabaseHas('audio_assets', ['id' => $assetId]);

        // 2. Convert audio (Bypass)
        $convertResp = $this->withHeaders($headers)->postJson('/api/conversions', [
            'audio_file_id' => $audioFileId,
            'output_format' => 'ogg',
            'speed_factor' => 2.5,
        ]);

        $convertResp->assertStatus(201)
            ->assertJson(['message' => 'Bypass conversion completed successfully'])
            ->assertJsonStructure([
                'data' => ['id', 'speed_factor', 'playback_speed_normal', 'playback_speed_upbeat'],
                'bypass_info' => [
                    'nama_file',
                    'durasi_asli',
                    'durasi_bypass',
                    'ukuran_file',
                    'faktor_speed_proses',
                    'sample_rate',
                    'settingan_roblox_studio' => [
                        'playback_speed_normal',
                        'playback_speed_upbeat',
                        'volume',
                    ],
                ],
            ]);

        $this->assertDatabaseHas('conversion_jobs', [
            'audio_file_id' => $audioFileId,
            'output_format' => 'ogg',
            'status' => 'completed',
        ]);

        // 3. Upload to Roblox Cloud
        $rblxResp = $this->withHeaders($headers)->postJson('/api/uploads', [
            'audio_file_id' => $audioFileId,
            'audio_asset_id' => $assetId,
            'spatial_3d' => true,
        ]);

        $rblxResp->assertStatus(201)
            ->assertJsonStructure(['roblox_asset_id', 'data']);

        // Check asset has Roblox ID
        $this->assertNotNull($rblxResp->json('roblox_asset_id'));

        // 4. Toggle Favorite
        $favResp = $this->withHeaders($headers)->postJson('/api/favorites', [
            'audio_asset_id' => $assetId,
        ]);
        $favResp->assertStatus(201);

        $getFavs = $this->withHeaders($headers)->getJson('/api/favorites');
        $getFavs->assertStatus(200)
            ->assertJsonCount(1, 'data');

        // 5. Dashboard Stats
        $statsResp = $this->withHeaders($headers)->getJson('/api/dashboard/stats');
        $statsResp->assertStatus(200)
            ->assertJsonPath('overview.total_audio', 2); // 1 original + 1 converted
    }
}
