#!/usr/bin/env python3
"""tools/instances.py — every instance of a cp1 component found on the gallery's shots (S220.3, row cp3), cropped,
laid side by side at 4x on one sheet, and checked against docs/components.md's spec: a difference of one pixel, one
colour value or one spacing step is a finding, with its surface, state, theme and place.

    python3 -B tools/instances.py SHEETS keycap [--out DIR]     the keys: SHEETS/THEME/AREA/STATE.png (tools/sheets.sh)
    python3 -B tools/instances.py SHEETS separator [--out DIR]  the lines between things (S220: "line separators everywhere")
    python3 -B tools/instances.py SHEETS corner [--out DIR]     the gold corners: the kanagu and the stair (cp1 Gold corners)
    python3 -B tools/instances.py SHEETS frame [--out DIR]      the frames those corners make: hairline and shadow (cp1 Frames)
    python3 -B tools/instances.py SHEETS band [--out DIR]       the cursor's band and its pointer (cp1 The cursor, §3)
    python3 -B tools/instances.py SHEETS level [--out DIR]      the levels' pips and the switches (cp1 Levels and switches)
    python3 -B tools/instances.py SHEETS heading [--out DIR]    a panel's headings, by their waku (cp1 Headings)
    python3 -B tools/instances.py SHEETS field [--out DIR]      a panel's field: inset, sign, cursor, rule (cp1 The field)
    python3 -B tools/instances.py SHEETS caret [--out DIR]      the typing places: carets and foot's block (cp1 Text screens)

keycap — a tile framed in one ink with its corner pixels left out: a panel's (`key` paper, an `edge2` frame and an
`edge2` lip under it, 17 rows: §3, §4), a text screen's (no paper, the frame and a second foot row in the label's ink,
`muted`, 18 rows: §7 Keys) or the typing lesson's (O151: every pixel drawn 2 x 2 — `key` paper, an `edge` frame 2 px
wide, an `edge2` lip, its label `text`: 19 rows of 2, 38 px; seen through the terminal's glass, so its inks are matched
a value or two off). Found by its two sides (outlines()), so a frame broken where its glyphs meet is one key.
Per key: its kind, box, height, its top corner pixels, a break in its top line or foot (a letter's tail through it
too), its paper. Out: DIR/keycap.png (every key at 4x, both themes, a row a state), DIR/keycap.tsv
(one line a key: theme, area/state, x, y, w, h, kind, finding or "ok").

separator — a line, 1 to 3 rows (the top row stands for it; 2 or 3 said: §7 draws 1), 40 px or more, in any ink but
the shot's ground and the brass (gaps of up to 4 px bridged: a stud, a broken join), on paper (two rows deep on one
side: not a rod's or a bevel's stack of inks; in an ink no separator has — `edge2`, `edge`, `accent`, `accent_lo` —
that paper one colour, the shot's ground or a paper of the theme, and going on past both its ends or meeting a
frame there: not a graph's column, a glyph's stroke, a rod's band); the same down a
column (a rail, found on the shot turned). Not a separator: a panel's frame (a fitting at its end, or its `hair`) or a window's
(dwl's `border`, `focus`: the frame finder's), a frame 62 px tall or less (a key's, a word's or a field's, its corners
square or rounded: cp5, cp6), a key's line
(inside a keycap's box), a floating panel's shadow row (dwl.colors' shadow over what is under it), an underline (glyphs
over it end to end: the typing lesson's typed words, a link), a meter's lit part (its track going on past its end in a
separator ink), a line in a picture (the two rows above it and the two under it four colours: a wallpaper thumbnail's
graded sky), a picture's frame (a box in `faint`, §7 A picture in a screen; or one whose inside is not the paper round
it), a web page's own drawing (apps/browser-page). Fetch's rule in `rule` is its approved look (THIN: bar-and-fetch.md).
Kinds: `waku`, a heading's rail with brass studs in its gaps (§4 Heading: a 1 x 3 stop of kanagu_hi, kanagu, kanagu_lo
a pixel before the rail and after it, a 3 x 3 stud every 17 px, centred so the rail is its own mirror); `dashed`, three
gaps or more of one width at one pitch (a meter's track: the mixer's), listed, never a finding; `box`, a TUI pane's
edge (a side going only up or only down from an end); `rail`, a line down a column; `dotted`, 1 px every 2 (the notes'
ruled paper); `rule`, any other (a divider joined to its box's sides ├ ┤ among them). Each kind's ink in its own mood
(ROLE: a box, rail, waku or dotted rule `edge2`; a rule `edge2`, `accent` as far as read or the field's `accent_lo`),
named by the theme's tokens (panel.conf, waybar.css, dwl.colors) or its hex. A rule with a gap is broken; one whose
row goes on past its end in another separator ink (not a frame's side it ends on, not §7's rule `accent` as far as
read and `edge2` the rest) is one line in two inks; a rule's ink again past its end between words (a run under 40 px
with a glyph within 5 px either side: btop's '7.50─GiB') is said; the same line in another ink in the other mood
(its row, an overlap of half the shorter) is said.
Out: DIR/separator.png (each line's two ends at 4x, a row a state), DIR/separator.tsv (theme, area/state, x, y, w,
ink, kind, finding or "ok").

corner — the frames' gold corners, each read in its own mirror so all four corners compare with one art. `kanagu`: the
12 x 12 fitting of notices and panels, no window since S222 (KANAGU below, from the reference `notices/notice` 1502,42:
pixels a row 10 12 10 9 7 7 6 4 4 3 2 1, the corner pixel clear, the 2 x 2 rivet at 3,3), found where two arms of
`kanagu_hi` 6 px or longer meet a pixel off the corner; every one of its pixels against the art (a brass ink where the
art has none is one too). `stair`: the bar's and every window's (S221, S222), rows of 4 3 2 1 in dwl.colors' `stair` from
2,2 of its frame's corner (the hairline 8 px along both sides of it, the corner pixel drawn), found where two runs of 4
meet with no stair ink before them nor 3,3 from where they meet (a fill is no stair) and a frame within 4 px; its
shape and its place. Out: DIR/corner.png (each at
4x with 3 px round it, a row a state), DIR/corner.tsv (theme, area/state, x, y, kind, which corner, finding or "ok").

frame — every frame four corners of one kind make (a covered or cut corner makes none, counted): its four hairlines
past the fittings one ink; a floating frame's (kanagu) shadow, every pixel against dwl.colors' shadow1/shadow2 laid
over what is under it (judge_frame); a tiled frame's (stair) none. Out: DIR/frame.png (its top-left corner and its
bottom-right with the shadow at 4x), DIR/frame.tsv (theme, area/state, x, y, w, h, floating or tiled, the hairline's
ink by name, the shadow's two inks, finding or "ok").

band — every cursor band (`band` ink, bands()): a panel's against §3 (21 rows, an instrument's 45; 20 px of paper to
the hairlines in the family, 8 in any other panel; the one pointer 5 x 9 from 6 px in, centred; its name
`text_on_select`), a text screen's (no hairline near) listed for cp6. Out: DIR/band.png (both ends at 4x), DIR/band.tsv
(theme, area/state, x, y, w, h, panel or text, finding or "ok").

level — every level (pips(): 3 x 9 blocks of one ink at a pitch of 5, two or more, then its cells to 12) and every
switch (switches(): an 18 x 9 outline of one ink) against §3: an empty pip one dot in its cell's middle on the middle
row, `faint` (`muted` on the band); a switch on its knob filled 1 px in from the right in `text`, off hollow 1 px in from
the left in `faint` (`muted` on the band). Out: DIR/level.png (each at 4x), DIR/level.tsv (theme, area/state, x, y,
pips or switch, what it shows, finding or "ok").

heading — every panel heading, found by its waku (separator kind `waku`): the name's `strong` ink to the rule's start
stop against §4's 8 px (F20); from the panel's hairline the icon's middle and the name's cell on the face's 8 px grid,
each against the heading most often met (§4 names no common origin: F11). Out: DIR/heading.png (icon to rule at 4x),
DIR/heading.tsv (theme, area/state, x, y, the icon's size, its middle from the hairline, the name's cell, name to rule,
finding or "ok").

field — every panel's field (an `inset` band with a hairline within 40 px) against §4 Field (judge_field): 21 rows,
its paper as a band's, its `accent_lo` rule, its `faint` sign's middle on the icon column's, the find sign as FIND, the
cursor a 7 x 11 `accent` block. Out: DIR/field.png (its first 64 columns at 4x), DIR/field.tsv (theme, area/state, x,
y, w, h, finding or "ok").

caret — every text screen's search line (a 2 x 20 `accent` caret after §7's 5 x 10 chevron; one with none is a list's
row edge) and foot's 10 x 20 block (run_carets): the chevron's ink and its air to the caret against the theme's usual
(F15, F27). Out: DIR/caret.png (the chevron and the caret at 4x), DIR/caret.tsv (theme, area/state, x, y, caret or
block, its chevron, finding or "ok").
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
    """every ink the theme names, hex → its names: panel.conf's first, then waybar.css's (`rule`, the windows' hairline)
    and dwl.colors' (`border`, `focus`: a window's frame)"""
    d = THEMES / theme
    conf = re.findall(r"^(\w+)=([0-9a-f]{6})", (d / "panel.conf").read_text(), re.M)
    conf += re.findall(r"@define-color ([\w-]+)\s+#([0-9a-f]{6})", (d / "waybar.css").read_text())
    conf += [(n, h) for n, h in re.findall(r"^(\w+) ([0-9a-f]{6})", (d / "dwl.colors").read_text(), re.M)
             if n in ("border", "focus", "urgent", "stair")]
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
ROLE = {"rule": ("edge2", "accent", "accent_lo"), "box": ("edge2",), "rail": ("edge2",), "waku": ("edge2",),
        "dotted": ("edge2",)}   # (each kind's inks, in its own mood: §7 a text screen's rules, boxes and rails
                                # `edge2` (btop's, cp4), its heading's rule `accent` as far as read; the field's
                                # `accent_lo` (§4 Field); a dashed track is listed, never judged)
BRASS = ("kanagu_hi", "kanagu", "kanagu_lo", "gold")
PAPER = ("ground", "surface", "key", "inset", "band", "select")   # (what a line in an ink no separator has is drawn on:
                                                                  # not a rod's lacquer, not another line's ink)
FRAME = ("border", "focus", "urgent", "hair")   # (a window's frame in dwl's inks, a panel's or the chess board's in
                                                # its hairline: the frame finder's)
NOT_OURS = ("apps/browser-page",)     # (a web page draws its own lines)


def hexname(rgb, pal):
    """a pixel's token, or its hex where the theme names none"""
    return ink_name(rgb, pal) or "#%02x%02x%02x" % tuple(int(v) for v in rgb)


