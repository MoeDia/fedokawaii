"""keytile.py — a key as one tile of whole cells of Sumi Icons Term, its ink centred in its frame (S246.2).

The writers of a tile (bin/kawa-learn, kawa-chess, kawa-torrents, kawatype, tools/build-themes.py's notices; screen.sh's
screen_tile does the same in bash) hand it the signs of the key: ASCII codes, 27 for Super's picture, 28 for Shift's.
~/.config/fedokawaii/keytile.tsv (tools/build-icons.py) holds each sign's air left and right in its cell and its first and last
ink row. The tile is dropped or raised as a whole so its ink sits centred between the frame's top and bottom (rows 3-16), and
its ends take 0-4 px of air inside their wall so its ink sits centred between the walls; where the spare is one pixel, it
is on the right and below (the ink up and to the left), in every keycap of the desktop (docs/design-system.md §7 Keys)."""
import os

PLANE = 1 << 20     # U+100000
CELLS = 0xFF000
DY = range(-8, 6)
AIR = (0, 1, 2, 3, 4)
_TABLE = {}


def load(path=None):
    """keytile.tsv as {code: (air left, air right, first row, last row)}; no path: the installed one, read once"""
    if path is None and _TABLE:
        return _TABLE
    cached = path is None
    path = path or os.path.join(os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config"), "fedokawaii/keytile.tsv")
    table = _TABLE if cached else {}
    for line in open(path, encoding="utf-8"):
        if line.startswith("#") or not line.strip():
            continue
        c, left, right, top, bottom = (int(v) for v in line.split("\t"))
        table[c] = (left, right, top, bottom)
    return table


def plan(cells, table):
    """the signs of a tile → (dy, air left, air right): how far its signs are moved down, and the air inside each wall"""
    ink = [table[c] for c in cells if c in table]
    top, bottom = min(t[2] for t in ink), max(t[3] for t in ink)
    dy = 3 + (14 - (bottom - top + 1)) // 2 - top
    left, right = ink[0][0], ink[-1][1]
    best = None
    for al in AIR:
        for ar in AIR:
            gap = (ar + right) - (al + left)          # (the right's air less the left's: 0 or 1, never negative)
            miss = 0 if gap in (0, 1) else abs(gap - 0.5)
            key = (miss, abs(al - 2) + abs(ar - 2), al)
            if best is None or key < best[0]:
                best = (key, al, ar)
    if dy not in DY:
        raise ValueError(f"keytile: no variant {dy} rows for {cells}")
    return dy, best[1], best[2]


def code(c, dy):
    return CELLS + c if dy == 0 else PLANE + (dy + 8) * 0x80 + c


def end(side, air):
    if air == 2:
        return chr(CELLS + (1 if side == "left" else 2))
    return chr(PLANE + 0x800 + (0 if side == "left" else 8) + air)


def tile(cells, table=None):
    """the signs of a key (ASCII codes; 27 Super, 28 Shift) → its string of cells, ends included"""
    table = table or load()
    dy, al, ar = plan(cells, table)
    return end("left", al) + "".join(chr(code(c, dy)) for c in cells) + end("right", ar)
