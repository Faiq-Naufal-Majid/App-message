# App_message (SiBot)

Aplikasi mobile chatbot sederhana berbasis **Flutter** bernama **SiBot** yang terhubung ke backend API PHP di folder `../abot`. Proyek ini dibuat menggunakan `flutter create --empty` agar struktur project tetap bersih, rapi, dan mudah dipahami.

---

## Gambaran Umum & Alur Kerja

Aplikasi ini bekerja dengan pola **client–server** sederhana:

1. Pengguna mengetik pesan di aplikasi Flutter (`App_message`) atau memilih salah satu chip pertanyaan cepat (*quick reply*).
2. Aplikasi mengirim HTTP `GET` request ke endpoint `abot/index.php` dengan membawa dua parameter query:
   - `key`: API key (`qna-st407`)
   - `input`: pesan dari pengguna
3. Backend PHP (`abot/index.php` & `abot/funcs.php`) memvalidasi API key, membaca basis pengetahuan di `abot/data.json`, menormalisasi teks, lalu mencari pertanyaan yang paling mirip menggunakan `similar_text()`.
4. Backend mengembalikan respons JSON berisi balasan bot yang dipilih secara acak dari daftar `response` yang cocok.
5. Flutter membaca JSON tersebut dan menampilkannya sebagai chat bubble di layar.

Contoh respons JSON dari `abot/index.php`:

```json
{
  "timestamp": "2026-12-02 10:00:00",
  "message": "OK",
  "input": "halo",
  "response": "Halo! Ada yang bisa aku bantu?"
}
```

---

## Struktur Folder `lib/`

Kode utama dipisahkan per tanggung jawab agar mudah dibaca dan dirawat:

```text
lib/
├── main.dart                    # Titik masuk aplikasi & pengaturan tema
├── config/
│   └── api_config.dart          # Konfigurasi base URL default, API key, dan pembentuk URI
├── models/
│   └── chat_message.dart        # Model data satu pesan chat + format waktu
├── services/
│   └── bot_api_service.dart     # Komunikasi HTTP GET ke backend abot & parsing JSON
├── theme/
│   └── app_theme.dart           # Palet warna hijau olive & dark slate
├── screens/
│   └── chat_screen.dart         # Halaman utama chat, manajemen state, & pengaturan server
└── widgets/
    ├── chat_header.dart         # Header hijau SiBot dengan avatar, status online, reset & settings
    ├── chat_bubble.dart         # Gelembung pesan bot (kiri) dan user (kanan) dengan animasi
    ├── typing_indicator.dart    # Animasi 3 titik saat menunggu balasan server
    ├── quick_reply_bar.dart     # Chip pertanyaan cepat berdasarkan topik di abot/data.json
    └── chat_input_bar.dart      # Kolom input pill gelap ("ketik disini") & tombol kirim hijau
```

---

## Penjelasan Bagian Kode Penting

### 1. Konfigurasi Endpoint (`lib/config/api_config.dart`)

File ini mengatur `defaultApiKey` (`qna-st407`) dan `defaultBaseUrl` yang otomatis menyesuaikan platform:
- Di **Android Emulator**, `localhost` komputer host diakses melalui `http://10.0.2.2:8000`.
- Di **Web / Linux / Desktop / iOS Simulator**, langsung menggunakan `http://localhost:8000`.

Fungsi `ApiConfig.buildChatUri()` menyusun URL lengkap ke `index.php` sekaligus melakukan *URL encoding* otomatis pada parameter `key` dan `input`.

### 2. Pemanggilan API & Parsing JSON (`lib/services/bot_api_service.dart`)

`BotApiService.sendMessage(userInput)` bertugas mengirim request ke server menggunakan package `http`:
- Memanggil `_client.get(uri)` dengan batas waktu `10 detik` (`requestTimeout`) supaya aplikasi tidak menggantung jika server belum dinyalakan.
- Melakukan decode response body memakai `utf8.decode` dan `jsonDecode`, lalu memetakannya ke objek `BotApiResponse`.
- Jika status HTTP `200` dan `message == "OK"`, jawaban bot (`response`) dikembalikan ke UI.
- Jika terjadi error (API key salah, server mati, timeout, atau format bukan JSON), service melempar `BotApiException` dengan pesan yang jelas agar bisa ditampilkan di layar.