def on_paper(px, ground, pal):
    """whether a row of pixels px is the shot's ground or a paper of the theme (PAPER)"""
    m = tuple(int(v) for v in np.median(px, axis=0))
    return max(abs(u - v) for u, v in zip(m, ground, strict=True)) <= GLASS or ink_name(m, pal) in PAPER


def paper(px, rgb):
    """whether a row of pixels px is paper beside a line of rgb: nine in ten of them one colour (within GLASS), not the
    line's"""
    m = np.median(px, axis=0)
    return near_row(px, m).mean() >= 0.9 and np.abs(m - np.array(rgb)).max() > GLASS


def deep(a, yy, y, x0, x1, step, past):
    """whether the paper on row yy beside a line on row y (x0..x1) is two rows deep (yy + step the same) and, if past,
    lies 4 px past each of its ends on row y — or a frame's edge stands there (a column of one ink 7 rows high across
    its row, a pixel past it: Firefox's tab strip line, its window's side to side)"""
    h, w, _ = a.shape
    if not 0 <= yy + step < h:
        return False
    m = np.median(a[yy, x0:x1 + 1], axis=0)
    def end(x, dx):
        if 0 <= x + 4 * dx < w and near_row(a[[y], [x + 4 * dx]], m).all():
            return True
        e = x + dx
        return 0 <= e < w and 3 <= y < h - 3 and near_row(a[y - 3:y + 4, e], a[y - 3, e]).all() and not near_row(a[[y - 3], [e]], m).all()
    return near_row(a[yy + step, x0:x1 + 1], m).mean() >= 0.9 and (not past or end(x0, -1) and end(x1, 1))


def span(a, x, y, yb, rgb):
    """how far a side of rgb runs up from row y or down from row yb at column x"""
    h, w, _ = a.shape
    if not 0 <= x < w:
        return 0
    col = near_row(a[:, x], rgb)
    up = y
    while up > 0 and col[up - 1]:
        up -= 1
    down = yb
    while down + 1 < h and col[down + 1]:
        down += 1
    return max(y - up, down - yb)


def opposite(a, y, yb, x0, x1, rgb, joined=True):
    """how far the nearest row of rgb as long as a line (x0..x1, nine in ten of it) lies over or under it, within 62
    px, joined to it by a side of rgb at one of its ends (within 9 px, seven tenths of the way: a rounded corner's): its own box's other edge,
    not the foot of a box over it (unless not joined: a rounded field's antialiased corners); 63 none"""
    h, w, _ = a.shape
    cols = [x for x in range(x0 - 9, x0 + 2)] + [x for x in range(x1 - 1, x1 + 10)]
    for d in range(2, 63):
        for yy in (y - d, yb + d):
            if 0 <= yy < h and near_row(a[yy, x0:x1 + 1], rgb).mean() >= 0.9:
                lo, hi = (yy + 1, y - 1) if yy < y else (yb + 1, yy - 1)
                if not joined or any(0 <= x < w and near_row(a[lo:hi + 1, x], rgb).mean() >= 0.7 for x in cols):
                    return d
    return 63


def underline(a, y, x0, x1):
    """whether a line on row y (x0..x1) underlines words: on the 12 rows over it, those that are glyphs (a pixel off
    the paper in at most 65 % of its columns: not a fill) mark 15 % of its columns or more, the first and the last
    within 6 px of its ends, no gap in them wider than 48 px (a heading's rule under a name and a date is a rule)"""
    if y < 12:
        return False
    rows = a[y - 12:y, x0:x1 + 1].astype(np.int16)
    off = np.abs(rows - np.median(a[y - 1, x0:x1 + 1], axis=0)).max(axis=2) > GLASS
    glyphs = off[off.mean(axis=1) <= 0.65].any(axis=0)
    xs = np.where(glyphs)[0]
    return glyphs.mean() >= 0.15 and xs[0] <= 6 and xs[-1] >= x1 - x0 - 6 and np.diff(xs).max(initial=0) <= 48


