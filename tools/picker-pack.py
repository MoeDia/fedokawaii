#!/usr/bin/env python3
"""tools/picker-pack.py — the pieces of the owner's picker page that stay (S57.3: the option sheets went with the picks):

    python3 tools/picker-pack.py wall SRC OUT           # the picture cropped to cover the screen, as swaybg shows it
    python3 tools/picker-pack.py motion REC HI SET N MS CROP  # SET-N-dark.mp4 and .png from a recording of a whole screen
"""
import pathlib
import sys

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent
sys.dont_write_bytecode = True


def cut_wall(src, out):
    im = Image.open(src).convert("RGB")
    s = max(1920 / im.width, 1080 / im.height)
    w, h = round(im.width * s), round(im.height * s)
    x, y = (w - 1920) // 2, (h - 1080) // 2
    im.resize((w, h), Image.LANCZOS).crop((x, y, x + 1920, y + 1080)).save(out)


def motion(rec, hi, st, n, ms, crop):
    """The events' frames found, the motion's first to its last with 0.3 s either side, at 60 fps, 1:1, under 3 MB. CROP
    W:H:X:Y, or auto: what moved on a whole screen's recording, with air (at most 1280 x 720). The still: the first event at half of MS."""
    import subprocess

    import numpy as np
    size = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v", "-show_entries", "stream=width,height", "-of", "csv=p=0", rec],
                          capture_output=True, text=True, check=True).stdout.strip().split(",")
    w, h = int(size[0]), int(size[1])
    top = 34 if h == 1080 else 0                    # (a whole screen: under the bar, its clock would jump where the loop closes)
    h -= top
    raw = subprocess.Popen(["ffmpeg", "-v", "error", "-i", rec, "-vf", f"crop={w}:{h}:0:{top},fps=60,format=gray", "-f", "rawvideo", "-"],
                           stdout=subprocess.PIPE)
    prev, changed, box, i = None, [], None, 0
    while buf := raw.stdout.read(w * h):
        f = np.frombuffer(buf, np.uint8).reshape(h, w)
        if prev is not None:
            ys, xs = np.nonzero(np.abs(f.astype(np.int16) - prev) > 4)
            if len(ys) > 400:                       # (more than a blinking cursor)
                changed.append(i)
                b = (xs.min(), ys.min(), xs.max(), ys.max())
                box = b if box is None else (min(box[0], b[0]), min(box[1], b[1]), max(box[2], b[2]), max(box[3], b[3]))
        prev, i = f.astype(np.int16), i + 1
    raw.wait()
    if not changed:
        sys.exit(f"{rec}: nothing moved")
    if crop == "auto":
        print("moved", box)
        cw = min(1280, (box[2] - box[0] + 81) // 2 * 2)
        ch = min(720, (box[3] - box[1] + 81) // 2 * 2)
        cx = min(1920 - cw, max(0, (box[0] + box[2] - cw) // 2)) // 2 * 2
        cy = min(1080 - ch, max(top, (box[1] + box[3]) // 2 + top - ch // 2)) // 2 * 2
        crop = f"{cw}:{ch}:{cx}:{cy}"
    a, b = max(0, changed[0] - 18), changed[-1] + 19
    secs = (b - a) / 60
    print(f"{st}-{n}: frames {i}, moving {changed[0]}..{changed[-1]} ({len(changed)}), {secs:.2f} s, crop {crop}")
    if not 3 <= secs <= 5:
        print(f"{st}-{n}: NOT 3 to 5 s", file=sys.stderr)
    vf = f"crop={crop},fps=60,tpad=stop_mode=clone:stop_duration=1,trim=start_frame={a}:end_frame={b},setpts=PTS-STARTPTS,scale=in_range=pc:out_range=tv,format=yuv420p"
    out = pathlib.Path(hi) / f"{st}-{n}-dark.mp4"
    for crf in range(14, 34, 2):
        subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", rec, "-vf", vf, "-an", "-c:v", "libx264", "-preset", "slow", "-crf", str(crf),
                        "-color_range", "tv", "-r", "60", "-movflags", "+faststart", str(out)], check=True)
        if out.stat().st_size <= 3_000_000:
            break
    print(out.name, "crf", crf, out.stat().st_size)
    key = changed[0] + round(int(ms) / 2 * 60 / 1000)
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", rec, "-vf", f"crop={crop},fps=60,select=eq(n\\,{key})", "-frames:v", "1", "-update", "1",
                    str(out.with_suffix(".png"))], check=True)


if __name__ == "__main__":
    fn = {"motion": motion, "wall": cut_wall}[sys.argv[1]]
    fn(*sys.argv[2:])
