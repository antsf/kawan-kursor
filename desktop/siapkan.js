// Builds app/ from ../index.html and ../ekstensi, like build.sh does. The result is also a loadable browser extension. The Tauri app passes its own folder.
const fs = require('fs'), path = require('path');
const root = path.join(__dirname, '..'), out = path.join(__dirname, process.argv[2] ?? 'app');
fs.rmSync(out, {recursive: true, force: true});
fs.cpSync(path.join(root, 'ekstensi'), out, {recursive: true});
const s = fs.readFileSync(path.join(root, 'index.html'), 'utf8').replace(/<link rel="stylesheet" href="https:\/\/fonts[^>]*>\r?\n/, ''); // no network requests
const a = s.lastIndexOf('<script>'), b = s.lastIndexOf('</script>');
if (a < 0 || b < a) throw new Error('index.html: <script> tidak ditemukan');
fs.writeFileSync(path.join(out, 'overlay.js'), s.slice(a + 8, b));
fs.writeFileSync(path.join(out, 'overlay.html'), s.slice(0, a) + '<script src="overlay.js">' + s.slice(b));
