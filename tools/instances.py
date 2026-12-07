#!/usr/bin/env python3
"""tools/instances.py — every instance of a cp1 component found on the gallery's shots (S220.3, row cp3), cropped,
laid side by side at 4x on one sheet, and checked against docs/components.md's spec: a difference of one pixel, one
colour value or one spacing step is a finding, with its surface, state, theme and place.

    python3 -B tools/instances.py SHEETS keycap [--out DIR]     the keys: SHEETS/THEME/AREA/STATE.png (tools/sheets.sh)
    python3 -B tools/instances.py SHEETS separator [--out DIR]  the lines between things (S220: "line separators everywhere")
    python3 -B tools/instances.py SHEETS corner [--out DIR]     the gold corners: the kanagu and the stair (cp1 Gold corners)

keycap — a tile framed in one ink with its corner pixels left out: a panel's (`key` paper, an `edge2` frame and an
`edge2` lip under it, 17 rows: §3, §4), a text screen's (no paper, the frame and a second foot row in the label's ink,
`muted`, 18 rows: §7 Keys) or the typing lesson's (O151: every pixel drawn 2 x 2 — `key` paper, an `edge` frame 2 px
wide, an `edge2` lip, its label `text`: 19 rows of 2, 38 px; seen through the terminal's glass, so its inks are matched
a value or two off). Found by its two sides (outlines()), so a frame broken where its glyphs meet is one key.
Per key: its kind, box, height, its top corner pixels, a break in its top line or foot (a letter's tail through it
too), its paper. Out: DIR/keycap.png (every key at 4x, both themes, a row a state), DIR/keycap.tsv
(one line a key: theme, area/state, x, y, w, h, kind, finding or "ok").

separator — a line one row high and 40 px or more in a separator's ink (design-system §4, §7, the page: `edge2` the
rails and rules, `edge`, `accent` the notes' tabline, `accent_lo` the field's), gaps of up to 4 px in it bridged (a stud,
a broken join); not a box's edge (a side of its ink going down or up from either end, or a fitting at its end: a frame
with its kanagu), not a key's (inside a keycap's box), not a web page's own drawing (apps/browser-page).
Kinds: `waku`, a heading's rail with brass studs in its gaps (§4 Heading: a 1 x 3 stop of kanagu_hi, kanagu, kanagu_lo
a pixel before the rail and after it, a 3 x 3 stud every 17 px, centred so the rail is its own mirror); `dashed`, three
gaps or more of one width at one pitch (a meter's track: the mixer's), listed, never a finding; `rule`, any other (its ink
named: edge2, accent_lo …; seen through a terminal's glass a value or two off). A rule with a gap is broken.
Out: DIR/separator.png (each line's two ends at 4x, a row a state), DIR/separator.tsv (theme, area/state, x, y, w,
ink, kind, finding or "ok").

corner — the frames' gold corners, each read in its own mirror so all four corners compare with one art. `kanagu`: the
12 x 12 fitting of floating windows, notices and panels (KANAGU below, from the reference `notices/notice` 1502,42:
pixels a row 10 12 10 9 7 7 6 4 4 3 2 1, the corner pixel clear, the 2 x 2 rivet at 3,3), found where two arms of
`kanagu_hi` 6 px or longer meet a pixel off the corner; every one of its pixels against the art (a brass ink where the
art has none is one too). `stair`: the bar's and a tiled window's (S221), rows of 4 3 2 1 in dwl.colors' `stair` from
2,2 of its frame's corner (the hairline 8 px along both sides of it, the corner pixel drawn), found where two runs of 4
meet with no stair ink before them nor 3,3 from where they meet (a fill is no stair) and a frame within 4 px; its
shape and its place. Out: DIR/corner.png (each at
4x with 3 px round it, a row a state), DIR/corner.tsv (theme, area/state, x, y, kind, which corner, finding or "ok").
Exit 0 none off spec · 1 a finding · 2 misuse."""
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


def palette(theme):
    """every ink panel.conf names, hex → its names"""
    conf = re.findall(r"^(\w+)=([0-9a-f]{6})", (THEMES / theme / "panel.conf").read_text(), re.M)
    out = {}
    for name, h in conf:
        out.setdefault(tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)), []).append(name)
    return out


