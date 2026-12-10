#!/usr/bin/env bash
# tools/regress/typing.sh — never again: kawa-typing's screens measured, headless (tools/kit.sh, the real GPU, both moods),
# in the three windows 81x39 (Super+U's), 60x21 and 130x49 (S234.4: the Start screen, a lesson, the end's line):
#   · the Start screen: nothing but `day N of T`, a blank row and the Start key, the block centred on the 10 x 20 cell grid,
#     the two lines on one axis (their ink's middles 4 px apart at most: the nearest the 10 px cell allows)
#     ((cols - 15) / 2, (rows - 3) / 2); the digits strong, the words muted; the same screen again after Esc from a lesson
#   · a lesson: the heading's rule carries nothing but its beads (no speed, no clock, no bar); ten ring dots, a hand's five
#     each, on the pitch of 20 px x the multiple, one lit in the accent and only one; the text's left edge the line's
#   · the end: one line, muted, centred on the Start block's first row; then the Start screen
#   · typing at 120 wpm, recorded: no frame shows a tile of the text blank (each change a whole frame, mode 2026)
#   · a theme switch repaints the Start screen in the other mood's inks
#   bash tools/regress/typing.sh [KIT OPTION…]   (e.g. --tree /var/tmp/s234-kt2, or --bin bin --repo-art before an apply)
# Exit 0 held · 1 broken (said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-typing.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
printf '%s\n' 'Tea began as a medicine and grew into a beverage. In China, in the eighth century, it entered the realm of poetry as one of the polite amusements.' >"$out/text"
printf '%s' 'tea began as a medicine and grew' >"$out/short"
cat >"$out/play.sh" <<PLAY
export XDG_STATE_HOME=\$HOME/.local/state
mkdir -p "\$XDG_STATE_HOME/fedokawaii/typing"
echo '{"baseline":40}' >"\$XDG_STATE_HOME/fedokawaii/typing/progress.json"
up() { local _; for _ in \$(seq 150); do [[ -s "$out/up" ]] && break; nap 0.1; done; nap 0.5; }   # (its first frame, however loaded the PC)
for size in 81x39 60x21 130x49; do
  footclient -a float -T typing -W \$size -- kawa-typing >/dev/null 2>>"\$KIT_OUT/err.log" &
  nap 3
  shot start-\$size
  key Return; nap 2.5
  wtype -s 300 -- f          # (right or wrong: the key-cap over the finger goes for 0.9 s)
  nap 0.45
  shot lesson-\$size
  key Escape; nap 0.6
  shot back-\$size
  key Escape; nap 0.5
done
footclient -a float -T typing -W 81x39 -- kawa-typing "$out/short" >/dev/null 2>>"\$KIT_OUT/err.log" &
nap 3
wtype -s 300 -d 40 -- 'tea began as a medicine and grew'
nap 0.3
shot end
nap 2.2
shot after-end
key Escape; nap 0.5
rm -f "$out/up"
footclient -a float -T typing -W 81x39 -- kawa-typing --trace "$out/up" "$out/text" >/dev/null 2>>"\$KIT_OUT/err.log" &
up
wf-recorder -y -c ffv1 -f "$out/rec-\$(basename "\$KIT_OUT").mkv" >/dev/null 2>&1 & rec=\$!
nap 0.6
wtype -s 300 -d 100 -- "Tea began as a medicine and grew into a"
nap 0.2
kill -INT \$rec; wait \$rec 2>/dev/null
key Escape; nap 0.4; key Escape; nap 0.5
footclient -a float -T typing -W 81x39 -- kawa-typing >/dev/null 2>>"\$KIT_OUT/err.log" &
nap 3
kawa-theme \$( [[ "\$KIT_OUT" == */dark ]] && echo light || echo dark ) >/dev/null 2>&1
nap 1.6
shot switched
PLAY
fail=0
for th in dark light; do
  bash "$here/../kit.sh" --theme "$th" "$@" --out "$out/$th" --play "$out/play.sh" --time 120 play >"$out/kit-$th.log" 2>&1 \
    || { echo "typing: the kit failed: $(tail -n 2 "$out/kit-$th.log")" >&2; exit 2; }
  [[ -s $out/$th/err.log ]] && { echo "typing ($th): it said: $(tail -n 3 "$out/$th/err.log")" >&2; fail=1; }
  python3 -I - "$out/$th" "$th" "$here/../.." "$out/rec-$th.mkv" <<'EOF' || fail=1
