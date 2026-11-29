<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        $categories = [
            ['name' => 'Sound FX', 'description' => 'Impacts, foley, explosions, and gameplay SFX'],
            ['name' => 'Background Music (BGM)', 'description' => 'Loopable soundtracks, OSTs, and atmospheric scores'],
            ['name' => 'Voice Lines', 'description' => 'Character vocals, shouts, and narrator dialogs'],
            ['name' => 'Ambience', 'description' => 'Room tones, nature, weather, and sci-fi drone fields'],
            ['name' => 'UI Sounds', 'description' => 'Menu clicks, notifications, and button audio feedback'],
        ];

        foreach ($categories as $cat) {
            Category::firstOrCreate(['name' => $cat['name']], $cat);
        }

        User::firstOrCreate(
            ['email' => 'creator@sounddeck.com'],
            [
                'name' => 'SoundDeck Pro Creator',
                'password' => Hash::make('password123'),
                'roblox_username' => 'SoundDeckStudio',
                'avatar' => null,
            ]
        );
    }
}
