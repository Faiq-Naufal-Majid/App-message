# abot (Backend API SiBot)

Backend REST API berbasis PHP untuk aplikasi Flutter `App_message`. Server ini dirancang ringan agar bisa dijalankan di laptop lokal maupun 24 jam di STB Linux (Armbian, Debian, atau Ubuntu).

### Cara Kerja Backend

1. Pertanyaan yang masuk dinormalisasi lalu dicocokkan dengan daftar pola di `data.json` menggunakan gabungan `similar_text()` (60%) dan kecocokan kata (40%).
2. Jika skor kemiripan mencapai `QNA_THRESHOLD` (default `65`), server langsung membalas dari `data.json` dengan `source: "qna"`.
3. Jika skor di bawah `65` dan `AI_API_KEY` diisi di `.env`, pertanyaan beserta riwayat chat terakhir diteruskan ke `botAI.php` dengan `source: "ai"`.
4. Jika `AI_API_KEY` kosong atau koneksi internet terputus, server tetap mengembalikan pesan fallback agar aplikasi tidak error.

### Struktur File

| File | Keterangan |
|---|---|
| `index.php` | Endpoint HTTP GET/POST, validasi API key dan input, health check |
| `config.php` | Pembaca konfigurasi dari file `.env` |
| `funcs.php` | Normalisasi teks dan perhitungan skor kemiripan `data.json` |
| `botAI.php` | Klien cURL untuk meneruskan pertanyaan ke layanan Bot AI |
| `data.json` | Basis pengetahuan QnA lokal |
| `.env.example` | Template konfigurasi server |
| `deploy/abot.service` | Konfigurasi `systemd` untuk server PHP di STB |
| `deploy/ngrok.service` | Konfigurasi `systemd` untuk tunnel Ngrok di STB |
| `test.php` | Klien CLI untuk uji coba lokal `data.json` |

### Konfigurasi (.env)

Salin `.env.example` menjadi `.env`, lalu sesuaikan nilainya:

```bash
cp .env.example .env
nano .env
```

Contoh isi `.env`:

```ini
APP_API_KEY=qna-st407
APP_TIMEZONE=Asia/Jakarta
BOT_MODE=hybrid
QNA_THRESHOLD=65
MAX_INPUT_LENGTH=500
AI_API_KEY=ISI_API_KEY_KAMU
AI_MODEL=gemini-3.5-flash-lite
AI_TIMEOUT=15
```

File `.env` sudah dimasukkan ke `.gitignore` agar API key tidak ikut ter-upload ke GitHub.

### Contoh Endpoint

Cek status server:

```bash
curl "http://localhost:8085/index.php?health=1"
```

Kirim pesan via GET:

```bash
curl "http://localhost:8085/index.php?key=qna-st407&input=halo"
```

Kirim pesan via POST JSON:

```bash
curl -X POST "http://localhost:8085/index.php" \
  -H "Content-Type: application/json" \
  -H "X-API-Key: qna-st407" \
  -d '{"input":"halo"}'
```

### Deploy 24 Jam di STB Linux

Pasang PHP dan ekstensi yang dibutuhkan:

```bash
sudo apt update
sudo apt install -y php-cli php-curl php-mbstring
```

Salin folder `abot` ke `/opt/abot`, buat `.env`, lalu aktifkan service `systemd`:

```bash
sudo cp /opt/abot/deploy/abot.service /etc/systemd/system/abot.service
sudo cp /opt/abot/deploy/ngrok.service /etc/systemd/system/ngrok.service
sudo systemctl daemon-reload
sudo systemctl enable --now abot ngrok
sudo systemctl status abot ngrok
```
