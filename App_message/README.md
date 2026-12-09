# App_message (SiBot)

`App_message` atau **SiBot** adalah aplikasi pesan sederhana berbasis Flutter yang memungkinkan pengguna bertukar pesan langsung dengan bot melalui tampilan chat.

### Gambaran Umum dan Fitur Utama

SiBot dibuat sebagai aplikasi obrolan yang ringan dan mudah digunakan. Pengguna cukup mengetik pertanyaan atau sapaan di kolom pesan, lalu SiBot akan membalas secara otomatis layaknya aplikasi chat pada umumnya. Untuk pertanyaan umum yang sudah ada di daftar jawaban, bot langsung memberikan balasan dengan cepat, sedangkan untuk pertanyaan lain di luar daftar, bot tetap bisa merespons dengan bantuan layanan AI di sisi backend.

Beberapa fitur utama yang tersedia di aplikasi ini:
- Ruang chat langsung antara pengguna dan bot dengan tampilan bubble yang jelas antara pesan masuk dan pesan keluar.
- Balasan bot yang mengikuti konteks obrolan sebelumnya sehingga percakapan terasa lebih nyambung.
- Tombol pertanyaan cepat (quick reply) di bagian bawah agar pengguna bisa langsung mencoba mengobrol tanpa harus mengetik dari awal.
- Indikator mengetik saat bot sedang memproses jawaban, scroll otomatis ke pesan terbaru, dan pemberitahuan langsung di chat jika koneksi sedang bermasalah.
- Koneksi otomatis yang bisa beralih ke server cadangan jika server lokal sedang tidak dinyalakan.
- Menu pengaturan untuk mengubah alamat server dan API key langsung dari aplikasi, serta tombol reset untuk memulai ulang obrolan.

### Spesifikasi Teknis dan Dependensi

- Framework: Flutter (Material 3)
- Bahasa: Dart
- Package tambahan di `pubspec.yaml`: `http` (digunakan untuk komunikasi HTTP GET ke backend API)
- State management: `StatefulWidget` (`setState`) karena aplikasi berfokus pada satu halaman percakapan dengan state yang terukur (`_messages` dan `_isTyping`)
- Konfigurasi Android (`android/app/src/main/AndroidManifest.xml`):
  - `<uses-permission android:name="android.permission.INTERNET" />` agar aplikasi dapat mengakses jaringan.
  - `android:usesCleartextTraffic="true"` agar aplikasi Android dapat terhubung ke server HTTP lokal (`http://10.0.2.2:8000` atau IP LAN).

### Struktur Folder Lengkap

```text
Responsi/
├── App_message/
│   ├── android/
│   │   └── app/src/main/AndroidManifest.xml
│   ├── lib/
│   │   ├── main.dart
│   │   ├── config/
│   │   │   └── api_config.dart
│   │   ├── models/
│   │   │   └── chat_message.dart
│   │   ├── services/
│   │   │   └── bot_api_service.dart
│   │   ├── theme/
│   │   │   └── app_theme.dart
│   │   ├── screens/
│   │   │   └── chat_screen.dart
│   │   └── widgets/
│   │       ├── chat_header.dart
│   │       ├── chat_bubble.dart
│   │       ├── typing_indicator.dart
│   │       ├── quick_reply_bar.dart
│   │       └── chat_input_bar.dart
│   ├── test/
│   │   └── chat_screen_test.dart
│   ├── pubspec.yaml
│   └── README.md
└── abot/
    ├── index.php
    ├── config.php
    ├── funcs.php
    ├── botAI.php
    ├── data.json
    ├── .env.example
    ├── deploy/
    │   ├── abot.service
    │   └── ngrok.service
    └── README.md
```

### Alur Kerja Project

Secara singkat, alur pengiriman pesan sampai muncul balasan berjalan seperti ini:

```text
User -> BotApiService -> abot/index.php -> data.json / botAI.php -> JSON -> ChatBubble
```

Penjelasan tiap tahapnya:

1. **Halaman dibuka**
   Saat `ChatScreen` pertama kali dijalankan, `initState()` langsung menambahkan pesan pembuka `"Halo, ada yang bisa saya bantu?"` supaya layar chat tidak kosong.

2. **User mengirim pesan**
   User bisa mengetik di `ChatInputBar` lalu tekan kirim/Enter, atau klik salah satu tombol di `QuickReplyBar`. Keduanya memanggil `_handleSend()` di `ChatScreen`.

