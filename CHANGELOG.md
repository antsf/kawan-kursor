# Changelog

Versi mengikuti [SemVer](https://semver.org/lang/id/). `CFBundleVersion` di aplikasi Mac naik satu di setiap versi.

## 1.5.0 - 2026-12-28

### Ditambahkan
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

### Diperbaiki
- Ekstensi: error `postMessage` karena posisi kursor dikirim sebelum bingkainya selesai dimuat.
- Ekstensi: error `Extension context invalidated` di tab lama setelah ekstensi dimuat ulang.

## 1.4.0 - 2026-12-27

- Karakter, mainan, dan umpan digambar 3D. Gambar 2D tetap dipakai kalau WebGL2 tidak tersedia.
- Rilis publik pertama di GitHub.
