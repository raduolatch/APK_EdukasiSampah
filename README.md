# Pilah Sampah

Aplikasi edukasi pemilahan sampah menggunakan Flutter dan Material 3. Aplikasi
berjalan tanpa login atau backend; skor tertinggi saja yang disimpan di perangkat.

## Menjalankan

Pastikan Flutter SDK dan perangkat Android atau emulator tersedia, lalu jalankan:

```sh
flutter pub get
flutter run
```

Orientasi aplikasi dikunci ke portrait. Font DM Serif Display dan DM Sans
menggunakan `google_fonts`; sambungan internet mungkin dibutuhkan untuk memuat
font pertama kali.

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
