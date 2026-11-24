#!/usr/bin/env python3
"""tools/figures.py — the handbook's pictures (docs/figures/NAME.png) put together from the kit's
shots (tools/kit.sh --out DIR/dark, DIR/light): a window cut out where it differs from the shot
under it, dark beside light, the bar's three parts at twice their size.
  python3 -B tools/figures.py KITDIR NAME…   (NAME: desktop-dark desktop-light bar launcher system menus
  terminal colors app-yazi app-nvim app-lazygit app-btop fetch yazi-preview nvim-split nvim-picker
  nvim-whichkey nvim-grep nvim-lsp lazygit-stage lazygit-commit lazygit-log clipboard notes books wallpaper-picker
  app-visidata app-wiremix app-bluetui app-torrents osd lock drives menu-drives menu-change yazi-drives app-share
  app-filechooser app-zathura app-mpv app-brave pack packsheet icons pointers grub)
A terminal program's shot is NAME.png in the kit's OUT: the whole screen (a full-screen program), or the
terminal's written part (terminal, colors; fetch: the twelve pictures in two rows of six, above the prompt).
menus: quick settings, sound, power and calendar (quick.png … calendar.png) cut where they differ
from base.png (power: from its own dim), a row a theme. A warm window (clipboard, notes), the books (books.png dark, books-add.png light: Ctrl+A) and the wallpaper
picker (wallpaper.png) are cut where they differ from base.png, the desktop before they opened.
osd: the notices (top right) over the level display (low in the middle) of osd.png, each cut where it
differs from base.png, dark beside light.
lock: the whole lock screen (lock2.png: gtklock with the module, its scene a few seconds in) at half its
size, dark beside light.
drives: the notice of a stick that opened (dstick.png) over eject's "safe to unplug" (dsafe.png), each cut where it differs
from base.png, a column a theme (a play: the repo's mako, stubs/lsblk and udiskie-umount first on PATH).
menu-drives: the drives' dropdown (drives.png, a play with docs/build/render/stubs/lsblk first on PATH)
cut where it differs from base.png, dark beside light.
menu-change: the change menu (change.png, a play: kawa-config, --bin bin --repo-art) cut where it differs
from base.png, dark beside light.
yazi-drives: M in yazi (ydrives.png, stubs/lsblk first on yazi's PATH): the drives' box, 24 px of yazi
around it. app-share: kawa-share's menu (share.png, four portal lines, wlr-randr stubbed) and
app-filechooser: kawa-pick's dialog, a PDF previewed (pick.png), each cut where it differs from base2.png.
app-zathura: a PDF (zathura's own manual, groff -man -Tps | ps2pdf) as it opens (zathura.png) beside the same
page after Ctrl+R (zathura-r.png), its top at 1:1, the dark theme; app-mpv: mpv paused on a video, its controller shown (mpv.png), the whole screen halved.
app-brave: Firefox's window (firefox.png, a kit play), dark beside light: its tab strip and toolbar in the
palette at 1:1 (the crop measured again when the figure is drawn from Firefox: O36's figure row).
A floating terminal (tools/kit.sh --tui: app-visidata, app-wiremix, app-bluetui, app-torrents) is cut where it differs from the ground
(app-torrents: kawa-torrents after a search, a stand-in Prowlarr answering twelve films; a column a theme).
The art takes no kit (KITDIR -): pack, the pack's own pair (lantern-lake by night and by day), and packsheet, every picture of the
list (configs/…/wallpapers.list, in its order, dark then light), each cropped to the screen as
kawa-wallpaper crops it (its side) and reduced (Lanczos), from the fetched pack
(~/.local/share/fedokawaii/wallpapers) or, for the desktop's own (toolkit:), from the repo;
icons and pointers, the builders' own sheets (build-icons.py, build-cursors.py --preview), drawn
from a copy of HEAD so the committed fonts stay untouched. grub: KITDIR/grub.png, the boot menu as GRUB
draws it (docs/build/render/grub.sh, the theme from render/grub-theme.sh), halved. Each is saved with a palette when its
colours fit in one (the pictures: 256 colours, dithered), to keep the set under 6 MB."""
import os
import subprocess
import sys
import tempfile

from PIL import Image, ImageChops

kit, names = sys.argv[1], sys.argv[2:]
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs", "figures")
GAP = 16


ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
PACK = os.path.expanduser("~/.local/share/fedokawaii/wallpapers")
DARK = (24, 23, 21)


def wallpapers():
    """the list's pictures, in order: (theme, name, crop side, file)"""
    for line in open(os.path.join(ROOT, "configs/home/.local/share/fedokawaii/wallpapers.list")):
        f = line.split()
        if f and f[0] in ("dark", "light"):
            own = f[5].startswith("toolkit:")
            yield f[0], f[1], f[3], os.path.join(ROOT, f[5][8:]) if own else os.path.join(PACK, f[0], f[1] + ".src")


def screen(path, side, w, h):
    """the picture cropped to W×H's shape from the middle (north: from the top), reduced to W×H"""
    im = Image.open(path).convert("RGB")
    k = max(w / im.width, h / im.height)
    cw, ch = round(w / k), round(h / k)
    x0 = (im.width - cw) // 2
    y0 = 0 if side == "north" else (im.height - ch) // 2
    return im.crop((x0, y0, x0 + cw, y0 + ch)).resize((w, h), Image.LANCZOS)


def built(tool):
    """a builder's --preview sheet, drawn in a copy of HEAD"""
    with tempfile.TemporaryDirectory() as t:
        git = subprocess.run(["git", "-C", ROOT, "archive", "HEAD"], capture_output=True, check=True).stdout
        subprocess.run(["tar", "-x", "-C", t], input=git, check=True)
        subprocess.run([sys.executable, "-B", os.path.join(t, "tools", tool), "--preview", os.path.join(t, "s.png")],
                       cwd=t, check=True, capture_output=True)
        return Image.open(os.path.join(t, "s.png")).convert("RGB")


