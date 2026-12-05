# SiBot (Project Responsi)

Repository ini merupakan project tugas responsi pembuatan aplikasi chatbot mobile bernama SiBot yang dikerjakan secara berkelompok. Project dibagi menjadi dua folder utama, yaitu `App_message` untuk aplikasi mobile berbasis Flutter dan `abot` untuk backend REST API berbasis PHP.

### Anggota Tim

| No | Nama | NIM | Peran | Pembagian Tugas |
|---|---|---|---|---|
| 1 | Anggota 1 | `...` | Lead & Integrasi API | Setup repository, konfigurasi API, model data, dan integrasi HTTP |
| 2 | Anggota 2 | `...` | UI Tema & Header | Desain palet warna aplikasi dan komponen header chat |
| 3 | Anggota 3 | `...` | UI Chat & Animasi | Komponen bubble chat, formatting teks balasan, dan animasi mengetik |
| 4 | Anggota 4 | `...` | UI Interaksi & Pengaturan | Kolom input pesan, quick reply, dan menu pengaturan server |
| 5 | Anggota 5 | `...` | Backend & Pengujian | Pengembangan backend `abot`, deploy ke server, serta pengujian |

### Catatan untuk Anggota Tim Sebelum Push Perubahan

Agar pengerjaan kelompok tetap rapi dan tidak saling menimpa kode satu sama lain, perhatikan aturan berikut sebelum melakukan commit atau push:

1. Selalu tarik pembaruan terbaru dari `main` sebelum mulai mengedit kode:
   ```bash
   git checkout main
   git pull origin main
   ```
2. Kerjakan perubahan di branch terpisah sesuai bagian tugas masing-masing, jangan langsung mengedit di branch `main`:
   ```bash
   git checkout -b fitur/nama-bagian
   ```
3. Pastikan kode Flutter bebas error sebelum di-commit dengan menjalankan `flutter analyze` dan `flutter test` di dalam folder `App_message`.
4. Jangan pernah meng-upload file `.env`, API key, atau token pribadi ke GitHub. Gunakan `.env.example` hanya sebagai template kosong.
5. Gunakan pesan commit yang singkat dan jelas menggambarkan perubahan, misalnya:
   ```bash
   git add .
   git commit -m "update tampilan header dan warna tombol"
   git push -u origin fitur/nama-bagian
   ```
6. Setelah push, buat Pull Request (PR) ke branch `main` melalui GitHub agar perubahan bisa dicek dulu sebelum digabungkan.
7. Jika saat push ke branch yang sama muncul pesan `rejected (fetch first)`, jalankan `git pull --rebase origin main` terlebih dahulu lalu selesaikan konflik jika ada sebelum melakukan `git push` ulang.

### Dokumentasi Project

Penjelasan lengkap mengenai alur aplikasi, struktur folder, integrasi kode, dan cara menjalankan project dapat dilihat pada dokumentasi berikut:

- Dokumentasi lengkap aplikasi dan alur project: [App_message/README.md](App_message/README.md)
- Dokumentasi backend API dan deploy server: [abot/README.md](abot/README.md)