def separators(a, pal, keys=(), shadows=(), rail=False):
    """the lines of a shot: (y, x0, x1, ink, gaps, thick, box) — runs on one row of one ink (within GLASS), any ink
    but the shot's ground and the brass, gaps up to 4 bridged; 40 px or more (8 or more off a junction, or where the
    row goes on in another separator ink: btop's ├─ stubs), up to 3 rows thick (the top row stands for it; 4 or more
    is a filled shape); a box's edge (a side of its ink going only up or only down from an end) kept as a box unless
    its ink is a window's frame or a fitting is at its end (a panel's kanagu: the frame finder's); a side going both
    ways is a junction, ├ ┤: a divider, judged as a rule. A shot's rails: separators(a.transpose(1, 0, 2), …)"""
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
            name = ink_name(rgb, pal)
            if x1 - x0 + 1 < 8 or name in BRASS or near(rgb, ground) or (gaps and name not in SEP_INKS):
                continue                     # (broken in an ink no separator has: a pattern, a graph's grid, glyphs)
            def side(x, up, y=y, rgb=rgb):
                return 0 <= x < w and (near_row(a[y - 4:y, x], rgb).all() if up else near_row(a[y + 1:y + 5, x], rgb).all()) \
                    if (y >= 4 if up else y + 5 <= h) else False
            if 0 < y and near_row(a[y - 1, x0:x1 + 1], rgb).mean() > 0.5:
                continue                     # (not its top row: the top row stands for a line 2 or 3 rows thick)
            thick = 1
            while y + thick < h and near_row(a[y + thick, x0:x1 + 1], rgb).mean() > 0.5:
                thick += 1
            if thick > 3:
                continue                     # (4 rows or more: a filled shape, not a line)
            yb = y + thick - 1               # (its bottom row: a thick frame's side goes down from there)
            def side_b(x, up, rgb=rgb, yb=yb):
                return side(x, 1) if up else (0 <= x < w and yb + 5 <= h and near_row(a[yb + 1:yb + 5, x], rgb).all())
            ends = [(x0 - 1, x0), (x1, x1 + 1)]
            junction = any(side(x, 1) and side_b(x, 0) for e in ends for x in e)
            onward = any(0 <= x < w and ink_name(a[y, x], pal) in SEP_INKS and not near(tuple(int(v) for v in a[y, x]), rgb)
                         for x in (x0 - 1, x1 + 1))
            if x1 - x0 + 1 < 40 and not (name in SEP_INKS and (junction or onward) and 0 < y < h - 1 and all(
                    (np.abs(a[yy, x0 + 1:x1].astype(np.int16) - a[yy, x0 + 1].astype(np.int16)) <= GLASS).all() for yy in (y - 1, y + 1))):
                continue                     # (a short one: off a junction or going on in another ink, paper over and under it
                                             # inside its ends: a junction's side passes its end)
            if any(kx0 - 1 <= x0 and x1 <= kx1 + 1 and ky0 - 1 <= y <= ky1 + 1 for kx0, ky0, kx1, ky1 in keys):
                continue                     # (a key's top line or foot)
            if thick == 1 and 2 <= y < h - 2 and len({tuple(np.median(a[yy, x0:x1 + 1], axis=0).astype(int)) for yy in (y - 2, y - 1, y + 1, y + 2)}) == 4:
                continue                     # (in a picture: a wallpaper thumbnail's sky, a colour a row, one a value from the ink)
            sides = [0 <= yy < h and (name in SEP_INKS or paper(a[yy, x0:x1 + 1], rgb)) for yy in (y - 1, yb + 1)]
            if not any(ok and deep(a, yy, y, x0, x1, yy - (y if yy < y else yb), name not in SEP_INKS)
                       and (name in SEP_INKS or on_paper(a[yy, x0:x1 + 1], ground, pal))
                       for ok, yy in zip(sides, (y - 1, yb + 1), strict=True)):
                continue                     # (a line is drawn on paper, on one side two rows deep — not a rod's or a
                                             # bevel's stack of inks; in another ink than a separator's, that paper one
                                             # colour and going on past both its ends on its row too — not a graph's
                                             # column, a glyph's stroke)
            if yb + 1 < h and any(np.abs(srgb * al + a[yb + 1, x0] * (1 - al) - np.array(rgb)).max() <= 3 for srgb, al in shadows):
                continue                     # (a floating panel's shadow row: dwl.colors' shadow over what is under it)
            if not rail and underline(a, y, x0, x1):
                continue                     # (an underline: the typing lesson's typed words, a link's: the words' own)
            if thick > 1 and x1 + 3 < w and ink_name(a[y + thick // 2, x1 + 2], pal) in SEP_INKS \
                    and ink_name(a[y + thick // 2, x1 + 2], pal) != name:
                continue                     # (a meter's lit part, its track going on past its end in a quiet ink: cp6)
            box = any(not any(side(x, 1) and side_b(x, 0) for x in e) and any(side(x, 1) or side_b(x, 0) for x in e)
                      for e in ends)      # (an end on a corner: a side one way only)
            fitted = False
            for x in (x0 - 1, x1 + 1):       # (a fitting at its end: a panel's frame, unless it is a waku's stop)
                if 0 <= x < w:
                    stop = [ink_name(a[yy, x], pal) for yy in (y - 1, y + 1)] == ["kanagu_hi", "kanagu_lo"]
                    if not stop and any(ink_name(a[yy, xx], pal) in BRASS
                                        for yy in range(max(y - 1, 0), min(y + 2, h)) for xx in range(max(x - 1, 0), min(x + 2, w))):
                        fitted = True
            if name not in SEP_INKS and not all(s_ and on_paper(a[yy, x0:x1 + 1], ground, pal)
                                                for s_, yy in zip(sides, (y - 1, yb + 1), strict=True)):
                continue                     # (in an ink no separator has: paper of the theme on both sides — not a rod's
                                             # last band on the desk, a picture's edge)
            if fitted or (box and ({name} | set(pal.get(tuple(int(v) for v in rgb), ()))) & set(FRAME)):
                continue
            rounded = not gaps and name in SEP_INKS and all(any(0 <= y + dy < h and 0 <= x + dx * k < w and near(tuple(int(v) for v in a[y + dy, x + dx * k]), rgb)
                              for dy in (-1, 1) for k in range(2, 7)) for x, dx in ((x0, -1), (x1, 1)))
            box = box or rounded             # (a rounded box's edge, unbroken: its ink steps off the row at both ends, a field's frame)
            tall = max(span(a, x, y, yb, rgb) for x in (x0 - 1, x0, x1, x1 + 1))
            if box and name == "faint":
                continue                     # (a picture's frame: §7 A picture in a screen, its outermost pixel a `faint`
                                             # hairline — Super+W's preview, Super+R's cover)
            if box and not rounded and x1 - x0 > 8:
                down = any(side_b(x, 0) for e in ends for x in e)
                inner, outer = (yb + 2, y - 1) if down else (y - 2, yb + 1)
                if 0 <= inner < h and 0 <= outer < h and np.abs(np.median(a[inner, x0 + 3:x1 - 2], axis=0)
                                                                - np.median(a[outer, x0 + 3:x1 - 2], axis=0)).max() > 2 * GLASS:
                    continue                 # (a picture's frame: what it holds is not the paper round it — the
                                             # wallpaper preview's screen in `faint`, bin/kawa-wallpaper make_preview)
            if box and (x1 - x0 + 1 <= 62 if rail else tall <= 62 and opposite(a, y, yb, x0, x1, rgb) <= 62) \
                    or rounded and opposite(a, y, yb, x0, x1, rgb, joined=False) <= 62:   # (its corners antialiased)
                continue                     # (a closed frame 62 px tall or less, its other edge there: a key's, a word's or a
                                             # field's, cp5 and cp6 — not a box's top cut short by a title's ┐ ┌)
            out.append((y, x0, x1, hexname(rgb, pal), gaps, thick, box))
    return out


def dotted(a, pal):
    """the dotted rules of a shot (the notes' page: 1 px every 2): (y, x0, x1, ink, gaps) — 20 dots or more of one
    separator ink at a pitch of 2 on one row, each alone (no ink beside it on its row, nor on the rows over and under it
    a pixel either side: a dither is no rule); one dot missing bridged and kept as a gap"""
    h, w, _ = a.shape
    out = []
    for rgb, names in pal.items():
        if names[0] not in SEP_INKS:
            continue
        m = mask(a, rgb, GLASS)
        pad = np.zeros((h + 2, w + 2), bool)
        pad[1:-1, 1:-1] = m
        alone = m & ~pad[1:-1, :-2] & ~pad[1:-1, 2:] & ~pad[:-2, :-2] & ~pad[:-2, 2:] & ~pad[2:, :-2] & ~pad[2:, 2:]
        for y in np.where(alone.sum(axis=1) >= 20)[0]:
            xs = np.where(alone[y])[0].tolist()
            run = [xs[0]]
            for x in xs[1:] + [None]:
                if x is not None and x - run[-1] in (2, 4):
                    run.append(x)
                    continue
                if len(run) >= 20:
                    gaps = [(p + 2, p + 2) for p, q in zip(run, run[1:], strict=False) if q - p == 4]
                    out.append((int(y), run[0], run[-1], names[0], gaps, 1, False))
                run = [x]
    return out


def judge_separator(a, line, pal, rail=False, state=""):
    """(kind, findings) of one line (a rail's on the shot turned: a.transpose(1, 0, 2))"""
    y, x0, x1, ink, gaps, thick, box = line

    def name(x, yy):
        return ink_name(a[yy, x], pal) if 0 <= x < a.shape[1] and 0 <= yy < a.shape[0] else ""
    studs = [g for g in gaps if any(name(x, y) in ("kanagu", "gold", "kanagu_hi", "kanagu_lo") for x in range(g[0], g[1] + 1))]
    if not studs and len(gaps) >= 3 and len({g1 - g0 for g0, g1 in gaps}) == 1 \
            and len({b[0] - a[0] for a, b in zip(gaps, gaps[1:], strict=False)}) == 1:
        return "dashed", []
    if not studs:
        kind = "rail" if rail else "box" if box else "rule"
        f = [f"broken at x {gaps[0][0]}" + (f" and {len(gaps) - 1} more" if len(gaps) > 1 else "")] if gaps else []
        for where, x in (("start", x0 - 1), ("end", x1 + 1)):     # (its row going on in another line's ink: btop's
            other = name(x, y) if 0 <= x < a.shape[1] else ""      # junction cells in its box's, row cp4)
            side = 0 < y < a.shape[0] - 1 and other in (name(x, y - 1), name(x, y + 1))   # (a frame's side it ends on)
            if other in SEP_INKS and other != ink and not side and {ink, other} != {"accent", "edge2"}:
                f.append(f"one line in two inks: `{other}` at its {where}")   # (accent then edge2: a rule read so far, §7)
        f += role(kind, ink, thick, state)
        if kind == "rule" and not rail:
            f += through(a, line, pal)
        return kind, f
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
    return "waku", f + role("waku", ink, thick)


THIN = ("-fetch", "rule", "rule")   # (fetch's rule: "a thin rule 14 cells wide in the thin-rule colour", his approved
                                   # bar-and-fetch.md item 2, S172 — v9-spec's thin rules (96, 40, 30) / (176, 120, 100),
                                   # the windows' `rule`; §7 and components.md say so)


def role(kind, ink, thick, state=""):
    """a line's ink and weight against its kind's (ROLE, THIN; §7: 1 px)"""
    ok = ink in ROLE[kind] or (state.endswith(THIN[0]) and (kind, ink) == THIN[1:])
    f = [] if ok else [f"in `{ink}`: a {kind} is `{ROLE[kind][0]}`"]
    return f + ([f"{thick} px thick (spec 1)"] if thick > 1 else [])


def through(a, line, pal):
    """a rule's ink again past its end between words: a run of 4 to 39 px of it (no line of its own) within 120 px, a glyph's ink (not
    the ground, not the rule's) within 5 px on both sides of it (a narrow '1' stands 4 px off its cell's edge) (btop writes a value's space as a cursor move over its
    divider: '7.50─GiB', F31)"""
    y, x0, x1, ink, *_ = line
    w = a.shape[1]
    rgb = a[y, x1]
    row = near_row(a[y], rgb)
    packed = (a[:, :, 0].astype(np.int32) << 16 | a[:, :, 1].astype(np.int32) << 8 | a[:, :, 2]).ravel()
    g = int(np.bincount(packed).argmax())
    ground = np.array((g >> 16, g >> 8 & 255, g & 255), np.int16)
    def glyph(x):
        return 0 <= x < w and not row[x] and np.abs(a[y, x].astype(np.int16) - ground).max() > GLASS
    out, x = [], x1 + 1
    while x < min(x1 + 121, w):
        if not row[x]:
            x += 1
            continue
        s = x
        while x < w and row[x]:
            x += 1
        if 4 <= x - s < 40 and any(glyph(xx) for xx in range(s - 5, s)) and any(glyph(xx) for xx in range(x, x + 5)):
            out.append(f"its ink again between the words past its end: x {s}..{x - 1}")
    return out


def run_separators(sheets, out):
    rows, lines, bad = [], [], 0
    found = {}      # (theme, state) → [(line, kind, findings, rail)], the shot's array
    for theme in ("dark", "light"):
        pal = palette(theme)
        for p in sorted((sheets / theme).glob("*/*.png")):
            if p.name == "_base.png" or f"{p.parent.name}/{p.stem}" in NOT_OURS:
                continue
            a = np.asarray(Image.open(p).convert("RGB"))
            t = a.transpose(1, 0, 2)         # (the shot turned: its rails are rows)
            k = inks(theme)
            keys = typing_caps(a, k) + outlines(mask(a, k["edge2"])) + outlines(mask(a, k["muted"]))
            sh = shadow_inks(theme)
            flat = separators(a, pal, keys, sh)
            rails = separators(t, pal, [(y0, x0, y1, x1) for x0, y0, x1, y1 in keys], sh, rail=True)
            st = f"{p.parent.name}/{p.stem}"
            judged = [(ln, *judge_separator(a, ln, pal, state=st), False) for ln in flat]
            judged += [(ln, *judge_separator(t, ln, pal, rail=True, state=st), True) for ln in rails]
            judged += [(ln, "dotted", [f"broken at x {ln[4][0][0]}" + (f" and {len(ln[4]) - 1} more" if len(ln[4]) > 1 else "")]
                        if ln[4] else [], False) for ln in dotted(a, pal)]
            if judged:
                found[(theme, f"{p.parent.name}/{p.stem}")] = (sorted(judged, key=lambda j: (j[3], j[0][0], j[0][1])), a)
    # (the same line, the same place, in another ink in the other mood: light btop's `edge` beside every other light
    # rule's `edge2`, cp4; matched by its row and an overlap of half the shorter, so a pixel of length between the
    # moods does not hide it. A dashed track's quiet ink is the mood's own, build-themes)
    where = {}
    for (th, st), (js, _) in found.items():
        for ln, kind, _, rail in js:
            where.setdefault((th, st, rail, ln[0]), []).append((ln[1], ln[2], ln[3], kind))
    for (th, st), (js, _) in found.items():
        other = "light" if th == "dark" else "dark"
        for ln, kind, f, rail in js:
            for o0, o1, oink, okind in where.get((other, st, rail, ln[0]), ()):
                if min(ln[2], o1) - max(ln[1], o0) + 1 >= min(ln[2] - ln[1], o1 - o0) / 2 \
                        and "dashed" not in (kind, okind) and oink != ln[3]:
                    f.append(f"the {other} mood draws it `{oink}`")
                    break
    for (theme, state), (js, a) in found.items():
        tiles = []
        for ln, kind, f, rail in js:
            y, x0, x1, ink = ln[:4]
            b = a.transpose(1, 0, 2) if rail else a
            lines.append(f"{theme}\t{state}\t{y if rail else x0}\t{x0 if rail else y}\t{x1 - x0 + 1}\t{ink}\t{kind}\t{'; '.join(f) or 'ok'}")
            bad |= bool(f)
            ends = [b[max(y - 4, 0):y + 5, max(x0 - 4, 0):x0 + 20], b[max(y - 4, 0):y + 5, max(x1 - 19, 0):x1 + 5]]
            if rail:                         # (a rail's two ends as they stand: upright)
                ends = [e.transpose(1, 0, 2) for e in ends]
            c = Image.new("RGB", (sum(e.shape[1] for e in ends) + 4, max(e.shape[0] for e in ends)), (128, 128, 128))
            c.paste(Image.fromarray(np.ascontiguousarray(ends[0])), (0, 0))
            c.paste(Image.fromarray(np.ascontiguousarray(ends[1])), (ends[0].shape[1] + 4, 0))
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


def theme_inks(theme):
    """every ink of panel.conf by name"""
    return {n: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
            for n, h in re.findall(r"^(\w+)=([0-9a-f]{6})", (THEMES / theme / "panel.conf").read_text(), re.M)}


def corners(a, k, st):
    """every gold corner of a shot: (kind, which corner, x, y of its frame's corner pixel, findings)"""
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
    return found


def shots(sheets, theme):
    for p in sorted((sheets / theme).glob("*/*.png")):
        if p.name != "_base.png" and f"{p.parent.name}/{p.stem}" not in NOT_OURS:
            yield f"{p.parent.name}/{p.stem}", np.asarray(Image.open(p).convert("RGB"))


def run_corners(sheets, out):
    rows, lines, bad = [], [], 0
    for theme in ("dark", "light"):
        k, st = theme_inks(theme), stair_ink(theme)
        for state, a in shots(sheets, theme):
            found = corners(a, k, st)
            if not found:
                continue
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


def shadow_inks(theme):
    """dwl.colors' shadow1 and shadow2 (mako's shadow-color the same two): rgb and their alpha 0-1"""
    t = dict(re.findall(r"^(shadow[12]) ([0-9a-f]{8})", (THEMES / theme / "dwl.colors").read_text(), re.M))
    return [(np.array([int(t[n][i:i + 2], 16) for i in (0, 2, 4)], float), int(t[n][6:], 16) / 255) for n in ("shadow1", "shadow2")]


def frames(found):
    """the frames four corners of one kind make: (kind, x0, y0, x1, y1), each top left with the nearest top right on
    its row and bottom left on its column whose bottom right is there too; and how many corners made none"""
    out, used = [], set()
    for kind in ("kanagu", "stair"):
        at = {(nm, x, y) for kd, nm, x, y, _ in found if kd == kind}
        for _, x0, y0 in sorted(c for c in at if c[0] == "tl"):
            for x1 in sorted(x for nm, x, y in at if nm == "tr" and y == y0 and x > x0 + 16):
                y1 = next((y for y in sorted(y for nm, x, y in at if nm == "bl" and x == x0 and y > y0 + 16)
                           if ("br", x1, y) in at), None)
                if y1 is not None:
                    out.append((kind, x0, y0, x1, y1))
                    used |= {("tl", x0, y0), ("tr", x1, y0), ("bl", x0, y1), ("br", x1, y1)}
                    break
    return out, sum(1 for kd, nm, x, y, _ in found if (nm, x, y) not in used)


def hx(px):
    return "%02x%02x%02x" % tuple(int(v) for v in px)


def judge_frame(a, box, shades, names):
    """(hairline ink, shadow inks, findings) of one frame: its four hairlines past the fittings one ink; a floating
    frame's shadow (kanagu) two rows under, the first from x 1 to under the right hairline, the second from x 2 a pixel
    further, the column right from the third row in the second's ink, its own corner left out — each pixel dwl.colors'
    shadow1 or shadow2 laid over what is under it (read two rows further down, or two columns further right, where that
    is flat), rounded: more than 2 off, or nearer what is under it than the blend, is its shape; 1 or 2 its ink; a
    tiled one (stair) none"""
    kind, x0, y0, x1, y1 = box
    h, w, _ = a.shape
    f = []
    sides = {"top": a[y0, x0 + 12:x1 - 11], "bottom": a[y1, x0 + 12:x1 - 11],
             "left": a[y0 + 12:y1 - 11, x0], "right": a[y0 + 12:y1 - 11, x1]}
    inks = {}
    for nm, px in sides.items():
        if len(px) == 0:
            continue
        cs = {hx(v) for v in px}
        main = max(cs, key=lambda c: sum(1 for v in px if hx(v) == c))
        inks[nm] = main
        if len(cs) > 1:
            i = next(i for i, v in enumerate(px) if hx(v) != main)
            f.append(f"{nm} hairline broken at {'x' if nm in ('top', 'bottom') else 'y'} "
                     f"{(x0 + 12 if nm in ('top', 'bottom') else y0 + 12) + i} ({hx(px[i])})")
    if len(set(inks.values())) > 1:
        f.append("hairlines in " + ", ".join(f"{n} {c}" for n, c in inks.items()))
    hair = names.get(inks.get("top", ""), inks.get("top", ""))
    if y1 + 3 >= h or x1 + 3 >= w:
        return hair, "", f + ["its shadow off the shot"] if kind == "kanagu" else f
    r1 = a[y1 + 1, x0 + 1:x1 + 1]
    if kind == "stair":
        if len({hx(v) for v in r1}) == 1 and hx(r1[0]) != hx(a[y1 + 3, x0 + 1]):
            f.append(f"a shadow under it ({hx(r1[0])})")
        return hair, "", f
    (s1, al1), (s2, al2) = shades
    parts = {   # (each shadow pixel, the pixel under it: the same column two rows further, or the same row two further)
        "its first row under": ([(x, y1 + 1) for x in range(x0 + 1, x1 + 1)], s1, al1),
        "its second row under": ([(x, y1 + 2) for x in range(x0 + 2, x1 + 2)], s2, al2),
        "its column right": ([(x1 + 1, y) for y in range(y0 + 2, y1 + 1)], s2, al2),
        "its ends (the shadow's own corner, a pixel before each row and the column)":
            ([(x0, y1 + 1), (x1 + 1, y1 + 1), (x0 + 1, y1 + 2), (x1 + 1, y0 + 1)], None, 0),
        "a third row or a second column": ([(x, y1 + 3) for x in range(x0 + 2, x1 + 2)] + [(x1 + 2, y) for y in range(y0 + 2, y1 + 3)], None, 0)}
    off, shape = [], []
    for nm, (px, ink, al) in parts.items():
        bad = 0
        for x, y in px:
            ux, uy = (x, y1 + 4) if y > y1 else (x1 + 3, y)
            if ux + 1 >= w or uy + 1 >= h or (a[uy, ux] != (a[uy + 1, ux] if y > y1 else a[uy, ux + 1])).any():
                continue                     # (what is under it not flat here: no telling)
            under = a[uy, ux].astype(float)
            want = np.rint(ink * al + under * (1 - al)) if ink is not None else under
            d = int(np.abs(a[y, x] - want).max())
            none = int(np.abs(a[y, x] - under).max())     # (a dark shadow2 over a dark ground: 2 values from it)
            if d > 2 or (d and ink is None) or (ink is not None and d > none):
                bad += 1
            elif d:
                off.append((x, y, hx(a[y, x]), hx(want)))
        if bad:
            shape.append(f"{nm}: {bad} px not the shadow's blend")
    if off and not shape:
        x, y, got, want = off[0]
        f.append(f"{len(off)} shadow px a value off the blend of dwl.colors' shadow1/shadow2, the first {got} for {want} at {x},{y}")
    return hair, f"{hx(a[y1 + 1, x0 + 1])} {hx(a[y1 + 2, x0 + 2])}", f + shape


def run_frames(sheets, out):
    rows, lines, bad, loose = [], [], 0, 0
    for theme in ("dark", "light"):
        k, st, shades = theme_inks(theme), stair_ink(theme), shadow_inks(theme)
        names = {}
        for src in ("dwl.colors", "panel.conf"):     # (the hairline's ink by its name: dwl's first, a window's)
            for n, c in re.findall(r"^(\w+)[ =]([0-9a-f]{6})", (THEMES / theme / src).read_text(), re.M):
                names.setdefault(c, n)
        for state, a in shots(sheets, theme):
            boxes, n = frames(corners(a, k, st))
            loose += n
            if not boxes:
                continue
            tiles = []
            for box in sorted(boxes, key=lambda b: (b[2], b[1])):
                kind, x0, y0, x1, y1 = box
                hair, shade, f = judge_frame(a, box, shades, names)
                lines.append(f"{theme}\t{state}\t{x0}\t{y0}\t{x1 - x0 + 1}\t{y1 - y0 + 1}\t"
                             f"{'floating' if kind == 'kanagu' else 'tiled'}\t{hair}\t{shade or '-'}\t{'; '.join(f) or 'ok'}")
                bad |= bool(f)
                ends = [a[max(y0 - 3, 0):y0 + 17, max(x0 - 3, 0):x0 + 17], a[y1 - 16:y1 + 5, x1 - 16:x1 + 5]]
                c = Image.new("RGB", (sum(e.shape[1] for e in ends) + 4, max(e.shape[0] for e in ends)), (128, 128, 128))
                c.paste(Image.fromarray(ends[0]), (0, 0))
                c.paste(Image.fromarray(ends[1]), (ends[0].shape[1] + 4, 0))
                c = c.resize((c.width * 4, c.height * 4), Image.NEAREST)
                if f:
                    ImageDraw.Draw(c).rectangle((0, 0, c.width - 1, c.height - 1), outline=(255, 0, 255), width=2)
                tiles.append(c)
            rows.append((f"{theme} {state}", tiles))
    (out / "frame.tsv").write_text("theme\tstate\tx\ty\tw\th\tkind\thairline\tshadow\tfinding\n" + "\n".join(lines) + "\n")
    sheet(rows, out / "frame.png")
    off = sum(1 for ln in lines if not ln.endswith("\tok"))
    print(f"frame: {len(lines)} frames on {len(rows)} shots ({loose} corners in none: covered or cut), {off} off spec"
          f" → {out}/frame.tsv, frame.png")
    return 1 if bad else 0


POINTER = (1, 2, 3, 4, 5, 4, 3, 2, 1)   # (the band's pointer, a row at a time: §4 Cursor)


def bands(a, ink):
    """the bands of ink in a shot: on each row, its pixels split where none come for more than 24 px (a picture on a
    band is 16 wide at most); a part 60 px or more and half of it the ink, 4 rows or more on end with the same first and
    last x, two such joined where the columns at both ends go on between them: (x0, y0, x1, y1)"""
    m = mask(a, ink)
    spans = {}
    for y in np.where(m.sum(axis=1) >= 60)[0]:
        xs = np.where(m[y])[0]
        cuts = np.where(np.diff(xs) > 25)[0]
        for part in np.split(xs, cuts + 1):
            if len(part) >= 60 and len(part) * 2 >= part[-1] - part[0] + 1:
                spans.setdefault((int(part[0]), int(part[-1])), []).append(int(y))
    out = []
    for (x0, x1), ys in spans.items():
        run = [ys[0]]
        for y in ys[1:] + [None]:
            if y is not None and y == run[-1] + 1:
                run.append(y)
                continue
            if len(run) >= 4:
                out.append((x0, run[0], x1, run[-1]))
            run = [y]
    out.sort(key=lambda b: (b[0], b[2], b[1]))
    merged = []     # (one band whose middle is mostly something else, an instrument's meter: its two ends' columns go on)
    for b in out:
        p = merged[-1] if merged else None
        if p and (b[0], b[2]) == (p[0], p[2]) and all(m[y, b[0]] and m[y, b[2]] for y in range(p[3] + 1, b[1])):
            merged[-1] = (p[0], p[1], p[2], b[3])
        else:
            merged.append(b)
    return sorted(merged, key=lambda b: (b[1], b[0]))


def judge_band(a, box, k):
    """(kind, findings) of a cursor band: a panel's (a `hair` column within 40 px either side of its middle row) against
    design-system §3: 21 rows (21 of a row's 24; an instrument's two rows 45, §3 instrument); the family's (214 wide) 20 px of paper from either hairline, any other panel's 8; its
    pointer 5 x 9 of `select_edge` (1 2 3 4 5 4 3 2 1) in its first 16 columns, from 6 px in (its middle on 8), centred
    on its rows; the name on it `text_on_select`. With no hairline it is a text screen's row (cp6): listed, not judged"""
    x0, y0, x1, y1 = box
    f = []
    mid = (y0 + y1) // 2
    hair = mask(a[mid:mid + 1], k["hair"])[0]
    left = [x for x in range(x0 - 1, max(x0 - 40, -1), -1) if hair[x]]
    right = [x for x in range(x1 + 1, min(x1 + 40, a.shape[1])) if hair[x]]
    if not left and not right:
        return "text", []
    if (y1 - y0 + 1 - 21) % 24 or y1 - y0 + 1 < 21:
        f.append(f"{y1 - y0 + 1} rows (spec 21, an instrument's two rows 45)")
    air = (x0 - left[0] - 1 if left else None, right[0] - x1 - 1 if right else None)
    want = 20 if x1 - x0 + 1 == 214 else 8
    if air != (want, want):
        f.append("paper to the hairlines " + " and ".join("none in 40 px" if v is None else f"{v} px" for v in air) + f" (spec {want})")
    pm = mask(a[y0:y1 + 1, x0:x0 + 16], k["select_edge"])
    if not pm.any():
        f.append("no pointer")
    else:
        ys, xs = np.where(pm)
        widths = tuple(int(pm[y].sum()) for y in range(ys.min(), ys.max() + 1))
        if widths != POINTER:
            f.append(f"its pointer's rows {' '.join(map(str, widths))} (spec 1 2 3 4 5 4 3 2 1)")
        elif xs.min() != 6 or ys.min() - 0 != (y1 - y0 + 1 - 9) // 2:
            f.append(f"its pointer from {xs.min()},{ys.min()} of the band (spec 6,{(y1 - y0 + 1 - 9) // 2})")
    words = a[y0:y1 + 1, x0 + 16:x1 - 15].reshape(-1, 3)
    inks = {tuple(int(v) for v in px) for px in words} - {k["band"], k["select_edge"]}
    if inks and k["text_on_select"] not in inks:
        f.append("its name not `text_on_select`")
    return "panel", f


def run_bands(sheets, out):
    rows, lines, bad = [], [], 0
    for theme in ("dark", "light"):
        k = theme_inks(theme)
        for state, a in shots(sheets, theme):
            found = bands(a, k["band"])
            if not found:
                continue
            tiles = []
            for box in found:
                x0, y0, x1, y1 = box
                kind, f = judge_band(a, box, k)
                lines.append(f"{theme}\t{state}\t{x0}\t{y0}\t{x1 - x0 + 1}\t{y1 - y0 + 1}\t{kind}\t{'; '.join(f) or 'ok'}")
                bad |= bool(f)
                ends = [a[y0 - 3:y1 + 4, max(x0 - 24, 0):x0 + 40], a[y0 - 3:y1 + 4, x1 - 20:x1 + 25]]
                c = Image.new("RGB", (sum(e.shape[1] for e in ends) + 4, ends[0].shape[0]), (128, 128, 128))
                c.paste(Image.fromarray(ends[0]), (0, 0))
                c.paste(Image.fromarray(ends[1]), (ends[0].shape[1] + 4, 0))
                c = c.resize((c.width * 4, c.height * 4), Image.NEAREST)
                if f:
                    ImageDraw.Draw(c).rectangle((0, 0, c.width - 1, c.height - 1), outline=(255, 0, 255), width=2)
                tiles.append(c)
            rows.append((f"{theme} {state}", tiles))
    (out / "band.tsv").write_text("theme\tstate\tx\ty\tw\th\tkind\tfinding\n" + "\n".join(lines) + "\n")
    sheet(rows, out / "band.png")
    off = sum(1 for ln in lines if not ln.endswith("\tok"))
    print(f"band: {len(lines)} bands on {len(rows)} shots, {off} off spec → {out}/band.tsv, band.png")
    return 1 if bad else 0


def pips(a, k, pal):
    """the levels: 3 x 9 blocks of one ink (lit pips, nothing of it round them) in a row at a pitch of 5, then the
    cells after them to 12; (x of the first, y, ink name, how many lit, the dots: (x, its ink name) of each empty cell)"""
    out = []
    for nm in ("text", "text_on_select", "muted"):
        m = mask(a, k[nm])
        blk = np.ones_like(m)
        for j in range(9):
            for i in range(3):
                blk &= shift(m, i, j)
        blk &= ~shift(m, -1, 4) & ~shift(m, 3, 4) & ~shift(m, 1, -1) & ~shift(m, 1, 9)
        at = {(int(x), int(y)) for y, x in np.argwhere(blk)}
        for x, y in sorted(at):
            if (x - 5, y) in at:
                continue                     # (not the first of its row)
            n = 1
            while (x + 5 * n, y) in at:
                n += 1
            if n < 2 and (x - 5, y) not in at:
                continue                     # (a lone block: a letter's stroke, an I)
            dots = []
            for c in range(n, 12):
                cell = a[y:y + 9, x + 5 * c - 1:x + 5 * c + 4]
                inked = [(int(i) - 1, int(j), ink_name(cell[j, i], pal)) for j, i in np.argwhere(
                    (cell != cell[0, 0]).any(axis=2))]
                dots.append(inked)
            out.append((x, y, nm, n, dots))
    return out


def judge_pips(level, on_band):
    """a level against §3: 12 cells; every empty one a single dot on the pips' middle row (row 4), in its cell's middle
    column (1), `faint` (`muted` on the band)"""
    x, y, nm, n, dots = level
    f = []
    want = "muted" if on_band else "faint"
    for c, inked in enumerate(dots, n):
        if not inked:
            f.append(f"cell {c + 1} empty with no dot")
            break
        if len(inked) != 1:
            f.append(f"cell {c + 1}: {len(inked)} px, not a dot")
            break
        i, j, ink = inked[0]
        if (i, j) != (1, 4):
            f.append(f"the empty cells' dot on column {i} row {j} of the cell (spec its middle, 1,4)")
            break
        if ink != want:
            f.append(f"the empty cells' dot `{ink}` (spec `{want}`)")
            break
    return f


SWITCH = ("x" * 18, "x" + "." * 16 + "x") + tuple("x" + "." * 16 + "x" for _ in range(5)) + ("x" + "." * 16 + "x", "x" * 18)


def switches(a, k):
    """18 x 9 outlines of one ink, corners drawn, nothing of it round them: (x, y, ink name, state, findings) — on: the
    5 x 5 knob filled 1 px in from the right; off: hollow 1 px in from the left"""
    out = []
    for nm in ("text", "faint", "muted", "text_on_select"):
        m = mask(a, k[nm])
        ok = np.ones_like(m)
        for i in range(18):
            ok &= shift(m, i, 0) & shift(m, i, 8)
        for j in range(9):
            ok &= shift(m, 0, j) & shift(m, 17, j)
        ok &= ~shift(m, -1, 4) & ~shift(m, 18, 4)
        for y, x in np.argwhere(ok):
            x, y = int(x), int(y)
            inner = m[y + 1:y + 8, x + 1:x + 17]
            knob_on, knob_off = np.zeros((7, 16), bool), np.zeros((7, 16), bool)
            knob_on[1:6, 10:15] = True
            knob_off[1:6, 1:6] = True
            knob_off[2:5, 2:5] = False
            state = "on" if (inner == knob_on).all() else "off" if (inner == knob_off).all() else "?"
            f = [] if state != "?" else ["its knob neither filled at the right (on) nor hollow at the left (off)"]
            out.append((x, y, nm, state, f))
    return out


def run_levels(sheets, out):
    rows, lines, bad = [], [], 0
    for theme in ("dark", "light"):
        k = theme_inks(theme)
        pal = palette(theme)
        for state, a in shots(sheets, theme):
            bm = mask(a, k["band"])
            found = []
            for lv in pips(a, k, pal):
                x, y = lv[0], lv[1]
                on_band = bool(bm[y + 4, x - 2])
                found.append(("pips", x, y, 59, f"{lv[3]} lit, `{lv[2]}`", judge_pips(lv, on_band)))
            for x, y, nm, st, f in switches(a, k):
                on_band = bool(bm[y + 4, x - 2])
                want = ("muted" if on_band else "faint") if st == "off" else "text"
                if st != "?" and nm != want:
                    f = f + [f"`{nm}` (spec `{want}` {'on the band' if on_band else 'off it'})"]
                found.append(("switch", x, y, 18, f"{st}, `{nm}`", f))
            if not found:
                continue
            tiles = []
            for kind, x, y, w, what, f in sorted(found, key=lambda t: (t[2], t[1])):
                lines.append(f"{theme}\t{state}\t{x}\t{y}\t{kind}\t{what}\t{'; '.join(f) or 'ok'}")
                bad |= bool(f)
                crop = a[y - 3:y + 12, x - 3:x + w + 3]
                c = Image.fromarray(crop).resize((crop.shape[1] * 4, crop.shape[0] * 4), Image.NEAREST)
                if f:
                    ImageDraw.Draw(c).rectangle((0, 0, c.width - 1, c.height - 1), outline=(255, 0, 255), width=2)
                tiles.append(c)
            rows.append((f"{theme} {state}", tiles))
    (out / "level.tsv").write_text("theme\tstate\tx\ty\tkind\twhat\tfinding\n" + "\n".join(lines) + "\n")
    sheet(rows, out / "level.png")
    off = sum(1 for ln in lines if not ln.endswith("\tok"))
    kinds = {kd: sum(1 for ln in lines if ln.split("\t")[4] == kd) for kd in ("pips", "switch")}
    print(f"level: {kinds['pips']} levels, {kinds['switch']} switches on {len(rows)} shots, {off} off spec → {out}/level.tsv, level.png")
    return 1 if bad else 0


def heading(a, line, k):
    """a panel heading by its waku (line, from separators()): the name's `strong` ink on the rows round the rail
    (row 10 of its 24) left of the start stop, words up to 12 px apart; the icon's `muted` within 24 px left of the
    name; the panel's left hairline within 60 px of it. (stop x, rail y, the name's first and last x, the icon's box or
    None, the hairline's x or None)"""
    y, x0 = line[0], line[1]
    stop = x0 - 1
    rows = slice(max(y - 11, 0), y + 4)
    st = mask(a[rows, max(stop - 400, 0):stop], k["strong"]).any(axis=0)
    xs = np.where(st)[0] + max(stop - 400, 0)
    if not len(xs):
        return None
    last = first = int(xs[-1])
    for x in xs[::-1][1:]:
        if first - x > 12:
            break
        first = int(x)
    mu = mask(a[rows, max(first - 24, 0):first], k["muted"])
    icon = None
    if mu.any():
        jj, ii = np.where(mu)
        icon = (int(ii.min()) + max(first - 24, 0), int(jj.min()) + rows.start, int(ii.max()) + max(first - 24, 0), int(jj.max()) + rows.start)
    left = (icon[0] if icon else first) - 1
    hair = [x for x in range(left, max(left - 60, -1), -1) if mask(a[y:y + 1, x:x + 1], k["hair"])[0, 0]]
    return stop, y, first, last, icon, (hair[0] if hair else None)


def run_headings(sheets, out):
    found = []
    for theme in ("dark", "light"):
        k, pal = theme_inks(theme), palette(theme)
        for state, a in shots(sheets, theme):
            keys = typing_caps(a, k) + outlines(mask(a, k["edge2"])) + outlines(mask(a, k["muted"]))
            for ln in separators(a, pal, keys):
                if judge_separator(a, ln, pal)[0] == "waku":
                    h = heading(a, ln, k)
                    if h:
                        found.append((theme, state, a, h))
    # (§4 names no common origin for the icon and the name: the heading most often met is the measure, F11)
    # (§4 names no common origin for the icon and the name, F11: the heading most often met is the measure, from the
    # panel's hairline: the icon's middle, in half pixels (centred by its ink: an odd width is a half off), and the
    # cell of the face's 8 px grid the name's ink starts in (a letter's ink may start a pixel or two into its cell))
    def usual(v):
        v = [x for x in v if x is not None]
        return max(set(v), key=v.count) if v else None
    mids = [h[4][0] + h[4][2] - 2 * h[5] if h[4] and h[5] is not None else None for *_, h in found]
    cells = [(h[2] - h[5] - 1) // 8 if h[5] is not None else None for *_, h in found]
    um, uc = usual(mids), usual(cells)
    rows, lines, bad = {}, [], 0
    for (theme, state, a, (stop, y, first, last, icon, _)), mid, cell in zip(found, mids, cells, strict=True):
        f = []
        if stop - last - 1 != 8:
            f.append(f"name to rule {stop - last - 1} px (§4: 8; F20)")
        if icon is None:
            f.append("no icon")
        elif mid is not None and abs(mid - um) > 1:
            f.append(f"the icon's middle {mid / 2:g} px from the hairline (the usual {um / 2:g})")
        if cell is not None and cell != uc:
            f.append(f"the name in cell {cell} from the hairline (the usual {uc})")
        iw = f"{icon[2] - icon[0] + 1} x {icon[3] - icon[1] + 1}" if icon else "-"
        lines.append(f"{theme}\t{state}\t{first}\t{y}\t{iw}\t{'-' if mid is None else f'{mid / 2:g}'}\t"
                     f"{'-' if cell is None else cell}\t{stop - last - 1}\t{'; '.join(f) or 'ok'}")
        bad |= bool(f)
        x0 = (icon[0] if icon else first) - 6
        crop = a[y - 14:y + 7, x0:stop + 8]
        c = Image.fromarray(crop).resize((crop.shape[1] * 4, crop.shape[0] * 4), Image.NEAREST)
        if f:
            ImageDraw.Draw(c).rectangle((0, 0, c.width - 1, c.height - 1), outline=(255, 0, 255), width=2)
        rows.setdefault(f"{theme} {state}", []).append(c)
    (out / "heading.tsv").write_text("theme\tstate\tx\ty\ticon\ticon's middle from the hairline\tname's cell\tname to rule\tfinding\n" + "\n".join(lines) + "\n")
    sheet(list(rows.items()), out / "heading.png")
    off = sum(1 for ln in lines if not ln.endswith("\tok"))
    print(f"heading: {len(lines)} headings on {len(rows)} shots, {off} off spec → {out}/heading.tsv, heading.png")
    return 1 if bad else 0


FIND = ("·xxxx····",   # (the find sign, 9 x 9 from 20,6 of the inset: cp1 The field, `menus/help` 584,143)
        "x····x···",
        "x····x···",
        "x····x···",
        "x····x···",
        "·xxxx····",
        "·····xx··",
        "······xx·",
        "·······xx")


def judge_field(a, box, k):
    """a panel's field (an `inset` band) against cp1: 21 rows; the paper to the hairlines as a band's (20 in the family,
    8 in any other panel); the `accent_lo` rule under it, its width; its sign `faint`, its middle on the icon column's
    (24,10 of the inset; an even size a half off), the find sign drawn as FIND (§4 Field: the calculator's an equals, a
    password's a lock); the cursor a 7 x 11 `accent` block from row 5, from x 40 when nothing is typed"""
    x0, y0, x1, y1 = box
    f = []
    if y1 - y0 + 1 != 21:
        f.append(f"{y1 - y0 + 1} rows (spec 21)")
    mid = (y0 + y1) // 2
    hair = mask(a[mid:mid + 1], k["hair"])[0]
    left = [x for x in range(x0 - 1, max(x0 - 40, -1), -1) if hair[x]]
    right = [x for x in range(x1 + 1, min(x1 + 40, a.shape[1])) if hair[x]]
    air = (x0 - left[0] - 1 if left else None, right[0] - x1 - 1 if right else None)
    want = 20 if x1 - x0 + 1 == 214 else 8
    if air != (want, want):
        f.append("paper to the hairlines " + " and ".join("none in 40 px" if v is None else f"{v} px" for v in air) + f" (spec {want})")
    rule = mask(a[y1 + 1:y1 + 2, x0 - 1:x1 + 2], k["accent_lo"])[0]
    if not rule[1:-1].all() or rule[0] or rule[-1]:
        f.append("its rule not `accent_lo` under its width")
    sign = mask(a[y0:y1 + 1, x0 + 8:x0 + 41], k["faint"])
    if not sign.any():
        f.append("no sign")
    else:
        jj, ii = np.where(sign)
        sx0, sx1, sy0, sy1 = int(ii.min()) + 8, int(ii.max()) + 8, int(jj.min()), int(jj.max())
        if abs(sx0 + sx1 - 48) > 1 or abs(sy0 + sy1 - 20) > 1:
            f.append(f"its sign's middle {(sx0 + sx1) / 2:g},{(sy0 + sy1) / 2:g} (spec the icon column's, 24,10)")
        if (sx1 - sx0 + 1, sy1 - sy0 + 1) == (9, 9):
            want_sign = np.array([[c == "x" for c in row] for row in FIND])
            if (sign[sy0:sy1 + 1, sx0 - 8:sx1 - 7] != want_sign).any():
                f.append("its find sign not FIND")
    cur = mask(a[y0:y1 + 1, x0:x1 + 1], k["accent"])
    if not cur.any():
        f.append("no cursor")
    else:
        jj, ii = np.where(cur)
        if (ii.max() - ii.min() + 1, jj.max() - jj.min() + 1, int(cur.sum())) != (7, 11, 77):
            f.append(f"its cursor {ii.max() - ii.min() + 1} x {jj.max() - jj.min() + 1} (spec a 7 x 11 block)")
        elif jj.min() != 5:
            f.append(f"its cursor from row {jj.min()} (spec 5)")
        typed = mask(a[y0:y1 + 1, x0 + 30:x1 + 1], k["text"]).any()
        if not typed and ii.min() != 40:
            f.append(f"its cursor from x {ii.min()} with nothing typed (spec 40)")
    return f


def run_fields(sheets, out):
    rows, lines, bad = [], [], 0
    for theme in ("dark", "light"):
        k = theme_inks(theme)
        for state, a in shots(sheets, theme):
            tiles = []
            for box in bands(a, k["inset"]):
                x0, y0, x1, y1 = box
                mid = (y0 + y1) // 2
                if not mask(a[mid:mid + 1, max(x0 - 40, 0):x1 + 40], k["hair"]).any():
                    continue                 # (an inset not in a panel: a text screen's, cp6)
                f = judge_field(a, box, k)
                lines.append(f"{theme}\t{state}\t{x0}\t{y0}\t{x1 - x0 + 1}\t{y1 - y0 + 1}\t{'; '.join(f) or 'ok'}")
                bad |= bool(f)
                crop = a[y0 - 3:y1 + 4, max(x0 - 24, 0):x0 + 64]
                c = Image.fromarray(crop).resize((crop.shape[1] * 4, crop.shape[0] * 4), Image.NEAREST)
                if f:
                    ImageDraw.Draw(c).rectangle((0, 0, c.width - 1, c.height - 1), outline=(255, 0, 255), width=2)
                tiles.append(c)
            if tiles:
                rows.append((f"{theme} {state}", tiles))
    (out / "field.tsv").write_text("theme\tstate\tx\ty\tw\th\tfinding\n" + "\n".join(lines) + "\n")
    sheet(rows, out / "field.png")
    off = sum(1 for ln in lines if not ln.endswith("\tok"))
    print(f"field: {len(lines)} fields on {len(rows)} shots, {off} off spec → {out}/field.tsv, field.png")
    return 1 if bad else 0


def solid(m, w, h):
    """the top-left pixels of every w x h block of m with none of m on any side of it"""
    ok = np.ones_like(m)
    for j in range(h):
        for i in range(w):
            ok &= shift(m, i, j)
    for j in range(h):
        ok &= ~shift(m, -1, j) & ~shift(m, w, j)
    for i in range(w):
        ok &= ~shift(m, i, -1) & ~shift(m, i, h)
    return [(int(x), int(y)) for y, x in np.argwhere(ok)]


def run_carets(sheets, out):
    """the typing places: foot's block cursor (10 x 20 of `accent`, its outline whole: the letter in it is the ground's
    ink) and a text screen's caret (`screen_caret`, 2 x 20 of `accent`) with §7's chevron before it (the nearest ink left
    of it within 40 px on its rows, 5 x 10; a 2 x 20 block with none is a list's row edge): the chevron's ink (name and
    hex: light `accent` and `accent_text` are one value) and its air to the caret, against the theme's search line most
    often met (§7 names one chevron: F15)"""
    found = []
    for theme in ("dark", "light"):
        k, pal = theme_inks(theme), palette(theme)
        for state, a in shots(sheets, theme):
            m = mask(a, k["accent"])
            for x, y in solid(m, 2, 20):
                ground = a[y + 10, x + 3]
                left = a[y:y + 20, max(x - 40, 0):x]
                ink = (np.abs(left.astype(np.int16) - ground.astype(np.int16)).max(axis=2) > 24)
                if not ink.any():
                    continue                 # (no chevron: a list's 2 px row edge, fzf's, not a caret)
                jj, ii = np.where(ink)
                cx1 = int(ii.max()) + max(x - 40, 0)
                cols = ink[:, :ii.max() + 1]
                cx0 = cx1
                while cx0 - 1 - max(x - 40, 0) >= 0 and cols[:, cx0 - 1 - max(x - 40, 0)].any():
                    cx0 -= 1
                part = ink[:, cx0 - max(x - 40, 0):cx1 - max(x - 40, 0) + 1]
                pj = np.where(part.any(axis=1))[0]
                px = left[pj[0]:pj[-1] + 1, cx0 - max(x - 40, 0):cx1 - max(x - 40, 0) + 1]
                inks = [ink_name(v, pal) for v in px.reshape(-1, 3)
                        if np.abs(v.astype(np.int16) - ground.astype(np.int16)).max() > 24]
                name = max(set(inks), key=inks.count) or "no name"
                hexes = {hx(v) for v in px.reshape(-1, 3) if np.abs(v.astype(np.int16) - ground.astype(np.int16)).max() > 24}
                if (cx1 - cx0 + 1, int(pj[-1] - pj[0] + 1)) == (5, 10):     # (§7's chevron: else no search line's)
                    found.append((theme, state, a, "caret", x, y, (5, 10, f"{name} {'/'.join(sorted(hexes))}", x - cx1 - 1)))
            # (foot's block: 10 x 20 of accent but for its letter: its outline whole)
            ring = np.ones_like(m)
            for i in range(10):
                ring &= shift(m, i, 0) & shift(m, i, 19)
            for j in range(20):
                ring &= shift(m, 0, j) & shift(m, 9, j)
            ring &= ~shift(m, -1, 10) & ~shift(m, 10, 10) & ~shift(m, 5, -1) & ~shift(m, 5, 20)
            for y, x in np.argwhere(ring):
                found.append((theme, state, a, "block", int(x), int(y), None))
    usuals = {}
    for th in ("dark", "light"):
        chevs = [c[6] for c in found if c[0] == th and c[3] == "caret"]
        usuals[th] = max(set(chevs), key=chevs.count) if chevs else None
    rows, lines, bad = {}, [], 0
    for theme, state, a, kind, x, y, chev in found:
        f = []
        usual = usuals[theme]
        if kind == "caret":
            if chev != usual:
                w, h, ink, air = chev
                f.append(f"its chevron {w} x {h} `{ink}`, {air} px to the caret (the usual {usual[0]} x {usual[1]} `{usual[2]}`, {usual[3]} px; F15)")
        what = "-" if chev is None else f"{chev[0]} x {chev[1]} `{chev[2]}`, {chev[3]} px"
        lines.append(f"{theme}\t{state}\t{x}\t{y}\t{kind}\t{what}\t{'; '.join(f) or 'ok'}")
        bad |= bool(f)
        crop = a[max(y - 3, 0):y + 23, max(x - 44, 0):x + 14]
        c = Image.fromarray(crop).resize((crop.shape[1] * 4, crop.shape[0] * 4), Image.NEAREST)
        if f:
            ImageDraw.Draw(c).rectangle((0, 0, c.width - 1, c.height - 1), outline=(255, 0, 255), width=2)
        rows.setdefault(f"{theme} {state}", []).append(c)
    (out / "caret.tsv").write_text("theme\tstate\tx\ty\tkind\tits chevron\tfinding\n" + "\n".join(lines) + "\n")
    sheet(list(rows.items()), out / "caret.png")
    off = sum(1 for ln in lines if not ln.endswith("\tok"))
    kinds = {kd: sum(1 for ln in lines if ln.split("\t")[4] == kd) for kd in ("caret", "block")}
    print(f"caret: {kinds['caret']} carets, {kinds['block']} blocks on {len(rows)} shots, {off} off spec → {out}/caret.tsv, caret.png")
    return 1 if bad else 0


def main(argv):
    if len(argv) < 2 or argv[1] not in ("keycap", "separator", "corner", "frame", "band", "level", "heading", "field", "caret"):
        print(__doc__, file=sys.stderr)
        return 2
    sheets = pathlib.Path(argv[0])
    out = pathlib.Path(argv[argv.index("--out") + 1]) if "--out" in argv else pathlib.Path("/dev/shm/r29/instances")
    out.mkdir(parents=True, exist_ok=True)
    if argv[1] == "separator":
        return run_separators(sheets, out)
    if argv[1] == "corner":
        return run_corners(sheets, out)
    if argv[1] == "frame":
        return run_frames(sheets, out)
    if argv[1] == "band":
        return run_bands(sheets, out)
    if argv[1] == "level":
        return run_levels(sheets, out)
    if argv[1] == "heading":
        return run_headings(sheets, out)
    if argv[1] == "field":
        return run_fields(sheets, out)
    if argv[1] == "caret":
        return run_carets(sheets, out)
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
