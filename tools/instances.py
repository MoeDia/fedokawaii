#!/usr/bin/env python3
"""tools/instances.py — every instance of a cp1 component found on the gallery's shots (S220.3, row cp3), cropped,
laid side by side at 4x on one sheet, and checked against docs/components.md's spec: a difference of one pixel, one
colour value or one spacing step is a finding, with its surface, state, theme and place.

    python3 -B tools/instances.py SHEETS keycap [--out DIR]     the keys: SHEETS/THEME/AREA/STATE.png (tools/sheets.sh)

keycap — a tile framed in one ink with its corner pixels left out: a panel's (`key` paper, an `edge2` frame and an
`edge2` lip under it, 17 rows: §3, §4), a text screen's (no paper, the frame and a second foot row in the label's ink,
`muted`, 18 rows: §7 Keys) or the typing lesson's (O151: every pixel drawn 2 x 2 — `key` paper, an `edge` frame 2 px
wide, an `edge2` lip, its label `text`: 19 rows of 2, 38 px; seen through the terminal's glass, so its inks are matched
a value or two off). Found by its two sides (outlines()), so a frame broken where its glyphs meet is one key.
Per key: its kind, box, height, its top corner pixels, a break in its top line or foot (a letter's tail through it
too), its paper. Out: DIR/keycap.png (every key at 4x, both themes, a row a state), DIR/keycap.tsv
(one line a key: theme, area/state, x, y, w, h, kind, finding or "ok"). Exit 0 none off spec · 1 a finding · 2 misuse."""
import pathlib
import re
import sys

import numpy as np
from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent
THEMES = ROOT / "configs/home/.config/fedokawaii/themes"


def inks(theme):
    conf = dict(re.findall(r"^(\w+)=([0-9a-f]{6})", (THEMES / theme / "panel.conf").read_text(), re.M))
    return {k: tuple(int(conf[k][i:i + 2], 16) for i in (0, 2, 4)) for k in ("key", "edge", "edge2", "muted", "text", "ground")}


def mask(a, rgb, tol=0):
    if tol:   # (an ink seen through kawa-glass's 0.99: each value within tol)
        return (np.abs(a.astype(np.int16) - np.array(rgb, np.int16)) <= tol).all(axis=2)
    return (a[:, :, 0] == rgb[0]) & (a[:, :, 1] == rgb[1]) & (a[:, :, 2] == rgb[2])


GLASS = 2   # (the typing key's tolerance: its picture under the terminal's see-through ground)


def typing_caps(a, k):
    """the typing lesson's key-caps: in the `edge` mask, a side is two columns inked on the same 32 rows (16 rows of 2:
    the frame's side less its corner cells); the left and right sides of one key 18-240 px apart with the top line's
    two rows inked between them. Box: the outer columns, from the top line to the lip's last row"""
    m = mask(a, k["edge"], GLASS)
    h, w = m.shape
    runs = {}       # (a side's last row → its columns and where each starts: a corner cell drawn starts it 2 higher)
    for x in range(w):
        col = m[:, x]
        if not col.any():
            continue
        d = np.diff(np.concatenate(([0], col.astype(np.int8), [0])))
        for s, e in zip(np.where(d == 1)[0], np.where(d == -1)[0], strict=True):
            if 28 <= e - s <= 36:
                runs.setdefault(int(e) - 1, []).append((x, int(s)))
    out = []
    for b0, xs in sorted(runs.items()):
        sides = []      # (pairs of adjacent columns: a side 2 px wide, [x0, x1, its top row])
        for x, s in sorted(xs):
            if sides and x == sides[-1][1] + 1:
                sides[-1][1], sides[-1][2] = x, max(sides[-1][2], s)
            else:
                sides.append([x, x, s])
        sides = [sd for sd in sides if sd[1] - sd[0] == 1]
        for (l0, _, sl), (_, r1, sr) in zip(sides, sides[1:], strict=False):
            a0 = max(sl, sr)
            if 18 <= r1 - l0 <= 240 and a0 >= 2 and m[a0 - 2:a0, l0 + 2:r1 - 1].mean() > 0.9:
                out.append((l0, a0 - 2, r1, min(b0 + 4, h - 1)))
    return out


