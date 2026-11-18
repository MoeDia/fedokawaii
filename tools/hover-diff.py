#!/usr/bin/env python3
"""tools/hover-diff.py DIR — which hover shots differ from the resting one, and where (bounding box)."""
# (run: bash tools/kit.sh --theme dark --play tools/hover-play.sh --out DIR play; then python3 tools/hover-diff.py DIR)
import glob
import os
import sys
from PIL import Image, ImageChops
d = sys.argv[1]
for rest, pat in (("hover-rest", "hover-bar-*"), ("hover-quick-rest", "hover-quick-[0-9]*")):
    r = Image.open(f"{d}/{rest}.png").convert("RGB")
    for f in sorted(glob.glob(f"{d}/{pat}.png"), key=lambda f: int(os.path.basename(f).split("-")[-1].split("x")[0].split(".")[0])):
        box = ImageChops.difference(r, Image.open(f).convert("RGB")).getbbox()
        print(os.path.basename(f), box or "same")
