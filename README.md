# Kawan Kursor 1.6.0

Hewan kecil yang mengejar kursor: kodok, kapibara, walrus, lobster air tawar. Ukuran dan warnanya bisa diubah.

Bentuknya 3D dengan garis tepi putih, digambar langsung oleh shader tanpa file model. Kodok merangkak, melompat, dan berenang; kapibara berjalan, berlari, lalu menguap dan tidur kalau kursornya diam. Keduanya bisa menghadap ke segala arah, sedangkan walrus dan lobster menghadap ke samping. Di halaman web dan ekstensi, tiap hewan punya mainan (teratai, bebek, kerang, atau bola) yang bisa digeser, dilempar, atau diketuk supaya dikejar dan dimainkan. Riwayat perubahan ada di [CHANGELOG.md](CHANGELOG.md).

Unduh file untuk platform Anda di [Releases](https://github.com/antsf/kawan-kursor/releases). Tiap platform dirilis terpisah: `ekstensi-v…` untuk browser, `mac-v…` untuk Mac, `windows-v…` untuk Windows, dan `linux-v…` untuk Linux (versi 1.4.0 ke bawah masih satu rilis, `v1.4.0`). Atau buka `index.html` di browser untuk versi halaman web.

**Browser (Chrome, Edge, Brave, dan browser berbasis Chromium lain)**
1. Buka zip `kawan-kursor-ekstensi.zip` dan simpan foldernya di tempat tetap.
2. Buka `chrome://extensions`, nyalakan Mode pengembang, klik "Muat yang belum dikemas", pilih folder itu.
3. Muat ulang tab yang sudah terbuka. Pilih karakter, ukuran, dan warna dari ikon ekstensi.

Untuk memperbarui: ganti isi folder itu dengan versi baru, klik tombol muat ulang pada Kawan Kursor di `chrome://extensions`, lalu muat ulang tab yang sudah terbuka. Kalau foldernya dipindah, hapus ekstensinya dan muat lagi dari tempat baru.

**Mac (macOS 12 ke atas)**
1. Buka zip `kawan-kursor-mac.zip`, pindahkan "Kawan Kursor" ke folder Aplikasi, lalu buka.
2. Jika macOS menolak karena pengembang tidak dikenal: Pengaturan Sistem > Privasi & Keamanan > Tetap Buka.
3. Pilih karakter, ukuran, dan warna dari ikon di menu bar.

**Windows (10 dan 11)**
1. Jalankan `kawan-kursor-windows-instal.exe`. Jika SmartScreen memperingatkan, klik "Info selengkapnya", lalu "Tetap jalankan": aplikasinya belum bertanda tangan.
2. Pilih karakter, ukuran, dan warna dari ikon di tray.

**Linux (64-bit, Ubuntu 22.04, Debian 12, Fedora 38, atau yang lebih baru)**
1. Pasang paketnya dari folder unduhan: `sudo apt install ./kawan-kursor-linux.deb` untuk Ubuntu dan Debian, atau `sudo dnf install ./kawan-kursor-linux.rpm` untuk Fedora.
2. Buka "Kawan Kursor" dari menu aplikasi. Pengaturannya ada di ikon tray; kalau desktop Anda tidak punya tray (misalnya GNOME bawaan), buka aplikasinya sekali lagi.
3. Pada sesi Wayland, hewan hanya mengikuti kursor saat kursor berada di atas aplikasi X11. Pakai sesi X11, atau ekstensi browser di atas.

Yang dibaca hanya posisi, klik, dan gulir kursor. Tidak ada ketikan atau isi halaman yang dibaca, dan tidak ada data yang dikirim.

Membangun ulang ekstensi dan versi Mac: `./build.sh` (butuh macOS, Xcode Command Line Tools, dan Python 3). Versi Windows dan Linux: `npm install` lalu `npm run build` di folder `tauri` (butuh Node.js, Rust, dan [alat bawaan Tauri](https://tauri.app/start/prerequisites/)); hasilnya di `tauri/target/release/bundle`.

## Kontribusi dan lisensi

Kawan Kursor adalah proyek open source dengan [lisensi MIT](LICENSE). Cara ikut mengembangkannya ada di [CONTRIBUTING.md](CONTRIBUTING.md).
