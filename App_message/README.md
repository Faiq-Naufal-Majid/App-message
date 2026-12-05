# App_message (SiBot)

Aplikasi mobile chatbot berbasis Flutter yang terhubung ke backend REST API PHP di folder `../abot` untuk memproses pertanyaan pengguna dan menampilkan balasan dalam bentuk antarmuka percakapan.

### Gambaran Umum dan Fitur Utama

SiBot dirancang mengikuti referensi antarmuka chat mobile dengan dominasi warna hijau olive, abu gelap, dan latar terang yang bersih. Beberapa fitur utama yang ada pada aplikasi ini:

1. Percakapan real-time dengan backend hybrid (`data.json` lokal dan modul `botAI.php`).
2. Pengiriman konteks riwayat chat otomatis (maksimal 6 pesan terakhir) sehingga balasan AI tetap nyambung dengan pertanyaan sebelumnya.
3. Mekanisme auto-fallback koneksi: mencoba server lokal terlebih dahulu, lalu otomatis beralih ke server cadangan jika server lokal tidak aktif.
4. Chip pertanyaan cepat (quick reply) yang disesuaikan dengan topik di `abot/data.json`.
5. Animasi kemunculan bubble chat dan indikator mengetik tiga titik selama menunggu respons server.
6. Parser teks sederhana pada bubble chat untuk merapikan format tebal (`**teks**`), miring (`*teks*`), kode (`` `kode` ``), dan daftar poin (`* ` atau `- `).
7. Penanda kecil `AI` pada bubble balasan yang dihasilkan oleh modul `botAI.php`.
8. Menu pengaturan Base URL dan API key langsung dari dalam aplikasi tanpa perlu mengubah kode dan melakukan rebuild.
9. Tombol reset untuk memulai ulang percakapan.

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

### Alur Kerja Project Secara Rinci

Berikut urutan lengkap proses yang terjadi dari saat pengguna mengirim pesan hingga balasan tampil di layar:

1. Inisialisasi halaman
   Saat `ChatScreen` pertama kali dibuka, `initState()` memanggil `_addInitialGreeting()` untuk menampilkan sapaan awal `"Halo, ada yang bisa saya bantu?"` di daftar pesan.

2. Input pesan dari user
   User mengetik pesan di `ChatInputBar` lalu menekan tombol kirim (atau menekan Enter), atau memilih salah satu chip pada `QuickReplyBar`. Keduanya memanggil fungsi `_handleSend()` di `ChatScreen`.

3. Pembaruan state UI sebelum request
   Sebelum pesan terbaru ditambahkan, `ChatScreen` menyalin daftar pesan sebelumnya (`previousMessages`) sebagai riwayat konteks. Pesan user langsung dimasukkan ke `_messages`, `_isTyping` diubah menjadi `true` agar `TypingIndicator` muncul, dan `ListView` otomatis scroll ke posisi paling bawah.

4. Pembentukan URL dan pengiriman request
   `BotApiService.sendMessage(text, history: previousMessages)` menyaring maksimal 6 pesan terakhir yang bukan error, memotong teks yang terlalu panjang agar URL tetap ringan, lalu mengubahnya menjadi JSON string pada parameter `history`. `ApiConfig.buildChatUri()` membentuk URL lengkap ke `index.php?key=...&input=...&history=...`.

5. Mekanisme Auto-Fallback Server
   Jika user belum mengubah URL secara manual di menu Pengaturan (`useAutoFallback == true`), `BotApiService` mencoba menghubungi server lokal (`baseUrl`) terlebih dahulu dengan batas waktu singkat 2 detik (`localProbeTimeout`).
   - Jika server lokal aktif, respons langsung diambil dari server lokal.
   - Jika server lokal tidak aktif (gagal koneksi atau timeout) dan `fallbackBaseUrl` terisi, `BotApiService` otomatis mengulang request yang sama ke server cadangan dengan timeout 20 detik (`requestTimeout`).
   - Jika server lokal aktif tetapi mengembalikan error API (seperti `401 API Key is not valid`), aplikasi tidak melakukan fallback dan langsung menampilkan pesan error dari server.

