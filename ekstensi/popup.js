const NAMA = ['Kodok', 'Kapibara', 'Lobster', 'Walrus'];
const TINTS = [['Hijau', '#7ccf4e'], ['Toska', '#35c2b0'], ['Biru', '#4f9df5'], ['Ungu', '#ab8cf2'], ['Merah muda', '#ff9fbf'], ['Merah', '#ef5b5b'], ['Jingga', '#ff9a3d'], ['Kuning', '#ffd145'], ['Abu-abu', '#a9b4bd'], ['Cokelat', '#c08a5a']];
const $ = id => document.getElementById(id);
let s = {aktif: true, karakter: 0, ukuran: 1, warna: {}}; // warna: one colour per character
const simpan = window.simpanan ?? chrome.storage.local; // the desktop app brings its own

function show() {
  const hex = s.warna[s.karakter] ?? '';
  $('aktif').checked = s.aktif; $('nama').textContent = NAMA[s.karakter]; $('ukuran').value = s.ukuran * 100; $('persen').textContent = Math.round(s.ukuran * 100) + '%';
  [...$('pilih').children].forEach((b, i) => b.setAttribute('aria-pressed', i === s.karakter));
  for (const b of $('warna').children) b.setAttribute('aria-pressed', b.dataset.hex === hex);
  $('bebas').value = hex || '#7ccf4e';
}
const save = change => { Object.assign(s, change); simpan.set(change); show(); };
const paint = hex => save({warna: {...s.warna, [s.karakter]: hex}});

NAMA.forEach((nama, i) => {
  const b = document.createElement('button'), img = new Image(); img.src = `gambar/${i}.png`; img.alt = nama; b.title = nama;
  b.append(img); b.onclick = () => save({karakter: i, aktif: true}); $('pilih').append(b);
});
for (const [nama, hex] of [...TINTS, ['Warna asli', '']]) {
  const b = document.createElement('button'); b.dataset.hex = hex; b.title = nama; b.setAttribute('aria-label', nama);
  if (hex) b.style.setProperty('--c', hex); else b.textContent = 'Asli';
  b.onclick = () => paint(hex); $('warna').append(b);
}
$('aktif').onchange = e => save({aktif: e.target.checked});
$('ukuran').oninput = e => save({ukuran: e.target.value / 100});
$('bebas').onchange = e => paint(e.target.value);
simpan.get(s).then(saved => { s = saved; if (!NAMA[s.karakter]) s.karakter = 0; show(); });
