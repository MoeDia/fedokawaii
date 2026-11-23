#!/usr/bin/env bash
# tools/regress/saver-dark.sh — away for long (bug 1, "a frozen picture, then a sudden cut"): the screens go dark over the
# screensaver and it stops: no frame asked for, no step, no CPU. A key lights them; it holds the sleeping picture while
# the monitor finds its signal, then the lock. Since S206.1 the sleeping picture is the lock's ground alone, one colour
# (saver-wall.png) a few units off the desk's: asleep and held are judged by that colour, woke by the lock's box
# (lock-box.png at kawa-lockmod.c's 780,520), not by how much changed. Headless (tools/kit.sh, the real GPU), the installed
# saver, lock and module; logger stood in for.
#   bash tools/regress/saver-dark.sh [KIT OPTION…]
#   LOCK_HOME=DIR …   the lock's files before they are applied (as tools/regress/lock-start.sh)
# Exit 0 held · 1 broken (said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-saverdark.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
src=${LOCK_HOME:-$HOME} art=${LOCK_HOME:-$HOME}/.local/share/fedokawaii/dark
cat >"$out/play.sh" <<'PLAY'
mkdir -p "$HOME/.local/share/fedokawaii" "$HOME/.local/lib" "$KIT_OUT/stub"
rm -rf "$HOME/.local/share/fedokawaii/dark" "$HOME/.local/share/fedokawaii/light" "$HOME/.local/lib/fedokawaii"   # (a --tree home has its own: the links replace them)
ln -s "$REAL/.local/share/fedokawaii/dark" "$REAL/.local/share/fedokawaii/light" "$HOME/.local/share/fedokawaii/"
ln -s "$REAL/.local/lib/fedokawaii" "$HOME/.local/lib/fedokawaii"
if [[ $REAL != "$CALLER" ]]; then
  cp "$REAL/.config/fedokawaii/lock.ui" "$HOME/.config/fedokawaii/lock.ui"
  for t in dark light; do cp "$REAL/.config/fedokawaii/themes/$t/"{gtklock.css,saver.conf} "$HOME/.config/fedokawaii/themes/$t/"; done
fi
printf '#!/bin/sh\nexit 0\n' >"$KIT_OUT/stub/logger"; chmod +x "$KIT_OUT/stub/logger"
ln -s "$REAL/.local/bin/kawa-saver" "$KIT_OUT/stub/kawa-saver"   # (a --tree home has a stand-in kawa-saver: the real one goes first on PATH)
cpu() { local s; read -r s <"/proc/$1/stat"; s=${s##*) }; set -- $s; echo $((${12} + ${13})); }
PATH="$KIT_OUT/stub:$PATH" KAWA_LOCK_SLEEP=0 kawa-saver --idle >"$KIT_OUT/saver.log" 2>&1 & S=$!
nap 3
for _ in {1..50}; do [[ -e $XDG_RUNTIME_DIR/kawa-lock.locked ]] && break; nap 0.2; done
shot asleep
wlopm --off '*'; nap 2.5
a=$(cpu "$S"); nap 6; b=$(cpu "$S")
say "ticks in the dark: $((b - a)) in 6 s"
key space; nap 0.4; shot held     # (the key itself lights them: dwl, saverinput)
nap 2; shot woke
st=$(cat "/proc/$S/stat" 2>/dev/null); st=${st##*) }; [[ -z $st || ${st%% *} == Z ]] && say "gone" || say "still running"   # (bash has it reaped, or not yet)
PLAY
sed -i "1i REAL=$src CALLER=$HOME" "$out/play.sh"
bash "$here/../kit.sh" --theme dark --time 60 "$@" --out "$out" --play "$out/play.sh" play >"$out/kit.log" 2>&1 || { echo "saver-dark: the kit failed: $(tail -n 2 "$out/kit.log")" >&2; exit 2; }
for s in asleep held woke; do [[ -s $out/$s.png ]] || { echo "saver-dark: no shot ($s)" >&2; exit 2; }; done
ticks=$(sed -n 's/^ticks in the dark: \([0-9]*\).*/\1/p' "$out/play.log")
grep -q '^gone$' "$out/play.log" || { echo "saver-dark: it had not gone 2.3 s after the key" >&2; exit 1; }
((ticks <= 3)) || { echo "saver-dark: it worked in the dark ($ticks ticks in 6 s, want at most 3)" >&2; exit 1; }
verdict=$(python3 -I - "$out" "$art" <<'PY'
import sys
import numpy as np
from PIL import Image
o, art = sys.argv[1:3]
wall = np.asarray(Image.open(f"{art}/saver-wall.png").convert("RGB"), int)[0, 0]
box = np.asarray(Image.open(f"{art}/lock-box.png").convert("RGB"), int)
a, h, w = (np.asarray(Image.open(f"{o}/{n}.png").convert("RGB"), int) for n in ("asleep", "held", "woke"))
print(f"{(a == wall).all(-1).mean():.3f} {(h == wall).all(-1).mean():.3f} {np.abs(w[520:560, 780:1140] - box).mean():.2f}")
PY
) || { echo "saver-dark: the shots could not be read" >&2; exit 2; }
read -r asleep_wall held_wall woke_box <<<"$verdict"
python3 -I -c 'import sys; sys.exit(0 if float(sys.argv[1]) > 0.99 else 1)' "$asleep_wall" || { echo "saver-dark: asleep, only $asleep_wall of the screen is the saver's ground" >&2; exit 1; }
python3 -I -c 'import sys; sys.exit(0 if float(sys.argv[1]) > 0.99 else 1)' "$held_wall" || { echo "saver-dark: 0.4 s after the key it no longer shows the sleeping picture (only $held_wall of the screen is its ground)" >&2; exit 1; }
python3 -I -c 'import sys; sys.exit(0 if float(sys.argv[1]) < 2 else 1)' "$woke_box" || { echo "saver-dark: it did not wake onto the lock (its box off by $woke_box a channel)" >&2; exit 1; }
echo "saver-dark: held — $ticks ticks in 6 s in the dark, the sleeping picture while the monitor comes, then the lock"