3. **Tampilan langsung diperbarui**
   Sebelum pesan baru dimasukkan, daftar pesan sebelumnya disalin dulu sebagai riwayat konteks (`previousMessages`). Setelah itu pesan user langsung tampil di layar, indikator mengetik (`TypingIndicator`) dimunculkan, dan daftar chat otomatis scroll ke bawah.

4. **Request dikirim ke server**
   `BotApiService.sendMessage()` mengambil maksimal 6 pesan terakhir (selain pesan error) untuk dikirim sebagai parameter `history`. Lalu `ApiConfig.buildChatUri()` menyusun URL lengkap ke `index.php?key=...&input=...&history=...`.

5. **Pengecekan server lokal dan fallback otomatis**
   Selama user belum mengganti URL manual di menu Pengaturan, aplikasi mencoba menghubungi server lokal dulu selama 2 detik.
   - Kalau server lokal aktif, jawaban langsung diambil dari sana.
   - Kalau server lokal mati atau timeout, request otomatis diarahkan ke server cadangan dengan batas waktu 20 detik.
   - Kalau server lokal hidup tapi mengembalikan error API (misalnya API key salah `401`), error langsung ditampilkan tanpa pindah ke server cadangan.

6. **Pemrosesan di backend `abot`**
   `abot/index.php` mengecek method (`GET`/`POST`), mencocokkan API key dengan `hash_equals()`, lalu memvalidasi isi pesan. Setelah itu `abot/funcs.php` menormalisasi teks dan menghitung kemiripannya dengan `abot/data.json` memakai gabungan `similar_text()` (60%) dan kecocokan kata (40%).
   - Jika skor minimal 65%, backend langsung mengambil jawaban acak dari entri yang cocok di `data.json` (`source: "qna"`).
   - Jika skor di bawah 65% dan `AI_API_KEY` terisi di `.env`, pertanyaan beserta `history` diteruskan ke `abot/botAI.php` lewat cURL (`source: "ai"`, batas output 4000 token). Jika jawaban menyentuh batas token, bot otomatis menambahkan catatan agar user bisa mengetik `"lanjutkan"`.
   - Jika `AI_API_KEY` belum diisi atau koneksi AI sedang bermasalah, backend mengembalikan pesan fallback biasa (`source: "fallback"`).

7. **Respons ditampilkan di layar**
   `BotApiService` membaca respons JSON menjadi `BotApiResponse`. Setelah itu `ChatScreen` mematikan indikator mengetik, menampilkan balasan bot (atau bubble error jika koneksi gagal), lalu scroll lagi ke pesan paling bawah.

### Format Komunikasi API (JSON)

Aplikasi mengirim pertanyaan lewat endpoint berikut:

```text
GET /index.php?key=qna-st407&input=halo&history=[...]
```

Contoh respons saat jawaban diambil dari `data.json`:

```json
{
  "timestamp": "2026-12-05 01:30:00",
  "message": "OK",
  "input": "halo",
  "response": "Halo! Ada yang bisa aku bantu?",
  "source": "qna",
  "score": 100
}
```

Contoh respons saat jawaban diproses oleh `botAI.php`:

```json
{
  "timestamp": "2026-12-05 01:32:10",
  "message": "OK",
  "input": "jelaskan apa itu flutter secara singkat",
  "response": "Flutter adalah framework UI open-source dari Google untuk membuat aplikasi mobile, web, dan desktop dari satu basis kode.",
  "source": "ai",
  "score": 21.5
}
```

Keterangan field JSON:
- `timestamp`: waktu server saat memproses permintaan.
- `message`: status respons (`"OK"` jika berhasil, atau pesan error jika gagal).
- `input`: teks pertanyaan yang dikirim user.
- `response`: teks balasan dari bot.
- `source`: asal jawaban (`"qna"` dari `data.json`, `"ai"` dari `botAI.php`, atau `"fallback"` jika gagal/tidak cocok).
- `score`: persentase kemiripan tertinggi terhadap `data.json` (`0` sampai `100`).

Status error HTTP yang ditangani backend:

| HTTP Status | Kondisi | Keterangan `message` |
|---|---|---|
| `400` | Parameter `key`/`input` tidak dikirim, kosong, atau terlalu panjang | `Missing required parameters...` / `Parameter 'input' cannot be empty.` |
| `401` | Nilai `key` tidak cocok dengan `APP_API_KEY` | `API Key is not valid.` |
| `405` | Method HTTP bukan `GET` atau `POST` | `Method not allowed. Use GET or POST.` |
| `500` | File `data.json` gagal dimuat atau format JSON rusak | `Failed to load knowledge base.` |