6. Pemrosesan di backend `abot`
   `abot/index.php` memvalidasi method (`GET`/`POST`), memeriksa API key dengan `hash_equals()`, serta mengecek input kosong dan batas panjang karakter. Selanjutnya `abot/funcs.php` menormalisasi teks dan menghitung skor kemiripan terhadap seluruh entri di `abot/data.json` menggunakan kombinasi `similar_text()` (60%) dan kecocokan kata Jaccard (40%).
   - Jika skor >= 65% (`QNA_THRESHOLD`), backend langsung memilih salah satu jawaban acak dari entri yang cocok di `data.json` (`source: "qna"`).
   - Jika skor < 65% dan `AI_API_KEY` tersedia di `.env`, backend meneruskan pertanyaan beserta `history` ke `abot/botAI.php` via cURL (`source: "ai"`, batas output 4000 token). Jika jawaban mencapai batas token (`finishReason == "MAX_TOKENS"`), backend menambahkan catatan agar user bisa mengetik `"lanjutkan"`.
   - Jika `AI_API_KEY` belum diisi atau koneksi ke layanan AI gagal, backend mengembalikan pesan fallback aman (`source: "fallback"`).

7. Parsing respons dan pembaruan UI
   `BotApiService` melakukan decode UTF-8 dan `jsonDecode()` menjadi objek `BotApiResponse`. `ChatScreen` mematikan `_isTyping`, menambahkan pesan balasan bot (atau bubble error merah jika terjadi `BotApiException`) ke `_messages`, lalu melakukan auto-scroll ke pesan terbaru.

### Format Komunikasi API (JSON)

Endpoint utama yang dipanggil aplikasi:

```text
GET /index.php?key=qna-st407&input=halo&history=[...]
```

Contoh respons sukses dari `data.json`:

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

Contoh respons sukses dari modul `botAI.php`:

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

Daftar status error yang ditangani:

| HTTP Status | Kondisi | Keterangan `message` |
|---|---|---|
| `400` | Parameter `key`/`input` hilang, kosong, atau melebihi batas panjang | `Missing required parameters...` / `Parameter 'input' cannot be empty.` |
| `401` | Nilai parameter `key` tidak cocok dengan `APP_API_KEY` | `API Key is not valid.` |
| `405` | Method HTTP bukan `GET` atau `POST` | `Method not allowed. Use GET or POST.` |
| `500` | File `data.json` gagal dibaca atau format JSON rusak | `Failed to load knowledge base.` |

Selain endpoint chat, backend juga menyediakan endpoint cek status di `GET /index.php?health=1` untuk memastikan server aktif dan melihat apakah konfigurasi AI sudah terpasang.

### Penjelasan Detail Setiap File Kode

#### 1. `lib/main.dart`
Titik masuk aplikasi. Mengatur `SystemUiOverlayStyle` agar status bar Android menyatu dengan warna header hijau, lalu menjalankan `AppMessageApp` dengan `AppTheme.lightTheme` dan halaman utama `ChatScreen`.

#### 2. `lib/config/api_config.dart`
Berisi seluruh konstanta koneksi:
- `defaultApiKey`: bernilai `'qna-st407'`, sesuai default backend `abot`.
- `requestTimeout`: 20 detik (memberi ruang untuk respons AI).
- `localProbeTimeout`: 2 detik (pengecekan cepat server lokal sebelum fallback).
- `fallbackStbUrl`: alamat server publik cadangan jika server lokal tidak dinyalakan.
- `defaultBaseUrl`: memilih `http://10.0.2.2:8000` untuk Android (karena pada emulator Android, `localhost` mengarah ke emulator sendiri bukan komputer host) dan `http://localhost:8000` untuk Web/Desktop.
- `buildChatUri()`: merapikan trailing slash pada URL, menambahkan `/index.php` otomatis jika belum ada, dan melakukan URL encoding pada `key`, `input`, serta `history`.

