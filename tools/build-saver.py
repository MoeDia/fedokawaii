#!/usr/bin/env python3
"""tools/build-saver.py — what kawa-saver shows, per mood, made from the lock's own parts (tools/build-lk2.py):
the lock LK-2 asleep. One world with the lock (S114.11: "the screensaver was not updated at all" — it still
showed the old lock's engraved painting, the oni and the angel, after the lock had become the Game Boy):

  saver-wall.png   the lock's scene 4× (1920 × 1080, pixel for pixel), its words gone from the box, the tanuki there
  saver-lids.png   a patch over it: the tanuki with its eyes shut
  saver-NAME.png   the scene's own moving parts 4× (the pines, the moon, the stars, the lanterns' flames and pools)
  saver-seal.png   the time's seal and its ten digits, alpha only (kawa-saver inks it): pixels, 4 × 4 each
  saver-scene.txt  where each goes, for kawa-saver

    python3 tools/build-saver.py [--art DIR]     DIR: the folder of dark/ and light/ (default the repository's)
Run it after tools/build-lk2.py (tests/look/test_saver.sh says when it was forgotten). Needs python3-pillow."""
import argparse
import hashlib
import pathlib

from PIL import Image, ImageChops, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
K = 4                                      # the scene's pixel on a 1080p screen, as the lock shows it
SIZE = (1920, 1080)
ASLEEP = 2                                 # the tanuki's frame with its eyes shut (lock-tanuki.txt: its blink)
REACH = 200                                # how far a stone lantern's pool reaches, in pixels at 1920 × 1080
REST = 220                                 # how far the sleeper's own light reaches
SPOTS = ((330, 330), (1590, 330), (330, 750), (1590, 750))   # where the seal lands, in turn: the dark either side of the Game Boy
SEAL = (168, 228)                          # the time's seal, in pixels: two rows of two digits
DIGIT = (68, 92)                           # a digit's cell in it
FONT = ROOT / "configs/home/.local/share/fonts/SumiUI16-Bold.ttf"


def words(path):
    """a scene file's lines: key → the lists of its values"""
    kv = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        f = line.split("#")[0].split()
        if f:
            kv.setdefault(f[0], []).append(f[1:])
    return kv


def big(im):
    return im.resize((im.size[0] * K, im.size[1] * K), Image.NEAREST)


