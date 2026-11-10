#!/usr/bin/env python3
"""tools/figures.py — the handbook's pictures (docs/figures/NAME.png) put together from the kit's
shots (tools/kit.sh --out DIR/dark, DIR/light): a window cut out where it differs from the shot
under it, dark beside light, the bar's three parts at twice their size.
  python3 -B tools/figures.py KITDIR NAME…   (NAME: desktop-dark desktop-light bar launcher system menus
  terminal colors app-yazi app-nvim app-lazygit app-btop fetch yazi-preview nvim-split nvim-picker
  nvim-whichkey nvim-grep nvim-lsp lazygit-stage lazygit-commit lazygit-log clipboard notes books wallpaper-picker
  app-visidata app-wiremix app-bluetui osd lock menu-drives menu-change yazi-drives app-share
  app-filechooser)
A terminal program's shot is NAME.png in the kit's OUT: the whole screen (a full-screen program), or the
terminal's written part (terminal, colors; fetch: the ten pictures in two rows, above the prompt).
menus: quick settings, sound, power and calendar (quick.png … calendar.png) cut where they differ
from base.png (power: from its own dim), a row a theme. A warm window (clipboard, notes), the books (books.png dark, books-add.png light: Ctrl+A) and the wallpaper
picker (wallpaper.png) are cut where they differ from base.png, the desktop before they opened.
osd: the notices (top right) over the level display (low in the middle) of osd.png, each cut where it
differs from base.png, dark beside light.
lock: the whole lock screen (lock2.png: gtklock with the module, its scene a few seconds in) at half its
size, dark beside light.
menu-drives: the drives' dropdown (drives.png, a play with docs/build/render/stubs/lsblk first on PATH)
cut where it differs from base.png, dark beside light.
menu-change: the change menu (change.png, a play: kawa-config, --bin bin --repo-art) cut where it differs
from base.png, dark beside light.
yazi-drives: M in yazi (ydrives.png, stubs/lsblk first on yazi's PATH): the drives' box, 24 px of yazi
around it. app-share: kawa-share's menu (share.png, four portal lines, wlr-randr stubbed) and
app-filechooser: kawa-pick's dialog, a PDF previewed (pick.png), each cut where it differs from base2.png.
A floating terminal (tools/kit.sh --tui: app-visidata, app-wiremix, app-bluetui) is cut where it differs from the ground."""
import os
import sys

from PIL import Image, ImageChops

kit, names = sys.argv[1], sys.argv[2:]
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs", "figures")
GAP = 16


def shot(theme, name):
    return Image.open(os.path.join(kit, theme, name + ".png")).convert("RGB")


def cut(theme, name, under, pad=12):
    """the part of NAME that differs from UNDER (the window that opened), PAD pixels around it"""
    a, b = shot(theme, name), shot(theme, under)
    d = ImageChops.difference(a, b).convert("L").point(lambda v: 255 if v else 0)
    d = d.crop((12, 58, d.width - 12, d.height - 12))    # (the bar's clock ticks; the frame under it greys)
    # the window: the rows and columns with a long run of change (a cursor's blink is a few pixels)
    w, h = d.size
    px = d.load()
    rows = [y for y in range(h) if sum(1 for x in range(0, w, 2) if px[x, y]) > 40]
    cols = [x for x in range(w) if sum(1 for y in range(0, h, 2) if px[x, y]) > 40]
    x0, y0, x1, y1 = cols[0] + 12, rows[0] + 58, cols[-1] + 13, rows[-1] + 59
    return a.crop((max(0, x0 - pad), max(46, y0 - pad), min(a.width, x1 + pad), min(a.height, y1 + pad)))


def pair(a, b, ground):
    im = Image.new("RGB", (a.width + GAP + b.width, max(a.height, b.height)), ground)
    im.paste(a, (0, 0))
    im.paste(b, (a.width + GAP, 0))
    return im


def stack(parts, ground):
    im = Image.new("RGB", (max(p.width for p in parts), sum(p.height for p in parts) + GAP * (len(parts) - 1)), ground)
    y = 0
    for p in parts:
        im.paste(p, (0, y))
        y += p.height + GAP
    return im


