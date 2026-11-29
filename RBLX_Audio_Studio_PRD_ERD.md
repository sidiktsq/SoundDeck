# SoundDeck

## Product Requirements Document (PRD) & Entity Relationship Diagram (ERD)

**Versi:** 1.0 (Draft)\
**Tanggal:** 28 November 2026\
**Platform:** Android\
**Frontend:** Flutter\
**Backend:** Laravel\
**Database:** MySQL\
**Desain UI:** Glassmorphism\
**Model aplikasi:** Gratis

------------------------------------------------------------------------

# 1. Ringkasan Produk

SoundDeck adalah aplikasi Android untuk membantu kreator Roblox
mengelola aset audio dalam satu tempat. Aplikasi berfokus pada
pengelolaan file audio, konversi format, koleksi audio, pencatatan
Roblox Asset ID, serta pemantauan proses upload aset yang memang
diizinkan untuk digunakan.

Aplikasi ini bukan alat untuk menghindari deteksi hak cipta, menyamarkan
audio berhak cipta, atau melewati moderasi Roblox. Pengguna bertanggung
jawab memastikan bahwa mereka memiliki hak atau izin yang diperlukan
atas audio yang diproses dan diunggah.

## 1.1 Tujuan

1.  Mempermudah pengelolaan file audio.
2.  Menyediakan konversi format audio untuk kebutuhan yang sah.
3.  Menyimpan dan mengorganisasi koleksi audio.
4.  Membantu pengguna mencatat dan mengelola Roblox Asset ID.
5.  Menyediakan integrasi upload melalui jalur resmi yang didukung
    Roblox.
6.  Menampilkan status dan riwayat konversi maupun upload.

## 1.2 Target Pengguna

-   Roblox experience/map creator.
-   Roblox game developer.
-   Kreator map musik.
-   Pengguna yang mengelola aset audio milik sendiri atau yang memiliki
    izin penggunaan.

## 1.3 Platform dan Teknologi

  -----------------------------------------------------------------------
  Bagian                  Teknologi               Tanggung jawab
  ----------------------- ----------------------- -----------------------
  Mobile app              Flutter                 UI dan interaksi
                                                  pengguna

  Backend                 Laravel                 REST API, autentikasi,
                                                  validasi, proses bisnis

  Database                MySQL                   Penyimpanan data
                                                  aplikasi

  HTTP client             Dio                     Komunikasi Flutter
                                                  dengan API

  Authentication          Laravel Sanctum         Autentikasi API

  Audio processing        FFmpeg                  Konversi format audio

  Roblox integration      Roblox Open Cloud       Integrasi aset sesuai
                                                  dokumentasi dan izin
                                                  resmi
  -----------------------------------------------------------------------

------------------------------------------------------------------------

# 2. Ruang Lingkup Fitur

## 2.1 Dashboard

-   Menampilkan ringkasan jumlah audio.
-   Menampilkan aktivitas terbaru.
-   Menampilkan audio yang baru ditambahkan.
-   Menyediakan akses cepat ke Converter, Library, dan Upload Manager.

## 2.2 Audio Converter

-   Memilih file audio dari perangkat.
-   Mendukung format input yang ditetapkan aplikasi, misalnya MP3, WAV,
    M4A, dan OGG, bergantung pada dukungan codec server.
-   Memilih format output yang tersedia.
-   Menampilkan progress konversi.
-   Menampilkan hasil dan opsi menyimpan atau mengunduh hasil.
-   Menampilkan pesan kesalahan jika file tidak valid atau konversi
    gagal.

Konversi hanya untuk kompatibilitas format dan kebutuhan penggunaan yang
sah. Fitur ini tidak boleh mengubah audio dengan tujuan menghindari
sistem deteksi hak cipta atau moderasi.

## 2.3 Audio Library

-   Menampilkan daftar audio milik pengguna.
-   Mencari audio berdasarkan judul.
-   Memfilter berdasarkan kategori atau format.
-   Melihat detail audio.
-   Menandai audio sebagai favorit.
-   Menghapus audio dari library.

## 2.4 Audio Asset Manager

