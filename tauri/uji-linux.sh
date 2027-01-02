#!/bin/sh
# Smoke test for the installed Linux app on a virtual X screen: it appears, is see-through and click-through, and opens its settings.
set -eu
out=$1
openbox & picom --backend xrender & sleep 2
xsetroot -solid '#8899aa'
xev -geometry 300x200+900+500 -event button > "$out/klik.txt" & sleep 1
kawan-kursor 2> "$out/galat.txt" & app=$!
sleep 12
for i in $(seq 20); do xdotool mousemove $((300 + i * 15)) $((300 + i * 5)); sleep .05; done
sleep 4; import -window root "$out/layar-1.png"
xdotool click 1; sleep .25; import -window root "$out/layar-2.png"
xdotool mousemove 1000 600 click 1 click 4; sleep 2
kawan-kursor || true; sleep 5; import -window root "$out/layar-3.png"
kill -0 $app || { echo "Aplikasinya berhenti sendiri"; cat "$out/galat.txt"; exit 1; }
cat "$out/galat.txt"
hijau=$(convert "$out/layar-1.png" -fuzz 18% -fill white -opaque '#7ccf4e' -fill black +opaque white -format '%[fx:int(mean*w*h)]' info:)
latar=$(convert "$out/layar-1.png" -format '%[pixel:p{60,60}]' info:)
echo "piksel hijau: $hijau, latar: $latar"
[ "$hijau" -gt 400 ] || { echo "Kodoknya tidak terlihat"; exit 1; }
case "$latar" in *136,153,170*) ;; *) echo "Jendelanya tidak tembus pandang"; exit 1 ;; esac
grep -q ButtonPress "$out/klik.txt" || { echo "Klik tidak sampai ke jendela di bawahnya"; exit 1; }
