#!/usr/bin/env bash
# tools/regress/prompt-geometry.sh — never again (S124, 13 Nov 2026: "the dollar sign and corner are
# broken"): the prompt rendered headless (tools/kit.sh --play, the real GPU, both themes) in a git folder,
# a new window's and the one after a command that failed, and measured to the pixel:
#   · a gold corner at every prompt (the first one too), 21 rows arm to arm, its upright 1 px with no
#     gap, both arms 4 px
#   · the symbol in its one cell: 5 x 9 px at most (the lowercase letters are 9), its last row on the
#     baseline (6 rows under the lower arm), no ink in the next cell
#   bash tools/regress/prompt-geometry.sh [KIT OPTION…]   (--repo-art: the repository's prompt and foot.ini)
# Exit 0 held · 1 broken (said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-prompt.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
src=$HOME/.bashrc.d/fedokawaii.sh ini=$HOME/.config/foot/foot.ini
if [[ " $* " == *" --repo-art "* ]]; then
  src=$here/../../configs/home/.bashrc.d/fedokawaii.sh ini=$here/../../configs/home/.config/foot/foot.ini
fi
cat >"$out/play.sh" <<'PLAY'
cp "$INI" "$HOME/.config/foot/foot.ini"
mkdir -p "$HOME/.bashrc.d" "$HOME/dojo/fedokawaii" "$HOME/.local/share" && cp "$SRC" "$HOME/.bashrc.d/"
ln -s "$REAL/.local/share/blesh" "$HOME/.local/share/blesh"
cd "$HOME/dojo/fedokawaii" && git init -q -b main . && touch a
# (ble.sh's caches built first, as the installer's blesh_warm and a login's first terminal do)
printf '%s\n' "source $HOME/.local/share/blesh/ble.sh --attach=none --norc" 'exit 0' >"$HOME/warm.rc"
TERM=foot python3 -I -c 'import pty, sys; pty.spawn(["bash", "--rcfile", sys.argv[1], "-i"])' "$HOME/warm.rc" </dev/null >/dev/null 2>&1
foot --working-directory="$HOME/dojo/fedokawaii" bash -i >/dev/null 2>&1 &
nap 4
wtype -s 1000 -d 60 -- "sleep 3.2; (exit 2)"; key Return; nap 6
shot prompt
PLAY
sed -i "1i REAL=$HOME SRC=$src INI=$ini" "$out/play.sh"
fail=0
for th in dark light; do
  bash "$here/../kit.sh" --theme "$th" "$@" --play "$out/play.sh" --out "$out/$th" --time 90 play >"$out/kit-$th.log" 2>&1 \
    || { echo "prompt-geometry: the kit failed: $(tail -n 2 "$out/kit-$th.log")" >&2; exit 2; }
  [[ -s $out/$th/prompt.png ]] || { echo "prompt-geometry: $th — no shot" >&2; exit 2; }
  python3 -I - "$out/$th/prompt.png" "$th" "$ini" <<'PYEOF' || fail=1
import re, sys
from PIL import Image
shot, th, ini = sys.argv[1:4]
sec = re.search(r"^\[colors-%s\]\n(.*?)(?=^\[|\Z)" % th, open(ini).read(), re.S | re.M).group(1)
G = tuple(bytes.fromhex(re.search(r"^regular3=([0-9a-f]{6})", sec, re.M).group(1)))   # the gold: the corner
A = tuple(bytes.fromhex(re.search(r"^16=([0-9a-f]{6})", sec, re.M).group(1)))         # the accent: the symbol
im = Image.open(shot).convert("RGB"); px = im.load(); W, H = im.size
bad = []
def no(what): bad.append(f"{th}: {what}")
# the corners: runs of gold rows in the window's first 24 columns (under the bar: from row 41), one for each prompt (two: the new
# window's and the one after the command that failed)
rows = [y for y in range(41, H) if any(px[x, y] == G for x in range(0, 24))]
runs = []
for y in rows:
    if runs and y == runs[-1][1] + 1: runs[-1][1] = y
    else: runs.append([y, y])
if len(runs) != 2: no(f"{len(runs)} corners for 2 prompts (rows {runs}): one is missing, or one is broken in two")
for n, (ya, yb) in enumerate(runs, 1):
    if yb - ya != 20: no(f"prompt {n}: the corner spans {yb - ya + 1} rows, want 21 (arm to arm: one cell)")
    xs = sorted({x for x in range(0, 24) for y in range(ya, yb + 1) if px[x, y] == G}); x0, x1 = xs[0], xs[-1]
    if any(sum(px[x, y] == G for x in range(x0, x1 + 1)) != 1 for y in range(ya + 1, yb)): no(f"prompt {n}: the corner's upright is not 1 px on every row (a gap, or a thicker stroke)")
    for y, name in ((ya, "upper"), (yb, "lower")):
        arm = [x for x in range(x0, x1 + 1) if px[x, y] == G]
        if arm != list(range(x0, x1 + 1)) or len(arm) != 4: no(f"prompt {n}: the {name} arm is {len(arm)} px (want 4, unbroken)")
    # the symbol: the accent's ink in the third cell of the second row, one cell after the corner's
    sx0 = x0 - 3 + 16
    ink = [(x, y) for y in range(yb - 9, yb + 11) for x in range(sx0, sx0 + 8) if px[x, y] == A]
    if not ink: no(f"prompt {n}: no symbol in its cell"); continue
    w = max(x for x, _ in ink) - min(x for x, _ in ink) + 1; top = min(y for _, y in ink); bot = max(y for _, y in ink)
    if w > 5 or bot - top + 1 > 9: no(f"prompt {n}: the symbol is {w} x {bot - top + 1} px, want 5 x 9 at most (the lowercase letters are 9)")
    if bot - yb != 6: no(f"prompt {n}: the symbol ends {bot - yb} rows under the lower arm, want 6 (the baseline)")
    if any(px[x, y] == A for y in range(yb - 9, yb + 11) for x in range(sx0 + 8, sx0 + 10)): no(f"prompt {n}: the symbol's ink reaches into the next cell")
for b in bad: print("prompt-geometry: " + b, file=sys.stderr)
sys.exit(1 if bad else 0)
PYEOF
done
((fail)) && exit 1
echo "prompt-geometry: held — a corner at every prompt, 1 px and unbroken; the symbol one cell, no taller than the lowercase letters, on the baseline; both themes"