-   Menyimpan Roblox Asset ID.
-   Menghubungkan catatan aset dengan file audio lokal.
-   Menyimpan judul, deskripsi, kategori, dan status izin.
-   Menampilkan informasi status aset berdasarkan data yang tersedia.
-   Tidak menganggap sebuah ID sebagai bukti bahwa audio bebas
    digunakan.

## 2.5 Upload Manager

-   Mengajukan upload audio yang hak penggunaannya telah dipastikan.
-   Memvalidasi file dan metadata sebelum upload.
-   Mengirim permintaan melalui integrasi resmi yang didukung.
-   Menampilkan status: `pending`, `processing`, `completed`, atau
    `failed`.
-   Menampilkan Roblox Asset ID atau referensi permintaan jika tersedia.
-   Menyimpan pesan kesalahan yang aman untuk ditampilkan kepada
    pengguna.

Ketersediaan endpoint, persyaratan akun, batas ukuran, dan izin upload
harus mengikuti dokumentasi Roblox terbaru. Jangan menyimpan API key
Roblox di aplikasi Flutter.

## 2.6 History

-   Riwayat konversi.
-   Riwayat upload.
-   Status setiap pekerjaan.
-   Waktu aktivitas.
-   Detail kegagalan jika ada.

## 2.7 Profile dan Settings

-   Melihat informasi akun.
-   Mengubah nama atau avatar jika fitur disediakan.
-   Logout.
-   Pengaturan tema.
-   Informasi aplikasi dan kebijakan penggunaan.

------------------------------------------------------------------------

# 3. Navigasi Aplikasi

Bottom navigation utama:

  Menu        Fungsi
  ----------- -------------------------
  Home        Dashboard dan ringkasan
  Converter   Konversi format audio
  Library     Koleksi audio pengguna
  Uploads     Pemantauan upload
  Profile     Akun dan pengaturan

------------------------------------------------------------------------

# 4. Kebutuhan Fungsional

  -----------------------------------------------------------------------
  ID                      Kebutuhan               Prioritas
  ----------------------- ----------------------- -----------------------
  FR-01                   Pengguna dapat membuat  Must
                          akun                    

  FR-02                   Pengguna dapat login    Must
                          dan logout              

  FR-03                   Pengguna dapat          Must
                          mengunggah file audio   
                          ke penyimpanan aplikasi 

  FR-04                   Sistem memvalidasi      Must
                          format dan ukuran file  

  FR-05                   Pengguna dapat          Must
                          mengonversi audio ke    
                          format output yang      
                          didukung                

  FR-06                   Pengguna dapat melihat  Must
                          hasil konversi          

  FR-07                   Pengguna dapat          Must
                          mengelola koleksi audio 

  FR-08                   Pengguna dapat          Must
                          menyimpan Roblox Asset  
                          ID                      

  FR-09                   Pengguna dapat          Should
                          mengelola audio favorit 

  FR-10                   Pengguna dapat          Should
                          mengajukan upload aset  
                          yang diizinkan melalui  
                          integrasi resmi         

  FR-11                   Pengguna dapat melihat  Must
                          status dan riwayat      
                          pekerjaan               

  FR-12                   Pengguna dapat melihat  Should
                          profil dan mengubah     
                          pengaturan              
  -----------------------------------------------------------------------

# 5. Kebutuhan Non-Fungsional

-   API menggunakan HTTPS pada lingkungan produksi.
-   Endpoint privat memerlukan autentikasi.
-   Validasi file dilakukan di backend.
-   Batasi ukuran file, durasi, dan format berdasarkan konfigurasi
    server.
-   API key dan token pihak ketiga hanya disimpan di backend.
-   Gunakan rate limiting pada endpoint sensitif.
-   Gunakan queue untuk pekerjaan konversi atau upload yang memerlukan
    waktu.
-   File sementara dibersihkan sesuai kebijakan retensi.
-   Pesan error tidak boleh membocorkan secret atau detail internal
    server.
-   UI menyediakan loading, empty state, success state, dan error state.
-   Data pengguna harus dipisahkan berdasarkan kepemilikan akun.

------------------------------------------------------------------------

# 6. Entity Relationship Diagram (ERD)