def judge_typing(a, box, k):
    """the typing key-cap against its spec (art.py Fingers._cap at x 2): 38 rows; its 2 x 2 corner cells clear; the top
    line and the frame's foot whole, 2 rows each; the lip, 2 rows of `edge2`, its end cells clear; the face `key`"""
    x0, y0, x1, y1 = box
    f = []
    e, e2 = mask(a, k["edge"], GLASS), mask(a, k["edge2"], GLASS)
    if y1 - y0 + 1 != 38:
        f.append(f"{y1 - y0 + 1} rows (spec 38: 19 of 2)")
    for nm, (cx, cy) in {"tl": (x0, y0), "tr": (x1 - 1, y0), "bl": (x0, y0 + 34), "br": (x1 - 1, y0 + 34)}.items():
        if e[cy:cy + 2, cx:cx + 2].any():
            f.append(f"corner {nm} drawn")
    for nm, r0 in (("top line", y0), ("foot", y0 + 34)):
        line = e[r0:r0 + 2, x0 + 2:x1 - 1]
        if not line.all():
            f.append(f"{nm} broken at x {x0 + 2 + int(np.where(~line.all(axis=0))[0][0])}")
    lip = e2[y0 + 36:y0 + 38, x0 + 2:x1 - 1]
    if lip.shape[0] < 2 or not lip.all():
        f.append("lip not 2 rows of `edge2`")
    face = a[y0 + 2:y0 + 34, x0 + 2:x1 - 1]
    if not (mask(face, k["key"], GLASS) | mask(face, k["text"], GLASS)).mean() > 0.6:
        f.append("its paper is not `key`")
    return f


def outlines(m):
    """the keys' frames in m: a left side and a right side (vertical runs of 14-22 rows, a key's height less its top
    line and foot) on the same rows, 6-240 px apart, the row above them inked over most of the span between: so a frame
    broken where its glyphs meet is still one key, its breaks judged after. Of two lefts for one right, the nearer."""
    h, w = m.shape
    runs = []
    for x in range(w):
        col = m[:, x]
        if not col.any():
            continue
        d = np.diff(np.concatenate(([0], col.astype(np.int8), [0])))
        for a, b in zip(np.where(d == 1)[0], np.where(d == -1)[0], strict=True):
            if 12 <= b - a <= 22:
                runs.append((x, int(a), int(b) - 1))
    by_rows = {}
    for x, a, b in runs:
        by_rows.setdefault((a, b), []).append(x)
    out = []
    for (a, b), xs in sorted(by_rows.items()):
        xs.sort()
        used = set()
        for i, xl in enumerate(xs):
            if xl in used:
                continue
            for xr in xs[i + 1:]:
                if xr - xl < 6 or xr - xl > 240:
                    continue
                top = m[a - 1, xl + 1:xr] if a > 0 else np.zeros(0, bool)
                if top.size and top.mean() > 0.5 and not m[a - 1, xl] and not m[a - 1, xr]:
                    foot = b + 1
                    while foot + 1 < h and m[foot + 1, xl + 1:xr].mean() > 0.5:
                        foot += 1
                    out.append((xl, a - 1, xr, foot))
                    used.update((xl, xr))
                    break
    return out


def judge(a, box, ink, kind, k):
    """a key's findings against its kind's spec"""
    x0, y0, x1, y1 = box
    f = []
    m = mask(a, ink)
    h = y1 - y0 + 1
    want = 17 if kind == "panel" else 18
    if h != want:
        f.append(f"{h} rows (spec {want})")
    for nm, (cx, cy) in {"tl": (x0, y0), "tr": (x1, y0)}.items():
        if m[cy, cx]:
            f.append(f"corner {nm} drawn")
    top = m[y0, x0 + 1:x1]
    if not top.all():
        holes = [x0 + 1 + i for i in np.where(~top)[0]]
        f.append(f"top line broken at x {holes[0]}" + (f" and {len(holes) - 1} more" if len(holes) > 1 else ""))
    # the foot: a panel key's bottom line (its lip under it, inset a pixel each end), a text key's two rows
    for r in ((y1 - 1,) if kind == "panel" else (y1 - 1, y1)):
        line = m[r, x0 + 1:x1]
        if not line.all():
            f.append(f"foot row {r - y0} broken at x {x0 + 1 + int(np.where(~line)[0][0])}")
    if kind == "panel":
        face = a[y0 + 1:y1 - 1, x0 + 1:x1]
        if not (mask(face, k["key"]) | mask(face, k["muted"])).mean() > 0.6:
            f.append("its paper is not `key`")
    return f