def written(theme, name, pad=16, bottom=None):
    """the terminal's written part: below the bar, inside the window's frame, where it differs from its
    ground (above BOTTOM: the prompt left out)"""
    a = shot(theme, name)
    g = a.getpixel((960, 1000))
    inner = a.crop((12, 46, a.width - 12, bottom or a.height - 12))
    box = ImageChops.difference(inner, Image.new("RGB", inner.size, g)).convert("L").point(lambda v: 255 if v > 8 else 0).getbbox()
    return a.crop((max(0, box[0] + 12 - pad), max(0, box[1] + 46 - pad), min(a.width, box[2] + 12 + pad), min(a.height, box[3] + 46 + pad)))


def floating(theme, name, pad=10):
    """the floating window: below the bar, where NAME differs from the ground, its frame and PAD pixels around"""
    a = shot(theme, name)
    box = ImageChops.difference(a.crop((0, 46, a.width, a.height)), Image.new("RGB", (a.width, a.height - 46), a.getpixel((960, 1070)))).getbbox()
    return a.crop((box[0] - pad, box[1] + 46 - pad, box[2] + pad, box[3] + 46 + pad))


def dimmed(theme, name, pad=24):
    """a window over the dimmed screen (the power menu): where NAME differs from its own dim, PAD of the dim around"""
    a = shot(theme, name)
    low = a.crop((0, 60, a.width, a.height))
    box = ImageChops.difference(low, Image.new("RGB", low.size, a.getpixel((100, 1000)))).convert("L").point(lambda v: 255 if v > 8 else 0).getbbox()
    return a.crop((box[0] - pad, box[1] + 60 - pad, box[2] + pad, box[3] + 60 + pad))


def part(theme, name, under, box, pad=12):
    """inside BOX (x0, y0, x1, y1) of the screen: the part of NAME that differs from UNDER, PAD around"""
    a = shot(theme, name).crop(box)
    d = ImageChops.difference(a, shot(theme, under).crop(box)).convert("L").point(lambda v: 255 if v > 8 else 0).getbbox()
    return a.crop((max(0, d[0] - pad), max(0, d[1] - pad), min(a.width, d[2] + pad), min(a.height, d[3] + pad)))


def ground_of(theme):
    return shot(theme, "base").getpixel((960, 1000))


def ground(theme):
    return shot(theme, "full").getpixel((960, 1000))


