# Berkontribusi

Laporan bug, ide, dan pull request diterima. Untuk perubahan besar, misalnya karakter baru, buka issue dulu supaya arahnya disepakati.

## Alur
1. Fork repo ini, atau buat branch baru kalau Anda kolaborator. `main` hanya berubah lewat pull request.
2. Ubah sumbernya: `index.html`, `ekstensi/`, atau `mac/`. Jangan mengedit `dist/`, karena isinya dibuat ulang oleh build.
3. Buka pull request. Jelaskan apa yang berubah dan apa yang sudah dicek, dan sertakan gambar kalau tampilannya berubah.

## Build
`./build.sh` membuat ekstensi dan aplikasi Mac di `dist/`. Perlu macOS, Xcode Command Line Tools, dan Python 3. Untuk mengubah karakter saja, cukup buka `index.html` di browser.

## Yang perlu dicek
- Semua gerakan keempat karakter di `index.html#lembar`.
- Berjalan ke empat arah, berbalik, tidur, dan bangun.
- Ekstensi atau aplikasi Mac, kalau bagian itu ikut berubah.

Struktur kode dan cara kerja 3D dijelaskan di [CLAUDE.md](CLAUDE.md).

## Lisensi
Kontribusi Anda dilisensikan dengan [MIT](LICENSE), sama seperti proyek ini. Kirim hanya kode dan gambar yang Anda buat sendiri atau yang lisensinya mengizinkan.
