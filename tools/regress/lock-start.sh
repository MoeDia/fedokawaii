#!/usr/bin/env bash
# tools/regress/lock-start.sh — the lock comes up (every update proves it: lib/guard.sh
# desktop_starts): kawa-lock in a headless kit — gtklock with its layout and kawa-lockmod, the
# installed ones — locks the session within 3 s, and the screen shows the mood's scene (his card: kawa-lockmod.c's
# draw(), tools/build-lock4.py) at whole pixels, pixel for pixel: lock-ground.png covering the screen, the card's back
# 4 px an art px, centred, its top at y 230 (in light its 1 px rim, lock-card-rim.png's ink, as rimmed() draws it),
# lock-box.png centred 32 px under it (the box's inside aside: the caret and the keys' dots) — the instant the lock is
# up and a second later: not the desktop, not gtklock's own line for a single frame (the master's T20
# review 1: it eased in for ~140 ms). Both moods, a kit each.
# Nothing is written to the journal (logger stood in for). Headless (tools/kit.sh, the real GPU).
#   bash tools/regress/lock-start.sh [KIT OPTION…]
#   LOCK_HOME=DIR …   a home of the lock's files before they are applied: its share/fedokawaii,
#                     lib/fedokawaii, lock.ui and the themes' gtklock.css (with --bin bin: kawa-lock)
# Exit 0 held · 1 broken (said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-lock.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
src=${LOCK_HOME:-$HOME}
for mood in dark light; do
  a=$src/.local/share/fedokawaii/$mood
  [[ -s $a/lock-ground.png && -s $a/lock-box.png && -s $a/lock-card-back.png ]] || { echo "lock-start: no $mood lock in $a (fedokawaii apply)" >&2; exit 1; }
done
cat >"$out/play.sh" <<'PLAY'
mkdir -p "$HOME/.local/share/fedokawaii" "$HOME/.local/lib" "$KIT_OUT/stub"
rm -rf "$HOME/.local/share/fedokawaii/dark" "$HOME/.local/share/fedokawaii/light" "$HOME/.local/lib/fedokawaii"   # (a --tree home has its own: the links replace them)
ln -s "$REAL/.local/share/fedokawaii/dark" "$REAL/.local/share/fedokawaii/light" "$HOME/.local/share/fedokawaii/"
ln -s "$REAL/.local/lib/fedokawaii" "$HOME/.local/lib/fedokawaii"
if [[ $REAL != "$CALLER" ]]; then   # (LOCK_HOME: its layout and look too)
  cp "$REAL/.config/fedokawaii/lock.ui" "$HOME/.config/fedokawaii/lock.ui"
  for t in dark light; do cp "$REAL/.config/fedokawaii/themes/$t/gtklock.css" "$HOME/.config/fedokawaii/themes/$t/"; done