for n in names:
    if n in ("desktop-dark", "desktop-light"):
        im = shot(n.split("-")[1], "desktop")
    elif n == "bar":
        blocks = []
        for t in ("dark", "light"):
            b = shot(t, "desktop").crop((0, 0, 1920, 42))    # (the bar, its 2 px under it: the frame below left out)
            w, h = b.size
            bits = [b.crop((0, 0, 460, h)), b.crop((w // 2 - 160, 0, w // 2 + 160, h)), b.crop((w - 290, 0, w, h))]
            bits = [p.resize((p.width * 2, p.height * 2), Image.NEAREST) for p in bits]
            blk = Image.new("RGB", (max(p.width for p in bits), sum(p.height for p in bits)), ground(t))
            y = 0
            for p in bits:
                blk.paste(p, (0, y))
                y += p.height
            blocks.append(blk)
        im = stack(blocks, ground("dark"))
    elif n == "menus":
        # quick settings, the sound panel, the power menu, the calendar: a row a theme (a play: base.png first)
        rows = []
        for t in ("dark", "light"):
            bits = [cut(t, s, "base") for s in ("quick", "sound")] + [dimmed(t, "power"), cut(t, "calendar", "base")]
            row = Image.new("RGB", (sum(b.width for b in bits) + GAP * 3, max(b.height for b in bits)), ground_of(t))
            x = 0
            for b in bits:
                row.paste(b, (x, 0))
                x += b.width + GAP
            rows.append(row)
        im = stack(rows, ground_of("dark"))
    elif n == "osd":    # the notices above the level display, a column a theme
        cols = []
        for t in ("dark", "light"):
            notes, level = part(t, n, "base", (1200, 40, 1920, 600)), part(t, n, "base", (560, 700, 1360, 1080))
            col = Image.new("RGB", (notes.width, notes.height + GAP + level.height), ground_of(t))
            col.paste(notes, (0, 0))
            col.paste(level, ((notes.width - level.width) // 2, notes.height + GAP))
            cols.append(col)
        im = pair(cols[0], cols[1], ground_of("dark"))
    elif n == "menu-drives":    # the drives' dropdown (stubs/lsblk: a stick open, a disk closed), dark beside light
        im = pair(*(part(t, "drives", "base", (1400, 44, 1920, 500), pad=7) for t in ("dark", "light")), ground_of("dark"))
    elif n == "menu-change":    # the change menu (Super+Shift+U) in the middle of the screen, dark beside light
        im = pair(*(part(t, "change", "base", (0, 60, 1920, 1080), pad=7) for t in ("dark", "light")), ground_of("dark"))
    elif n == "yazi-drives":    # the drives' box (its frame 692,482 to 1212,622 on the screen) and yazi around it
        im = pair(*(shot(t, "ydrives").crop((668, 458, 1237, 647)) for t in ("dark", "light")), ground_of("dark"))
    elif n in ("app-share", "app-filechooser"):    # the share menu, the file dialog, in the middle of the screen
        im = pair(*(part(t, {"app-share": "share", "app-filechooser": "pick"}[n], "base2", (0, 60, 1920, 1080), pad=7)
                    for t in ("dark", "light")), ground_of("dark"))
    elif n == "lock":    # the whole screen, halved (a 2x2 box each pixel: the scene's pixels are 2 px)
        im = pair(*(shot(t, "lock2").resize((960, 540), Image.BOX) for t in ("dark", "light")), shot("dark", "lock2").getpixel((0, 1079)))
    elif n == "launcher":
        im = pair(cut("dark", n, "full"), cut("light", n, "full"), ground("dark"))
    elif n == "system":    # the status on the dark, the update tab (the next Fedora) on the light
        im = pair(cut("dark", n, "full"), cut("light", "system-1", "full"), ground("dark"))
    elif n in ("clipboard", "notes"):
        im = pair(cut("dark", n, "base"), cut("light", n, "base"), shot("dark", "base").getpixel((960, 1000)))
    elif n == "books":
        im = pair(cut("dark", "books", "base"), cut("light", "books-add", "base"), shot("dark", "base").getpixel((960, 1000)))
    elif n == "wallpaper-picker":
        im = pair(cut("dark", "wallpaper", "base"), cut("light", "wallpaper", "base"), shot("dark", "base").getpixel((960, 1000)))
    elif n == "app-visidata":
        im = pair(floating("dark", n), floating("light", n), shot("dark", n).getpixel((960, 1070)))
    elif n == "app-bluetui":
        im = pair(floating("dark", n), floating("light", n), shot("dark", n).getpixel((960, 1070)))
    elif n == "app-wiremix":
        im = stack([floating("dark", n), floating("light", n)], shot("dark", n).getpixel((960, 1070)))
    elif n == "terminal":
        im = written("dark", n)
    elif n == "colors":
        im = pair(written("dark", n), written("light", n), shot("dark", n).getpixel((960, 1000)))
    elif n == "fetch":
        im = stack([written("dark", n, bottom=500), written("light", n, bottom=500)], shot("dark", n).getpixel((960, 1000)))
    elif n in ("app-yazi", "app-nvim", "app-lazygit", "app-btop", "yazi-preview", "nvim-split", "nvim-picker",
               "nvim-whichkey", "nvim-grep", "nvim-lsp", "lazygit-stage", "lazygit-commit", "lazygit-log"):
        im = shot("dark", n)
    else:
        sys.exit(f"figures: no recipe for {n}")
    im.save(os.path.join(out, n + ".png"), optimize=True)
    print(n, im.size, os.path.getsize(os.path.join(out, n + ".png")))
