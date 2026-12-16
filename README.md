# Pilah Sampah

Aplikasi edukasi pemilahan sampah menggunakan Flutter dan Material 3. Aplikasi
berjalan tanpa login atau backend. Skor tertinggi dan riwayat percakapan EcoBot
disimpan secara lokal di perangkat.

Setiap ronde mengambil 10 sampah secara acak dari 44 contoh; ronde berikutnya
tidak mengulang item dari ronde sebelumnya. Daftar soal game masih dikurasi lokal.
Gemini digunakan untuk percakapan EcoBot, yang dapat menjawab pertanyaan umum
dan pertanyaan seputar sampah; Gemini tidak digunakan untuk membuat soal game.

## Menjalankan

Pastikan Flutter SDK dan perangkat Android atau emulator tersedia, lalu jalankan:

```sh
flutter pub get
flutter run
```

Orientasi aplikasi dikunci ke portrait. Gemini dan font DM Serif Display/DM Sans
memerlukan sambungan internet.

## Mengaktifkan Gemini

Tempel key dari Google AI Studio ke file `.env` di folder utama proyek, pada
baris berikut:

```dotenv
GEMINI_API_KEY=API_KEY_ANDA
```

File `.env` sudah diabaikan Git. Jika belum ada, salin `.env.example` menjadi
`.env`, lalu isi nilainya. Jalankan ulang aplikasi setelah mengubah key.

Peringatan: `.env` disertakan sebagai aset aplikasi saat build, sehingga key
tetap dapat diekstrak dari APK. Cara ini hanya cocok untuk uji lokal/pribadi.
Untuk distribusi publik gunakan backend/proxy yang menyimpan key, batasi key
hanya ke Gemini API, dan tetapkan kuota.

Riwayat chat juga tersimpan di perangkat dan ikut dikirim ke Gemini sebagai
konteks percakapan terbaru. Gunakan tombol hapus riwayat pada halaman EcoBot
untuk menghapusnya.

## Skenario uji manual

1. **Jawaban benar:** mulai bermain, pilih tong yang cocok atau seret sampah ke
   tongnya. Pastikan kartu “Anda benar!”, penjelasan, skor bertambah 10, dan
   tombol “Lanjut” muncul.
2. **Jawaban salah lalu coba lagi:** pilih tong yang tidak cocok. Pastikan
   sampah tetap tampil, tong tersebut bertanda “Bukan di sini”, jawaban benar
   tidak dibocorkan, dan “Coba lagi” mengaktifkan pemilihan ulang.
3. **Selesaikan 10 sampah:** jawab dan lanjutkan sampai akhir. Pastikan halaman
   hasil menunjukkan skor, jumlah dari 10, sampah yang paling sering tertukar
   (jika ada), dan tong yang benar. Main lagi untuk memastikan ronde baru dimulai.
4. **Pertanyaan EcoBot dikenali:** buka EcoBot dan kirim “Kertas berminyak masuk
   mana?”. Pastikan jawaban menjelaskan tong residu dan mengingatkan aturan lokal.
5. **Pertanyaan di luar topik:** kirim pertanyaan yang tidak terkait sampah.
   Pastikan EcoBot membatasi topik dengan sopan dan memberi contoh pertanyaan.
