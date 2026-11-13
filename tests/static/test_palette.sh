#!/usr/bin/env bash
# tests/static/test_palette.sh — one source of colour (S123.1): every #rrggbb and 0xrrggbb in a file the
# desktop ships (bin, configs, src, lib, iso, the root scripts) is a value of the palette in
# tools/build-themes.py — its tokens, its terminal colours, the editor's, the owner's own pictures' inks.
# A number that is no colour (an ioctl, a mask, a mark) or a colour that is another program's own (dwl's
# stock config in the patch's context, a comment that quotes one) stands in palette.waive with its reason:
# FILE<TAB>VALUE<TAB>WHY. A waiver nothing uses any more fails too.
. "$(dirname "$0")/../lib/harness.sh"
sandbox
case_ "every colour in a shipped file is the palette's; what is not a colour, or not ours, is waived by name"
python3 -B -I - "$REPO" <<'PY'
import importlib.util
import os
import re
import sys
repo = sys.argv[1]
spec = importlib.util.spec_from_file_location("bt", repo + "/tools/build-themes.py")
bt = importlib.util.module_from_spec(spec)
sys.argv = ["build-themes.py", "--none"]
try:
    spec.loader.exec_module(bt)
except SystemExit:
    pass
known = {v for p in bt.P.values() for v in p.values() if isinstance(v, str) and re.fullmatch(r"[0-9a-f]{6}", v)}
known |= {c for p in bt.P.values() for c in bt.ansi(p)} | set(bt.EDITOR.values())
for name in ("KAKEJIKU_INK", "KAKEJIKU_LIT", "LANTERN_INK", "LANTERN_LIT"):
    known |= {v for d in getattr(bt, name).values() for v in d.values()}
known |= {v for c in bt.CORD.values() for v in c} | set(bt.KEYLINE.values())
known |= {"".join(f"{c:02x}" for c in bt.solid_hair(bt.KAMI[m], bt.P[m]["ground"])[:3]) for m in bt.P}   # (a window's opaque hairline)
known |= {"e7cfa1", "2c2a26", "eb5324", "122625", "fffbe8", "c8401c"}   # (the logo's inks, the owner's own: tools/build-logo.py INK)
waive = {}
for ln in open(repo + "/tests/static/palette.waive", encoding="utf-8"):
    if ln.strip() and not ln.startswith("#"):
        f, v, why = ln.rstrip("\n").split("\t")
        waive[f, v.lower()] = 0
files = ["setup.sh", "theme.sh", "verify.sh", "fedokawaii.sh"]      # (walked, not asked of git: a copy of the tree has none)
for top in ("bin", "configs", "src", "lib", "iso"):
    for d, _, names in os.walk(f"{repo}/{top}"):
        files += [os.path.relpath(f"{d}/{n}", repo) for n in names if "__pycache__" not in d]
bad = []
for f in files:
    if not f or "/themes/dark/" in f or "/themes/light/" in f:      # (the builder's own output: held by its --check)
        continue
    try:
        text = open(f"{repo}/{f}", encoding="utf-8").read()
    except (UnicodeDecodeError, FileNotFoundError, IsADirectoryError):
        continue
    for n, line in enumerate(text.splitlines(), 1):
        for h in re.findall(r"(?:#|0x)([0-9a-fA-F]{6})(?:[0-9a-fA-F]{2})?(?![0-9A-Za-z])", line):
            h = h.lower()
            if h in known:
                continue
            if (f, h) in waive:
                waive[f, h] += 1
            else:
                bad.append(f"{f}:{n}: {h} is no colour of the palette")
bad += [f"palette.waive: {f} {v} is waived and no longer there" for (f, v), n in waive.items() if not n]
print("\n".join(bad[:12]))
sys.exit(1 if bad else 0)
PY
eq "$?" 0
done_