import subprocess, sys
from PIL import Image
d, th, repo, rec = sys.argv[1:5]
inks, other = {}, {}
for line in open(repo + '/configs/home/.local/lib/fedokawaii/kawatype/inks.txt'):
    if not line.startswith('#'):
        t, a, b = line.split()
        da, li = tuple(int(a[i:i + 2], 16) for i in (0, 2, 4)), tuple(int(b[i:i + 2], 16) for i in (0, 2, 4))
        inks[t], other[t] = (da, li) if th == 'dark' else (li, da)
bad = 0


def no(*a):
    global bad
    bad += 1
    print(f'typing ({th}):', *a, file=sys.stderr)


def near(a, b, tol=2):
    return all(abs(x - y) <= tol for x, y in zip(a, b))


class Shot:
    """a shot of the floating window: its hairline found walking out from the middle, the cell grid from it (the text area
    starts 20 px in from the pixel inside the hairline), and the ink inside"""

    def __init__(self, name):
        self.im = Image.open(f'{d}/{name}.png').convert('RGB')
        self.px = self.im.load()
        W, H = self.im.size
        g = inks['ground']

        def edge(x, y, dx, dy):
            while near(self.px[x, y], g, 3):
                x, y = x + dx, y + dy
            return x if dx else y

        def mode(v):       # (the middle's own columns and rows may hold ink: the edge at several, the commonest)
            return max(set(v), key=v.count)
        cx, cy = W // 2, H // 2
        self.left = mode([edge(cx - 120 + i, cy - 60 + j, -1, 0) for i in (0, 10) for j in (0, 60, 120)])
        self.right = mode([edge(cx + 120 + i, cy - 60 + j, 1, 0) for i in (0, 10) for j in (0, 60, 120)])
        self.top = mode([edge(cx - 150 + i, cy - 100, 0, -1) for i in (0, 10, 20, 30)])
        self.bottom = mode([edge(cx - 150 + i, cy + 100, 0, 1) for i in (0, 10, 20, 30)])
        self.ox, self.oy = self.left + 21, self.top + 21
        self.cols, self.rows = (self.right - self.left - 40) // 10, (self.bottom - self.top - 40) // 20

    def ink(self, x0, y0, x1, y1, tokens=None):
        """the pixels in the box that are not the ground (or those near one of the tokens' inks)"""
        out = []
        for y in range(y0, y1):
            for x in range(x0, x1):
                p = self.px[x, y]
                if tokens is None:
                    if not near(p, inks['ground'], 12):
                        out.append((x, y))
                elif any(near(p, inks[t], 3) for t in tokens):
                    out.append((x, y))
        return out

    def inside(self):
        return self.left + 12, self.top + 12, self.right - 12, self.bottom - 12      # (the hairline's corner marks are out of it)

    @staticmethod
    def bbox(pts):
        return (min(p[0] for p in pts), min(p[1] for p in pts), max(p[0] for p in pts), max(p[1] for p in pts)) if pts else None

    def groups(self):
        """the runs of pixel rows holding ink: [(first, last)]"""
        x0, y0, x1, y1 = self.inside()
        rows = [any(not near(self.px[x, y], inks['ground'], 12) for x in range(x0, x1)) for y in range(y0, y1)]
        out, start = [], None
        for i, on in enumerate(rows + [False]):
            if on and start is None:
                start = i
            elif not on and start is not None:
                out.append((y0 + start, y0 + i - 1))
                start = None
        return out


