# Changelog

Versi mengikuti [SemVer](https://semver.org/lang/id/). `CFBundleVersion` di aplikasi Mac naik satu di setiap versi.

## 1.6.0 - 2027-01-02

### Ditambahkan
- Aplikasi untuk Windows dan Linux. File instal Windows sekitar 1,4 MB, karena memakai mesin browser yang sudah ada di sistem. Pengaturannya dibuka dari ikon di tray, atau dengan menjalankan aplikasinya sekali lagi.

### Diperbaiki
- Semua aplikasi dan ekstensi: pemakaian CPU jauh lebih rendah, terutama saat hewan tidur. Sebelumnya hewan yang tidur tetap digambar 60 kali per detik, dan seluruh layar digambar ulang di setiap frame.

### Masalah yang diketahui
- Linux: pada sesi Wayland, hewan hanya mengikuti kursor saat kursor berada di atas aplikasi X11.

## 1.5.0 - 2026-12-28

### Ditambahkan
- Ekstensi: teratai, bebek, kerang, dan bola kini muncul di halaman web. Geser atau lempar sesuka hati; diketuk, hewannya langsung mengejar dan memainkannya.
- Lisensi MIT dan panduan kontribusi. Kawan Kursor kini open source.

### Diubah
- Semua karakter: permukaan lebih sederhana, garis tepi putih, mata dan proporsi baru.
- Kodok: badan lebih panjang. Lompatannya kini jongkok, kaki terentang, melayang, lalu mendarat dengan tangan dulu. Cara merangkak dan berenang juga baru.
- Kapibara: dibentuk ulang dari foto hewan aslinya, dengan bulu halus. Jeruk di kepalanya dihapus.
- Kodok dan kapibara bisa menghadap ke segala arah dan berputar dulu sebelum bergerak.
- Gerakan mulai dan berhenti perlahan, kaki menapak tanpa meluncur, dan kedipan memakai kelopak mata.
- Kapibara duduk, menguap, dan rebah sebelum tidur, lalu meregangkan badan saat bangun.
- Animasi saat diam naik dari sekitar 20 ke 30 fps.
- Ikon karakter dan aplikasi mengikuti bentuk baru.
- Cara bermain lebih alami: hewan mengejar, menyenggol mainannya, lalu kodok bersantai di teratai, kapibara duduk dengan bebek di kepala, lobster membuka kerang sampai kaget, dan walrus menyeimbangkan bola di hidung. Selancar, parade anak bebek, dan juggling mutiara dihapus.
- Umpan dan mainan kini membesar dan mengecil mengikuti ukuran hewannya.
- Lalat, cacing, dan ikan lebih realistis. Umpan kapibara berganti dari semangka menjadi jeruk.

### Diperbaiki
- Ekstensi: error `postMessage` karena posisi kursor dikirim sebelum bingkainya selesai dimuat.
- Ekstensi: error `Extension context invalidated` di tab lama setelah ekstensi dimuat ulang.

## 1.4.0 - 2026-12-27

- Karakter, mainan, dan umpan digambar 3D. Gambar 2D tetap dipakai kalau WebGL2 tidak tersedia.
- Rilis publik pertama di GitHub.
