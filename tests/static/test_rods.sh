#!/usr/bin/env bash
# tests/static/test_rods.sh — no lacquer rods (S232, S248): dwl once hung Vandyke-red bars along a layer surface's top
# and bottom edge. Every surface is one frame now; tools/rod-check.py fails a picture holding such a bar.
. "$(dirname "$0")/../lib/harness.sh"
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT

case_ "rod-check: a frame passes, a thick bar of the lacquer's inks fails, a word in the lacquer passes"
python3 -B - "$d" <<'TR_PY'
import sys
from PIL import Image, ImageDraw
d = sys.argv[1]
def pic(name, rod=False, word=False):
    im = Image.new("RGB", (300, 200), (0x18, 0x17, 0x15))
    g = ImageDraw.Draw(im)
    g.rectangle((50, 20, 249, 179), outline=(0x80, 0x73, 0x5b))
    if rod:
        g.rectangle((46, 14, 253, 19), fill=(0x82, 0x24, 0x1f)); g.rectangle((46, 20, 253, 21), fill=(0x4e, 0x15, 0x12))
    if word:
        g.rectangle((60, 60, 90, 70), fill=(0x82, 0x24, 0x1f))   # (a 10 px high, 31 px wide patch is a thick run too: kept short below)
    im.save(f"{d}/{name}.png")
pic("none"); pic("rod", rod=True)
im = Image.new("RGB", (300, 200), (0x18, 0x17, 0x15)); ImageDraw.Draw(im).rectangle((60, 60, 70, 70), fill=(0x82, 0x24, 0x1f)); im.save(f"{d}/word.png")
TR_PY
python3 -B "$REPO/tools/rod-check.py" "$d/none.png" >/dev/null && _ok || _no "a frame without a rod failed"
python3 -B "$REPO/tools/rod-check.py" "$d/rod.png" >/dev/null; [[ $? == 1 ]] && _ok || _no "a rod passed"
python3 -B "$REPO/tools/rod-check.py" "$d/word.png" >/dev/null && _ok || _no "a small patch of the lacquer failed"
python3 -B "$REPO/tools/rod-check.py" >/dev/null; [[ $? == 2 ]] && _ok || _no "no argument is not exit 2"

case_ "the tree draws no rod: dwl's patch and the panel have none of their names"
! grep -q '^+.*\(Rods\|ROD_T\|l->mount\|c->rods\|g->rods\)' "$REPO/src/dwl/dwl.patch" && _ok || _no "a name of the rods is in dwl.patch"
! grep -q 'rod(cr' "$REPO/bin/kawa-panel" && _ok || _no "kawa-panel draws a rod"
done_