## 6.1 Daftar Tabel

    No. Tabel             Fungsi
  ----- ----------------- -----------------------------------------
      1 users             Akun pengguna
      2 audio_files       File audio yang dikelola pengguna
      3 categories        Kategori audio
      4 audio_assets      Metadata aset audio dan Roblox Asset ID
      5 conversion_jobs   Riwayat pekerjaan konversi
      6 upload_jobs       Riwayat pekerjaan upload
      7 favorites         Audio favorit pengguna
      8 activity_logs     Catatan aktivitas pengguna

## 6.2 Diagram ERD

``` mermaid
erDiagram
    USERS ||--o{ AUDIO_FILES : owns
    USERS ||--o{ AUDIO_ASSETS : manages
    USERS ||--o{ CONVERSION_JOBS : creates
    USERS ||--o{ UPLOAD_JOBS : creates
    USERS ||--o{ FAVORITES : saves
    USERS ||--o{ ACTIVITY_LOGS : generates

    CATEGORIES ||--o{ AUDIO_ASSETS : categorizes

    AUDIO_FILES ||--o{ CONVERSION_JOBS : converts
    AUDIO_FILES ||--o{ UPLOAD_JOBS : uploads
    AUDIO_FILES o|--o{ AUDIO_ASSETS : represents

    AUDIO_ASSETS ||--o{ FAVORITES : favorited
    AUDIO_ASSETS o|--o{ UPLOAD_JOBS : tracks
```

## 6.3 Struktur Tabel

### 1. `users`

  Kolom        Tipe                     Keterangan
  ------------ ------------------------ ------------------
  id           BIGINT UNSIGNED          Primary key
  name         VARCHAR(255)             Nama pengguna
  email        VARCHAR(255)             Email, unique
  password     VARCHAR(255)             Password hash
  avatar       VARCHAR(255), nullable   Path avatar
  created_at   TIMESTAMP                Waktu dibuat
  updated_at   TIMESTAMP                Waktu diperbarui

### 2. `audio_files`

  -------------------------------------------------------------------------
  Kolom                     Tipe                    Keterangan
  ------------------------- ----------------------- -----------------------
  id                        BIGINT UNSIGNED         Primary key

  user_id                   BIGINT UNSIGNED         FK ke users.id

  original_name             VARCHAR(255)            Nama file asli

  storage_path              VARCHAR(255)            Lokasi file

  mime_type                 VARCHAR(100)            MIME type

  file_size                 BIGINT UNSIGNED         Ukuran byte

  duration                  DECIMAL(10,2), nullable Durasi detik

  permission_confirmed_at   TIMESTAMP, nullable     Konfirmasi hak
                                                    penggunaan

  created_at                TIMESTAMP               Waktu dibuat

  updated_at                TIMESTAMP               Waktu diperbarui
  -------------------------------------------------------------------------

### 3. `categories`

  Kolom         Tipe              Keterangan
  ------------- ----------------- ------------------
  id            BIGINT UNSIGNED   Primary key
  name          VARCHAR(100)      Nama kategori
  description   TEXT, nullable    Deskripsi
  created_at    TIMESTAMP         Waktu dibuat
  updated_at    TIMESTAMP         Waktu diperbarui

### 4. `audio_assets`

  Kolom               Tipe                        Keterangan
  ------------------- --------------------------- -----------------------
  id                  BIGINT UNSIGNED             Primary key
  user_id             BIGINT UNSIGNED             FK ke users.id
  audio_file_id       BIGINT UNSIGNED, nullable   FK ke audio_files.id
  category_id         BIGINT UNSIGNED, nullable   FK ke categories.id
  title               VARCHAR(255)                Judul aset
  description         TEXT, nullable              Deskripsi
  roblox_asset_id     VARCHAR(100), nullable      ID aset Roblox
  permission_status   VARCHAR(50)                 Status informasi izin
  created_at          TIMESTAMP                   Waktu dibuat
  updated_at          TIMESTAMP                   Waktu diperbarui

Catatan: `permission_status` adalah informasi yang dicatat aplikasi,
bukan jaminan bahwa Roblox akan menyetujui atau mengizinkan aset
digunakan pada semua experience.

