#!/bin/sh
# Smoke test for the installed Linux app on a virtual X screen: it appears, is see-through and click-through, and opens its settings.
set -eu
out=$1
openbox 2>/dev/null & picom --backend xrender 2>/dev/null & sleep 2
hsetroot -solid '#8899aa' # unlike xsetroot, this tells picom what the wallpaper is
stdbuf -oL xev -geometry 300x200+900+500 -event button > "$out/klik.txt" & sleep 2 # line by line, or the clicks are still in its buffer when they are counted
clicks() { grep -c ButtonPress "$out/klik.txt" || true; }
under() { eval "$(xdotool getmouselocation --shell)"; echo "di bawah kursor $X,$Y: $(xwininfo -id "$WINDOW" | grep 'Window id')"; }
xdotool mousemove 1000 600; sleep .5; under; xdotool click 1; sleep .5; awal=$(clicks); echo "klik sebelum aplikasi dibuka: $awal"
xdotool mousemove 100 100; sleep .5
import -window root "$out/layar-0.png"
kawan-kursor 2> "$out/galat.txt" & app=$!
sleep 12
for i in $(seq 20); do xdotool mousemove $((300 + i * 15)) $((300 + i * 5)); sleep .05; done
sleep 4; import -window root "$out/layar-1.png"
xdotool click 1; sleep .25; import -window root "$out/layar-2.png"
xdotool mousemove 1000 600; sleep .5; under; xdotool click 1; sleep .2; xdotool click 4; sleep 1; tembus=$(($(clicks) - awal))
sleep 5; import -window root "$out/layar-4.png" # the click raised the other window; the frog has to be on top of it
kawan-kursor 2>> "$out/galat.txt" || true; sleep 5; import -window root "$out/layar-3.png"
hidup=ya; kill -0 $app || hidup=tidak
cat "$out/galat.txt"
python3 - "$out" $hidup $awal $tembus <<'PY'
import subprocess, sys
out, alive, before, clicks = sys.argv[1:]; clicks = int(clicks)
W, H = 1280, 800
def shot(n):
    d = subprocess.run(['convert', f'{out}/layar-{n}.png', '-depth', '8', 'rgb:-'], capture_output=True, check=True).stdout
    assert len(d) == W * H * 3, len(d); return d
def changed(a, b): # picture of what differs, and a small map of it for the log
    hit = [i for i in range(W * H) if max(abs(a[i * 3 + c] - b[i * 3 + c]) for c in range(3)) > 12]
    cells = {(i % W // 16, i // W // 32) for i in hit}
    print('\n'.join(''.join('#' if (x, y) in cells else '.' for x in range(W // 16)) for y in range(H // 32)))
    return hit
s = [shot(n) for n in range(5)]
print('latar awal', tuple(s[0][:3])); print('hewan dan umpan:'); pet = changed(s[0], s[1])
green = sum(1 for i in pet if s[1][i * 3 + 1] > s[1][i * 3] * 1.15 and s[1][i * 3 + 1] > s[1][i * 3 + 2] * 1.5)
print('setelah klik:'); changed(s[1], s[2]); print('dengan pengaturan:'); popup = changed(s[2], s[3])
over = sum(1 for y in range(490, 740) for x in range(900, 1200) for i in [(y * W + x) * 3] if s[4][i + 1] > s[4][i] * 1.15 and s[4][i + 1] > s[4][i + 2] * 1.5)
print(f'::notice::di atas jendela lain {over}, berubah {len(pet)} piksel, hijau {green}, jendela pengaturan {len(popup)}, klik tembus {clicks}')
bad = [m for ok, m in [(int(before) >= 1, 'Ujinya sendiri tidak bisa menghitung klik'), (alive == 'ya', 'Aplikasinya berhenti sendiri'), (green > 400, 'Kodoknya tidak terlihat'), (len(pet) < W * H * .05, 'Jendelanya tidak tembus pandang'),
    (clicks >= 2, 'Klik tidak sampai ke jendela di bawahnya'), (over > 200, 'Kodoknya tertutup jendela lain'), (len(popup) > 60000, 'Jendela pengaturan tidak terbuka')] if not ok]
for m in bad: print('::error::' + m)
sys.exit(bool(bad))
PY