def kind_of(a, box, k):
    x0, y0, x1, y1 = box
    inside = a[y0 + 2:y1 - 2, x0 + 2:x1 - 1]
    return "panel" if mask(inside, k["key"]).mean() > 0.4 else "text"


def main(argv):
    if len(argv) < 2 or argv[1] != "keycap":
        print(__doc__, file=sys.stderr)
        return 2
    sheets = pathlib.Path(argv[0])
    out = pathlib.Path(argv[argv.index("--out") + 1]) if "--out" in argv else pathlib.Path("/dev/shm/r29/instances")
    out.mkdir(parents=True, exist_ok=True)
    rows, lines, bad = [], [], 0
    for theme in ("dark", "light"):
        k = inks(theme)
        for p in sorted((sheets / theme).glob("*/*.png")):
            if p.name == "_base.png":
                continue
            a = np.asarray(Image.open(p).convert("RGB"))
            found = [(box, "typing", judge_typing(a, box, k)) for box in typing_caps(a, k)]
            for ink_name in ("edge2", "muted"):
                for box in outlines(mask(a, k[ink_name])):
                    kind = kind_of(a, box, k)
                    if (kind == "panel") != (ink_name == "edge2"):
                        continue
                    f = judge(a, box, k[ink_name], kind, k)
                    found.append((box, kind, f))
            if not found:
                continue
            state = f"{p.parent.name}/{p.stem}"
            tiles = []
            for (x0, y0, x1, y1), kind, f in sorted(found, key=lambda t: (t[0][1], t[0][0])):
                lines.append(f"{theme}\t{state}\t{x0}\t{y0}\t{x1 - x0 + 1}\t{y1 - y0 + 1}\t{kind}\t{'; '.join(f) or 'ok'}")
                bad |= bool(f)
                c = Image.fromarray(a[y0 - 2:y1 + 3, x0 - 2:x1 + 3]).resize(((x1 - x0 + 5) * 4, (y1 - y0 + 5) * 4), Image.NEAREST)
                if f:
                    ImageDraw.Draw(c).rectangle((0, 0, c.width - 1, c.height - 1), outline=(255, 0, 255), width=2)
                tiles.append(c)
            rows.append((f"{theme} {state}", tiles))
    (out / "keycap.tsv").write_text("theme\tstate\tx\ty\tw\th\tkind\tfinding\n" + "\n".join(lines) + "\n")
    sheet(rows, out / "keycap.png")
    n = len(lines)
    off = sum(1 for ln in lines if not ln.endswith("\tok"))
    print(f"keycap: {n} keys on {len(rows)} shots, {off} off spec → {out}/keycap.tsv, keycap.png")
    return 1 if bad else 0


def sheet(rows, path, width=1800):
    """the crops a state a row (wrapped at WIDTH), its name above in plain pixels' room; findings framed magenta"""
    placed, y = [], 8
    for name, tiles in rows:
        x, h = 8, 0
        y += 14
        top = y - 12
        for t in tiles:
            if x + t.width > width:
                x, y, h = 8, y + h + 6, 0
            placed.append((t, x, y))
            x += t.width + 6
            h = max(h, t.height)
        placed.append((name, 8, top))
        y += h + 10
    im = Image.new("RGB", (width, y + 8), (96, 96, 96))
    g = ImageDraw.Draw(im)
    for t, x, yy in placed:
        if isinstance(t, str):
            g.text((x, yy), t, fill=(255, 255, 255))
        else:
            im.paste(t, (x, yy))
    im.save(path)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
