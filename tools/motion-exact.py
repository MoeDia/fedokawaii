#!/usr/bin/env python3
"""tools/motion-exact.py — design-system §11's moves frame by frame, no recording: the play of tools/motion-exact.sh steps a test
build of dwl's animation clock 1/60 s a frame ($XDG_RUNTIME_DIR/dwl-stepclock) and grim takes each frame; then every frame's edge
is measured and compared with the formula.
    freeze                       (inside the play) the clock stopped at now
    frames DIR COUNT             (inside the play) COUNT frames into DIR: a shot, then 1/60 s on
    edge RUN KIND CURVE MS       every event of RUN (its folders NN-name, in order) against CURVE (de, nagare) over MS:
                                 KIND rod   the lock's rod rising off the screen (its top row at x 960, the inks of dwl's lockroll):
                                            at (H + 12) · (1 − curve) − 12
                                 KIND right a window's right edge on row 540 (the last pixel of the colour it has at rest), carried
                                            a screen's width to the left and back: from where it rests, to W to the left, and back
                                 KIND foot  a tiled window's foot (its bottom hairline, column W/2) unrolling from closed — its two
                                            stairs one on the other, 12 px (S221) — to its rest (event 1, MS) and rolling up (event 2,
                                            MS2 of MS given as MS/MS2): top + 12 + (h − 12) · curve − 1, the roll-up 1 − curve
                                 A line per frame: ms, p, measured, the formula's; exit 1: a frame over a pixel off.
Under the stepped clock a move's first frame was drawn while the clock stood (its clock starts a refresh before it: dwl's
animat), so frame k shows p = (k · 1000/60 + 1000/144) / MS.
"""
import os
import pathlib
import subprocess
import sys
import time

FRAME = 1000 / 60
REFRESH = 1000 / 144   # (the headless output's mode: tools/hl-dwl.sh)
ROD = ((63, 11, 0), (150, 73, 63))   # (dwl's lockroll: its first two rows)


def clockfile():
    return pathlib.Path(os.environ["XDG_RUNTIME_DIR"]) / "dwl-stepclock"


def setclock(ms):
    tmp = clockfile().with_suffix(".tmp")
    tmp.write_text(f"{ms:.6f}\n")
    tmp.rename(clockfile())


def freeze():
    setclock(time.monotonic() * 1000)


def frames(folder, count):
    folder = pathlib.Path(folder)
    folder.mkdir(parents=True)
    t0 = float(clockfile().read_text())
    for k in range(int(count)):
        setclock(t0 + k * FRAME)
        subprocess.run(["grim", "-t", "ppm", str(folder / f"{k:04d}.ppm")], check=True)
    setclock(t0 + int(count) * FRAME)


def de(p):
    return 1 - (1 - p) ** 3


def nagare(p):
    return p ** 3 * (p * (6 * p - 15) + 10)


def edge(run, kind, curve, ms):
    from PIL import Image
    ms, ms2 = (ms.split("/") + [ms])[:2]
    curve, ms, ms2 = {"de": de, "nagare": nagare}[curve], float(ms), float(ms2)
    events = [sorted(d.glob("*.ppm")) for d in sorted(p for p in pathlib.Path(run).iterdir() if p.is_dir() and p.name[:2].isdigit())]
    if not events:
        sys.exit("motion-exact: no frames")
    ims = [[Image.open(f).convert("RGB") for f in ev] for ev in events]
    W, H = ims[0][0].size
    if kind == "right":
        rest = ims[-1][-1]
        ink = rest.getpixel((W // 2, 540))
        x0 = max(x for x in range(W) if rest.getpixel((x, 540)) == ink)
    if kind == "foot":
        rest = ims[0][-1]
        desk = rest.getpixel((W // 2, H - 1))
        col = [y for y in range(H) if rest.getpixel((W // 2, y)) != desk]
        top, bottom = col[0], col[-1]
        ink, h, lo = rest.getpixel((W // 2, bottom)), bottom - top + 1, 12
        print(f"at rest: top {top}, foot {bottom} ({h} px), the hairline {'%02x%02x%02x' % ink}")
    off = shown = 0
    for e, ev in enumerate(ims):
        for k, im in enumerate(ev):
            p = min(1.0, (k * FRAME + REFRESH) / (ms2 if kind == "foot" and e else ms))
            c = curve(p)
            if kind == "rod":
                want = round((H + 12) * (1 - c)) - 12
                px = im.load()
                got = next((y for y in range(H - 1) if px[W // 2, y] == ROD[0] and px[W // 2, y + 1] == ROD[1]), None)
                if not 0 <= want < H - 1:
                    continue
            elif kind == "foot":
                if e and p >= 1:          # (rolled up: gone)
                    continue
                want = top + lo + round((h - lo) * (1 - c if e else c)) - 1
                ys = [y for y in range(H) if im.getpixel((W // 2, y)) == ink]
                got = max(ys) if ys else None
            else:
                a, b = (x0, x0 - W) if e % 2 == 0 else (x0 - W, x0)
                want = a + round((b - a) * c)
                xs = [x for x in range(W) if im.getpixel((x, 540)) == ink]
                got = max(xs) if xs else None
                if not 0 <= want < W:
                    continue
            shown += 1
            bad = got is None or abs(got - want) > 1
            off += bad
            print(f"{e + 1}.{k:02d} {k * FRAME:6.1f} ms p {p:.4f} measured {got} formula {want}" + ("  OFF" if bad else ""))
    print(f"{shown} frames measured, {off} off by more than a pixel")
    sys.exit(1 if off or not shown else 0)


if __name__ == "__main__":
    fn = {"freeze": freeze, "frames": frames, "edge": edge}[sys.argv[1]]
    fn(*sys.argv[2:])
