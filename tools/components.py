#!/usr/bin/env python3
"""tools/components.py — the component inventory measured (S220.1, row cp1): every part that repeats, read off the
gallery's shots (tools/sheets.sh's DIR: THEME/AREA/STATE.png at 1920 x 1080), both themes, by script.

    python3 -B tools/components.py SHEETS [--out DIR] [--only NAME,…]   the numbers, one block a component
    python3 -B tools/components.py SHEETS --same A,B                   two frames' corners, rows under and column
                                                                       right compared pixel by pixel (S220.2: exit 1
                                                                       with each difference)
    python3 -B tools/components.py SHEETS --crops DIR                  and each reference crop at 1:1
                                                                       (DIR/NAME-THEME.png) and at 4x, the two
                                                                       themes side by side (DIR/NAME-4x.png)

Each component of REFS has one reference: an area/state shot and a box on it (the same box in both themes: the
sheets lay every state where it lies in the other theme). What is measured there:
  every ink in the box, with its count and the palette names it has in that theme (TOKENS: panel.conf,
  dwl.colors, waybar.css, colors.sh of configs/…/themes/THEME; one value under two names is said so);
  a frame's hairline (the ink of each side's middle), its corner pixels (drawn or left out), the fitting in its
  corner (its size and inks: the 12 x 12 kanagu, the bar's stair) and its shadow (the rows under it, the column
  right of it: their inks and extent);
  a rule's run (row, x from and to, ink), a band's rows and ends, a keycap's tile (face, frame, lip, label).
Exit 0 · 2 a shot or a component missing. It judges nothing: docs/components.md writes the spec, cp3 the
instance finder that diffs every other instance against these."""
import pathlib
import re
import sys
from collections import Counter

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
THEMES = ROOT / "configs/home/.config/fedokawaii/themes"


def tokens(theme):
    """hex → the names it has in that theme's files (a name per file it comes from: 'gold' in panel.conf and
    waybar.css may differ, and that is a finding)."""
    d = THEMES / theme
    names = {}

    def add(h, n):
        names.setdefault(h.lower()[:6], []).append(n)
    for line in (d / "panel.conf").read_text().splitlines():
        if m := re.fullmatch(r"(\w+)=([0-9a-fA-F]{6})(?:[0-9a-fA-F]{2})?", line):
            add(m[2], f"panel:{m[1]}")
    for line in (d / "dwl.colors").read_text().splitlines():
        if m := re.fullmatch(r"(\w+) ([0-9a-fA-F]{6})(?:[0-9a-fA-F]{2})?", line):
            add(m[2], f"dwl:{m[1]}")
    for m in re.finditer(r"@define-color\s+([\w-]+)\s+#([0-9a-fA-F]{6})", (d / "waybar.css").read_text()):
        add(m[2], f"bar:{m[1]}")
    for m in re.finditer(r"^C_(\w+)=([0-9a-fA-F]{6})\b", (d / "colors.sh").read_text(), re.M):
        add(m[2], f"sh:{m[1].lower()}")
    return names


def hexof(px):
    return "%02x%02x%02x" % px[:3]


def inks(im, box):
    x, y, w, h = box
    return Counter(hexof(im.getpixel((i, j))) for j in range(y, y + h) for i in range(x, x + w))


def named(h, tok):
    """the ink and its names, each once (panel:gold and bar:gold are one name here: tokens() keeps them apart)"""
    n = list(dict.fromkeys(x.split(":", 1)[1] for x in tok.get(h, ())))
    return f"{h} ({', '.join(n[:4])}{', …' if len(n) > 4 else ''})" if n else f"{h} (no name)"


def run(im, y, x0, x1):
    """the inks along a row from x0 to x1, as runs: [(ink, from, to)]"""
    out = []
    for x in range(x0, x1 + 1):
        c = hexof(im.getpixel((x, y)))
        if out and out[-1][0] == c:
            out[-1][2] = x
        else:
            out.append([c, x, x])
    return out