_SEEN = {}   # (palette, pixel) → its token: a shot asks for the same few inks thousands of times


def ink_name(rgb, pal):
    """a pixel's token: exact, or within GLASS (a terminal's see-through ground); '' none"""
    key = (id(pal), tuple(int(v) for v in rgb))
    if key not in _SEEN:
        _SEEN[key] = pal[key[1]][0] if key[1] in pal else next(
            (n[0] for p, n in pal.items() if max(abs(a - b) for a, b in zip(key[1], p, strict=True)) <= GLASS), "")
    return _SEEN[key]


def near_row(px, rgb):
    """which of the pixels px (n x 3) are rgb within GLASS"""
    return (np.abs(px.astype(np.int16) - np.array(rgb, np.int16)) <= GLASS).all(axis=-1)


def segments(a, ground):
    """every run of one colour 4 px or longer, a row at a time, not the shot's ground: (y, x0, x1, rgb)"""
    h, w, _ = a.shape
    out = []
    for y in range(1, h - 1):
        row = a[y]
        ch = np.any(row[1:] != row[:-1], axis=1)
        starts = np.concatenate(([0], np.where(ch)[0] + 1))
        ends = np.concatenate((starts[1:] - 1, [w - 1]))
        for x0, x1 in zip(starts, ends, strict=True):
            if x1 - x0 >= 3 and tuple(row[x0]) != ground:
                out.append((y, int(x0), int(x1), tuple(int(v) for v in row[x0])))
    return out


SEP_INKS = ("edge2", "edge", "accent", "accent_lo")
BRASS = ("kanagu_hi", "kanagu", "kanagu_lo", "gold")
NOT_OURS = ("apps/browser-page",)     # (a web page draws its own lines)


def separators(a, pal, keys=()):
    """the lines of a shot: (y, x0, x1, ink, gaps) — runs on one row of one ink (within GLASS), gaps up to 4 bridged;
    40 px or more, one row high, no side of its ink at either end"""
    packed = (a[:, :, 0].astype(np.int32) << 16 | a[:, :, 1].astype(np.int32) << 8 | a[:, :, 2]).ravel()
    g = int(np.bincount(packed).argmax())
    ground = (g >> 16, g >> 8 & 255, g & 255)
    def near(p, q):
        return max(abs(u - v) for u, v in zip(p, q, strict=True)) <= GLASS
    rows = {}
    for y, x0, x1, rgb in segments(a, ground):
        rows.setdefault(y, []).append((x0, x1, rgb))
    out = []
    h, w, _ = a.shape
    for y, segs in rows.items():
        segs.sort()
        lines = []
        for x0, x1, rgb in segs:
            if lines and near(lines[-1][3], rgb) and 0 < x0 - lines[-1][1] - 1 <= 4:
                lines[-1][4].append((lines[-1][1] + 1, x0 - 1))
                lines[-1][1] = x1
            elif lines and near(lines[-1][3], rgb) and x0 == lines[-1][1] + 1:
                lines[-1][1] = x1
            else:
                lines.append([x0, x1, y, rgb, []])
        for x0, x1, _, rgb, gaps in lines:
            if x1 - x0 + 1 < 40 or ink_name(rgb, pal) not in SEP_INKS:
                continue
            if any(kx0 - 1 <= x0 and x1 <= kx1 + 1 and ky0 - 1 <= y <= ky1 + 1 for kx0, ky0, kx1, ky1 in keys):
                continue                     # (a key's top line or foot)
            if near_row(a[y - 1, x0:x1 + 1], rgb).mean() > 0.5 or near_row(a[y + 1, x0:x1 + 1], rgb).mean() > 0.5:
                continue                     # (two rows or more: a filled shape, not a line)
            box = False
            for x in (x0 - 1, x0, x1, x1 + 1):
                if 0 <= x < w:
                    if (y >= 4 and near_row(a[y - 4:y, x], rgb).all()) or (y + 5 <= h and near_row(a[y + 1:y + 5, x], rgb).all()):
                        box = True
            for x in (x0 - 1, x1 + 1):       # (a fitting at its end: a frame's edge, unless it is a waku's stop)
                if 0 <= x < w:
                    stop = [ink_name(a[yy, x], pal) for yy in (y - 1, y + 1)] == ["kanagu_hi", "kanagu_lo"]
                    if not stop and any(ink_name(a[yy, xx], pal) in BRASS
                                        for yy in range(max(y - 1, 0), min(y + 2, h)) for xx in range(max(x - 1, 0), min(x + 2, w))):
                        box = True
            if not box:
                out.append((y, x0, x1, ink_name(rgb, pal), gaps))
    return out


