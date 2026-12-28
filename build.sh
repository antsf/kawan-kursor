#!/bin/sh
# Builds the browser extension and the Mac app from index.html into dist/.
set -eu
cd "$(dirname "$0")"
rm -rf dist; mkdir -p dist
cp -R ekstensi dist/kawan-kursor-ekstensi; cp LICENSE dist/kawan-kursor-ekstensi/
python3 - <<'PY'
import re
s = open('index.html').read()
# The character and colour lists live in three places; stop if they drift apart.
names, hexes = re.findall(r"\{name:'([^']+)'", s), re.findall(r'#\w{6}', re.search('const TINTS.*', s)[0])
for f in ('ekstensi/popup.js', 'mac/main.swift'):
    t = open(f).read(); at = [t.index(x) for x in names + hexes]; assert at == sorted(at), f
s = re.sub(r'<link rel="stylesheet" href="https://fonts[^>]*>\n', '', s)  # no network requests from the installed versions
a, b = s.rindex('<script>'), s.rindex('</script>')
d = 'dist/kawan-kursor-ekstensi/'
open(d + 'overlay.js', 'w').write(s[a + 8:b])
open(d + 'overlay.html', 'w').write(s[:a] + '<script src="overlay.js">' + s[b:])
PY
app="dist/Kawan Kursor.app/Contents"; mkdir -p "$app/MacOS" "$app/Resources" dist/ikon.iconset
cp mac/Info.plist "$app/"
cp LICENSE dist/kawan-kursor-ekstensi/overlay.* ekstensi/gambar/[0-3].png "$app/Resources/"
for n in 16 32 128 256; do sips -z $n $n ekstensi/gambar/ikon.png --out dist/ikon.iconset/icon_${n}x$n.png >/dev/null; done
iconutil -c icns dist/ikon.iconset -o "$app/Resources/ikon.icns"; rm -r dist/ikon.iconset
for arch in arm64 x86_64; do swiftc -O -swift-version 5 -target $arch-apple-macos12 mac/main.swift -o dist/$arch & done; wait
lipo -create dist/arm64 dist/x86_64 -output "$app/MacOS/KawanKursor"; rm dist/arm64 dist/x86_64
codesign --force --sign - "dist/Kawan Kursor.app"
(cd dist && ditto -c -k --keepParent "Kawan Kursor.app" kawan-kursor-mac.zip && ditto -c -k --keepParent kawan-kursor-ekstensi kawan-kursor-ekstensi.zip)
ls -lh dist