def seal_atlas(path):
    """saver-seal.png, alpha only: the seal's body, a square of 4 px pixels with its corners cut and a line inside
    its edge, then the ten digits (Sumi UI 16 Bold, each pixel 4 × 4), each a mask to cut out of it"""
    w, h = SEAL[0] // K, SEAL[1] // K
    body = Image.new("L", (w, h), 255)
    d = ImageDraw.Draw(body)
    for x, y in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)):
        d.point((x, y), 0)
    d.rectangle((2, 2, w - 3, h - 3), outline=0)
    strip = Image.new("L", (SEAL[0] + DIGIT[0] * 10, SEAL[1]), 0)
    strip.paste(big(body), (0, 0))
    font = ImageFont.truetype(str(FONT), 16)
    cw, ch = DIGIT[0] // K, DIGIT[1] // K
    for i in range(10):
        cell = Image.new("1", (cw, ch), 0)
        box = font.getbbox(str(i))
        ImageDraw.Draw(cell).text(((cw - (box[2] - box[0])) // 2 - box[0], (ch - (box[3] - box[1])) // 2 - box[1]), str(i), font=font, fill=1)
        strip.paste(big(cell.convert("L")), (SEAL[0] + i * DIGIT[0], 0))
    white = Image.new("L", strip.size, 255)
    Image.merge("RGBA", (white, white, white, strip)).save(path, optimize=True)


def build(d, mood):
    kv = words(d / "lock-scene.txt")
    scene = Image.open(d / "lock-scene.png").convert("RGB")
    if (scene.size[0] * K, scene.size[1] * K) != SIZE:
        raise SystemExit(f"{d / 'lock-scene.png'}: {scene.size}, not {SIZE[0] // K} × {SIZE[1] // K}")
    # the box's words go: the saver says nothing (the paper's own colour, the one most of the box is)
    sx, sy, sw, sh = (int(v) for v in kv["says"][0][:4])
    box = scene.crop((sx, sy, sx + sw, sy + sh))
    paper = max(box.getcolors(sw * sh), key=lambda c: c[0])[1]
    scene.paste(paper, (sx, sy, sx + sw, sy + sh))
    # the tanuki: there on the wall, its eyes shut in the patch over it
    tx, ty = (int(v) for v in kv["tanuki"][0][:2])
    tw, th = (int(v) for v in words(d / "lock-tanuki.txt")["cell"][0][:2])
    strip = Image.open(d / "lock-tanuki.png").convert("RGBA")
    awake, asleep = scene.copy(), scene.copy()
    for im, n in ((awake, 0), (asleep, ASLEEP)):
        f = strip.crop((n * tw, 0, (n + 1) * tw, th))
        im.paste(f, (tx, ty), f)
    big(awake).save(d / "saver-wall.png", optimize=True)
    # (the patch: only what differs — its shut eyes)
    x0, y0, x1, y1 = ImageChops.difference(awake, asleep).getbbox()
    big(asleep.crop((x0, y0, x1, y1))).save(d / "saver-lids.png", optimize=True)
    out = [f"size {SIZE[0]} {SIZE[1]}",
           "wall saver-wall.png   # the lock's scene, 4×, its words gone",
           f"patch saver-lids.png {x0 * K} {y0 * K}   # over it, the tanuki's eyes shut",
           f"centre {(tx + tw // 2) * K} {(ty + th // 2) * K}   # the tanuki's place: where the world opens",
           f"rest {REST}   # how far the sleeper's own light reaches"]
    out += [f"spot {x} {y}   # where the seal lands" for x, y in SPOTS]
    # the scene's own moving parts, 4× each: the pines, the moon, the stars, the lanterns' flames and their pools
    fires = []
    for name, x, y, w, h, n, ms in kv["anim"]:
        x, y, w, h = (int(v) * K for v in (x, y, w, h))
        big(Image.open(d / f"lock-{name}.png").convert("RGBA")).save(d / f"saver-{name}.png", optimize=True)
        out.append(f"anim saver-{name}.png {x} {y} {w} {h} {n} {ms}   # a strip: file, place, a frame's size, frames, ms a frame")
        if name.startswith("flame"):
            fires.append((x + w // 2, y + h // 2))
    out += [f"torch {x} {y} {REACH}   # a stone lantern: its middle, how far its pool reaches" for x, y in fires]
    out.append("ceiling 40   # (where smoke would stop)")
    out.append("haze off   # no smoke: a stone lantern's flame is two pixels")
    seal_atlas(d / "saver-seal.png")
    out.append(f"seal {SEAL[0]} {SEAL[1]} {DIGIT[0]} {DIGIT[1]}   # saver-seal.png, its alpha: the seal, then the ten digits")
    sums = hashlib.sha256()
    for f in (d / "lock-scene.png", d / "lock-tanuki.png"):
        sums.update(f.name.encode() + f.read_bytes())
    out.append(f"art {sums.hexdigest()[:16]}   # the lock's art it was built from (tests/look/test_saver.sh)")
    (d / "saver-scene.txt").write_text(
        "# saver-scene.txt — for kawa-saver: tools/build-saver.py wrote it from the lock's parts; in the screen's pixels.\n"
        + "\n".join(out) + "\n", encoding="utf-8")
    print(f"{mood}: the tanuki at {tx * K} {ty * K}, {len(kv['anim'])} moving parts, {len(fires)} lanterns")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description="the screensaver, from the lock's parts")
    ap.add_argument("--art", type=pathlib.Path, default=ROOT / "configs/home/.local/share/fedokawaii")
    args = ap.parse_args()
    for m in ("dark", "light"):
        build(args.art / m, m)