### 3. Model Pesan (`lib/models/chat_message.dart`)

Class `ChatMessage` menyimpan data setiap bubble: `id`, `text`, `isUser`, `timestamp`, dan `isError`. Terdapat getter `formattedTime` untuk menampilkan jam dalam format 12 jam (contoh: `12.30 PM`) sesuai referensi desain.

### 4. Manajemen State Percakapan (`lib/screens/chat_screen.dart`)

`ChatScreen` menggunakan `StatefulWidget` untuk mengelola daftar pesan (`_messages`) dan status mengetik (`_isTyping`):
- Saat halaman pertama kali dibuka (`initState`), bot langsung menampilkan sapaan awal `"Halo, ada yang bisa saya bantu?"`.
- Ketika user mengirim pesan lewat `_handleSend()`:
  1. Pesan user langsung ditambahkan ke `_messages` dan `_isTyping` diubah menjadi `true` (memunculkan `TypingIndicator`).
  2. Aplikasi menunggu balasan dari `_apiService.sendMessage(text)`.
  3. Balasan bot (atau bubble error jika gagal terhubung) ditambahkan ke `_messages`, lalu layar otomatis *scroll* ke pesan paling bawah (`_scrollToBottom()`).
- Tersedia modal **Pengaturan Server API** (ikon pengaturan di kanan atas header) untuk mengubah Base URL atau API key langsung dari aplikasi tanpa perlu mengubah kode dan *rebuild*.

### 5. Komponen UI (`lib/widgets/`)

Tampilan mengacu pada referensi desain SiBot dengan beberapa peningkatan visual:
- **`ChatHeader`**: Header gradasi hijau olive dengan sudut bawah melengkung, avatar robot bulat di tengah, nama **SiBot**, indikator status online/mengetik, serta tombol reset percakapan dan pengaturan server.
- **`ChatBubble`**: Bubble bot rata kiri berwarna abu gelap (`#474E56`) dengan avatar robot, dan bubble user rata kanan berwarna hijau olive (`#78B13F`) dengan avatar user, dilengkapi animasi muncul halus (`TweenAnimationBuilder`).
- **`QuickReplyBar`**: Daftar chip horizontal berisi contoh pertanyaan yang sesuai dengan isi `abot/data.json` (seperti *Halo*, *Apa itu vibe coding?*, *Tips fokus saat ngoding*, dll.).
- **`ChatInputBar`**: Input berbentuk pill gelap dengan placeholder `"ketik disini"` dan tombol kirim bulat hijau.

---

## Cara Menjalankan Project

### 1. Jalankan Backend API (`abot`)

Masuk ke folder `abot` lalu jalankan server PHP bawaan (gunakan `0.0.0.0:8000` agar bisa diakses dari emulator maupun perangkat di jaringan lokal):

```bash
cd ../abot
php -S 0.0.0.0:8000
```

Pastikan API berjalan dengan mengetes lewat browser atau `curl`:

```bash
curl "http://localhost:8000/index.php?key=qna-st407&input=halo"
```

### 2. Jalankan Aplikasi Flutter (`App_message`)

Buka terminal baru, masuk ke folder `App_message`, install dependensi, lalu jalankan aplikasi:

```bash
cd App_message
flutter pub get
flutter run
```

> **Catatan Koneksi:**
> - Jika menggunakan **Android Emulator**, biarkan default `http://10.0.2.2:8000`.
> - Jika menggunakan **HP Android fisik**, pastikan HP dan laptop berada di Wi-Fi yang sama, lalu klik ikon **pengaturan** di pojok kanan atas aplikasi dan isi URL dengan IP lokal laptop (contoh: `http://192.168.1.10:8000`).
> - Jika backend dijalankan lewat **XAMPP/Apache**, ubah URL menjadi `http://10.0.2.2/abot` (emulator) atau `http://localhost/abot` (web/desktop).