def start_screen(name, size):
    cols, rows = map(int, size.split('x'))
    s = Shot(name)
    if (s.cols, s.rows) != (cols, rows):
        no(name, f'the window measures {s.cols}x{s.rows} cells, want {size}')
        return
    x, y = (cols - 15) // 2, (rows - 3) // 2
    b = s.bbox(s.ink(*s.inside()))
    if not b:
        no(name, 'nothing on the screen')
        return
    if not (s.ox + x * 10 <= b[0] <= s.ox + x * 10 + 8):
        no(name, f'the block starts {b[0] - s.ox - x * 10} px from its column {x} (the key\'s frame: 7, the tile\'s air)')
    rows_ink = [s.bbox(s.ink(s.ox, s.oy + r * 20, s.ox + cols * 10, s.oy + r * 20 + 20)) for r in (y, y + 2)]
    if all(rows_ink):
        m0, m1 = ((r[0] + r[2]) / 2 for r in rows_ink)
        if abs(m0 - m1) > 4:
            no(name, f'day N of T\'s ink is centred {m0 - m1:+.1f} px from the key\'s: one axis: the nearest cell, 4 px at most')
    if not (s.oy + y * 20 <= b[1] <= s.oy + y * 20 + 10):
        no(name, f'the block starts {b[1] - s.oy - y * 20} px from its row {y}')
    if b[3] >= s.oy + (y + 3) * 20 or b[2] >= s.ox + (x + 15) * 10:
        no(name, f'ink outside the block: the box ends at {b[2] - s.ox},{b[3] - s.oy}')
    if b[2] < s.ox + (x + 13) * 10:
        no(name, 'the block is not as wide as day N of T and the key line')
    if len(s.groups()) != 2:
        no(name, f'{len(s.groups())} rows of ink, want the line and the key line')
    if not s.ink(s.ox, s.oy + y * 20, s.ox + cols * 10, s.oy + y * 20 + 20, ('strong',)):
        no(name, 'day N of T: no strong digits')
    if not s.ink(s.ox, s.oy + (y + 2) * 20, s.ox + cols * 10, s.oy + (y + 3) * 20, ('muted',)):
        no(name, 'the Start key: no muted ink')
    if abs((b[0] + b[2]) / 2 - (s.left + s.right) / 2) > 10:
        no(name, f'the block is {(b[0] + b[2]) / 2 - (s.left + s.right) / 2:.0f} px off the window\'s middle')