#### 3. `lib/models/chat_message.dart`
Class model `ChatMessage` yang menyimpan `id`, `text`, `isUser`, `timestamp`, `isError`, dan `source`. Dilengkapi getter `formattedTime` yang mengubah `DateTime` menjadi format 12 jam (contoh: `1.32 AM` atau `12.30 PM`).

#### 4. `lib/services/bot_api_service.dart`
Berisi tiga class utama:
- `BotApiResponse`: model hasil parsing JSON dari server (`timestamp`, `message`, `input`, `response`, `source`).
- `BotApiException`: class error khusus dengan flag `isNetworkError` untuk membedakan error jaringan (layak fallback) dan error validasi dari server.
- `BotApiService`: mengelola instance `http.Client`, menyusun payload `history` (`_encodeHistory`), menambahkan header `ngrok-skip-browser-warning: true` secara otomatis jika host memakai domain Ngrok, serta menjalankan alur request lokal ke fallback. Constructor juga menerima `http.Client? client` agar mudah diuji dengan `MockClient`.

#### 5. `lib/theme/app_theme.dart`
Menyimpan palet warna terpusat agar konsisten di seluruh widget:
- `primaryGreen` (`#78B13F`) dan `primaryGreenDark` (`#5D922B`) untuk header, bubble user, dan tombol kirim.
- `primaryGreenSoft` (`#EAF4DF`) untuk latar chip quick reply.
- `darkSlate` (`#474E56`) dan `darkSlateLight` (`#5B636D`) untuk bubble bot, avatar, dan kolom input.
- `canvasBg` (`#F5F7F2`) untuk latar area percakapan.
- `errorRed` dan `errorBg` untuk tampilan bubble saat terjadi gangguan koneksi.

#### 6. `lib/screens/chat_screen.dart`
Halaman utama yang menyusun `ChatHeader`, daftar pesan (`ListView.builder`), `QuickReplyBar`, dan `ChatInputBar` dalam satu `Column`. Fungsi penting di file ini:
- `_handleSend([String? quickText])`: memproses pengiriman pesan dari kolom input maupun quick reply secara asynchronous.
- `_scrollToBottom()`: menggunakan `WidgetsBinding.instance.addPostFrameCallback` agar list bergulir halus ke pesan terbaru setelah widget selesai dirender.
- `_handleResetChat()`: membersihkan daftar pesan dan mengembalikan sapaan awal.
- `_showSettingsSheet()`: menampilkan modal bottom sheet berisi input Base URL, API key, dan 3 tombol preset (`10.0.2.2:8000`, `localhost:8000`, `localhost/abot`). Ketika user menyimpan URL manual, `useAutoFallback` otomatis dimatikan agar pilihan manual selalu diprioritaskan.

#### 7. `lib/widgets/chat_header.dart`
Header melengkung di bagian atas layar dengan gradasi hijau olive, avatar bulat ikon robot, judul `SiBot`, badge status yang berubah dinamis (`Online • Asisten AI` atau `Sedang mengetik...`), serta tombol aksi reset di kiri atas dan pengaturan di kanan atas.

#### 8. `lib/widgets/chat_bubble.dart`
Menampilkan satu gelembung pesan dengan animasi masuk halus menggunakan `TweenAnimationBuilder`.
- Pesan bot: rata kiri, disertai avatar robot di sebelah kiri, bubble abu gelap, badge `AI` jika `source == 'ai'`, dan warna merah muda jika `isError == true`.
- Pesan user: rata kanan, bubble gradasi hijau olive, jam, dan ikon centang ganda.
- `_buildFormattedText()`: fungsi ringan berbasis `RegExp` dan `TextSpan` untuk mengubah markdown sederhana (`**tebal**`, `*miring*`, `` `kode` ``, heading `#`, serta bullet `* ` / `- `) menjadi teks terformat rapi di `SelectableText.rich` tanpa perlu package tambahan.

