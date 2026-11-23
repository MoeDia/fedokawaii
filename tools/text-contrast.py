#!/usr/bin/env python3
"""tools/text-contrast.py — the words' contrast as the gallery shows them (S206.3b): every shot of tools/sheets.sh,
each pixel in one of the palette's word inks against the ground it stands on, by the WCAG 2 ratio; the shots, not
what the files should say (tools/contrast.py reads the files).

  python3 tools/text-contrast.py [SHEETS]     (default /dev/shm/r29/sheets: THEME/AREA/STATE.png)
  exit 0 every pair at its floor · 1 a pair under it · 2 no shots

How: Sumi UI is drawn without smoothing, so a word's stems are its ink exactly; Sumi Term's are, at their cores. A
pixel in an ink token next to (4-neighbour) a pixel in a ground token, that ground pixel a real ground (5 or more of
its 3 × 3 are the same ground: not a 1 px frame or rule a letter happens to touch), is one contact of that pair. A
pair seen in 24 contacts or more in a shot counts (a word's worth: one 'a' alone gives about 20).
Floors (WCAG 2.2, w3.org/TR/WCAG22, read 23 Nov 2026): words — strong, text, muted, the selected and inverted inks —
7 : 1 (SC 1.4.6, Contrast (Enhanced)); faint, the ink of what is not there or not to be chosen now ("none", an empty
workspace, an item off, the field's ghost), 3 : 1 — SC 1.4.6 leaves "an inactive user interface component" without
a requirement, we keep 1.4.11's 3 : 1 for it; the marks — the vermilion's ink, asagi's lit tile, ink on the seal —
3 : 1 (SC 1.4.11, non-text: an icon, a mark; never words to be read, docs/design-system.md §1).
"""
import collections
import importlib.util
import pathlib
import sys

import numpy as np
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
_spec = importlib.util.spec_from_file_location("wada_palette", ROOT / "tools/wada-palette.py")
_wada = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_wada)
P, _KAMI, TILE, _EDITOR = _wada.palette()
DESK = {"dark": "100e0d", "light": "f1ebd7"}           # (tools/build-themes.py DESK: the solid ground, S206.1)

WORD_INKS = ("strong", "text", "muted", "text_on_select", "lit_text", "text_on_lacquer")
FAINT_INKS = ("faint",)
MARK_INKS = ("accent_text", "asagi", "text_on_accent")
FLOOR = {**{i: 7.0 for i in WORD_INKS}, **{i: 3.0 for i in FAINT_INKS}, **{i: 3.0 for i in MARK_INKS}}
OPEN = ("ground", "surface", "view", "key", "edge", "ansi0", "select_hi", "tile", "desk")   # (what words stand on)
FILL = {"lit_text": "lit", "text_on_lacquer": "lacquer", "text_on_accent": "accent"}       # (an ink kept to its fill)
CONTACTS = 24


def tokens(m):
    """mood m's inks and grounds as hex, by name: the palette's, the bar's paper (tile) and the desk."""
    p = dict(P[m], tile=TILE[m], desk=DESK[m])
    inks = {n: p[n] for n in WORD_INKS + FAINT_INKS + MARK_INKS}
    grounds = {}
    for n in OPEN + tuple(FILL.values()):              # (one name a colour: the dark's view is its surface)
        if p[n] not in grounds.values() or n in FILL.values():
            grounds[n] = p[n]
    return inks, grounds


def code(h):
    return (int(h[0:2], 16) << 16) | (int(h[2:4], 16) << 8) | int(h[4:6], 16)


def pairs(path, inks, grounds):
    """(ink, ground) → contacts in one shot. An ink is read on the open grounds (never on one of its own colour:
    lit_text is the ground's colour, the light's text_on_accent the key's), or, when FILL keeps it, on its fill
    alone; anything else beside the fills is art (the logo's beak on its keyline, a meter's red), not words."""
    a = np.asarray(Image.open(path).convert("RGB"), dtype=np.uint32)
    c = (a[..., 0] << 16) | (a[..., 1] << 8) | a[..., 2]
    h, w = c.shape
    real = {}
    for gname, gh in grounds.items():                  # (a real ground: 5 or more of its 3 × 3 the same colour)
        g = (c == code(gh))
        if not g.any():
            continue
        pad = np.pad(g, 1).astype(np.int8)
        same = sum(pad[1 + dy:1 + dy + h, 1 + dx:1 + dx + w] for dy in (-1, 0, 1) for dx in (-1, 0, 1))
        real[gname] = np.pad(g & (same >= 5), 1)
    out = collections.Counter()
    for iname, ih in inks.items():
        ys, xs = np.nonzero(c == code(ih))
        if not len(ys):
            continue
        allowed = (FILL[iname],) if iname in FILL else [g for g in OPEN if g in grounds]
        for gname in allowed:
            if gname not in real or grounds[gname] == ih:
                continue
            r = real[gname]
            out[(iname, gname)] += int(sum(r[ys + 1 + dy, xs + 1 + dx].sum()
                                           for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1))))
    return out


def main(argv):
    sheets = pathlib.Path(argv[1] if len(argv) > 1 else "/dev/shm/r29/sheets")
    shots = sorted(p for p in sheets.glob("*/*/*.png") if p.parent.parent.name in P)
    if not shots:
        print(f"no shots under {sheets}")
        return 2
    seen = {}                                   # (mood, ink, ground) → [contacts, shots, worst shot]
    for s in shots:
        m = s.parent.parent.name
        for (ink, gnd), n in pairs(s, *tokens(m)).items():
            if n < CONTACTS:
                continue
            e = seen.setdefault((m, ink, gnd), [0, 0, None])
            e[0] += n
            e[1] += 1
            e[2] = e[2] or f"{s.parent.name}/{s.stem}"
    bad = 0
    for (m, ink, gnd), (n, k, first) in sorted(seen.items()):
        inks, grounds = tokens(m)
        r = _wada.contrast(inks[ink], grounds[gnd])
        low = r < FLOOR[ink]
        bad += low
        print(f"{'✘' if low else '✔'} {m:5} {ink:15} on {gnd:9} {r:5.2f} (≥ {FLOOR[ink]:g})  {k:3} shots, {n:6} contacts"
              f"  e.g. {first}")
    print(f"{len(shots)} shots, {len(seen)} pairs, {bad} under their floor")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
