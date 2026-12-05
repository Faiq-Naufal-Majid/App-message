### App_message (SiBot)

Aplikasi mobile chatbot sederhana berbasis Flutter yang terhubung ke backend PHP di folder `../abot`. Project ini dibuat memakai perintah `flutter create --empty` agar struktur awalnya bersih tanpa kode bawaan counter.

### Alur Kerja Aplikasi

1. Pengguna mengetik pesan atau memilih salah satu chip pertanyaan cepat di bagian bawah layar.
2. `BotApiService` mengirim HTTP GET ke `abot/index.php` dengan parameter `key`, `input`, dan `history`.
3. Jika server lokal (`10.0.2.2:8000` di emulator atau `localhost:8000` di PC/Web) tidak sedang berjalan, aplikasi otomatis mengalihkan request ke server STB cadangan (`fallbackStbUrl`).
4. Respons JSON dari server di-decode lalu ditampilkan ke daftar percakapan.

### Struktur Folder lib

```text
lib/
├── main.dart
├── config/
│   └── api_config.dart
├── models/
│   └── chat_message.dart
├── services/
│   └── bot_api_service.dart
├── theme/
│   └── app_theme.dart
├── screens/
│   └── chat_screen.dart
└── widgets/
    ├── chat_header.dart
    ├── chat_bubble.dart
    ├── typing_indicator.dart
    ├── quick_reply_bar.dart
    └── chat_input_bar.dart
```

### Penjelasan Bagian Kode

- `lib/config/api_config.dart` menyimpan `defaultApiKey` (`qna-st407`), alamat server lokal otomatis berdasarkan platform, `fallbackStbUrl`, dan helper `buildChatUri()` untuk menyusun query URL.
- `lib/models/chat_message.dart` menyimpan data satu pesan (`id`, `text`, `isUser`, `timestamp`, `isError`, `source`) beserta format jam 12 jam (`12.30 PM`).
- `lib/services/bot_api_service.dart` mengirim request menggunakan package `http`, menyertakan maksimal 6 pesan terakhir sebagai konteks, dan menangani error jaringan maupun timeout dengan `BotApiException`.
- `lib/screens/chat_screen.dart` mengelola state daftar pesan (`_messages`) dan indikator mengetik (`_isTyping`) menggunakan `StatefulWidget`, ditambah modal pengaturan untuk mengubah Base URL dan API key secara langsung.
- `lib/widgets/` berisi komponen tampilan yang dipisah per bagian: header (`chat_header.dart`), gelembung pesan dengan parser markdown sederhana (`chat_bubble.dart`), animasi mengetik (`typing_indicator.dart`), chip pertanyaan cepat (`quick_reply_bar.dart`), dan kolom input (`chat_input_bar.dart`).

### Cara Menjalankan

```bash
cd App_message
flutter pub get
flutter run
```

Untuk menjalankan analisis kode dan pengujian:

```bash
flutter analyze
flutter test
```
