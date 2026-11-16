#!/usr/bin/env python3
"""tools/build-art.py — draw the boot splash's pictures, and the lock's
words (the lock's scene is tools/build-lk2.py's, the login's the old painting's copies).

    python3 tools/build-art.py

Writes (committed, so installing needs neither Python nor Pillow):
    configs/setup/plymouth/sumi/*.png   the boot splash's pictures (always ink-dark, like the boot
        menu), the logo (art/logo.txt ×26; its red seal stamped once the boot is past the half):
        "fedokawaii" (and, as the machine goes down, "shutting down" or "restarting") in Sumi UI
        ×3 — no kanji: the desktop keeps them to the workspace stamps, the lock's quote and the
        clock's day — the slim line with its ember, and for a disk password: its words, the box,
        the ◆ each typed character becomes
    art/gtklock.mo   gtklock's two messages in the desktop's words ("Login failed" →
        "wrong password", "Caps Lock is on" → "Caps Lock"; seen only on a lock without its
        module — the scene says both), a message
        catalogue for a language of its own ("fk": no package has one), which kawa-lock
        asks for (LANGUAGE=fk); setup installs it as /usr/share/locale/fk/LC_MESSAGES/gtklock.mo
The colours come from tools/build-themes.py's palettes (imported), so a colour changed
there is changed here at the next run.
Needs: Pillow (dnf install python3-pillow). The letters: Sumi UI (configs/setup/fonts/SumiUI.ttf).
"""
import pathlib
import struct
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
sys.dont_write_bytecode = True            # (importing build-themes.py leaves no __pycache__ in the repo)
import importlib.util  # noqa: E402

spec = importlib.util.spec_from_file_location("themes", ROOT / "tools/build-themes.py")
themes = importlib.util.module_from_spec(spec)
spec.loader.exec_module(themes)
P = themes.P
spec = importlib.util.spec_from_file_location("logo", ROOT / "tools/build-logo.py")
LOGO = importlib.util.module_from_spec(spec)
spec.loader.exec_module(LOGO)


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


MESSAGES = {"Login failed": "wrong password", "Caps Lock is on": "Caps Lock"}


def mo(messages):
    """A GNU message catalogue (.mo): the header entry, then the messages, sorted."""
    items = sorted({"": "Content-Type: text/plain; charset=UTF-8\n", **messages}.items())
    ids = [k.encode() for k, _ in items]
    strs = [v.encode() for _, v in items]
    n = len(items)
    start = 7 * 4 + 16 * n                 # header, then the two tables of (length, offset)
    data, otab, ttab = b"", [], []
    for b in ids:
        otab.append((len(b), start + len(data)))
        data += b + b"\0"
    for b in strs:
        ttab.append((len(b), start + len(data)))
        data += b + b"\0"
    head = struct.pack("<7I", 0x950412DE, 0, n, 7 * 4, 7 * 4 + 8 * n, 0, 0)
    return head + b"".join(struct.pack("<2I", *e) for e in otab + ttab) + data


