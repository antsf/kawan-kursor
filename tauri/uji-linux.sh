#!/bin/sh
# Smoke test for the installed Linux app on a virtual X screen: it appears, is see-through and click-through, and opens its settings.
set -eu
out=$1
openbox 2>/dev/null & picom --backend xrender 2>/dev/null & sleep 2
hsetroot -solid '#8899aa' # unlike xsetroot, this tells picom what the wallpaper is
stdbuf -oL xev -geometry 300x200+900+500 -event button > "$out/klik.txt" & sleep 2 # line by line, or the clicks are still in its buffer when they are counted
clicks() { grep -c ButtonPress "$out/klik.txt" || true; }
under() { eval "$(xdotool getmouselocation --shell)"; echo "::notice::di bawah kursor $X,$Y: $(xwininfo -id "$WINDOW" | grep 'Window id')"; }
xdotool mousemove 1000 600; sleep .5; under; xdotool click 1; sleep .5; awal=$(clicks); echo "klik sebelum aplikasi dibuka: $awal"
xdotool mousemove 100 100; sleep .5
import -window root "$out/layar-0.png"
kawan-kursor 2> "$out/galat.txt" & app=$!
sleep 12
for i in $(seq 20); do xdotool mousemove $((300 + i * 15)) $((300 + i * 5)); sleep .05; done
sleep 4; import -window root "$out/layar-1.png"
xdotool click 1; sleep .25; import -window root "$out/layar-2.png"
xdotool mousemove 1000 600; sleep .5; under; xdotool click 1; sleep .2; xdotool click 4; sleep 1; tembus=$(($(clicks) - awal))
cat > "$out/bentuk.py" <<'PY'
import sys
from Xlib import display
from Xlib.ext import shape
d = display.Display(); root = d.screen().root; say = []
def walk(w, path=''):
    try:
        g, n = w.get_geometry(), w.get_wm_name()
        if g.width >= 1000 and w.get_attributes().map_state == 2:
            r = [(q.x, q.y, q.width, q.height) for q in w.shape_get_rectangles(shape.SK.Input).rectangles]
            say.append(f'{path}{w.id:#x} {n} {g.width}x{g.height}+{g.x}+{g.y} klik={r[:3]}')
        for c in w.query_tree().children: walk(c, path + '>')
    except Exception as e: say.append(f'{path}{w.id:#x} {e!r}')
for c in root.query_tree().children: walk(c)
print('::notice::' + sys.argv[1] + ' | ' + ' | '.join(say))
PY
python3 "$out/bentuk.py" openbox || true
xfwm4 --replace --compositor=off 2>/dev/null & sleep 4
xdotool mousemove 1001 601; sleep .5; under; python3 "$out/bentuk.py" xfwm4 || true
openbox --replace 2>/dev/null & sleep 3
xdotool mousemove 1000 600; sleep .5; under; python3 "$out/bentuk.py" 'openbox lagi' || true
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
s = [shot(n) for n in range(4)]
print('latar awal', tuple(s[0][:3])); print('hewan dan umpan:'); pet = changed(s[0], s[1])
green = sum(1 for i in pet if s[1][i * 3 + 1] > s[1][i * 3] * 1.15 and s[1][i * 3 + 1] > s[1][i * 3 + 2] * 1.5)
print('setelah klik:'); changed(s[1], s[2]); print('dengan pengaturan:'); popup = changed(s[2], s[3])
print(f'berubah {len(pet)} piksel, hijau {green}, jendela pengaturan {len(popup)}, klik tembus {clicks}')
bad = [m for ok, m in [(int(before) >= 1, 'Ujinya sendiri tidak bisa menghitung klik'), (alive == 'ya', 'Aplikasinya berhenti sendiri'), (green > 400, 'Kodoknya tidak terlihat'), (len(pet) < W * H * .05, 'Jendelanya tidak tembus pandang'),
    (clicks >= 2, 'Klik tidak sampai ke jendela di bawahnya'), (len(popup) > 60000, 'Jendela pengaturan tidak terbuka')] if not ok]
for m in bad: print('::error::' + m)
sys.exit(bool(bad))
PY
