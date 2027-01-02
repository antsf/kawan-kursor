# Kawan Kursor: panduan untuk sesi AI

Hewan kecil yang mengejar kursor, dalam tiga bentuk: halaman web, ekstensi browser (Manifest V3), dan aplikasi menu bar Mac. Tanpa library dan tanpa file model.

## Struktur
- `index.html`: seluruh karakter, gerak, suara, dan latar. Ini sumber untuk ketiga bentuk.
- `ekstensi/`: `content.js` memasang bingkai tembus klik dan mengirim posisi kursor; `popup.*` untuk pengaturan.
- Bingkai ekstensi tembus klik. Hanya mainan yang bisa disentuh: `overlay.html#tempel-mainan` melaporkan posisinya, lalu `content.js` menaruh pegangan bundar tak terlihat di sana. `#tempel` saja (aplikasi Mac) berarti tanpa mainan.
- `mac/main.swift`: jendela tembus pandang berisi halaman yang sama.
- `desktop/`: aplikasi Electron untuk Windows dan Linux. `siapkan.js` membuat `desktop/app/` (tidak masuk git) dari `index.html` dan `ekstensi/`; jendela pengaturannya memakai `popup.html` yang sama.
- `dist/`: hasil build, tidak masuk git. Jangan diedit langsung.

## Build
`./build.sh` memecah `index.html` menjadi `overlay.html` dan `overlay.js`, lalu membuat aplikasi, ekstensi, dan kedua zip. `dist/` dihapus dan dibuat ulang setiap kali.

Daftar karakter dan warna ada di `index.html`, `ekstensi/popup.js`, dan `mac/main.swift`. Urutannya harus sama; build berhenti kalau berbeda.

## Cara kerja 3D di `index.html`
- `FRAG` adalah shader yang mencari permukaan dari daftar elipsoid (`m.ball`) dan tungkai (`m.limb`). Batasnya 72 bagian per model; lobster paling dekat ke batas itu.
- `frog3`, `capy3`, `wal3`, `lob3` menyusun model dari sebuah pose. Fungsi `frog`, `capy`, `wal`, `lob` adalah cadangan 2D saat WebGL2 tidak ada.
- Klip (`CLIPS`, `CAPY`, `LOB`, `WAL`) adalah fungsi waktu ke pose. `glide` menghaluskan pose, `tread` menjaga kaki tetap menapak.
- Permainan ada di `toyStep`: fase `chase`, `touch` (senggol, `TOUCH`), lalu `play` (klip `drag`). Mainan yang dibawa di kepala atau hidung ditempatkan lewat `hold`.
- `head` adalah arah badan di lantai: 0 ke kanan, PI/2 ke arah penonton. Dipakai kodok dan kapibara; walrus dan lobster masih memakai `dir`.
- Parameter ke-5 `m.ball` adalah jarak lebur. Bagian badan pertama perlu nilai sebesar bagian sesudahnya, kalau tidak muncul garis patah.

## Pelajaran
- Bentuk hewan dimulai dari foto aslinya. Rumus "kepala dan mata besar" membuat kapibara tidak mirip.
- Gerak tiap hewan dibuat terpisah, jangan memakai ulang gerak hewan lain.
- Di `content.js`, jangan mengirim pesan sebelum bingkai dimuat, dan berhenti kalau `chrome.runtime.id` sudah tidak ada.

## Sebelum selesai
Belum ada test suite; `index.html` hanya punya beberapa `console.assert`. Setelah mengubah bentuk atau gerak:
1. Lihat semua gerakan keempat karakter di `index.html#lembar`.
2. Coba berjalan ke empat arah, berbalik, tidur, dan bangun.
3. Jalankan `./build.sh`, lalu coba aplikasi dan ekstensinya.

## Versi
SemVer. Ubah bersamaan: `README.md`, `CHANGELOG.md`, `ekstensi/manifest.json`, `desktop/package.json`, `desktop/package-lock.json`, dan `mac/Info.plist` (`CFBundleShortVersionString`, dan `CFBundleVersion` naik satu).

## Rilis
Tiap platform dirilis terpisah lewat tag di `main`: `ekstensi-vX.Y.Z` atau `mac-vX.Y.Z`. `.github/workflows/rilis.yml` merakit di macOS, lalu menerbitkan rilis berisi zip platform itu saja, dengan catatan dari `CHANGELOG.md`. Tag harus sama dengan versi di `ekstensi/manifest.json` atau `mac/Info.plist`; kalau berbeda, rilisnya batal.

    git tag mac-v1.5.0 origin/main && git push origin mac-v1.5.0
