# 🎵 SoundDeck v1.0.0 — Initial Release

> **SoundDeck: Crystal Audio Workspace** is a dedicated audio management studio tailored for Roblox game creators and sound designers. Convert audio, track asset IDs, categorize sound effects, and manage upload jobs effortlessly.

---

### ✨ Highlights & Features

- 🎧 **Audio Converter Studio**: Convert `.mp3`, `.wav`, and `.flac` into Roblox-optimized `.ogg` files with sample rate normalization (44.1 kHz).
- 🚀 **Roblox Asset ID Tracker**: Keep track of your audio files, ingestion status, and generated Roblox Asset IDs in one organized place.
- 📂 **Smart Categories & Library**: Filter tracks by SFX, BGM, Ambient, Voice, or custom tags with waveform & audio preview.
- 📊 **Activity & Upload History**: Monitor conversion logs, queue statuses, and favorite tracks.
- 🔐 **Dual Authentication**: Secure sign-in using Email/Password or 1-tap **Google Sign-In (OAuth 2.0)**.
- 💎 **Crystal Glassmorphism UI**: Premium visual experience with translucent cards, smooth animations, and lavender theme accents (`#594ABB`).
- 🌐 **Cloud Backend**: Connected 24/7 to the live SoundDeck Cloud API service (`https://sounddeck.alwaysdata.net`).

---

### 📦 Which APK Should I Download?

| File | Size | Architecture | Device Compatibility |
| :--- | :--- | :--- | :--- |
| **`app-arm64-v8a-release.apk`** | **19.4 MB** | `arm64-v8a` | **Recommended** for almost all modern Android phones (Android 8.0+) |
| **`app-armeabi-v7a-release.apk`** | **17.1 MB** | `armeabi-v7a` | For older 32-bit Android phones |
| **`app-x86_64-release.apk`** | **20.9 MB** | `x86_64` | For Android Emulators / ChromeOS |

---

### ⚙️ System Requirements
- **OS**: Android 8.0 (Oreo) or higher
- **Internet**: Required for cloud sync and conversion services
- **Storage**: ~30 MB free space

---

### 🛠️ Built With
- **Frontend**: Flutter 3.x (Dart), Riverpod, Just Audio, GoRouter, Glassmorphism
- **Backend**: Laravel 12.x / PHP 8.4 RESTful API, SQLite/MySQL, Laravel Sanctum
