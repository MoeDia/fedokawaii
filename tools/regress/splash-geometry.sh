#!/usr/bin/env bash
# tools/regress/splash-geometry.sh — never again (r28 s45c: the pixel audit; the disk's ◆ sat 6 px left
# and 6 px high in their box: the script spaced a 22 px glyph, the picture is its 10 px of ink): the boot
# splash put together at 1920 × 1080 from the script's own SetPosition expressions and its pictures,
# and measured by ink —
#   · the head, the word (each of the three modes), the line, the password's words and its box each
#     centred on the screen's middle column within half a pixel (an odd width cannot do better)
#   · the whole (head's ink to the line) centred on the screen's middle row
#   · 1 to 10 ◆ centred in the box both ways, within half a pixel; 8 px of air from the password's
#     words (their p) to the box
#   bash tools/regress/splash-geometry.sh
# Exit 0 held · 1 broken (said)
set -u
here=$(cd "$(dirname "$0")" && pwd)
python3 -I -B - "$here/../../configs/setup/plymouth/sumi" <<'PYEOF'
import re, sys
from PIL import Image
d = sys.argv[1]
src = open(f"{d}/sumi.script").read()
W, H = 1920, 1080
cx, cy, k = W // 2, H // 2, 1
mid_x, mid_y = (W - 1) / 2, (H - 1) / 2
bad = []
pics = {}
def pic(name):
    if name not in pics: pics[name] = Image.open(f"{d}/{name}").convert("RGBA")
    return pics[name]
def ink(name):                       # the ink's box, inclusive
    b = pic(name).getchannel("A").getbbox(); return b[0], b[1], b[2] - 1, b[3] - 1
def expr(e, env):                    # the script's arithmetic in Python
    e = e.replace("Math.Int(", "int(")
    e = re.sub(r"(\w+)\.image\.GetWidth\(\)", lambda m: f"{env[m[1]]}.width", e)
    e = re.sub(r"(\w+)\.GetWidth\(\)", lambda m: f"{env[m[1]]}.width", e)
    e = re.sub(r"(\w+)\.GetHeight\(\)", lambda m: f"{env[m[1]]}.height", e)
    return eval(e, {"int": int}, {"cx": cx, "cy": cy, "k": k, "P": pic, **env.get("vars", {})})
def pos(sprite):
    m = re.search(rf"^\s*{re.escape(sprite)}\.SetPosition\((.+), (.+), \d+\);", src, re.M)
    if not m: bad.append(f"no SetPosition for {sprite}"); return None
    return m[1], m[2]
def var(name):
    return re.search(rf"^{name} = (.+);", src, re.M)[1]
def centred(what, name, x):
    a, _, b, _ = ink(name)
    c = x + (a + b) / 2
    if abs(c - mid_x) > 0.5: bad.append(f"{what}: ink centred on x {c}, want {mid_x} within half a pixel")
# head, words, line, password, box
hx, hy = pos("head.sprite"); hx, hy = expr(hx, {}), expr(hy, {})
centred("the head", "logo.png", hx)
for word in ("starting.png", "stopping.png", "restarting.png"):
    wx, _ = pos("words.sprite"); env = {"words": f'P("{word}")'}
    centred(f"the word ({word})", word, expr(wx, env))
lx, ly = expr(var("line_x"), {}), expr(var("line_y"), {})
centred("the line", "line-off.png", lx)
ax, ay = pos("ask.sprite"); ax, ay = expr(ax, {"ask": 'P("password.png")'}), expr(ay, {})
centred("the disk's password", "password.png", ax)
bx, by = pos("box.sprite"); bx, by = expr(bx, {}), expr(by, {})
centred("the box", "box.png", bx)
if by - (ay + ink("password.png")[3]) - 1 != 8: bad.append(f"the disk's password: {by - (ay + ink('password.png')[3]) - 1} px over the box, want 8")
top = hy + ink("logo.png")[1]; bottom = ly + ink("line-off.png")[3]
if abs((top + bottom) / 2 - mid_y) > 0.5: bad.append(f"the splash: rows {top}–{bottom}, centred on {(top + bottom) / 2}, want {mid_y}")
# the ◆ in the box
m = re.search(r"^\s*left = (.+);", src, re.M)
mp = re.search(r"^\s*marks\[i\]\.SetPosition\((.+), (.+), \d+\);", src, re.M)
if not m or not mp: bad.append("the ◆: their placing is not found")
else:
    dia = 'P("diamond.png")'
    bw, bh = pic("box.png").size
    a, t, b, u = ink("diamond.png")
    for shown in range(1, 11):
        env = {"diamond": dia, "vars": {"shown": shown}}
        left = expr(m[1], env)
        xs = [expr(mp[1], {**env, "vars": {"shown": shown, "left": left, "i": i}}) for i in range(shown)]
        y = expr(mp[2], {**env, "vars": {"shown": shown, "left": left, "i": 0}})
        c = (xs[0] + a + xs[-1] + b) / 2
        if abs(c - mid_x) > 0.5: bad.append(f"{shown} ◆: centred on x {c}, want {mid_x}")
        if abs(y + (t + u) / 2 - (by + (bh - 1) / 2)) > 0.5:
            bad.append(f"{shown} ◆: centred on y {y + (t + u) / 2}, the box's middle {by + (bh - 1) / 2}")
        if xs[0] + a < bx + 2 or xs[-1] + b > bx + bw - 3: bad.append(f"{shown} ◆: out of the box")
for msg in dict.fromkeys(bad):
    print(f"splash-geometry: {msg}", file=sys.stderr)
if bad: sys.exit(1)
print("splash-geometry: held")
PYEOF
