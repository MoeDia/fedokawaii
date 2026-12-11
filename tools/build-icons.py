#!/usr/bin/env python3
"""tools/build-icons.py — build the desktop's pixel icon font from art/icons.txt.

    python3 tools/build-icons.py            # writes the font and icons.sh
    python3 tools/build-icons.py --preview out.png   # also draws every icon, 8x, centred

Outputs (all committed, so a normal install needs neither Python nor fontTools):
    configs/home/.local/share/fonts/SumiIcons.ttf       "Sumi Icons": bar, menus, notices
    configs/home/.local/share/fonts/SumiIconsTerm.ttf   "Sumi Icons Term": the same drawings
        beside the terminal's face, Sumi Term (JetBrains Mono Nerd Font at 16 px: a 16 px em, so every
        drawing pixel is one screen pixel), each centred in whole 10 px cells (a 12 px icon in
        two: foot draws it from its cell's left edge, into the space after it) and its middle
        on the capitals' middle (11.6 px tall: a 12 px icon from the baseline up)
    configs/home/.config/fedokawaii/icons.sh
    configs/home/.local/share/fonts/SumiBar.ttf         "Sumi Bar": the bar's face — the desktop's one face
        (art/face.txt: capitals 9 px tall and 7 wide, every stroke 1 px, 8 px a character), a small letter
        drawing its capital — and its signs (art/icons-bar.txt, 9 × 9, a capital's height), each sign at the
        bar twin of the icon it is named after, or at a place of its own (the design he approved, S166,
        refined S171)
    configs/home/.local/share/fonts/SumiFace.ttf        "Sumi Face": the same face and signs with its small
        letters their own: the menus', notices' and labels' (capitals on the bar, small letters in menus)

The font copies Sumi UI's grid: 1400 units per em, 100 units per pixel, so at 14 px (or 28,
42…) every pixel of the drawing lands on exactly one screen pixel.
Each run of '#' is merged into rectangles, so the outlines are few and gap-free.
Needs: python3-fonttools and python3-pillow (dnf install python3-fonttools python3-pillow).
"""
import argparse
import pathlib
import re
import sys

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import newTable
from fontTools.ttLib.tables import ttProgram

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "art" / "icons.txt"
TTF = ROOT / "configs/home/.local/share/fonts/SumiIcons.ttf"
TERM_TTF = ROOT / "configs/home/.local/share/fonts/SumiIconsTerm.ttf"
TERM_RAISE = 1                    # pixels: Sumi Term's capitals stand 11.6 px on the baseline (their middle 6)
TERM_CELL = 10                    # Sumi Term's cell (JetBrains Mono at 16 px: 10 × 20): each drawing centred in whole cells
TERM_UPM, TERM_ASC, TERM_DESC = 1600, 1600, -400  # Sumi Term's em and foot's line: 16 up, 4 down
SH = ROOT / "configs/home/.config/fedokawaii/icons.sh"
UPM, PX = 1400, 100               # Sumi UI's grid: a 14 px em, 100 units per pixel
ASC, DESC = 1200, -200            # its line: 12 up, 2 down — mixing the fonts keeps the line
FIRST = 0xFE000                   # Supplementary Private Use Area A: each icon at FIRST + its place
TWIN = 0xFE800                    # its bar twin at TWIN + the same place: a range of its own
CELLS = 0xFF000                   # whole terminal cells at fixed places, for what cannot read icons.sh (a
                                  # patched yazi, its Lua, a script): the frame's ring (art/icons.txt, cp=) and
                                  # the keycaps: U+FF000 + a key's ASCII code, its ends U+FF001 and U+FF002 (§7)
