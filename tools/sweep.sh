#!/usr/bin/env bash
# tools/sweep.sh — the function sweep: every surface of tools/gallery.sh opened the way a person
# opens it, shot, closed, shot again, in a headless dwl (tools/kit.sh). A table, one line a
# surface: "ok" (it drew something, and the desktop came back when it closed), "no-open" (the
# screen did not change), "no-close" (it is still there after its close). The bar's strips (top
# and bottom 48 px: the clock moves) are left out of the comparison.
#   bash tools/sweep.sh [--only NAME,NAME…] [--out DIR] [KIT OPTION…]
# Out (default /dev/shm/r29/sweep): sweep.txt (the table), THEME/*.png. Exit 0 all ok · 1 some not.
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=/dev/shm/r29/sweep only="" kit=()
while (($#)); do
  case $1 in
    --out) out=${2:?}; shift 2 ;;
    --only) only=${2:?}; shift 2 ;;
    *) kit+=("$1"); shift ;;
  esac
done
mkdir -p "$out"
# the surface list is the gallery's own: one place to keep
mapfile -t rows < <(sed -n '/^SURFACES=(/,/^)/p' "$here/gallery.sh" | sed '1d;$d;s/^ *"//;s/"$//')
{
  echo '. "$HOME/.config/fedokawaii/icons.sh"'
  echo 'panel; warm; nap 1.5; shot base'
  for s in "${rows[@]}"; do
    IFS='|' read -r name open close wait <<<"$s"
    [[ $name == bar || $name == level || $name == notice* ]] && continue
    [[ -z $only || ,$only, == *",$name,"* ]] || continue
    printf '%s\nnap %s\nshot %s\n%s\nnap 1\nshot %s-after\n' "$open" "$wait" "$name" "$close" "$name"
  done
} >"$out/play.sh"
bash "$here/kit.sh" --theme "${SWEEP_THEME:-dark}" --time 900 "${kit[@]}" --out "$out/shots" --play "$out/play.sh" play >"$out/kit.log" 2>&1 \
  || { echo "sweep: the kit failed: $(tail -n 2 "$out/kit.log")" >&2; exit 2; }
python3 -I - "$out" <<'PY'
import os, sys
from PIL import Image, ImageChops
out = sys.argv[1]; d = os.path.join(out, "shots")
def box(a, b):
    x = ImageChops.difference(Image.open(os.path.join(d, a + ".png")).convert("RGB"),
                              Image.open(os.path.join(d, b + ".png")).convert("RGB"))
    w, h = x.size
    return x.crop((0, 48, w, h - 48)).getbbox()
bad = 0; lines = []
for f in sorted(os.listdir(d)):
    if not f.endswith(".png") or f == "base.png" or f.endswith("-after.png"): continue
    n = f[:-4]
    if not os.path.exists(os.path.join(d, n + "-after.png")): continue
    o, c = box("base", n), box("base", n + "-after")
    r = "ok" if o and not c else ("no-open" if not o else "no-close")
    bad += r != "ok"; lines.append(f"{n}\t{r}\t{o or ''}\t{c or ''}")
open(os.path.join(out, "sweep.txt"), "w").write("\n".join(lines) + "\n")
print(f"{len(lines)} surfaces, {bad} not ok"); sys.exit(1 if bad else 0)
PY