for size in ('81x39', '60x21', '130x49'):
    start_screen(f'start-{size}', size)
    start_screen(f'back-{size}', size)
    # a lesson: the heading holds its beads and nothing else; the ten dots on their pitch; one lit
    s = Shot(f'lesson-{size}')
    cols, rows = map(int, size.split('x'))
    k = 1 if size == '60x21' else 2
    x0 = (cols - -(-304 * k // 10)) // 2
    head = s.ink(s.ox, s.oy + 20, s.ox + cols * 10, s.oy + 40, ('muted', 'strong', 'accent', 'text', 'accent_text'))
    title_end = s.ox + (x0 + 3 + len('meet f and j') + 1) * 10
    if [p for p in head if p[0] > title_end]:
        no(size, 'something on the heading beside its title: a speed, a clock or a bar')
    groups = s.groups()
    if len(groups) < 3:
        no(size, f'a lesson of {len(groups)} rows of ink, want the heading, the text, the dots')
        continue
    dots = groups[-1]
    pts = s.ink(s.ox, dots[0], s.ox + cols * 10, dots[1] + 1, ('muted', 'accent'))
    xs = sorted({p[0] for p in pts})
    clusters, cur = [], [xs[0]]
    for v in xs[1:]:
        if v - cur[-1] > k:
            clusters.append(cur)
            cur = [v]
        else:
            cur.append(v)
    clusters.append(cur)
    if len(clusters) != 10:
        no(size, f'{len(clusters)} dots, want ten')
    else:
        pitch = {clusters[i + 1][0] - clusters[i][0] for i in range(9)}
        if pitch != {20 * k}:
            no(size, f'the dots on pitches {sorted(pitch)}, want {20 * k}')
        if clusters[0][0] != s.ox + x0 * 10 + (45 - 2) * k:
            no(size, f'the first dot at {clusters[0][0] - s.ox - x0 * 10}, want {(45 - 2) * k} from the column')
        lit = [c for c in clusters if any(near(s.px[x, y], inks['accent'], 3) for x in c for y in range(dots[0], dots[1] + 1))]
        if len(lit) != 1:
            no(size, f'{len(lit)} dots lit, want the next key\'s finger alone')
    text = groups[1]
    pts = s.ink(s.ox, text[0], s.ox + cols * 10, text[1] + 1)
    lead = min(p[0] for p in pts) - (s.ox + x0 * 10)
    if not 0 <= lead <= 3 * k:
        no(size, f'the text starts {lead} px from the line\'s edge')

# the end: one line in muted, in the Start block's first row, centred; then the Start screen again
s = Shot('end')
words = 'well typed. see you tomorrow.'
x, y = (81 - len(words)) // 2, (39 - 3) // 2
b = s.bbox(s.ink(*s.inside()))
if not b:
    no('the end: nothing on the screen')
else:
    if not (s.ox + x * 10 <= b[0] <= s.ox + x * 10 + 5) or not (s.oy + y * 20 <= b[1] <= s.oy + y * 20 + 10) or b[3] >= s.oy + (y + 1) * 20:
        no(f'the end\'s line is not on row {y} from column {x}: {b[0] - s.ox},{b[1] - s.oy}..{b[2] - s.ox},{b[3] - s.oy}')
    if len(s.groups()) != 1:
        no('the end holds more than its one line')
    if s.ink(*s.inside(), ('strong', 'accent', 'accent_text')):
        no('the end\'s line is not muted')
start_screen('after-end', '81x39')

# a theme switch repaints the Start screen in the other mood's inks
s = Shot('switched')
if not any(near(s.px[a, b], other['muted'], 3) for a in range(s.left + 12, s.right - 12) for b in range(s.top + 12, s.bottom - 12, 2)):
    no('the theme changed: the Start screen kept the old mood')

# every recorded frame: a tile blank for a frame is a square all ground, between two frames that have it inked
# (the box: the lesson's text rows, from the shot of the same size)
s = Shot('lesson-81x39')
g = s.groups()
x, y1 = s.ox + (81 - 61) // 2 * 10 - 10, g[1][0] - 10
W, H = 640, 200
p = subprocess.Popen(['ffmpeg', '-v', 'error', '-i', rec, '-fps_mode', 'passthrough', '-vf', f'crop={W}:{H}:{x}:{y1},format=rgb24', '-f', 'rawvideo', '-'], stdout=subprocess.PIPE)
tw, th_ = 64, 60
frames = []
gr = inks['ground']
while True:
    b = p.stdout.read(W * H * 3)
    if len(b) < W * H * 3:
        break
    tiles = []
    for j in range(0, H - th_ + 1, th_):
        for i in range(0, W - tw + 1, tw):
            n = 0
            for yy in range(j, j + th_, 4):
                o = (yy * W + i) * 3
                row = b[o:o + tw * 3]
                for q in range(0, tw * 3, 12):
                    if abs(row[q] - gr[0]) > 6 or abs(row[q + 1] - gr[1]) > 6:
                        n += 1
            tiles.append(n)
    frames.append(tiles)
flash = 0
for a, b, c in zip(frames, frames[1:], frames[2:]):
    for ta, tb, tc in zip(a, b, c):
        if tb < min(ta, tc) * 0.4 and min(ta, tc) > 40:
            flash += 1
if len(frames) < 20:
    no(f'only {len(frames)} frames recorded')
if flash:
    no(f'{flash} tiles blank for a frame while typing, of {len(frames)} frames')
sys.exit(1 if bad else 0)
EOF
done
((fail)) || echo "typing: held in both moods"
exit "$fail"