def shot(theme, name):
    return Image.open(os.path.join(kit, theme, name + ".png")).convert("RGB")


def cut(theme, name, under, pad=12):
    """the part of NAME that differs from UNDER (the window that opened), PAD pixels around it"""
    a, b = shot(theme, name), shot(theme, under)
    d = ImageChops.difference(a, b).convert("L").point(lambda v: 255 if v > 8 else 0)    # (the panels' ground is one level off the plain screen's)
    d = d.crop((12, 44, d.width - 12, d.height - 12))    # (the bar's clock ticks; the frame under it greys)
    # the window: the rows and columns with a long run of change (a cursor's blink is a few pixels)
    w, h = d.size
    px = d.load()
    rows = [y for y in range(h) if sum(1 for x in range(0, w, 2) if px[x, y]) > 40]
    cols = [x for x in range(w) if sum(1 for y in range(0, h, 2) if px[x, y]) > 40]
    x0, y0, x1, y1 = cols[0] + 12, rows[0] + 44, cols[-1] + 13, rows[-1] + 45
    if px[w - 1, rows[0]]:    # (a panel against the screen's right edge: its own border lies in the 12 px the crop left out)
        x1 = a.width
    return a.crop((max(0, x0 - pad), max(44, y0 - pad), min(a.width, x1 + pad), min(a.height, y1 + pad)))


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
    for x in (0, inner.width - 8):    # the frame's corner ornaments reach 6 px into it: not writing
        inner.paste(g, (x, 0, x + 8, 8))
        if not bottom:
            inner.paste(g, (x, inner.height - 8, x + 8, inner.height))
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
    elif n == "drives":    # the stick's notice above eject's, a column a theme
        cols = []
        for t in ("dark", "light"):
            notes = [part(t, s, "base", (1200, 40, 1920, 300), pad=7) for s in ("dstick", "dsafe")]
            col = Image.new("RGB", (max(b.width for b in notes), sum(b.height for b in notes) + GAP), ground_of(t))
            col.paste(notes[0], (0, 0))
            col.paste(notes[1], (0, notes[0].height + GAP))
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
    elif n == "app-zathura":    # the page's top at 1:1 as it opens, beside the same after Ctrl+R (the theme's colours)
        im = pair(*(shot("dark", z).crop((539, 43, 1381, 523)) for z in ("zathura", "zathura-r")), shot("dark", "zathura").getpixel((300, 600)))
    elif n == "app-mpv":    # the whole screen halved: the video's own colours, the bar and frame in the dark theme
        im = shot("dark", "mpv").resize((960, 540), Image.BOX)
    elif n == "app-brave":    # the tab list, the centred address and the new tab's block, at 1:1
        im = pair(*(shot(t, "firefox").crop((0, 46, 1336, 690)) for t in ("dark", "light")), shot("dark", "firefox").getpixel((0, 1079)))
    elif n == "lock":    # the whole screen, halved (a 2x2 box each pixel: the scene's pixels are 2 px)
        im = pair(*(shot(t, "lock2").resize((960, 540), Image.BOX) for t in ("dark", "light")), shot("dark", "lock2").getpixel((0, 1079)))
    elif n == "launcher":
        im = pair(cut("dark", n, "full"), cut("light", n, "full"), ground("dark"))
    elif n == "system":    # Super+U's short menu, dark beside light
        im = pair(cut("dark", n, "full"), cut("light", n, "full"), ground("dark"))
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
    elif n == "app-torrents":
        im = stack([floating("dark", n), floating("light", n)], shot("dark", n).getpixel((960, 1070)))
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
    elif n == "pack":
        pics = {(t, m): (f, side) for t, m, side, f in wallpapers()}
        im = pair(screen(*pics["dark", "lantern-lake-night"], 768, 432), screen(*pics["light", "lantern-lake-day"], 768, 432), DARK)
    elif n == "packsheet":
        cols, tw, th, g = 14, 96, 54, 4
        rows = []
        for theme in ("dark", "light"):
            pics = [screen(f, side, tw, th) for t, m, side, f in wallpapers() if t == theme]
            band = Image.new("RGB", (cols * (tw + g) - g, -(-len(pics) // cols) * (th + g) - g), DARK)
            for i, p in enumerate(pics):
                band.paste(p, ((i % cols) * (tw + g), (i // cols) * (th + g)))
            rows.append(band)
        im = Image.new("RGB", (rows[0].width, rows[0].height + GAP + rows[1].height), DARK)
        im.paste(rows[0], (0, 0))
        im.paste(rows[1], (0, rows[0].height + GAP))
    elif n == "grub":    # GRUB's own screen (docs/build/render/grub.sh KITDIR/grub.png), halved: its pixels are 2 px
        im = Image.open(os.path.join(kit, "grub.png")).convert("RGB").resize((960, 540), Image.BOX)
    elif n == "icons":
        im = built("build-icons.py")
    elif n == "pointers":
        im = built("build-cursors.py")
    else:
        sys.exit(f"figures: no recipe for {n}")
    if im.getcolors(256):
        im = im.quantize(256, dither=Image.Dither.NONE)                     # exact: every colour kept
    elif n in ("pack", "packsheet", "app-mpv"):
        im = im.quantize(256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.FLOYDSTEINBERG)
    im.save(os.path.join(out, n + ".png"), optimize=True)
    print(n, im.size, os.path.getsize(os.path.join(out, n + ".png")))