BAR_GAP = 6                       # the bar: from a sign's ink to its value's (S172)
BAR_SRC = ROOT / "art" / "icons-bar.txt"
FACE = ROOT / "art" / "face.txt"
FACE_ROWS, FACE_UP = 12, 9        # the face's rows: 9 up from the baseline (capitals, ascenders), 3 under
BAR_TTF = ROOT / "configs/home/.local/share/fonts/SumiBar.ttf"
FACE_TTF = ROOT / "configs/home/.local/share/fonts/SumiFace.ttf"   # the same face and signs, every letter its own: the menus'
BAR_UPM, BAR_ASC, BAR_DESC = 1200, 900, -300      # the face's 12 px em, its line: 9 up, 3 down
BAR_MIDDLE = 5                    # a sign's middle over the baseline: a 9-row sign on the capitals' 9 rows
BAR_SPACE = 8                     # a space on the bar, in pixels: a character's advance
# the bar's own face (S172, 17 Nov 2026: "the tiny chunky font"): art/bar-face.txt, a 3 × 5 grid drawn 2x —
# letters 6 wide and 10 tall, 2 px between them, a space 4 px — and its signs on 5 × 5, the same way
CHUNKY = ROOT / "art" / "bar-face.txt"
CHUNKY_K = 2                      # a drawn cell, in pixels
CHUNKY_ASC, CHUNKY_DESC = 1000, -200              # its line in the 12 px em: 10 up, 2 down
CHUNKY_SPACE = 4
CHUNKY_AS = {"sign-clear": "sun", "workspace-current": "ws-box-on", "workspace-other": "ws-box",
             "workspace-other-with-windows": "ws-box-held"}   # the design file's names: the signs they are here
BAR_OWN = 0xFEF00                 # the bar's own signs (no icon of icons.txt): BAR_OWN + its place among them
MIDDLE = 5                        # an icon's middle in pixels above the baseline: the middle of
                                  # Sumi UI's capitals (10 px tall on it)