### 5. `conversion_jobs`

  Kolom           Tipe                     Keterangan
  --------------- ------------------------ ----------------------
  id              BIGINT UNSIGNED          Primary key
  user_id         BIGINT UNSIGNED          FK ke users.id
  audio_file_id   BIGINT UNSIGNED          FK ke audio_files.id
  input_format    VARCHAR(20)              Format input
  output_format   VARCHAR(20)              Format output
  output_path     VARCHAR(255), nullable   Lokasi hasil
  status          VARCHAR(30)              Status pekerjaan
  error_message   TEXT, nullable           Pesan kesalahan
  created_at      TIMESTAMP                Waktu dibuat
  updated_at      TIMESTAMP                Waktu diperbarui

### 6. `upload_jobs`

  -----------------------------------------------------------------------
  Kolom                   Tipe                    Keterangan
  ----------------------- ----------------------- -----------------------
  id                      BIGINT UNSIGNED         Primary key

  user_id                 BIGINT UNSIGNED         FK ke users.id

  audio_file_id           BIGINT UNSIGNED         FK ke audio_files.id

  audio_asset_id          BIGINT UNSIGNED,        FK ke audio_assets.id
                          nullable                

  provider_request_id     VARCHAR(255), nullable  Referensi permintaan
                                                  dari provider

  status                  VARCHAR(30)             Status pekerjaan

  error_message           TEXT, nullable          Pesan kesalahan

  created_at              TIMESTAMP               Waktu dibuat

  updated_at              TIMESTAMP               Waktu diperbarui
  -----------------------------------------------------------------------

### 7. `favorites`

  Kolom            Tipe              Keterangan
  ---------------- ----------------- -----------------------
  id               BIGINT UNSIGNED   Primary key
  user_id          BIGINT UNSIGNED   FK ke users.id
  audio_asset_id   BIGINT UNSIGNED   FK ke audio_assets.id
  created_at       TIMESTAMP         Waktu dibuat

Tambahkan unique constraint pada pasangan `user_id` dan `audio_asset_id`
agar satu aset tidak tersimpan dua kali oleh pengguna yang sama.

### 8. `activity_logs`

  Kolom         Tipe              Keterangan
  ------------- ----------------- ----------------------
  id            BIGINT UNSIGNED   Primary key
  user_id       BIGINT UNSIGNED   FK ke users.id
  action        VARCHAR(100)      Jenis aktivitas
  description   TEXT, nullable    Keterangan aktivitas
  created_at    TIMESTAMP         Waktu aktivitas

------------------------------------------------------------------------

# 7. Rancangan REST API Laravel

Prefix API: `/api`

## 7.1 Authentication

  Method   Endpoint      Fungsi            Auth
  -------- ------------- ----------------- -------
  POST     `/register`   Registrasi        Tidak
  POST     `/login`      Login             Tidak
  POST     `/logout`     Logout            Ya
  GET      `/user`       Profil pengguna   Ya

## 7.2 Audio Files dan Library

  Method   Endpoint         Fungsi              Auth
  -------- ---------------- ------------------- ------
  GET      `/audios`        Daftar audio        Ya
  POST     `/audios`        Tambah file audio   Ya
  GET      `/audios/{id}`   Detail audio        Ya
  DELETE   `/audios/{id}`   Hapus audio         Ya
  GET      `/categories`    Daftar kategori     Ya

## 7.3 Conversion

  Method   Endpoint              Fungsi                       Auth
  -------- --------------------- ---------------------------- ------
  POST     `/conversions`        Membuat pekerjaan konversi   Ya
  GET      `/conversions`        Riwayat konversi             Ya
  GET      `/conversions/{id}`   Detail/status konversi       Ya

## 7.4 Upload Manager

  Method   Endpoint          Fungsi                                  Auth
  -------- ----------------- --------------------------------------- ------
  POST     `/uploads`        Mengajukan upload aset yang diizinkan   Ya
  GET      `/uploads`        Daftar riwayat upload                   Ya
  GET      `/uploads/{id}`   Detail/status upload                    Ya

## 7.5 Favorites dan Activity

  Method   Endpoint            Fungsi              Auth
  -------- ------------------- ------------------- ------
  GET      `/favorites`        Daftar favorit      Ya
  POST     `/favorites`        Tambah favorit      Ya
  DELETE   `/favorites/{id}`   Hapus favorit       Ya
  GET      `/activities`       Riwayat aktivitas   Ya

