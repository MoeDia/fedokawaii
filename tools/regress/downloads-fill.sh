#!/usr/bin/env bash
# tools/regress/downloads-fill.sh — never again a download's progress that does not show (the owner's
# report: no percent; his 1 Nov note: the bar drawn inside the icon, perfectly in place): the real bar in
# a headless kit, a job of each percent, its tray measured to the pixel in both moods: 5 % a step, each
# step's pixels as art/icons-bar.txt draws dl-fill-N (sa25: a 16 × 2 tray, 32 pixels in 20 steps), in
# tairyoku's inks (sa15e3): the body's whole columns C_HP, the front C_HP_HI, all inside the tray's rows.
#   bash tools/regress/downloads-fill.sh [KIT OPTION…]   (e.g. --bin bin --repo-art)
# Exit 0 held · 1 the fill is wrong (each said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-fill.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
cat >"$out/play.sh" <<'PLAY'
# (the arrow moves over the tray: six shots a level, 8 frames a second — the fullest is the fill)
cp "$HOME/.config/fedokawaii/current/colors.sh" "$KIT_OUT/colors.sh"
kawa-downloads watch >/dev/null 2>&1 &          # (it wakes the bar's mark, asleep while nothing comes in)
sleep 600 & J=$!
d=$XDG_RUNTIME_DIR/kawa-downloads; mkdir -p "$d"
for p in 4 5 10 15 25 50 62 80 85 90 95 99 100; do
  printf 'a.iso\t%s\t100\t/tmp/a.iso\n' "$p" >"$d/pack.$J.t"; mv "$d/pack.$J.t" "$d/pack.$J"
  nap 2.6
  for s in 0 1 2 3 4 5 6 7; do shot "p$p-$s" 1500,0 260x39; nap 0.07; done
done
kill $J
PLAY
rc=0
for m in dark light; do
  mkdir -p "$out/$m"
  # (--repo-art takes the repository's themes, colours among them: the flame's)
  bash "$here/../kit.sh" --theme "$m" "$@" --out "$out/$m" --play "$out/play.sh" --time 200 play >"$out/kit.log" 2>&1 \
    || { echo "downloads-fill: the kit did not run ($m): $(tail -n 2 "$out/kit.log")" >&2; exit 2; }
  python3 -I - "$out/$m" "$m" "$here/../../art/icons-bar.txt" <<'MEASURE' || rc=1
import glob, os, re, sys
from PIL import Image
d, mood, art = sys.argv[1:4]
drawn, name = {}, None                                  # (each dl-fill-N's pixels, as drawn)
for l in open(art, encoding="utf-8"):
    if l.startswith("@"):
        name = l.split()[0][1:]; drawn[name] = 0
    elif name and l.strip() and not l.startswith("#"):
        drawn[name] += l.count("#")
px_of = lambda k: drawn[f"dl-fill-{k}"] if k else 0
c = {k: v.split()[0].strip('"') for k, v in (l.split("=", 1) for l in open(f"{d}/colors.sh") if l.startswith("C_") and "=" in l) if v.split()}
rgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
hp, hp_hi = rgb(c["C_HP"]), rgb(c["C_HP_HI"])
bad = 0
for p in (4, 5, 10, 15, 25, 50, 62, 80, 85, 90, 95, 99, 100):
    n = min(20, p // 5)
    body = max(0, (px_of(n) + 1) // 2 - 1) * 2             # (kawa-downloads: every whole column but the last, the front that one or its part)
    want = (body, px_of(n) - body)
    best, where = (0, 0), set()
    for f in glob.glob(f"{d}/p{p}-*.png"):
        im = Image.open(f).convert("RGB"); px = im.load()
        got = [0, 0]; at = set()
        for y in range(im.height):
            for x in range(im.width):
                v = px[x, y]
                if v in (hp, hp_hi):
                    got[(hp, hp_hi).index(v)] += 1; at.add(y)
        if sum(got) > sum(best): best, where = tuple(got), at
    # (the rows it lies in: two, side by side, once a column has its top)
    rows = sorted(where)
    ok = best == want and (not rows or rows[-1] - rows[0] <= 1)
    print(f"  {mood} {p:3d}%: {n:2d} steps, {px_of(n):2d} px, body·front {best[0]}·{best[1]} (want {want[0]}·{want[1]}), rows {rows}{'' if ok else '   ✘'}")
    bad += not ok
sys.exit(1 if bad else 0)
MEASURE
done
((rc == 0)) && echo "downloads-fill: held — each step as drawn, tairyoku's body and front, in the tray, both moods" || echo "downloads-fill: the fill is wrong (above)"
exit "$rc"