Tersedia juga endpoint cek status di `GET /index.php?health=1` untuk memastikan server sedang aktif dan mengecek apakah `AI_API_KEY` sudah terpasang.

### Penjelasan File Kode di `lib/`

#### 1. `lib/main.dart`
File awal yang dijalankan Flutter. Mengatur status bar Android supaya transparan menyatu dengan header hijau, lalu memanggil `AppMessageApp` dengan tema dari `AppTheme` dan halaman utama `ChatScreen`.

#### 2. `lib/config/api_config.dart`
Menyimpan semua pengaturan dasar koneksi ke backend:
- `defaultApiKey`: default `'qna-st407'`, sesuai konfigurasi `abot`.
- `requestTimeout`: 20 detik agar cukup menunggu balasan AI.
- `localProbeTimeout`: 2 detik untuk cek cepat server lokal sebelum pindah ke server cadangan.
- `fallbackStbUrl`: alamat server cadangan jika server lokal tidak aktif.
- `defaultBaseUrl`: otomatis memakai `http://10.0.2.2:8000` di Android Emulator (karena `localhost` di emulator menunjuk ke emulator sendiri) dan `http://localhost:8000` di Web/Desktop.
- `buildChatUri()`: menyusun URL lengkap ke `index.php` sekaligus meng-encode parameter `key`, `input`, dan `history`.

#### 3. `lib/models/chat_message.dart`
Model data `ChatMessage` untuk menyimpan informasi satu bubble chat (`id`, `text`, `isUser`, `timestamp`, `isError`, dan `source`). Ada juga getter `formattedTime` untuk mengubah jam ke format 12 jam seperti `1.32 AM` atau `12.30 PM`.

#### 4. `lib/services/bot_api_service.dart`
Bagian yang mengatur komunikasi HTTP dengan backend `abot`, terdiri dari 3 class:
- `BotApiResponse`: menampung hasil parsing JSON dari server.
- `BotApiException`: class error khusus dengan penanda `isNetworkError` untuk membedakan error jaringan dan error validasi API.
- `BotApiService`: mengirim request pakai `http.Client`, menyiapkan maksimal 6 pesan terakhir lewat `_encodeHistory()`, menambahkan header `ngrok-skip-browser-warning: true` secara otomatis jika URL memakai domain Ngrok, serta menjalankan fallback ke server cadangan. Constructor-nya menerima `http.Client?` opsional supaya gampang dites pakai `MockClient`.

#### 5. `lib/theme/app_theme.dart`
Menyimpan daftar warna aplikasi di satu tempat supaya konsisten:
- `primaryGreen` (`#78B13F`) dan `primaryGreenDark` (`#5D922B`) untuk header, bubble user, dan tombol kirim.
- `primaryGreenSoft` (`#EAF4DF`) untuk warna chip quick reply.
- `darkSlate` (`#474E56`) dan `darkSlateLight` (`#5B636D`) untuk bubble bot, avatar robot, dan kolom input.
- `canvasBg` (`#F5F7F2`) untuk latar belakang layar chat.
- `errorRed` dan `errorBg` untuk bubble ketika terjadi gangguan koneksi.

#### 6. `lib/screens/chat_screen.dart`
Halaman utama chat yang menggabungkan `ChatHeader`, daftar pesan (`ListView.builder`), `QuickReplyBar`, dan `ChatInputBar`. Fungsi utamanya:
- `_handleSend([String? quickText])`: mengirim pesan dari kolom ketik maupun quick reply secara asynchronous.
- `_scrollToBottom()`: menggulir daftar chat ke pesan paling bawah setiap ada pesan baru.
- `_handleResetChat()`: mengosongkan percakapan dan memunculkan kembali sapaan awal.
- `_showSettingsSheet()`: membuka menu Pengaturan Server (input Base URL, API key, dan 3 tombol preset: `10.0.2.2:8000`, `localhost:8000`, `localhost/abot`). Jika user menyimpan URL manual, `useAutoFallback` dimatikan agar URL pilihan user tetap dipakai.

#### 7. `lib/widgets/chat_header.dart`
Header melengkung di bagian atas dengan gradasi hijau olive, avatar robot di tengah, teks `SiBot`, status dinamis (`Online • Asisten AI` atau `Sedang mengetik...`), tombol reset di kiri atas, dan tombol pengaturan di kanan atas.