def judge_separator(a, line, pal):
    """(kind, findings) of one line"""
    y, x0, x1, ink, gaps = line

    def name(x, yy):
        return ink_name(a[yy, x], pal)
    studs = [g for g in gaps if any(name(x, y) in ("kanagu", "gold", "kanagu_hi", "kanagu_lo") for x in range(g[0], g[1] + 1))]
    if not studs and len(gaps) >= 3 and len({g1 - g0 for g0, g1 in gaps}) == 1 \
            and len({b[0] - a[0] for a, b in zip(gaps, gaps[1:], strict=False)}) == 1:
        return "dashed", []
    if not studs:
        return "rule", ([f"broken at x {gaps[0][0]}" + (f" and {len(gaps) - 1} more" if len(gaps) > 1 else "")] if gaps else [])
    f = []
    def stop(x):
        return (name(x, y - 1), name(x, y + 1)) == ("kanagu_hi", "kanagu_lo")
    if not stop(x0 - 1):
        f.append("no stop at its start")
    if not stop(x1 + 1):
        f.append("no stop at its end")
    centres = [(g0 + g1) // 2 for g0, g1 in studs]
    if centres and centres[0] - (x0 - 1) != (x1 + 1) - centres[-1]:
        f.append(f"not its own mirror: the first stud {centres[0] - (x0 - 1)} px after its stop, the last {(x1 + 1) - centres[-1]} before its end")
    pitch = sorted({b - c for c, b in zip(centres, centres[1:], strict=False)})
    if pitch and pitch != [17]:
        f.append(f"studs {', '.join(map(str, pitch))} px apart (spec 17)")
    if len(studs) != len(gaps):
        f.append(f"broken at x {[g for g in gaps if g not in studs][0][0]}")
    return "waku", f


def run_separators(sheets, out):
    rows, lines, bad = [], [], 0
    for theme in ("dark", "light"):
        pal = palette(theme)
        for p in sorted((sheets / theme).glob("*/*.png")):
            if p.name == "_base.png" or f"{p.parent.name}/{p.stem}" in NOT_OURS:
                continue
            a = np.asarray(Image.open(p).convert("RGB"))
            k = inks(theme)
            keys = typing_caps(a, k) + outlines(mask(a, k["edge2"])) + outlines(mask(a, k["muted"]))
            found = separators(a, pal, keys)
            if not found:
                continue
            state = f"{p.parent.name}/{p.stem}"
            tiles = []
            for ln in sorted(found, key=lambda t: (t[0], t[1])):
                y, x0, x1, ink, _ = ln
                kind, f = judge_separator(a, ln, pal)
                lines.append(f"{theme}\t{state}\t{x0}\t{y}\t{x1 - x0 + 1}\t{ink}\t{kind}\t{'; '.join(f) or 'ok'}")
                bad |= bool(f)
                ends = [a[max(y - 4, 0):y + 5, max(x0 - 4, 0):x0 + 20], a[max(y - 4, 0):y + 5, max(x1 - 19, 0):x1 + 5]]
                c = Image.new("RGB", (sum(e.shape[1] for e in ends) + 4, ends[0].shape[0]), (128, 128, 128))
                c.paste(Image.fromarray(ends[0]), (0, 0))
                c.paste(Image.fromarray(ends[1]), (ends[0].shape[1] + 4, 0))
                c = c.resize((c.width * 4, c.height * 4), Image.NEAREST)
                if f:
                    ImageDraw.Draw(c).rectangle((0, 0, c.width - 1, c.height - 1), outline=(255, 0, 255), width=2)
                tiles.append(c)
            rows.append((f"{theme} {state}", tiles))
    (out / "separator.tsv").write_text("theme\tstate\tx\ty\tw\tink\tkind\tfinding\n" + "\n".join(lines) + "\n")
    sheet(rows, out / "separator.png")
    off = sum(1 for ln in lines if not ln.endswith("\tok"))
    print(f"separator: {len(lines)} lines on {len(rows)} shots, {off} off spec → {out}/separator.tsv, separator.png")
    return 1 if bad else 0


KANAGU = ("·hhhhhhhhhh·",   # (h kanagu_hi, k kanagu, l kanagu_lo, r kanagu_rivet, · none of them: the corner pixel
          "hkkkkkkkkkkl",   # and the hairline from 0,11 and 11,0 on)
          "hkkkkkkkkl··",
          "hkkrrklll···",
          "hkkrrkl·····",
          "hkkkkkl·····",
          "hkklll······",
          "hkkl········",
          "hkkl········",
          "hkl·········",
          "hk··········",
          "·l··········")
KANAGU_INK = {"h": "kanagu_hi", "k": "kanagu", "l": "kanagu_lo", "r": "kanagu_rivet"}
MIRRORS = {"tl": (1, 1), "tr": (-1, 1), "bl": (1, -1), "br": (-1, -1)}


def stair_ink(theme):
    t = re.search(r"^stair ([0-9a-f]{6})", (THEMES / theme / "dwl.colors").read_text(), re.M).group(1)
    return tuple(int(t[i:i + 2], 16) for i in (0, 2, 4))


def read(a, x, y, dx, dy, n):
    """the n x n pixels from x,y going dx, dy (the corner's mirror read as the top left); out of the shot: -1"""
    h, w, _ = a.shape
    out = np.full((n, n, 3), -1, np.int16)
    for j in range(n):
        for i in range(n):
            xx, yy = x + dx * i, y + dy * j
            if 0 <= xx < w and 0 <= yy < h:
                out[j, i] = a[yy, xx]
    return out


def shift(m, dx, dy):
    """m moved so that each pixel holds what is dx, dy from it (off the shot: False)"""
    h, w = m.shape
    p = np.pad(m, max(abs(dx), abs(dy)))
    q = max(abs(dx), abs(dy))
    return p[q + dy:q + dy + h, q + dx:q + dx + w]


def meets(m, dx, dy, arm):
    """the pixels off m from which an arm of m `arm` long goes dx along the row and dy down the column"""
    ok = ~m
    for i in range(1, arm + 1):
        ok = ok & shift(m, dx * i, 0) & shift(m, 0, dy * i)
    return ok


def apexes(m, dx, dy, arm):
    """the pixels of m from which it runs `arm` more along the row (dx) and down the column (dy), with none of m
    before it either way"""
    ok = m & ~shift(m, -dx, 0) & ~shift(m, 0, -dy)
    for i in range(1, arm + 1):
        ok = ok & shift(m, dx * i, 0) & shift(m, 0, dy * i)
    return ok


def judge_kanagu(cell, k):
    """the pixels of one kanagu (its mirror read as the top left) off the art"""
    brass = [np.array(k[n], np.int16) for n in ("kanagu_hi", "kanagu", "kanagu_lo")]
    off = []
    for j, row in enumerate(KANAGU):
        for i, c in enumerate(row):
            px = cell[j, i]
            if c == "·":
                bad = any(np.abs(px - b).max() <= GLASS for b in brass)
            else:
                bad = np.abs(px - np.array(k[KANAGU_INK[c]], np.int16)).max() > GLASS
            if bad:
                off.append((i, j))
    return [f"{len(off)} px off the art, the first at {off[0][0]},{off[0][1]}"] if off else []


def judge_stair(cell, ink):
    """one stair (its mirror read as the top left, from its frame's corner pixel: the stair at 2,2) against S221: its
    shape, and its frame's corner pixel drawn"""
    f = []
    st = (np.abs(cell - np.array(ink, np.int16)) <= GLASS).all(axis=2)
    want = np.zeros(st.shape, bool)
    for j, n in enumerate((4, 3, 2, 1)):
        want[2 + j, 2:2 + n] = True
    if (st != want).any():
        j, i = np.argwhere(st != want)[0]
        f.append(f"{int((st != want).sum())} px off the 4 3 2 1, the first at {i - 2},{j - 2}")
    if (cell[0, 0] != cell[0, 4]).any():
        f.append("its frame's corner pixel left out")
    return f


def run_corners(sheets, out):
    rows, lines, bad = [], [], 0
    for theme in ("dark", "light"):
        k = {n: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
             for n, h in re.findall(r"^(\w+)=([0-9a-f]{6})", (THEMES / theme / "panel.conf").read_text(), re.M)}
        st = stair_ink(theme)
        for p in sorted((sheets / theme).glob("*/*.png")):
            if p.name == "_base.png" or f"{p.parent.name}/{p.stem}" in NOT_OURS:
                continue
            a = np.asarray(Image.open(p).convert("RGB"))
            found = []
            hi, sm = mask(a, k["kanagu_hi"], GLASS), mask(a, st, GLASS)
            for nm, (dx, dy) in MIRRORS.items():
                for y, x in np.argwhere(meets(hi, dx, dy, 6)):
                    found.append(("kanagu", nm, int(x), int(y), judge_kanagu(read(a, x, y, dx, dy, 12), k)))
                for y, x in np.argwhere(apexes(sm, dx, dy, 3) & ~shift(sm, 3 * dx, 3 * dy)):   # (a triangle, not a fill)
                    x, y = int(x), int(y)
                    if not (0 <= x + 8 * dx < a.shape[1] and 0 <= y + 8 * dy < a.shape[0]):
                        continue
                    inside = tuple(a[y + 5 * dy, x + 5 * dx])
                    for kk in range(1, 5):           # (its frame: the nearest row and column of one ink, not the inside's)
                        if not (0 <= y - kk * dy < a.shape[0] and 0 <= x - kk * dx < a.shape[1]):
                            break
                        ink = {tuple(a[y - kk * dy, x + dx * i]) for i in range(-1, 8)} | {tuple(a[y + dy * j, x - kk * dx]) for j in range(-1, 8)}
                        if len(ink) == 1 and ink != {inside}:
                            fx, fy = x - kk * dx, y - kk * dy
                            f = judge_stair(read(a, fx, fy, dx, dy, 10), st)
                            found.append(("stair", nm, fx, fy, ([f"{kk},{kk} from its frame's corner (spec 2,2)"] if kk != 2 else []) + f))
                            break
            if not found:
                continue
            state = f"{p.parent.name}/{p.stem}"
            tiles = []
            for kind, nm, x, y, f in sorted(found, key=lambda t: (t[3], t[2])):
                lines.append(f"{theme}\t{state}\t{x}\t{y}\t{kind}\t{nm}\t{'; '.join(f) or 'ok'}")
                bad |= bool(f)
                dx, dy = MIRRORS[nm]
                n = 12 if kind == "kanagu" else 10
                xs, ys = sorted((x - 3 * dx, x + dx * (n + 2))), sorted((y - 3 * dy, y + dy * (n + 2)))
                crop = a[max(ys[0], 0):ys[1] + 1, max(xs[0], 0):xs[1] + 1]
                c = Image.fromarray(crop).resize((crop.shape[1] * 4, crop.shape[0] * 4), Image.NEAREST)
                if f:
                    ImageDraw.Draw(c).rectangle((0, 0, c.width - 1, c.height - 1), outline=(255, 0, 255), width=2)
                tiles.append(c)
            rows.append((f"{theme} {state}", tiles))
    (out / "corner.tsv").write_text("theme\tstate\tx\ty\tkind\tcorner\tfinding\n" + "\n".join(lines) + "\n")
    sheet(rows, out / "corner.png")
    off = sum(1 for ln in lines if not ln.endswith("\tok"))
    kinds = {kd: sum(1 for ln in lines if ln.split("\t")[4] == kd) for kd in ("kanagu", "stair")}
    print(f"corner: {kinds['kanagu']} kanagu, {kinds['stair']} stairs on {len(rows)} shots, {off} off spec → {out}/corner.tsv, corner.png")
    return 1 if bad else 0


def main(argv):
    if len(argv) < 2 or argv[1] not in ("keycap", "separator", "corner"):
        print(__doc__, file=sys.stderr)
        return 2
    sheets = pathlib.Path(argv[0])
    out = pathlib.Path(argv[argv.index("--out") + 1]) if "--out" in argv else pathlib.Path("/dev/shm/r29/instances")
    out.mkdir(parents=True, exist_ok=True)
    if argv[1] == "separator":
        return run_separators(sheets, out)
    if argv[1] == "corner":
        return run_corners(sheets, out)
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