def text_png(font, parts, pad=0):
    """Words in Sumi UI, pixel-exact: parts is [(text, colour), …] side by side."""
    w = sum(int(font.getlength(t)) for t, _ in parts)
    asc, desc = font.getmetrics()
    im = Image.new("RGBA", (w + 2 * pad, asc + desc + 2 * pad), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.fontmode = "1"
    x = pad
    for t, c in parts:
        d.text((x, pad), t, font=font, fill=rgb(c))
        x += int(font.getlength(t))
    return im


def logo(sealed):
    """The logo (art/logo.txt, the chick penguin with its keyline: tools/build-logo.py's dark grid and inks) ×26
    on the splash's 384 × 400 canvas: centred across, its foot on y 360. Unsealed, the beak and the feet are
    the belly's ink: they take the accent once the boot is past the half."""
    rows = LOGO.grid("dark")
    x0, y0, x1, y1 = 0, 0, len(rows[0]), len(rows)
    ink = LOGO.INK["dark"]
    im = Image.new("RGBA", (384, 400), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    ox, oy = (384 - 26 * (x1 - x0)) // 2, 360 - 26 * (y1 - y0)
    for y in range(y0, y1):
        for x in range(x0, x1):
            c = rows[y][x]
            if c == ".":
                continue
            c = "w" if c == "o" and not sealed else c
            px, py = ox + (x - x0) * 26, oy + (y - y0) * 26
            d.rectangle([px, py, px + 25, py + 25], fill=rgb(ink[c]) + (255,))
    return im


def splash(font):
    """The boot splash's pictures, in the dark palette (the boot is always ink)."""
    p = P["dark"]
    out = ROOT / "configs/setup/plymouth/sumi"
    out.mkdir(parents=True, exist_ok=True)
    def big(text, colour, n=3):
        """Display size: Sumi UI at 14, ×3, each letter set by its own ink (a cell's air would let the i's float)."""
        small = ImageFont.truetype(font.path, 14)
        letters = []
        for ch in text:
            im = text_png(small, [(ch, colour)])
            box = im.getbbox()
            letters.append(im.crop((box[0], 0, box[2], im.height)) if box else Image.new("RGBA", (3, im.height)))
        im = Image.new("RGBA", (sum(ch.width for ch in letters) + 2 * (len(letters) - 1), letters[0].height))
        x = 0
        for ch in letters:
            im.paste(ch, (x, 0))
            x += ch.width + 2
        return im.resize((im.width * n, im.height * n), Image.NEAREST)

    logo(False).save(out / "logo.png", optimize=True)
    logo(True).save(out / "logo-sealed.png", optimize=True)      # (past the half the seal is stamped)
    big("fedokawaii", p["text"]).save(out / "starting.png", optimize=True)
    big("shutting down", p["text"]).save(out / "stopping.png", optimize=True)
    big("restarting", p["text"]).save(out / "restarting.png", optimize=True)
    pw = text_png(font, [("the disk's password", p["muted"])])
    pw.crop((0, 0, pw.getbbox()[2], pw.height)).save(out / "password.png", optimize=True)   # (to its ink: centred by it)
    # the boot's progress: the desktop's own meter (quick settings' sliders, §4 Meter), not a 2 px red line
    # (S114.14: "the boot progress bar looks bad"): a trough 320 × 10 between two rims, a brass stop at each end,
    # its fill gold with a lighter top row and a darker foot, a tick at each quarter laid over it, and a glint
    # of pale gold running on along what is still empty
    q = P["light"]
    off = Image.new("RGBA", (320, 10), rgb(p["lo"]) + (255,))
    d = ImageDraw.Draw(off)
    d.line([(0, 0), (319, 0)], fill=rgb(p["edge2"]))
    d.line([(0, 9), (319, 9)], fill=rgb(p["edge2"]))
    for x in (0, 1, 318, 319):
        d.line([(x, 0), (x, 9)], fill=rgb(p["yellow"]))
    off.save(out / "line-off.png", optimize=True)
    on = Image.new("RGBA", (1, 10), (0, 0, 0, 0))
    for y, c in enumerate((None, p["byellow"], *([p["yellow"]] * 6), q["yellow"], None)):
        if c:
            on.putpixel((0, y), rgb(c) + (255,))
    on.save(out / "line-on.png", optimize=True)
    ticks = Image.new("RGBA", (320, 10), (0, 0, 0, 0))
    for x in (80, 160, 240):
        ImageDraw.Draw(ticks).line([(x, 1), (x, 8)], fill=rgb(p["lo"]))
    ticks.save(out / "line-ticks.png", optimize=True)
    ember = Image.new("RGBA", (48, 10), (0, 0, 0, 0))      # (the glint: a tail that fades, its head bright)
    for x in range(48):
        for y in range(2, 8):
            ember.putpixel((x, y), rgb(p["byellow"]) + (round(150 * ((x + 1) / 48) ** 2),))
    ember.save(out / "ember.png", optimize=True)
    box = Image.new("RGBA", (288, 44), rgb(p["edge2"]) + (255,))      # the lock screen's box
    ImageDraw.Draw(box).rectangle([2, 2, 285, 41], fill=rgb(p["surface"]))
    box.save(out / "box.png", optimize=True)
    d = text_png(font, [("◆", p["accent"])])
    d.crop(d.getbbox()).save(out / "diamond.png", optimize=True)      # (its ink alone: the script spaces them)
    return 10




def icon_rows(name):
    """an icon of art/icons.txt as a 14 × 14 glyph: its 12 × 12 drawing on the em's rows 1–12, one column of air
    either side (where it sits beside words: the seal centres its ink anyway)"""
    rows, on = [], False
    for line in (ROOT / "art/icons.txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@"):
            if on:
                break
            on = line.split()[0] == "@" + name
        elif on and line and set(line) <= set("#."):
            rows.append(line)
    if not rows or len(rows) > 12 or max(map(len, rows)) > 12:
        sys.exit(f"build-art: icon {name}: not a 12 × 12 drawing in art/icons.txt")
    out = [0] * 14
    for y, line in enumerate(rows):
        out[1 + y] = sum(1 << (14 - 2 - x) for x, c in enumerate(line) if c == "#")
    return out


def main():
    ttf = ROOT / "configs/setup/fonts/SumiUI.ttf"
    font = ImageFont.truetype(str(ttf), 28)
    n = splash(font)
    (ROOT / "art/gtklock.mo").write_bytes(mo(MESSAGES))
    print(f"{n} pictures written, art/gtklock.mo")


if __name__ == "__main__":
    main()