def parse(text, src="icons.txt", even=True):
    icons, cur = [], None
    for n, raw in enumerate(text.splitlines(), 1):
        line = raw.rstrip()
        if cur is None and (line == "#" or line.startswith("# ")):
            continue                         # a comment between icons
        if line.startswith("@"):
            name, *opts = line[1:].split()
            if not re.fullmatch(r"[a-z][a-z0-9-]*", name):
                sys.exit(f"{src}:{n}: bad icon name {name!r}")
            settings = {}
            for o in opts:
                k, _, v = o.partition("=")
                if k == "cp" and re.fullmatch(r"[0-9A-F]{5}", v):   # a place of its own (CELLS, below)
                    if CELLS + 0x20 <= int(v, 16) <= CELLS + 0x7E:     # (a keycap's: U+FF000 + its printable ASCII)
                        sys.exit(f"{src}:{n}: cp={v} is the keycap of {chr(int(v, 16) - CELLS)!r} (U+FF000 + ASCII)")
                    settings[k] = int(v, 16)
                    continue
                if k not in ("adv", "x", "tx") or not re.fullmatch(r"-?\d+", v):
                    sys.exit(f"{src}:{n}: bad setting {o!r}")
                settings[k] = int(v)
            cur = {"name": name, "rows": [], "line": n, **settings}
            icons.append(cur)
        elif re.fullmatch(r"[#.]+", line):
            if cur is None:
                sys.exit(f"{src}:{n}: drawing outside an icon")
            cur["rows"].append(line)
        elif not line:
            cur = None
    seen = set()
    for ic in icons:
        rows, name = ic["rows"], ic["name"]
        if name in seen:
            sys.exit(f"{src}:{ic['line']}: {name} drawn twice")
        seen.add(name)
        if not rows:
            sys.exit(f"{src}:{ic['line']}: {name} has no drawing")
        widths = {len(r) for r in rows}
        if len(widths) != 1:
            sys.exit(f"{src}:{ic['line']}: {name} rows differ in width {sorted(widths)}")
        w, h = widths.pop(), len(rows)
        # even × even, its middle on the capitals' middle (12 beside words, 14 alone, 16 the
        # emblems); a part laid by the pixel (x given: the meters' pieces) any width
        if even and h % 2:
            sys.exit(f"{src}:{ic['line']}: {name} is {h} rows; heights are even")
        if even and "x" not in ic and w % 2:
            sys.exit(f"{src}:{ic['line']}: {name} is {w} × {h}; even × even")
        ic["w"], ic["h"] = w, h
        ic.setdefault("adv", -(-w // 7) * 7)    # whole 7 px columns of Sumi UI: a 12 or 14 px icon two
        ic.setdefault("x", (ic["adv"] - w) // 2)
    return icons


def rectangles(rows):
    """Greedy merge: horizontal runs, extended down while the run repeats exactly."""
    h, w = len(rows), len(rows[0])
    used = [[False] * w for _ in range(h)]
    out = []
    for y in range(h):
        x = 0
        while x < w:
            if rows[y][x] != "#" or used[y][x]:
                x += 1
                continue
            x1 = x
            while x1 < w and rows[y][x1] == "#" and not used[y][x1]:
                x1 += 1
            y1 = y + 1
            while y1 < h and all(rows[y1][i] == "#" and not used[y1][i] for i in range(x, x1)):
                y1 += 1
            for yy in range(y, y1):
                for i in range(x, x1):
                    used[yy][i] = True
            out.append((x, y, x1, y1))       # columns x..x1, rows y..y1 (top-down)
            x = x1
    return out


def glyph(ic, raise_px=0, middle=MIDDLE):
    pen = TTGlyphPen(None)
    top = ic.get("top", middle + raise_px + ic["h"] // 2)   # pixel row 0 sits just below this line
    x = ic["x"]
    for x0, y0, x1, y1 in rectangles(ic["rows"]):
        L, R = (x + x0) * PX, (x + x1) * PX
        T, B = (top - y0) * PX, (top - y1) * PX
        pen.moveTo((L, B))
        pen.lineTo((L, T))
        pen.lineTo((R, T))
        pen.lineTo((R, B))
        pen.closePath()                      # clockwise: TrueType's filled direction
    return pen.glyph()


def build(icons, path=TTF, family="Sumi Icons", raise_px=0, cell=0, upm=UPM, asc=ASC, desc=DESC, middle=MIDDLE, space=8):
    names = [".notdef", "space"] + ["i_" + ic["name"].replace("-", "_") for ic in icons]
    fb = FontBuilder(upm, isTTF=True)
    fb.setupGlyphOrder(names)
    fb.setupCharacterMap({0x20: "space", **{ic["code"]: names[i + 2] for i, ic in enumerate(icons)}})
    notdef = TTGlyphPen(None)                # a hollow box: outer clockwise, inner hole anticlockwise
    notdef.moveTo((100, 0))
    notdef.lineTo((100, 1300))
    notdef.lineTo((700, 1300))
    notdef.lineTo((700, 0))
    notdef.closePath()
    notdef.moveTo((200, 100))
    notdef.lineTo((600, 100))
    notdef.lineTo((600, 1200))
    notdef.lineTo((200, 1200))
    notdef.closePath()
    glyphs = {".notdef": notdef.glyph(), "space": TTGlyphPen(None).glyph()}
    metrics = {".notdef": (800, 100), "space": (space * PX, 0)}
    for ic, name in zip(icons, names[2:], strict=True):
        if cell:                             # (centred in whole cells of the terminal's face)
            adv = -(-ic["w"] // cell) * cell
            ic = {**ic, "adv": adv, "x": ic.get("tx", (adv - ic["w"]) // 2)}   # (tx: its own place: the skull)
        glyphs[name] = glyph(ic, raise_px, middle)
        metrics[name] = (ic["adv"] * PX, ic["x"] * PX)
    fb.setupGlyf(glyphs)
    glyf = fb.font["glyf"]
    for name in names:                       # lsb must equal the ink's real left edge (xMin),
        g = glyf[name]                       # or FreeType shifts the drawing by the difference
        g.recalcBounds(glyf)
        metrics[name] = (metrics[name][0], g.xMin if g.numberOfContours else 0)
    fb.setupHorizontalMetrics(metrics)
    fb.setupHorizontalHeader(ascent=asc, descent=desc, lineGap=0)
    ps = family.replace(" ", "")
    fb.setupNameTable({
        "familyName": family, "styleName": "Bold",
        "uniqueFontIdentifier": family + " Bold", "fullName": family + " Bold",
        "psName": ps + "-Bold", "version": "Version 1.0",
        "copyright": "Drawn for this desktop; free to use and change.",
    })
    fb.setupOS2(sTypoAscender=asc, sTypoDescender=desc, sTypoLineGap=0,
                usWinAscent=asc, usWinDescent=-desc, sxHeight=(asc - 400) // PX * PX, sCapHeight=(asc - 200) // PX * PX,
                achVendID="SUMI", fsType=0, usWeightClass=700, fsSelection=0x20)
    # bold, as Sumi UI and Sumi Term are (tools/build-fonts.py): an icon in a bold run is
    # never smeared by synthetic bold
    fb.setupPost(isFixedPitch=0)
    fb.setupHead(unitsPerEm=upm, fontRevision=1.0, macStyle=1)
    for g in glyphs.values():                # bounding boxes for head/hhea/glyf
        g.recalcBounds(fb.font["glyf"])
    # A font without instructions is auto-hinted by FreeType (GTK asks for "slight"
    # hinting), which moves edges by a pixel: icons came out 11 px wide instead of 10, or
    # a row too tall. One harmless instruction in fpgm marks the font as hinted by itself,
    # and every pixel lands where it is drawn, at 11 and 22 px, smoothed or not.
    fpgm = newTable("fpgm")
    fpgm.program = ttProgram.Program()
    fpgm.program.fromAssembly(["SVTCA[0]"])
    fb.font["fpgm"] = fpgm
    path.parent.mkdir(parents=True, exist_ok=True)
    fb.save(str(path))


def write_sh(icons, own=()):
    out = [
        "# ~/.config/fedokawaii/icons.sh — the desktop's pixel icons (font \"Sumi Icons\").",
        "# Generated by tools/build-icons.py from art/icons.txt: edit the drawing, not this file.",
        "# Written as UTF-8 bytes so the meaning never depends on the locale. Source it:",
        "#   . ~/.config/fedokawaii/icons.sh; printf '%s volume\\n' \"$ICON_SPEAKER\"",
        "# shellcheck shell=bash disable=SC2034",
    ]
    for ic in icons:
        if ic["code"] >= CELLS:              # (a cell: its place is fixed, no name needed)
            continue
        b = chr(ic["code"]).encode()
        esc = "".join(f"\\x{c:02x}" for c in b)
        var = "ICON_" + ic["name"].upper().replace("-", "_")
        out.append(f"{var}=$'{esc}'")
    # ICON_BAR_<NAME>: the icon as the bar draws it before a value, no space between: its
    # bar twin — the drawing with no air either side, its ink from the pen — then BAR_GAP px
    # of 2 px and 1 px spaces: the module's padding is the paper before the icon's ink,
    # whatever the icon, and BAR_GAP the paper between its ink and the value's
    code = {ic["name"]: chr(ic["code"]).encode() for ic in icons}
    def esc(b): return "".join(f"\\x{c:02x}" for c in b)
    def spaces(n): return code["gap"] * (n // 2) + code["gap1"] * (n % 2)
    out.append(f"# on the bar: \"$ICON_BAR_X$value\" ({BAR_GAP} px from the icon's ink to the value's)")
    for ic in icons:
        if ic.get("twin") or ic["name"].startswith("gap"):
            continue
        name = ic["name"]
        out.append(f"ICON_BAR_{name.upper().replace('-', '_')}=$'{esc(code[name + '-bar'] + spaces(BAR_GAP))}'")
    out.append("# the bar's own signs (art/icons-bar.txt): the sign alone, and before a value")
    for ic in own:
        var, b = ic["name"].upper().replace("-", "_"), chr(ic["code"]).encode()
        out.append(f"ICON_{var}_BAR=$'{esc(b)}'")
        out.append(f"ICON_BAR_{var}=$'{esc(b + spaces(BAR_GAP))}'")
    SH.parent.mkdir(parents=True, exist_ok=True)
    SH.write_text("\n".join(out) + "\n")


def preview(icons, path, scale=8):
    """A sheet of every drawing: each one centred to the pixel in a tile of its own (by its
    ink, so a narrow one sits in the middle like a wide one), its name centred under it."""
    from PIL import Image, ImageDraw, ImageFont
    label = None
    for f in ("/usr/share/fonts/dejavu-sans-fonts/DejaVuSans.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"):
        if pathlib.Path(f).exists():
            label = ImageFont.truetype(f, 18)
            break
    label = label or ImageFont.load_default()
    cols, tile, gap, text = 8, 22 * scale, 6, 36       # tile: 22 drawing pixels square
    rows = (len(icons) + cols - 1) // cols
    W = cols * tile + (cols + 1) * gap
    H = rows * (tile + text) + (rows + 1) * gap
    img = Image.new("RGB", (W, H), (15, 14, 12))
    d = ImageDraw.Draw(img)
    for i, ic in enumerate(icons):
        r, c = divmod(i, cols)
        short = cols - min(cols, len(icons) - r * cols)        # a last, shorter row: centred
        x0 = gap + c * (tile + gap) + short * (tile + gap) // 2
        y0 = gap + r * (tile + text + gap)
        d.rectangle((x0, y0, x0 + tile - 1, y0 + tile - 1), fill=(22, 20, 17))
        ink = [(x, y) for y, r in enumerate(ic["rows"]) for x, c in enumerate(r) if c == "#"]
        if ink:
            lf, t = min(x for x, _ in ink), min(y for _, y in ink)
            w = max(x for x, _ in ink) - lf + 1
            h = max(y for _, y in ink) - t + 1
            ox, oy = x0 + (tile - w * scale) // 2, y0 + (tile - h * scale) // 2   # (scale even: exact)
            for x, y in ink:
                X, Y = ox + (x - lf) * scale, oy + (y - t) * scale
                d.rectangle((X, Y, X + scale - 1, Y + scale - 1), fill=(207, 195, 166))
        tw = d.textlength(ic["name"], font=label)
        d.text((x0 + (tile - tw) / 2, y0 + tile + 8), ic["name"], fill=(135, 127, 111), font=label)
    img.save(path)


def left_air(ic):
    return ic["x"] + min(r.index("#") for r in ic["rows"] if "#" in r)


def right_air(ic):
    return ic["adv"] - ic["x"] - max(r.rindex("#") for r in ic["rows"] if "#" in r) - 1


KEY_PLANE = 1 << 20               # (S246.2) a key's variants: its sign dropped or raised dy rows, and the tile's ends with
KEY_DY = range(-8, 6)              # more or less air inside the wall — see keytile.tsv and docs/design-system.md §7 Keys
KEY_END_AIR = (0, 1, 3, 4)         # (2 is the plain end, U+FF001 and U+FF002)
KEYTILE = ROOT / "configs/home/.config/fedokawaii/keytile.tsv"


def key_glyphs():
    """Every sign a keycap's middle can hold, as ink rows 3-16 of a 10-wide cell: the ASCII signs from Sumi UI's own pixels, the
    ink itself centred in the cell (an odd spare pixel on the right), the capitals on rows 5-14 (centred in the frame's inside,
    rows 3-16); Super and Shift as the panels draw them (panel-art.txt, centred in the frame). → {code: set of (x, y)}"""
    from PIL import ImageFont
    face = ImageFont.truetype(str(ROOT / "configs/setup/fonts/SumiUI.ttf"), 14)
    out = {}
    for c in range(0x21, 0x7F):
        mask = face.getmask(chr(c), mode="1")
        w, h = mask.size
        top = face.getbbox(chr(c))[1]
        on = [(x, y) for y in range(h) for x in range(w) if mask.getpixel((x, y))]
        if not on:
            continue
        x0, x1 = min(x for x, _ in on), max(x for x, _ in on)
        ox = (TERM_CELL - (x1 - x0 + 1)) // 2 - x0
        oy = top + 3                      # (the em's row 0 on the cell's row 3: the frame's inside)
        out[c] = {(x + ox, y + oy) for x, y in on if 3 <= y + oy < 17 and 0 <= x + ox < TERM_CELL}
    art, cur = {}, None
    for line in (ROOT / "configs/home/.config/fedokawaii/panel-art.txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@"):
            cur = art.setdefault(line.split()[0][1:], [])
        elif cur is not None and line and set(line) <= set(".#"):
            cur.append(line)
        else:
            cur = None
    for name, code in (("key-super", 0x1B), ("key-shift", 0x1C)):
        rows = art[name]
        ox, oy = (TERM_CELL - len(rows[0])) // 2, 3 + (14 - len(rows)) // 2
        out[code] = {(ox + x, oy + y) for y, r in enumerate(rows) for x, v in enumerate(r) if v == "#"}
    return out


def key_cells():
    """The keycaps' middles and ends (docs/design-system.md §7 Keys; S233 canon 2: the panels' cap, kawa-panel CAP_Y 2, CAP_H
    16): every sign a whole terminal cell, 10 × 20 — the tile's top (row 2), its bottom (row 17) and its lip (row 18), the
    sign's ink centred in the cell. In one ink, on any ground: never a filled block, so tiles on two rows running stand 4 px
    apart (a row's free rows, 0, 1 and 19). S246.2: the ink of a tile is centred in its frame, left and right and above
    and below: each sign also stands as KEY_DY variants (dropped or raised, so a word of small letters, or a chord, is
    centred as a whole), and the two ends with 0 to 4 px of air inside their wall (the writers choose them from keytile.tsv)."""
    def cell(ink, dy=0):
        grid = [["."] * TERM_CELL for _ in range(20)]
        for x in range(TERM_CELL):
            grid[2][x] = grid[17][x] = grid[18][x] = "#"
        for x, y in ink:
            if 3 <= y + dy < 17:
                grid[y + dy][x] = "#"
        return ["".join(r) for r in grid]
    out = []
    for c, ink in sorted(key_glyphs().items()):
        for dy in KEY_DY:
            code = CELLS + c if dy == 0 else KEY_PLANE + (dy + 8) * 0x80 + c
            out.append({"name": f"key-{c:02x}" if dy == 0 else f"key-{c:02x}-d{dy}", "rows": cell(ink, dy), "line": 0,
                        "adv": TERM_CELL, "x": 0, "w": TERM_CELL, "h": 20, "twin": True, "code": code})
    out.append({"name": "key-20", "rows": cell(()), "line": 0, "adv": TERM_CELL, "x": 0, "w": TERM_CELL, "h": 20,
                "twin": True, "code": CELLS + 0x20})
    for side in ("left", "right"):          # the ends: the wall (rows 3-16) with its air to the sign; the line stubs beyond it
        for air in KEY_END_AIR:
            grid = [["."] * TERM_CELL for _ in range(20)]
            wall = TERM_CELL - 1 - air if side == "left" else air
            for y in range(3, 17):
                grid[y][wall] = "#"
            for x in (range(wall + 1, TERM_CELL) if side == "left" else range(wall)):
                grid[2][x] = grid[17][x] = grid[18][x] = "#"
            code = KEY_PLANE + 0x800 + (0 if side == "left" else 8) + air
            out.append({"name": f"key-{side}-{air}", "rows": ["".join(r) for r in grid], "line": 0, "adv": TERM_CELL, "x": 0,
                        "w": TERM_CELL, "h": 20, "twin": True, "code": code})
    return out


def write_keytile(path=KEYTILE):
    """configs/home/.config/fedokawaii/keytile.tsv: for each sign of a keycap, its code (decimal: the ASCII code, 27 Super, 28 Shift),
    the air left and right of its ink in its 10-wide cell, and its first and last ink row. A writer centres a tile with it
    (screen.sh screen_tile, kawa-learn tiles, tools/build-themes.py)."""
    lines = ["# generated by tools/build-icons.py from Sumi UI and panel-art.txt: code, air left, air right, first ink row, last ink row",
             f"# S246.2: a tile's variants live at U+FF000 + code (dy 0) and U+{KEY_PLANE:X} + (dy + 8) * 0x80 + code; its ends at U+FF001/U+FF002 "
             f"(2 px of air) and U+{KEY_PLANE:X} + 0x800 + (0 left, 8 right) + air"]
    for c, ink in sorted(key_glyphs().items()):
        xs = [x for x, _ in ink]
        ys = [y for _, y in ink]
        lines.append(f"{c}\t{min(xs)}\t{TERM_CELL - 1 - max(xs)}\t{min(ys)}\t{max(ys)}")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines) + "\n")


def twins(icons):
    """the bar twins (ICON_BAR_*): every icon again with no air either side — its ink from the
    pen, its advance its ink's width. Each icon's code is FIRST + its place in icons.txt, its
    twin's TWIN + the same place: an icon appended moves no other and no twin, so a session still
    running on the font it started with never draws a wrong icon (a new one: none, until then)"""
    def ink(ic):
        cols = [i for r in ic["rows"] for i, v in enumerate(r) if v == "#"]
        return min(cols), max(cols)
    if len(icons) > TWIN - FIRST:
        sys.exit(f"icons.txt: {len(icons)} icons — more than the {TWIN - FIRST} before the twins' range")
    fixed = [{**ic, "code": ic["cp"], "twin": True} for ic in icons if "cp" in ic]   # (cells: no number, no twin)
    icons = [ic for ic in icons if "cp" not in ic]
    for k, ic in enumerate(icons):
        ic["code"] = FIRST + k
    return icons + [{**ic, "name": ic["name"] + "-bar", "x": -ink(ic)[0],
                     "adv": ink(ic)[1] - ink(ic)[0] + 1, "twin": True, "code": TWIN + k}
                    for k, ic in enumerate(icons) if not ic["name"].startswith("gap")] + fixed + key_cells()


def bar_face(small=False):
    """art/face.txt as the bar sets it (small: as the menus do, every letter its own): @character, then its rows — each letter as wide as drawn and a pixel of
    air after it; capitals, digits and signs, a small letter drawing its capital"""
    out, cur = [], None
    for n, line in enumerate(FACE.read_text(encoding="utf-8").splitlines(), 1):
        if line.startswith("@") and len(line) == 2:
            cur = {"name": f"u{ord(line[1]):04x}", "rows": [], "line": n, "code": ord(line[1]), "x": 0, "top": FACE_UP}
            out.append(cur)
        elif cur is not None and re.fullmatch(r"[#.]+", line):
            cur["rows"].append(line)
        elif line and not line.startswith("#"):
            sys.exit(f"face.txt:{n}: neither a character nor a row: {line!r}")
    for ic in out:
        if len(ic["rows"]) != FACE_ROWS or len({len(r) for r in ic["rows"]}) != 1:
            sys.exit(f"face.txt:{ic['line']}: {chr(ic['code'])} is not {FACE_ROWS} rows of one width")
        ic["w"], ic["h"] = len(ic["rows"][0]), len(ic["rows"])
        ic["adv"] = ic["w"] + 1
    if small:
        return out
    out = [ic for ic in out if not chr(ic["code"]).islower()]
    return out + [{**ic, "name": ic["name"] + "s", "code": ord(chr(ic["code"]).lower())}
                  for ic in out if chr(ic["code"]).isupper()]


def chunky():
    """art/bar-face.txt: (letters, signs) — @character or @name, then its rows; every cell CHUNKY_K px. A letter
    as wide as drawn and a cell of air after it, a small letter drawing its capital; a sign as wide as drawn,
    its middle on the letters' middle"""
    blocks, cur = [], None
    for n, line in enumerate(CHUNKY.read_text(encoding="utf-8").splitlines(), 1):
        if line.startswith("@") and len(line) > 1:
            cur = {"name": line[1:], "rows": [], "line": n}
            blocks.append(cur)
        elif cur is not None and re.fullmatch(r"[#.]+", line):
            cur["rows"].append(line)
        elif line and not line.startswith("# "):
            sys.exit(f"bar-face.txt:{n}: neither a name nor a row: {line!r}")
    letters, signs = [], {}
    for b in blocks:
        if not b["rows"] or len({len(r) for r in b["rows"]}) != 1:
            sys.exit(f"bar-face.txt:{b['line']}: {b['name']} is not rows of one width")
        rows = ["".join(c * CHUNKY_K for c in r) for r in b["rows"] for _ in range(CHUNKY_K)]
        ic = {"rows": rows, "w": len(rows[0]), "h": len(rows), "x": 0, "line": b["line"]}
        if len(b["name"]) == 1:
            if len(b["rows"]) != 5:
                sys.exit(f"bar-face.txt:{b['line']}: {b['name']} is not 5 rows")
            # a drawn small letter sits in the private use area (the layout's name on the bar, "us" while Caps Lock is
            # off: kawa-dwlstatus writes U+E000 + the letter); every other lowercase letter still shows its capital
            code = ord(b["name"]) + (0xE000 if b["name"].islower() else 0)
            letters.append({**ic, "name": f"u{code:04x}", "code": code, "top": ic["h"], "adv": ic["w"] + CHUNKY_K})
        else:
            sign = {**ic, "top": 5 * CHUNKY_K - (5 * CHUNKY_K - ic["h"]) // 2, "adv": ic["w"]}
            if not b["name"].startswith("vol-"):  # a sign ends where its ink does (§8: 16 px from ink to ink); the volume's are a fixed slot
                cols = [c for c in range(ic["w"]) if any(r[c] == "#" for r in ic["rows"])]
                sign.update(x=-cols[0], adv=cols[-1] - cols[0] + 1)
            signs[CHUNKY_AS.get(b["name"], b["name"])] = sign
    letters += [{**ic, "name": ic["name"] + "s", "code": ord(chr(ic["code"]).lower())} for ic in letters if chr(ic["code"]).isupper()]
    return letters, signs


def chunky_bar(icons):
    """"Sumi Bar": the bar's letters and its signs in the chunky face — each sign at the place it has in Sumi Face
    (icons.sh's ICON_…_BAR and ICON_BAR_… name one sign in both), every sign of art/icons-bar.txt the bar shows
    drawn again here (the menus' sign-…, the old tick and the hourglass's steps are not the bar's)"""
    letters, signs = chunky()
    out = []
    for ic in bar_icons(icons, small=True):
        if ic["name"] in signs:
            out.append({**ic, **signs.pop(ic["name"])})
        elif ic["name"].startswith("gap"):
            out.append(ic)
        elif "top" not in ic and not ic["name"].startswith(("sign-", "hg-")) and ic["name"] != "tick":
            sys.exit(f"bar-face.txt: no drawing of {ic['name']} (art/icons-bar.txt has it: the bar would show the menus' thin one)")
    if signs:
        sys.exit(f"bar-face.txt: {', '.join(signs)}: no sign of that name in art/icons-bar.txt")
    return out + letters


def bar_icons(icons, small=False):
    """art/icons-bar.txt's drawings, each as wide as its ink (the empty side columns of a grid taken off; the volume's
    kept, a fixed slot): at the bar twin's place
    of the icon it is named after, or, the bar's own (no icon of that name), at BAR_OWN + its place among those
    (appended: one more moves no other); then the bar's letters and the two gaps"""
    place = {ic["name"]: ic for ic in icons if not ic.get("twin")}
    out, own = [], 0
    for ic in parse(BAR_SRC.read_text(), "icons-bar.txt", even=False):
        ic = {**ic, "x": 0, "adv": ic["w"]}
        if not ic["name"].startswith("vol-"):     # a sign ends where its ink does (§8: 16 px from ink to ink); the volume's are a fixed slot
            cols = [c for c in range(ic["w"]) if any(r[c] == "#" for r in ic["rows"])]
            ic = {**ic, "x": -cols[0], "adv": cols[-1] - cols[0] + 1}
        if ic["name"] in place:
            out.append({**ic, "code": TWIN + place[ic["name"]]["code"] - FIRST})
        else:
            out.append({**ic, "code": BAR_OWN + own, "own": True})
            own += 1
    return out + bar_face(small) + [{**place[g]} for g in ("gap", "gap1")]


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--preview", metavar="PNG")
    a = ap.parse_args()
    icons = twins(parse(SRC.read_text()))
    build(icons)
    build(icons, TERM_TTF, "Sumi Icons Term", TERM_RAISE, TERM_CELL, TERM_UPM, TERM_ASC, TERM_DESC)
    bar = bar_icons(icons)
    build(chunky_bar(icons), BAR_TTF, "Sumi Bar", upm=BAR_UPM, asc=CHUNKY_ASC, desc=CHUNKY_DESC, space=CHUNKY_SPACE)
    build(bar_icons(icons, small=True), FACE_TTF, "Sumi Face", upm=BAR_UPM, asc=BAR_ASC, desc=BAR_DESC, middle=BAR_MIDDLE, space=BAR_SPACE)
    write_sh(icons, [ic for ic in bar if ic.get("own")])
    write_keytile()
    print(f"{len(icons)} icons → {TTF.relative_to(ROOT)}, {TERM_TTF.relative_to(ROOT)}, {SH.relative_to(ROOT)}; "
          f"{len(bar)} → {BAR_TTF.relative_to(ROOT)}")
    if a.preview:
        preview(icons, a.preview)


if __name__ == "__main__":
    main()
