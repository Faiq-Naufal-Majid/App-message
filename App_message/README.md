# App_message (SiBot)

Aplikasi mobile chatbot sederhana berbasis Flutter yang terhubung ke backend REST API PHP di folder `../abot` untuk memproses pertanyaan user dan menampilkan balasan dalam bentuk antarmuka chat.

### Alur Kerja Project

Secara keseluruhan, alur komunikasi antara aplikasi Flutter dan backend PHP berjalan sebagai berikut:

1. User mengetik pesan pada kolom input di bagian bawah layar atau memilih salah satu chip pertanyaan cepat (quick reply).
2. `ChatScreen` menambahkan pesan user ke daftar percakapan, menyalakan indikator mengetik (`TypingIndicator`), lalu memanggil `BotApiService.sendMessage()`.
3. `BotApiService` menyusun URL request melalui `ApiConfig.buildChatUri()` dan mengirim HTTP GET ke `abot/index.php` dengan membawa parameter `key`, `input`, serta `history` (maksimal 6 pesan terakhir agar konteks percakapan tetap terjaga).
4. Di sisi backend, `abot/index.php` memvalidasi method, API key (`hash_equals`), dan isi input.
5. `abot/funcs.php` menormalisasi teks dan mencocokkannya dengan basis pengetahuan di `abot/data.json` menggunakan gabungan `similar_text()` (60%) dan kecocokan kata (40%).
6. Jika skor kemiripan minimal 65%, backend langsung membalas dari `data.json` (`source: "qna"`). Jika skor di bawah 65%, backend meneruskan pertanyaan beserta `history` ke `abot/botAI.php` (`source: "ai"`).
7. Backend mengembalikan respons dalam format JSON, kemudian Flutter mem-parsing JSON tersebut menjadi objek `BotApiResponse` dan menampilkannya sebagai bubble chat di layar.

Contoh respons JSON yang diterima aplikasi:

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

### Struktur Folder Project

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

### Integrasi Kode dan Penjelasan File Penting

Bagian konfigurasi dan jaringan (`App_message`):
- `lib/config/api_config.dart` menyimpan `defaultApiKey` (`qna-st407`), timeout request, serta penentuan alamat server lokal otomatis berdasarkan platform (`http://10.0.2.2:8000` untuk emulator Android dan `http://localhost:8000` untuk Web/Desktop). File ini juga menyimpan `fallbackStbUrl` sebagai alamat server cadangan dan fungsi `buildChatUri()` untuk membentuk URL beserta query parameter.
- `lib/services/bot_api_service.dart` menangani pengiriman request HTTP GET memakai package `http` dan konversi JSON ke `BotApiResponse`. Di dalamnya terdapat mekanisme auto-fallback: aplikasi mencoba terhubung ke server lokal terlebih dahulu selama 2 detik; jika server lokal tidak aktif, request otomatis dialihkan ke server cadangan. Error jaringan dan error dari API dipisahkan lewat `BotApiException`.
- `lib/models/chat_message.dart` mendefinisikan struktur satu pesan chat (`id`, `text`, `isUser`, `timestamp`, `isError`, `source`) beserta getter `formattedTime` untuk format waktu 12 jam.
- `android/app/src/main/AndroidManifest.xml` sudah ditambahkan izin `INTERNET` dan `usesCleartextTraffic="true"` agar aplikasi Android dapat mengakses endpoint HTTP lokal.

Bagian state dan tampilan (`App_message`):
- `lib/main.dart` menjadi titik masuk aplikasi dan menerapkan tema dari `AppTheme`.
- `lib/theme/app_theme.dart` menyimpan palet warna utama hijau olive (`#78B13F`), dark slate (`#474E56`), dan warna latar terang (`#F5F7F2`).
- `lib/screens/chat_screen.dart` mengelola state percakapan (`_messages` dan `_isTyping`) menggunakan `StatefulWidget`, auto-scroll ke pesan terbaru, reset chat, serta bottom sheet Pengaturan Server untuk mengganti Base URL dan API key secara langsung tanpa rebuild.
- `lib/widgets/chat_header.dart` menampilkan header hijau, avatar robot SiBot, status online/mengetik, tombol reset, dan tombol pengaturan.
- `lib/widgets/chat_bubble.dart` menampilkan bubble bot di kiri (dengan avatar robot dan penanda AI jika `source == "ai"`) dan bubble user di kanan, disertai animasi masuk dan perapian format teks sederhana (tebal, miring, kode, dan poin).
- `lib/widgets/typing_indicator.dart` menampilkan animasi tiga titik memantul selama menunggu balasan server.
- `lib/widgets/quick_reply_bar.dart` menampilkan daftar chip pertanyaan cepat yang diambil dari topik populer di `abot/data.json`.
- `lib/widgets/chat_input_bar.dart` menampilkan kolom input berbentuk pill gelap dan tombol kirim bulat hijau.

Bagian backend yang terhubung (`abot`):
- `abot/index.php` menerima request GET/POST, memvalidasi API key dan input, menyediakan endpoint `?health=1`, dan mengatur alur hybrid antara `data.json` dan `botAI.php`.
- `abot/funcs.php` menormalisasi teks dan menghitung skor kemiripan terhadap `data.json`.
- `abot/botAI.php` meneruskan pertanyaan beserta riwayat percakapan terakhir ke layanan AI menggunakan `cURL` dengan batas 4000 token.
- `abot/config.php` memuat konfigurasi dari file `.env` agar API key tidak ikut masuk ke repository GitHub.

### Cara Menjalankan Project

Menjalankan backend lokal (opsional, jika tidak dinyalakan maka aplikasi otomatis memakai server cadangan):

```bash
cd abot
cp .env.example .env
php -S 0.0.0.0:8000
```

Menjalankan aplikasi Flutter:

```bash
cd App_message
flutter pub get
flutter run
```

Menjalankan pengecekan kode dan pengujian otomatis (`test/chat_screen_test.dart`):

```bash
cd App_message
flutter analyze
flutter test
```
