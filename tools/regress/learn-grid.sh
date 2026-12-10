#!/usr/bin/env bash
# tools/regress/learn-grid.sh — never again (T27, S234.4): the lessons on the design system's grid, to the pixel, in both
# moods. A headless kit (the real GPU, nothing of the session): a window of 118 × 41, the Start screen (`day N of T`, a
# blank row, the Start key: two lines of ink and nothing else on one axis, the key's, within 4 px (the nearest cell), the block on the
# window's axis and middle row, as typing's and chess's), a lesson's page (its heading's rule beads in edge2 alone: no vermilion on
# it, nothing read or unread, no day), the one quiet line at a day's end (centred, alone, in the Start line's row), and
# the Start screen again once the line has gone; the
# moods alike in geometry (a theme is inks, never geometry).
#   bash tools/regress/learn-grid.sh [KIT OPTION…]   (e.g. --bin bin --repo-art --dwl /usr/local/bin/dwl)
# Exit 0 held · 1 broken (what, said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
out=$(mktemp -d /dev/shm/regress-learn.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT   # (KEEP=1: the shots kept, the folder said)
cat >"$out/play.sh" <<PLAY
mkdir -p "\$HOME/.local/state/fedokawaii"
printf '%s\tfirst-print\n' "\$(date +%F)" >"\$HOME/.local/state/fedokawaii/days"
footclient -a float -T lessons -W 118x41 -- env KAWA_TOOLKIT=$repo KAWA_LEARN=$repo/tests/content/fixtures/lessons kawa-learn >/dev/null 2>&1 &
nap 1.5
shot start
key Return; nap 0.8
shot lesson
key End; nap 0.3
key Return; nap 0.3
text "Super+U"; nap 0.2
key Return; nap 0.5
key Return; nap 0.3
shot end
nap 2
shot back
say "\$(readlink "\$HOME/.config/fedokawaii/current")"
PLAY
for th in dark light; do
  mkdir -p "$out/$th"
  bash "$here/../kit.sh" --theme "$th" "$@" --out "$out/$th" --play "$out/play.sh" play >"$out/kit-$th.log" 2>&1 \
    || { echo "learn-grid: the kit failed ($th): $(tail -n 1 "$out/kit-$th.log")" >&2; exit 2; }
done
python3 -I - "$out" "$repo" <<'PY'
import re, sys
from PIL import Image
out, repo = sys.argv[1:3]
bad = []
geo = {}
def hexs(p): return "%02x%02x%02x" % p
for th in ("dark", "light"):
    t = f"{repo}/configs/home/.config/fedokawaii/themes/{th}"
    pal = dict(re.findall(r"^C_(\w+)=([0-9a-f]{6})", open(f"{t}/colors.sh").read(), re.M))
    shots = {n: Image.open(f"{out}/{th}/{n}.png").convert("RGB") for n in ("start", "lesson", "end", "back")}
    im = shots["start"]; W, H = im.size; px = im.load()
    ground = px[5, H - 5]
    y = H // 2
    left = next(x for x in range(W) if px[x, y] != ground)
    right = next(x for x in range(W - 1, 0, -1) if px[x, y] != ground)
    top = next(j for j in range(40, H) if px[W // 2, j] != ground)
    bottom = next(j for j in range(H - 1, 0, -1) if px[W // 2, j] != ground)
    cx, cy = (left + right) / 2, (top + bottom) / 2

    def inks(name):
        """the ink groups of a shot inside the window: [(y0, y1, x0, x1)], rows of ink joined across 3 px of paper"""
        p = shots[name].load()
        bg = p[left + 30, top + 30]
        rows = {}
        for j in range(top + 4, bottom - 3):
            xs = [x for x in range(left + 4, right - 3) if p[x, j] != bg]
            if xs:
                rows[j] = (min(xs), max(xs))
        groups = []
        for j in sorted(rows):
            if groups and j - groups[-1][1] <= 3:
                g = groups[-1]; groups[-1] = [g[0], j, min(g[2], rows[j][0]), max(g[3], rows[j][1])]
            else:
                groups.append([j, j, rows[j][0], rows[j][1]])
        return groups

    s = inks("start")
    if len(s) != 2:
        bad.append(f"{th}: the Start screen has {len(s)} lines of ink, not two: {s}")
    else:
        mids = [(g[2] + g[3]) / 2 for g in s]
        if abs(mids[0] - mids[1]) > 4:
            bad.append(f"{th}: day N of T's ink is centred at x {mids[0]}, the key's at x {mids[1]}: one axis: the nearest cell, 4 px at most")
        if abs(mids[1] - cx) > 6:
            bad.append(f"{th}: the key is centred at x {mids[1]}, the window's axis is {cx}")
        mid = (s[0][0] + s[1][1]) / 2
        if abs(mid - cy) > 12:
            bad.append(f"{th}: the block's middle is at y {mid}, the window's {cy}")
        if not 34 <= s[1][0] - s[0][0] <= 46:
            bad.append(f"{th}: the two lines {s[1][0] - s[0][0]} px apart, one blank row of 20 between them")
    # a lesson's heading: edge2 beads on it, no vermilion, no day
    lp = shots["lesson"].load()
    head = None
    for j in range(top + 4, top + 120):
        n = sum(1 for x in range(left + 4, right - 3) if hexs(lp[x, j]) == pal["EDGE2"])
        if n > 20:
            head = j; break
    if head is None:
        bad.append(f"{th}: no heading rule on the lesson's page")
    else:
        for j in range(head - 10, head + 10):
            if any(hexs(lp[x, j]) == pal["ACCENT"] for x in range(left + 4, right - 3)):
                bad.append(f"{th}: vermilion on the lesson's heading (row {j}): the rule shows no progress")
                break
    e = inks("end")
    if len(e) != 1:
        bad.append(f"{th}: the day's end shows {len(e)} lines of ink, not the one quiet line: {e}")
    else:
        g = e[0]
        if abs((g[2] + g[3]) / 2 - cx) > 6 or (len(s) == 2 and abs((g[0] + g[1]) / 2 - (s[0][0] + s[0][1]) / 2) > 4):
            bad.append(f"{th}: the quiet line is off the axis or the Start line's row: {g}, axis {cx}, Start line {s[:1]}")
    b = inks("back")
    if len(b) != 2:
        bad.append(f"{th}: after the quiet line the Start screen has {len(b)} lines of ink: {b}")
    geo[th] = (left, top, right, bottom, head, [tuple(g) for g in s], [tuple(g) for g in e])
if geo.get("dark") != geo.get("light"):
    bad.append(f"the moods differ in geometry: {geo}")
print("\n".join("learn-grid: " + b for b in bad) if bad else "learn-grid: held — the Start screen's two lines on one axis, the lesson's rule beads in edge2 alone, the quiet line alone and centred, both moods alike")
sys.exit(1 if bad else 0)
PY
rc=$?
[[ ${KEEP:-} == 1 ]] && echo "learn-grid: shots kept in $out"
exit "$rc"
