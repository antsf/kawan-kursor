# Kawan Kursor 1.5.0

Hewan kecil yang mengejar kursor: kodok, kapibara, walrus, lobster air tawar. Ukuran dan warnanya bisa diubah.

Bentuknya 3D dengan garis tepi putih, digambar langsung oleh shader tanpa file model. Kodok merangkak, melompat, dan berenang; kapibara berjalan, berlari, lalu menguap dan tidur kalau kursornya diam. Keduanya bisa menghadap ke segala arah, sedangkan walrus dan lobster menghadap ke samping. Di halaman web dan ekstensi, tiap hewan punya mainan (teratai, bebek, kerang, atau bola) yang bisa digeser, dilempar, atau diketuk supaya dikejar dan dimainkan. Riwayat perubahan ada di [CHANGELOG.md](CHANGELOG.md).

Unduh zip untuk platform Anda di [Releases](https://github.com/antsf/kawan-kursor/releases). Tiap platform dirilis terpisah: `ekstensi-v…` untuk browser dan `mac-v…` untuk Mac (versi 1.4.0 ke bawah masih satu rilis, `v1.4.0`). Atau buka `index.html` di browser untuk versi halaman web.

**Browser (Chrome, Edge, Brave, dan browser berbasis Chromium lain)**
1. Buka zip `kawan-kursor-ekstensi.zip` dan simpan foldernya di tempat tetap.
2. Buka `chrome://extensions`, nyalakan Mode pengembang, klik "Muat yang belum dikemas", pilih folder itu.
3. Muat ulang tab yang sudah terbuka. Pilih karakter, ukuran, dan warna dari ikon ekstensi.

Untuk memperbarui: ganti isi folder itu dengan versi baru, klik tombol muat ulang pada Kawan Kursor di `chrome://extensions`, lalu muat ulang tab yang sudah terbuka. Kalau foldernya dipindah, hapus ekstensinya dan muat lagi dari tempat baru.

**Mac (macOS 12 ke atas)**
1. Buka zip `kawan-kursor-mac.zip`, pindahkan "Kawan Kursor" ke folder Aplikasi, lalu buka.
2. Jika macOS menolak karena pengembang tidak dikenal: Pengaturan Sistem > Privasi & Keamanan > Tetap Buka.
3. Pilih karakter, ukuran, dan warna dari ikon di menu bar.

Yang dibaca hanya posisi, klik, dan gulir kursor. Tidak ada ketikan atau isi halaman yang dibaca, dan tidak ada data yang dikirim.

Membangun ulang: `./build.sh` (butuh Xcode Command Line Tools dan Python 3).

## Kontribusi dan lisensi

Kawan Kursor adalah proyek open source dengan [lisensi MIT](LICENSE). Cara ikut mengembangkannya ada di [CONTRIBUTING.md](CONTRIBUTING.md).