fi
printf '#!/bin/sh\nexit 0\n' >"$KIT_OUT/stub/logger"; chmod +x "$KIT_OUT/stub/logger"   # (his journal untouched)
# (the lock's mood goes by the clock, kawa-sun: here the kit's, so each mood is proven at any hour)
printf '#!/bin/sh\nt=$(readlink "$HOME/.config/fedokawaii/current"); echo "${t##*/}"\n' >"$KIT_OUT/stub/kawa-sun"; chmod +x "$KIT_OUT/stub/kawa-sun"
t0=${EPOCHREALTIME/[.,]/}
PATH="$KIT_OUT/stub:$PATH" KAWA_LOCK_SLEEP=0 kawa-lock >"$KIT_OUT/kawa-lock.log" 2>&1
r=$?; shot first                       # (the instant it is up: a line easing in would show here)
say "locked $r $(( (${EPOCHREALTIME/[.,]/} - t0) / 1000 ))"
nap 1; shot lock
PLAY
sed -i "1i REAL=$src CALLER=$HOME" "$out/play.sh"
said=()
for mood in dark light; do
  o=$out/$mood art=$src/.local/share/fedokawaii/$mood
  bash "$here/../kit.sh" --theme "$mood" "$@" --out "$o" --play "$out/play.sh" play >"$o.log" 2>&1 || { echo "lock-start: the kit failed ($mood): $(tail -n 2 "$o.log")" >&2; exit 2; }
  read -r _ rc ms <"$o/play.log" 2>/dev/null || { echo "lock-start: the play said nothing ($mood)" >&2; exit 2; }
  ((rc == 0)) || { echo "lock-start: kawa-lock failed in $mood (exit $rc): $(tail -n 1 "$o/kawa-lock.log")" >&2; exit 1; }
  ((ms <= 3000)) || { echo "lock-start: $mood locked only after $ms ms" >&2; exit 1; }
  [[ -s $o/first.png && -s $o/lock.png ]] || { echo "lock-start: no shot ($mood)" >&2; exit 2; }
  # (each shot against the scene at the screen's whole scale, the box's inside left out)
  verdict=$(python3 -I - "$o" "$art" <<'PY'
import os, sys
import numpy as np
from PIL import Image
o, art = sys.argv[1], sys.argv[2]
SCENE_W, CARD_S, CARD_TOP, BOX_GAP, IN = 1920, 4, 230, 32, 6   # (kawa-lockmod.c; the box's frame and stair 6 px)
img = Image.open(f"{art}/lock-ground.png").convert("RGBA")
back = Image.open(f"{art}/lock-card-back.png").convert("RGBA")
box = Image.open(f"{art}/lock-box.png").convert("RGBA")
kw, kh = back.size
cx, cy = SCENE_W // 2 - kw * CARD_S // 2, CARD_TOP
img.alpha_composite(back.resize((kw * CARD_S, kh * CARD_S), Image.NEAREST), (cx, cy))
if os.path.exists(f"{art}/lock-card-rim.png"):      # (rimmed(): 1 px inside each exposed side of an art pixel, a square in each inner step)
    ink = Image.open(f"{art}/lock-card-rim.png").convert("RGB").getpixel((0, 0))
    a = np.pad(np.asarray(back)[:, :, 3] > 0, 1)
    px = np.asarray(img).copy()
    S = CARD_S
    for j, i in zip(*np.nonzero(a[1:-1, 1:-1])):
        J, I = j + 1, i + 1
        u, dn, l, rt = not a[J - 1, I], not a[J + 1, I], not a[J, I - 1], not a[J, I + 1]
        x, y = cx + i * S, cy + j * S
        if u: px[y, x:x + S, :3] = ink
        if dn: px[y + S - 1, x:x + S, :3] = ink
        if l: px[y:y + S, x, :3] = ink
        if rt: px[y:y + S, x + S - 1, :3] = ink
        if not u and not l and not a[J - 1, I - 1]: px[y, x, :3] = ink
        if not u and not rt and not a[J - 1, I + 1]: px[y, x + S - 1, :3] = ink
        if not dn and not l and not a[J + 1, I - 1]: px[y + S - 1, x, :3] = ink
        if not dn and not rt and not a[J + 1, I + 1]: px[y + S - 1, x + S - 1, :3] = ink
    img = Image.fromarray(px, "RGBA")
BX, BY = (SCENE_W - box.width) // 2, CARD_TOP + kh * CARD_S + BOX_GAP
img.alpha_composite(box, (BX, BY))
img = img.convert("RGB")
out = []
for name in ("first", "lock"):
    shot = np.asarray(Image.open(f"{o}/{name}.png").convert("RGB"))
    H, W = shot.shape[:2]
    n = max(1, min(W // img.width, H // img.height))
    ox, oy = (W - n * img.width) // 2, (H - n * img.height) // 2
    want = np.asarray(img.resize((img.width * n, img.height * n), Image.NEAREST))
    got = shot[oy:oy + want.shape[0], ox:ox + want.shape[1]]
    keep = np.ones(want.shape[:2], bool)
    keep[n * (BY + IN):n * (BY + box.height - IN), n * (BX + IN):n * (BX + box.width - IN)] = False   # (the caret, the dots)
    out.append(str(int((~(got == want).all(axis=2))[keep].sum())))   # (pixels off the scene)
print(*out, n)
PY
  ) || { echo "lock-start: the shots could not be read ($mood)" >&2; exit 2; }
  read -r first last n <<<"$verdict"
  ((first == 0 && last == 0)) || { echo "lock-start: the $mood screen is not the scene — $first pixels off it at once, $last a second later (×$n)" >&2; exit 1; }
  said+=("$mood in $ms ms")
done
echo "lock-start: held — the ground, the card and the box ×$n, not a pixel off them at once nor a second later: ${said[*]}"