def frame(im, box, tok):
    """a frame whose hairline's outer edge is the box: hairline, corners, fittings, shadow"""
    x, y, w, h = box
    x1, y1 = x + w - 1, y + h - 1
    ground = hexof(im.getpixel((x - 2, y - 2)))
    hair = {s: hexof(im.getpixel(p)) for s, p in
            (("top", (x + w // 2, y)), ("bottom", (x + w // 2, y1)), ("left", (x, y + h // 2)), ("right", (x1, y + h // 2)))}
    lines = [f"ground outside: {named(ground, tok)}"]
    lines += [f"hairline {s}: {named(c, tok)}" for s, c in hair.items()]
    corners = {"tl": (x, y), "tr": (x1, y), "bl": (x, y1), "br": (x1, y1)}
    lines.append("corner pixels: " + ", ".join(
        f"{k} {'the hairline' if hexof(im.getpixel(p)) == hair['top'] else 'left out (' + hexof(im.getpixel(p)) + ')'}"
        for k, p in corners.items()))
    # the fitting in the top-left corner: what is neither the hairline, the ground nor the frame's inside,
    # in the 12 x 12 from the corner (the kanagu's size; past it a bar's workspace box)
    inside = Counter(hexof(im.getpixel((i, j))) for j in (y + 1, y1 - 1) for i in range(x + 16, x1 - 15)).most_common(1)[0][0]
    fit = [(i, j) for j in range(y, y + 12) for i in range(x, x + 12)
           if hexof(im.getpixel((i, j))) not in (hair["top"], ground, inside)]
    if fit:
        fx0, fy0 = min(i for i, _ in fit), min(j for _, j in fit)
        fx1, fy1 = max(i for i, _ in fit), max(j for _, j in fit)
        rows = [sum(1 for i, j in fit if j == r) for r in range(fy0, fy1 + 1)]
        lines.append(f"fitting (top left): {fx1 - fx0 + 1} x {fy1 - fy0 + 1} from {fx0 - x},{fy0 - y} of the corner; "
                     f"pixels a row {rows}; inks " + ", ".join(named(c, tok) for c, _ in
                                                              Counter(hexof(im.getpixel(p)) for p in fit).most_common()))
    else:
        lines.append("fitting (top left): none")
    lines.append(f"inside: {named(inside, tok)}")
    # the shadow: the 3 rows under the bottom hairline, the 2 columns right of the right one
    for k in (1, 2, 3):
        r = [s for s in run(im, y1 + k, x - 2, x1 + 3) if s[0] != ground]
        lines.append(f"row {k} under: " + ("; ".join(f"{named(c, tok)} x {a - x}..{b - x}" for c, a, b in r) or "the ground"))
    for k in (1, 2):
        col = Counter(hexof(im.getpixel((x1 + k, j))) for j in range(y + 2, y1)).most_common(2)
        lines.append(f"column {k} right: " + ", ".join(f"{named(c, tok)} ×{n}" for c, n in col))
    return lines


def signature(im, box):
    """a frame's pixels that must agree between two frames made one (S220.2): each corner's 12 x 12 from the corner
    (the hairline 'h', its ground outside 'g', its inside 'i', any other ink by its hex: the fitting), mirrored to the
    top left so the four read alike; the two rows under the frame and the column right of it, each as its ink and its
    distance from either end"""
    x, y, w, h = box
    x1, y1 = x + w - 1, y + h - 1
    ground = hexof(im.getpixel((x - 2, y - 2)))
    hair = hexof(im.getpixel((x + w // 2, y)))
    inside = Counter(hexof(im.getpixel((i, j))) for j in (y + 1, y1 - 1) for i in range(x + 16, x1 - 15)).most_common(1)[0][0]

    def cls(i, j):
        c = hexof(im.getpixel((i, j)))
        return {hair: "h", ground: "g", inside: "i"}.get(c, c)
    sig = {}
    for k, (cx, cy, dx, dy) in {"tl": (x, y, 1, 1), "tr": (x1, y, -1, 1), "bl": (x, y1, 1, -1), "br": (x1, y1, -1, -1)}.items():
        sig[f"corner {k}"] = tuple(tuple(cls(cx + dx * i, cy + dy * j) for i in range(12)) for j in range(12))
    for n in (1, 2):
        r = [(c, a - x, x1 - b) for c, a, b in run(im, y1 + n, x - 2, x1 + 3) if c != ground and b - a > 20]
        sig[f"row {n} under"] = tuple(r)
    col = [j for j in range(y, y1 + 4) if hexof(im.getpixel((x1 + 1, j))) != ground]
    sig["column right"] = (hexof(im.getpixel((x1 + 1, y + h // 2))), col[0] - y, y1 - col[-1]) if col else ()
    return sig


def same(sheets, a, b):
    """--same A,B: two frames' signatures compared, theme by theme; each difference said"""
    refs = {r[0]: r for r in REFS}
    bad = 0
    for theme in ("dark", "light"):
        tok = tokens(theme)
        sigs = []
        for name in (a, b):
            _, state, box, _, _ = refs[name]
            im = Image.open(sheets / theme / f"{state}.png").convert("RGB")
            box = box or find_windows(im, tok).get(name)
            sigs.append(signature(im, box))
        diff = [k for k in sigs[0] if sigs[0][k] != sigs[1][k]]
        for k in diff:
            bad = 1
            if k.startswith("corner"):
                rows = [j for j in range(12) if sigs[0][k][j] != sigs[1][k][j]]
                j = rows[0]
                print(f"{theme}: {k}: {a} ≠ {b} on {len(rows)} of 12 rows; row {j}: {' '.join(sigs[0][k][j])} | {' '.join(sigs[1][k][j])}")
            else:
                print(f"{theme}: {k}: {a} {sigs[0][k] or 'none'} | {b} {sigs[1][k] or 'none'}")
        if not diff:
            print(f"{theme}: {a} and {b}: the same corners, rows under and column right")
    return bad


def rule(im, box, tok):
    """a separator: the inked rows in the box, each as its runs"""
    x, y, w, h = box
    ground = Counter(hexof(im.getpixel((i, y))) for i in range(x, x + w)).most_common(1)[0][0]
    lines = [f"paper: {named(ground, tok)}"]
    for j in range(y, y + h):
        r = [s for s in run(im, j, x, x + w - 1) if s[0] != ground]
        if r:
            lines.append(f"row {j - y}: " + "; ".join(f"{named(c, tok)} x {a - x}..{b - x}" for c, a, b in r[:12])
                         + (f"; … {len(r) - 12} runs more" if len(r) > 12 else ""))
    return lines


def parts(im, box, tok):
    """a small part (a keycap, a band and its pointer, a field, a focus line): its paper, then every other ink with its
    box inside the crop (x, y from the box's corner, w x h) and its count"""
    x, y, w, h = box
    c = inks(im, box)
    paper = c.most_common(1)[0][0]
    lines = [f"paper: {named(paper, tok)} ×{c[paper]}"]
    # (the words' own edges, blended by the font's antialiasing: counted, not listed)
    soft = [k for k in c if k != paper and k not in tok and c[k] < 20]
    for ink, n in c.most_common():
        if ink == paper or ink in soft:
            continue
        pts = [(i - x, j - y) for j in range(y, y + h) for i in range(x, x + w) if hexof(im.getpixel((i, j))) == ink]
        ax, ay = min(i for i, _ in pts), min(j for _, j in pts)
        bx, by = max(i for i, _ in pts), max(j for _, j in pts)
        lines.append(f"{named(ink, tok)} ×{n}: {ax},{ay} {bx - ax + 1} x {by - ay + 1}")
    if soft:
        lines.append(f"and {len(soft)} blended inks of the words' edges ({sum(c[k] for k in soft)} px)")
    return lines


# NAME, AREA/STATE, BOX (x, y, w, h), MEASURE, what it is (design-system.md §)
REFS = [
    ("bar-frame", "desktop/desktop", (8, 8, 1904, 26), frame, "the bar's box: border, the stair in yellow (§8)"),
    ("window-frame-focus", "desktop/tiles-2", None, frame, "the focused window's frame (§4, §12)"),
    ("window-frame", "desktop/tiles-2", None, frame, "an unfocused window's frame (§4, §12)"),
    ("window-frame-float", "apps/btop", None, frame, "a floating app window's frame, focused (§4, §12; S222)"),
    ("notice-frame", "notices/notice", (1502, 42, 410, 74), frame, "a notice's frame (mako, §4, §9)"),
    ("keycap", "menus/help", (614, 223, 70, 21), parts, "the keycap, a chord (Super, enter) in a panel (§3, §4)"),
    ("keycap-text", "apps/books", (543, 726, 76, 22), parts, "a key on a text screen (`screen_tile`, §7 Keys)"),
    ("heading-rule", "menus/help", (670, 197, 120, 8), rule, "a panel heading's rule, the waku (§4 Heading)"),
    ("heading-rule-end", "menus/help", (1290, 197, 40, 8), rule, "the waku's end at the content's edge (§4 Heading)"),
    ("rule-text", "apps/books", (620, 370, 380, 12), rule, "a heading's rule on a text screen (§7 Heading)"),
    ("field", "menus/help", (580, 141, 400, 26), parts, "the field: inset, find sign, cursor, rule (§4 Field)"),
    ("band", "launcher/launcher-down", (850, 505, 240, 26), parts, "the cursor's band and its pointer (§3, §4 Cursor)"),
    ("search-books", "apps/books", (552, 404, 40, 24), parts, "Super+R's search line: its chevron and caret (§7 Search line)"),
    ("pips", "quick/quick", (1810, 72, 64, 16), parts, "a level's 12 pips, 5 lit (§3 the family)"),
    ("switch-on", "quick/quick", (1850, 153, 24, 14), parts, "a switch, on: bluetooth (§3 the family)"),
    ("switch-off", "quick/quick", (1850, 178, 24, 14), parts, "a switch, off: night light (§3 the family)"),
    ("heading", "menus/help", (584, 190, 100, 22), parts, "a panel's heading: its icon, its name, the rule's start (§4 Heading)"),
    ("text-cursor", "desktop/terminal-cursor", (221, 50, 30, 30), parts, "the terminal's cursor, lit (foot.ini [cursor])"),
    ("caret", "torrents/torrents-find", (40, 92, 50, 24), parts, "a text screen's search line: its chevron and `screen_caret` (§7)"),
    ("heading-text", "apps/books", (540, 364, 100, 24), parts, "a heading on a text screen: its icon and name (§7 Heading)"),
    ("scroll-indicator", "desktop/terminal-scrolled", (1890, 690, 24, 50), parts, "foot's scrollback indicator by a window's right hairline"),
]


def find_windows(im, tok):
    """the windows on a shot: the tiled ones' boxes, whose top hairline is on y 42, by the dwl inks; a floating one's
    (focused, anywhere): the first row below the bar with a run of the focus ink over 300 px"""
    focus = [h for h, n in tok.items() if "dwl:focus" in n]
    border = [h for h, n in tok.items() if "dwl:border" in n]
    out = {}
    for name, ink in (("window-frame-focus", focus), ("window-frame", border), ("window-frame-float", focus)):
        y = 42
        if name == "window-frame-float":
            y = next((j for j in range(43, im.height - 40) if longest(im, j, ink) > 300), None)
            if y is None:
                continue
        xs = [x for x in range(im.width) if hexof(im.getpixel((x, y))) in ink]
        if not xs:
            continue
        x0, x1 = min(xs) - 1, max(xs) + 1          # (the corner pixel left out, the fitting over the ends)
        while x0 > 0 and hexof(im.getpixel((x0 - 1, y + 20))) in ink:
            x0 -= 1
        x0 = min(x for x in range(x0 - 14, x0 + 2) if hexof(im.getpixel((x, y + 20))) in ink)
        x1 = max(x for x in range(x1 - 1, min(x1 + 14, im.width)) if hexof(im.getpixel((x, y + 20))) in ink)
        ys = [j for j in range(y, im.height) if hexof(im.getpixel((x0 + 20, j))) in ink]
        out[name] = (x0, y, x1 - x0 + 1, max(ys) + 1 - y)
    return out


def longest(im, y, ink):
    """the longest run of one of the inks on row y"""
    best = n = 0
    for x in range(im.width):
        n = n + 1 if hexof(im.getpixel((x, y))) in ink else 0
        best = max(best, n)
    return best


def main(argv):
    if not argv or argv[0] in ("-h", "--help"):
        print(__doc__)
        return 0 if argv else 2
    sheets = pathlib.Path(argv[0])
    crops = None
    only = None
    a = argv[1:]
    while a:
        if a[0] == "--crops":
            crops, a = pathlib.Path(a[1]), a[2:]
        elif a[0] == "--same":
            x, y = a[1].split(",")
            return same(sheets, x, y)
        elif a[0] == "--only":
            only, a = set(a[1].split(",")), a[2:]
        else:
            print(f"components: what is {a[0]}?", file=sys.stderr)
            return 2
    if crops:
        crops.mkdir(parents=True, exist_ok=True)
    bad = 0
    for name, state, box, measure, what in REFS:
        if only and name not in only:
            continue
        print(f"## {name} — {what}; {state}")
        pics = {}
        for theme in ("dark", "light"):
            p = sheets / theme / f"{state}.png"
            if not p.exists():
                print(f"  {theme}: no shot {p}")
                bad = 1
                continue
            im = Image.open(p).convert("RGB")
            tok = tokens(theme)
            b = box or find_windows(im, tok).get(name)
            if not b:
                print(f"  {theme}: not found")
                bad = 1
                continue
            print(f"  {theme}: box {b[0]},{b[1]} {b[2]} x {b[3]}")
            for line in measure(im, b, tok):
                print(f"    {line}")
            pics[theme] = (im, b)
        if crops and len(pics) == 2:
            sheet(name, pics, crops, measure is frame)
    return 2 if bad else 0


def sheet(name, pics, out, is_frame):
    """the reference crops at 1:1 and both themes at 4x: a frame's top-left corner and its bottom-right with the shadow
    (40 x 40 each, side by side), any other part its whole box; 4 px of what is round it"""
    tiles = []
    for theme, (im, (x, y, w, h)) in pics.items():
        if is_frame:
            a = im.crop((x - 4, y - 4, x + 36, y + 36))
            by = max(y + h - 36, y - 4)            # (a frame under 40 px tall, the bar: both halves from the same row)
            b = im.crop((x + w - 36, by, x + w + 4, by + 40))
            c = Image.new("RGB", (a.width + b.width + 4, a.height), (128, 128, 128))
            c.paste(a, (0, 0))
            c.paste(b, (a.width + 4, 0))
        else:
            c = im.crop((x - 4, y - 4, x + w + 4, y + h + 4))
        c.save(out / f"{name}-{theme}.png")
        tiles.append(c.resize((c.width * 4, c.height * 4), Image.NEAREST))
    s = Image.new("RGB", (sum(t.width for t in tiles) + 16 * (len(tiles) + 1), max(t.height for t in tiles) + 32), (128, 128, 128))
    x = 16
    for t in tiles:
        s.paste(t, (x, 16))
        x += t.width + 16
    s.save(out / f"{name}-4x.png")


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