Semua endpoint harus memeriksa kepemilikan resource. Pengguna tidak
boleh membaca, mengubah, atau menghapus data milik pengguna lain.

------------------------------------------------------------------------

# 8. User Flow

``` mermaid
flowchart TD
    A[Splash Screen] --> B{Sudah Login?}
    B -->|Belum| C[Login / Register]
    B -->|Sudah| D[Dashboard]
    C --> D
    D --> E[Audio Converter]
    D --> F[Audio Library]
    D --> G[Upload Manager]
    E --> H[Import Audio]
    H --> I[Convert Audio]
    I --> J[Simpan Hasil]
    J --> F
    F --> K[Audio Details]
    K --> L[Kelola Roblox Asset ID]
    G --> M[Validasi Hak Penggunaan]
    M --> N[Ajukan Upload Resmi]
    N --> O[Status Upload]
    O --> D
```

------------------------------------------------------------------------

# 9. Acceptance Criteria

-   [ ] Pengguna dapat registrasi dan login.
-   [ ] Pengguna dapat mengunggah file audio.
-   [ ] Backend memvalidasi format dan ukuran file.
-   [ ] Pengguna dapat mengonversi format audio yang didukung.
-   [ ] Pengguna dapat melihat dan menyimpan hasil konversi.
-   [ ] Pengguna dapat mengelola koleksi audio.
-   [ ] Pengguna dapat menyimpan Roblox Asset ID.
-   [ ] Pengguna dapat menambahkan dan menghapus favorit.
-   [ ] Pengguna dapat mengajukan upload aset yang memiliki izin melalui
    integrasi resmi.
-   [ ] Pengguna dapat memantau status upload.
-   [ ] Pengguna dapat melihat riwayat aktivitas.
-   [ ] Data setiap pengguna terlindungi dan terisolasi.

------------------------------------------------------------------------

# 10. Struktur Folder Project

``` text
rblx_audio_studio/
│
├── flutter_app/
│   └── lib/
│       ├── core/
│       ├── models/
│       ├── services/
│       ├── providers/
│       ├── widgets/
│       └── screens/
│           ├── splash/
│           ├── auth/
│           ├── home/
│           ├── converter/
│           ├── library/
│           ├── uploads/
│           └── profile/
│
└── laravel_api/
    ├── app/
    │   ├── Models/
    │   ├── Http/
    │   │   ├── Controllers/
    │   │   ├── Requests/
    │   │   └── Resources/
    │   └── Jobs/
    ├── database/
    │   └── migrations/
    ├── routes/
    │   └── api.php
    └── storage/
```

------------------------------------------------------------------------

# 11. Catatan Implementasi dan Referensi

Sebelum integrasi Roblox dibuat, periksa dokumentasi resmi untuk
memastikan endpoint, autentikasi, izin, dan persyaratan upload yang
masih berlaku.

-   Roblox Audio Assets: https://create.roblox.com/docs/audio/assets
-   Roblox Open Cloud: https://create.roblox.com/docs/cloud/reference
-   Laravel Documentation: https://laravel.com/docs
-   Flutter Documentation: https://docs.flutter.dev

**Keamanan penting:** - Jangan menanamkan Roblox API key di aplikasi
Flutter. - Simpan kredensial integrasi hanya di backend. - Jangan
menganggap konversi format menghapus hak cipta. - Jangan menjanjikan
bahwa audio pasti lolos moderasi. - Pastikan pengguna memiliki hak atau
izin atas audio yang diunggah.

------------------------------------------------------------------------

# 12. Tahapan Pengembangan

  Tahap   Pekerjaan                   Status
  ------- --------------------------- ---------------
  1       PRD dan ERD                 Draft selesai
  2       UI/UX Design di Stitch AI   Berikutnya
  3       Setup Flutter               Belum dimulai
  4       Setup Laravel               Belum dimulai
  5       Database dan Migration      Belum dimulai
  6       Implementasi REST API       Belum dimulai
  7       Integrasi Flutter-Laravel   Belum dimulai
  8       Testing dan Build APK       Belum dimulai

**Dokumen ini merupakan draft awal.** Struktur tabel, endpoint, batas
file, dan integrasi Roblox dapat disesuaikan setelah desain UI dan
pemeriksaan dokumentasi teknis.
