# SiBot — App_message & Backend API (`abot`)

Repository ini berisi project kelompok aplikasi chatbot mobile **SiBot** yang terdiri dari dua bagian utama:

| Folder | Deskripsi | Dokumentasi |
|---|---|---|
| `App_message/` | Aplikasi mobile chatbot berbasis **Flutter** (`flutter create --empty`) | [App_message/README.md](App_message/README.md) |
| `abot/` | Backend REST API sederhana berbasis **PHP** dengan basis pengetahuan `data.json` | [abot/README.md](abot/README.md) |

---

## Cara Menjalankan Project

### 1. Jalankan Backend PHP (`abot`)

```bash
cd abot
php -S 0.0.0.0:8000
```

Tes endpoint lewat browser atau terminal:

```bash
curl "http://localhost:8000/index.php?key=qna-st407&input=halo"
```

### 2. Jalankan Aplikasi Flutter (`App_message`)

Buka terminal baru:

```bash
cd App_message
flutter pub get
flutter run
```

> **Tips Koneksi:**
> - **Android Emulator**: otomatis mengarah ke `http://10.0.2.2:8000`.
> - **Web / Desktop**: otomatis mengarah ke `http://localhost:8000`.
> - **HP Fisik / XAMPP**: ubah Base URL langsung dari tombol pengaturan (pojok kanan atas aplikasi).

---

## Alur Kerja Kolaborasi Tim

1. Clone repository lalu buat branch baru sesuai bagian tugas:
   ```bash
   git checkout -b fitur/nama-bagian
   ```
2. Commit perubahan secara berkala:
   ```bash
   git add .
   git commit -m "feat: deskripsi singkat perubahan"
   ```
3. Push branch dan buat **Pull Request (PR)** ke branch `main`:
   ```bash
   git push -u origin fitur/nama-bagian
   ```