#### 9. `lib/widgets/typing_indicator.dart`
Widget stateful dengan `AnimationController` berulang (`1100 ms`) untuk menganimasikan tiga titik putih yang memantul bergantian di dalam bubble bot selama menunggu balasan server.

#### 10. `lib/widgets/quick_reply_bar.dart`
Daftar horizontal (`ListView.separated`) berisi 7 `ActionChip` pertanyaan contoh yang sesuai dengan isi `abot/data.json` (seperti `Halo`, `Apa kabar?`, `Kamu bisa apa?`, `Apa itu vibe coding?`, `Tips fokus saat ngoding`, `Apa itu Cursor?`, dan `Terima kasih`). Chip dinonaktifkan sementara ketika `_isTyping` bernilai `true`.

#### 11. `lib/widgets/chat_input_bar.dart`
Bar input di bagian bawah layar dengan `TextField` di dalam container pill gelap (`hintText: 'ketik disini'`) dan tombol kirim bulat hijau. Saat `isSending` aktif, ikon kirim berubah menjadi `CircularProgressIndicator` kecil agar user tidak mengirim pesan ganda.

### Pengaturan Koneksi per Perangkat

- Tanpa menyalakan backend lokal: cukup jalankan `flutter run`, aplikasi otomatis terhubung ke server cadangan setelah pengecekan lokal 2 detik.
- Menggunakan backend lokal di Android Emulator: jalankan `php -S 0.0.0.0:8000` di folder `abot`, aplikasi otomatis memakai `http://10.0.2.2:8000`.
- Menggunakan backend lokal di Web atau Desktop: jalankan `php -S 0.0.0.0:8000` di folder `abot`, aplikasi otomatis memakai `http://localhost:8000`.
- Menggunakan backend lokal dari HP Android fisik di Wi-Fi yang sama: buka ikon pengaturan di pojok kanan atas aplikasi, lalu isi Base URL dengan IP lokal laptop (contoh: `http://192.168.1.10:8000`).

### Cara Menjalankan Project

1. Menjalankan backend lokal (opsional jika ingin menguji server di komputer sendiri):
   ```bash
   cd abot
   cp .env.example .env
   php -S 0.0.0.0:8000
   ```
2. Mengunduh dependensi dan menjalankan aplikasi Flutter:
   ```bash
   cd App_message
   flutter pub get
   flutter run
   ```

### Pengujian Otomatis

Project dilengkapi pengujian dasar di `test/chat_screen_test.dart` menggunakan `MockClient` dari package `http` sehingga tes tidak bergantung pada server aktif. Pengujian mencakup 4 skenario:

1. `ApiConfig.buildChatUri` membentuk path `/index.php` dan query parameter `key` serta `input` dengan benar.
2. `BotApiService.sendMessage` berhasil mem-parsing respons JSON HTTP 200 OK dari `abot`.
3. `BotApiService.sendMessage` otomatis beralih ke `fallbackBaseUrl` ketika server lokal gagal dihubungi.
4. Widget `ChatScreen` menampilkan judul `SiBot`, sapaan pembuka, menerima input teks, dan menampilkan balasan bot di layar.

Jalankan analisis kode dan pengujian dengan perintah berikut:

```bash
cd App_message
flutter analyze
flutter test
```

### Pemecahan Masalah Umum

- Pesan `"Koneksi ke server timeout"` muncul terus-menerus: pastikan server PHP di folder `abot` atau server cadangan sedang aktif, dan perangkat memiliki akses internet/jaringan lokal yang sesuai.
- Balasan selalu menampilkan pesan fallback saat memakai server lokal: pastikan file `abot/.env` sudah dibuat dari `.env.example` dan `AI_API_KEY` sudah diisi jika ingin mengaktifkan modul `botAI.php`.
- Error `401 API Key is not valid`: cek kesesuaian nilai `API Key` pada menu pengaturan aplikasi dengan `APP_API_KEY` di `abot/.env` (default `qna-st407`).