#### 8. `lib/widgets/chat_bubble.dart`
Menampilkan satu gelembung pesan dengan animasi muncul halus (`TweenAnimationBuilder`).
- Bubble bot berada di kiri dengan avatar robot, warna abu gelap, badge kecil `AI` jika `source == 'ai'`, dan warna merah muda saat error.
- Bubble user berada di kanan dengan gradasi hijau olive, jam, dan ikon centang ganda (tanpa avatar user).
- Fungsi `_buildFormattedText()` merapikan teks balasan AI yang mengandung `**tebal**`, `*miring*`, `` `kode` ``, heading `#`, dan daftar poin `* ` / `- ` supaya langsung tampil rapi di `SelectableText.rich`.

#### 9. `lib/widgets/typing_indicator.dart`
Menampilkan animasi tiga titik memantul di dalam bubble bot menggunakan `AnimationController` (durasi 1100 ms berulang) selama menunggu balasan dari server.

#### 10. `lib/widgets/quick_reply_bar.dart`
Barisan chip horizontal (`ListView.separated`) berisi 7 contoh pertanyaan dari `abot/data.json` (`Halo`, `Apa kabar?`, `Kamu bisa apa?`, `Apa itu vibe coding?`, `Tips fokus saat ngoding`, `Apa itu Cursor?`, dan `Terima kasih`). Tombol otomatis nonaktif sementara saat bot sedang mengetik.

#### 11. `lib/widgets/chat_input_bar.dart`
Kolom ketik berbentuk pill gelap di bagian bawah (`ketik disini`) dan tombol kirim bulat hijau. Saat pesan sedang dikirim (`isSending`), ikon kirim berubah menjadi loading bulat kecil supaya tidak terjadi pengiriman ganda.

### Pengaturan Koneksi per Perangkat

- Tanpa menyalakan backend lokal: langsung jalankan `flutter run`, aplikasi otomatis pindah ke server cadangan setelah cek lokal 2 detik.
- Backend lokal di Android Emulator: jalankan `php -S 0.0.0.0:8000` di folder `abot`, aplikasi otomatis memakai `http://10.0.2.2:8000`.
- Backend lokal di Web atau Desktop: jalankan `php -S 0.0.0.0:8000` di folder `abot`, aplikasi otomatis memakai `http://localhost:8000`.
- Backend lokal dari HP Android fisik di Wi-Fi yang sama: buka ikon pengaturan di pojok kanan atas aplikasi, lalu isi Base URL dengan IP lokal laptop (misalnya `http://192.168.1.10:8000`).

### Cara Menjalankan Project

Prasyarat: Flutter SDK 3.x (Dart 3.x), serta PHP 8.x dengan ekstensi `php-curl` jika ingin menjalankan backend secara lokal.

1. Menjalankan backend lokal (opsional, tidak wajib jika memakai server cadangan):
   ```bash
   cd abot
   cp .env.example .env
   php -S 0.0.0.0:8000
   ```
2. Mengunduh package dan menjalankan aplikasi Flutter:
   ```bash
   cd App_message
   flutter pub get
   flutter run
   ```

### Pengujian Otomatis

File `test/chat_screen_test.dart` berisi 4 pengujian dasar menggunakan `MockClient` sehingga bisa dijalankan tanpa harus menyalakan server:

1. Pembentukan URL `/index.php` beserta parameter `key` dan `input` di `ApiConfig.buildChatUri`.
2. Parsing respons JSON HTTP 200 OK di `BotApiService.sendMessage`.
3. Perpindahan otomatis ke `fallbackBaseUrl` saat server lokal tidak bisa dihubungi.
4. Tampilan sapaan awal dan alur kirim pesan di widget `ChatScreen`.

Perintah untuk menjalankan cek lint dan tes:

```bash
cd App_message
flutter analyze
flutter test
```

### Masalah Umum dan Solusinya

- Muncul `"Koneksi ke server timeout"` terus-menerus: cek apakah server PHP di folder `abot` atau server cadangan sedang aktif, dan pastikan koneksi internet/Wi-Fi lancar.
- Jawaban selalu keluar pesan fallback saat pakai server lokal: pastikan `abot/.env` sudah dibuat dari `.env.example` dan `AI_API_KEY` sudah diisi jika ingin mengaktifkan `botAI.php`.
- Muncul error `401 API Key is not valid`: samakan API key di menu Pengaturan aplikasi dengan `APP_API_KEY` di `abot/.env` (default `qna-st407`).
