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

**Windows dan Linux (dijalankan dari kode sumber; Linux belum diuji)**
1. Pasang [Node.js](https://nodejs.org) 22.12 ke atas, lalu di folder ini:
   ```
   cd desktop
   npm install
   npm start
   ```
   `npm start` pertama kali mengunduh Electron, jadi butuh internet.
2. Pilih karakter, ukuran, dan warna dari ikon di tray. Jika desktop Linux Anda tidak punya tray (misalnya GNOME bawaan), jalankan aplikasinya sekali lagi untuk membuka pengaturan.
3. Di Linux Wayland, aplikasi berjalan lewat XWayland: hewan hanya mengikuti kursor saat kursor berada di atas aplikasi X11. Pakai sesi X11, atau ekstensi browser di atas.

Yang dibaca hanya posisi, klik, dan gulir kursor. Tidak ada ketikan atau isi halaman yang dibaca, dan tidak ada data yang dikirim.

Di Windows dan Linux, klik dan gulir dibaca lewat pustaka `uiohook-napi`. Pustaka itu juga menerima kejadian papan ketik dari sistem, tetapi aplikasi ini tidak mendengarkan atau menyimpannya.

Membangun ulang ekstensi dan versi Mac: `./build.sh` (butuh macOS, Xcode Command Line Tools, dan Python 3). Versi desktop: `npm run build:win` di Windows atau `npm run build:linux` di Linux, dari folder `desktop`; hasilnya di `dist/desktop`. `npm run siapkan` hanya membuat `desktop/app`, yang juga bisa dimuat langsung sebagai ekstensi browser.

## Kontribusi dan lisensi

Kawan Kursor adalah proyek open source dengan [lisensi MIT](LICENSE). Cara ikut mengembangkannya ada di [CONTRIBUTING.md](CONTRIBUTING.md).
