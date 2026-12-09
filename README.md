# SiBot (Project Responsi Kelompok 4)

Repository ini merupakan project tugas responsi pembuatan aplikasi chatbot mobile bernama SiBot yang dikerjakan secara berkelompok. Project dibagi menjadi dua folder utama, yaitu `App_message` untuk aplikasi mobile berbasis Flutter dan `abot` untuk backend REST API berbasis PHP.

### Anggota Tim

| No | Nama | Peran | Pembagian Tugas |
|---|---|---|---|
<<<<<<< HEAD
| 1 | Anggota 1 | Lead & Integrasi API | Setup repository, konfigurasi API, model data, dan integrasi HTTP |
| 2 | Anggota 2 | UI Tema & Header | Desain palet warna aplikasi dan komponen header chat |
| 3 | Mifta kurniawan | UI Chat & Animasi | Komponen bubble chat, formatting teks balasan, dan animasi mengetik |
| 4 | Satria Ghifachri Ardhana | UI Interaksi & Pengaturan | Kolom input pesan, quick reply, dan menu pengaturan server |
| 5 | Faiq naufal M | Backend & Pengujian | Pengembangan backend `abot`, deploy ke server, serta pengujian |
=======
| 1 | Mifta Kurniawan | Lead & Integrasi API | Setup repository, konfigurasi API, model data, dan integrasi HTTP |
| 2 | Muh Faiz Ahza Al-Iftikhar | UI Tema & Header | Desain palet warna aplikasi dan komponen header chat |
| 3 | Muhammad Febrian Eka Yulianto | UI Chat & Animasi | Komponen bubble chat, formatting teks balasan, dan animasi mengetik |
| 4 | Satria Ghifachri Ardhana | UI Interaksi & Pengaturan | Kolom input pesan, quick reply, dan menu pengaturan server |
| 5 | Faiq Naufal Majid | Backend & Pengujian | Pengembangan backend `abot`, deploy ke server, serta pengujian |
>>>>>>> 55d84ce1e017e2aa76f1a12ce291f57b9e9623e4

### Catatan untuk Anggota Tim Sebelum Push Perubahan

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
