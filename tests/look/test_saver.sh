#!/usr/bin/env bash
# tests/look/test_saver.sh — kawa-saver, the screensaver (src/kawa-saver, C): built here as
# theme.sh builds it (when this machine has cc and Wayland's headers), then everything it
# decides before it shows — switched off (the lock alone), the lock already up, one at a time,
# its colours —, what it draws, measured from render.c's frames (the same world with no screen),
# its source's promises (input held and never passed on, the lock behind it); and kawa-idle,
# which starts it: never while something plays. On a screen: tools/regress/saver-lock.sh, saver-dark.sh.
. "$(dirname "$0")/../lib/harness.sh"
. "$(dirname "$0")/lib.sh"
SRC=$REPO/src/kawa-saver

case_ "the sources: built as theme.sh builds it, without a warning (and the world with no screen, for the rest of this test)"
look
if command -v cc >/dev/null && pkg-config --exists wayland-client wayland-scanner wayland-protocols libpng 2>/dev/null; then
  B=$TMP/build; mkdir -p "$B"; cp "$SRC"/* "$B/"
  make -s -C "$B" O="$B" >"$TMP/make.log" 2>&1 && _ok || _no "it does not build: $(head -n 5 "$TMP/make.log")"
  make -s -C "$B" O="$B" render >>"$TMP/make.log" 2>&1 && _ok || _no "the renderer does not build: $(head -n 5 "$TMP/make.log")"
  lacks "$(cat "$TMP/make.log")" "warning"
  SAVER=$B/kawa-saver RENDER=$B/kawa-saver-render
else
  echo "  (no cc or Wayland headers here: built by theme.sh only)"; SAVER="" RENDER=""
fi
grep -q 'TOOLS=(.*kawa-saver' "$REPO/theme.sh" && _ok || _no "theme.sh does not build it"
case_ "no kanji in it: he keeps them to the stamps, the lock's quote and the day; no sashiko, no dots left"
eq "$(python3 -I -c '
import sys, unicodedata
print("".join(c for f in sys.argv[1:] for c in open(f, encoding="utf-8").read() if unicodedata.east_asian_width(c) == "W"))' "$SRC/kawa-saver.c" "$SRC/world.h" "$SRC/render.c")" ""
for w in hitomezashi sashiko sew_step stitch_frame glyphs.h; do lacks "$(cat "$SRC/kawa-saver.c" "$SRC/world.h" "$SRC/Makefile")" "$w"; done

if [[ -n $SAVER ]]; then
  saver() { env -u WAYLAND_DISPLAY -u WAYLAND_SOCKET "$SAVER" "$@"; }
  W=$HOME/.local/state/fedokawaii/saver
  config .config/fedokawaii/themes .local/share/fedokawaii/dark .local/share/fedokawaii/light
  ln -sfn themes/dark "$HOME/.config/fedokawaii/current"

  stub kawa-lock                                    # (the lock behind it: a stand-in)
  case_ "--help, and wrong use: exit 2"
  rc 0 saver --help; has "$(saver --help)" "any input ends it"
  rc 2 saver --bogus; rc 2 saver --pace 0; rc 2 saver --idle 10

  case_ "the one transition is dwl's now (kawa-wash): no --wash here, no grim"
  rc 2 saver --wash
  src=$(cat "$SRC/kawa-saver.c" "$SRC/world.h")
  lacks "$src" "wash_frame"; lacks "$src" '"grim"'
  case_ "--idle (away 15 min): switched off in quick settings, the lock alone at once"
  mkdir -p "${W%/*}"; echo off >"$W"
  rc 0 saver --idle; called '^kawa-lock $'
  case_ "--idle, but it cannot show (no screen here): said — and the lock comes all the same"
  echo on >"$W"; reset_calls
  out=$(saver --idle 2>&1); has "$out" "no Wayland session"; called '^kawa-lock $'
  case_ "a look at it (no --idle) that cannot show: said, exit 1, nothing locks"
  reset_calls; out=$(saver 2>&1); eq "$?" 1; has "$out" "no Wayland session"; not_called '^kawa-lock'
  rm -f "$W"

  case_ "locked (kawa-lock's mark): nothing to show — the lock is over everything"
  : >"$XDG_RUNTIME_DIR/kawa-lock.locked"
  out=$(saver 2>&1); eq "$?$out" 0
  rm -f "$XDG_RUNTIME_DIR/kawa-lock.locked"

  case_ "one at a time: a second one while the first shows leaves at once"
  exec 7>"$XDG_RUNTIME_DIR/kawa-saver.lock"; flock 7
  out=$(saver 2>&1); eq "$?$out" 0
  exec 7>&-

  case_ "its colours: the theme's saver.conf, all ten — missing, it says what to repair"
  names="spark_hot spark spark_cool spark_dim drift drift_lo seal seal_hot seal_cut shade "
  for t in dark light; do
    eq "$(grep -c '^[a-z0-9_]*=[0-9a-f]\{6\}$' "$REPO/configs/home/.config/fedokawaii/themes/$t/saver.conf")" 10 "$t"
    eq "$(sed -n 's/=.*//p' "$REPO/configs/home/.config/fedokawaii/themes/$t/saver.conf" | grep -v '^#' | tr '\n' ' ')" "$names" "$t: the names kawa-saver reads"
  done
  has "$(cat "$SRC/world.h")" '"spark_hot", "spark", "spark_cool", "spark_dim", "drift", "drift_lo", "seal", "seal_hot", "seal_cut", "shade",'
  rm "$HOME/.config/fedokawaii/current"
  out=$(saver 2>&1); eq "$?" 1; has "$out" "saver.conf"; has "$out" "fedokawaii repair"
  ln -sfn themes/dark "$HOME/.config/fedokawaii/current"
fi

case_ "the scene, both moods (design v9, tools/build-lock.py): a plain one — the lock asleep: the night's ground and stars, the lantern where the lock's first frame has it, its stone dimmed, its box dark but for the ember (its strip's first step, four steps of 0.9 s, one of the lantern's pixels); the day's: the sun a ring 12 px thick where the sun is; no seal, no patch, no torch"
for t in dark light; do
  d=$REPO/configs/home/.local/share/fedokawaii/$t
  out=$(python3 -I - "$d" "$t" <<'PY' 2>&1
import pathlib, sys
from PIL import Image
d, mood = pathlib.Path(sys.argv[1]), sys.argv[2]
kv = {}
for ln in (d / "saver-scene.txt").read_text().splitlines():
    w = ln.split("#")[0].split()
    if w:
        kv.setdefault(w[0], []).append(w[1:])
lock = {}
for ln in (d / "lock-scene.txt").read_text().splitlines():
    w = ln.split("#")[0].split()
    if w:
        lock.setdefault(w[0], []).append(w[1:])
assert kv["size"] == [["1920", "1080"]] and kv["wall"] == [["saver-wall.png"]] and "plain" in kv
assert not set(kv) & {"seal", "spot", "patch", "torch", "rest", "centre"}, "a word of the old sleep"
wall = Image.open(d / "saver-wall.png").convert("RGB")
W, H = wall.size; assert (W, H) == (1920, 1080)
ground = tuple(int(lock["ground"][0][0][i:i + 2], 16) for i in (0, 2, 4))
assert wall.getpixel((0, 0)) == ground
cols = {c for _, c in wall.getcolors(1 << 20)}
if mood == "dark":
    name, ax, ay, aw, ah, an, ams = lock["anim"][0]; ax, ay, aw, ah = map(int, (ax, ay, aw, ah))
    f0 = Image.open(d / f"lock-{name}.png").convert("RGBA").crop((0, 0, aw, ah))
    for y in range(ah):
        for x in range(aw):
            assert (f0.getpixel((x, y))[3] > 0) == (wall.getpixel((ax + x, ay + y)) != ground), f"the lantern asleep is not where the lock's is ({x}, {y})"
    lit = {f0.getpixel((x, y))[:3] for x in range(aw) for y in range(ah) if f0.getpixel((x, y))[3]}
    dim = {wall.getpixel((ax + x, ay + y)) for x in range(aw) for y in range(ah)} - {ground}
    assert len(dim & lit) == 2, "the stone asleep is not dimmed (only the box's dark and the ember's ink are the lock's)"
    [e] = kv["anim"]; assert e[0] == "saver-ember.png"
    ex, ey, ew, eh, en, ems = map(int, e[1:])
    assert (ew, eh, en, ems) == (6, 6, 4, 900), "the ember: one of the lantern's pixels, four steps of 0.9 s"
    strip = Image.open(d / "saver-ember.png").convert("RGBA"); assert strip.size == (ew * en, eh)
    steps = []
    for i in range(en):
        c = strip.crop((i * ew, 0, (i + 1) * ew, eh)).getcolors()
        assert len(c) == 1 and c[0][1][3] == 255, "a step of the ember is not one flat ink"
        steps.append(c[0][1][:3])
    assert len(set(steps)) == 3 and steps[1] == steps[3], "the pulse: bright, less, least, less"
    assert all(wall.getpixel((ex + i, ey + j)) == steps[0] for i in range(ew) for j in range(eh)), "the picture's ember is not the strip's first step"
    ox, oy, ow, oh = map(int, lock["opens"][0][:4])
    assert ox <= ex and ex + ew <= ox + ow and oy <= ey and ey + eh <= oy + oh, "the ember is not in the light box"
    box = {wall.getpixel((x, y)) for x in range(ox, ox + ow) for y in range(oy, oy + oh)}
    assert len(box) == 2, "the light box holds more than its dark and the ember"
    assert len(cols) == 8, f"{len(cols)} colours: ground, two stars', three of the stone, the box, the ember"
else:
    assert "anim" not in kv and len(cols) == 2
    sun = (cols - {ground}).pop()
    row = [wall.getpixel((x, H // 2)) == sun for x in range(W)]
    xs = [x for x in range(W) if row[x]]
    assert (xs[0], xs[-1]) == (W // 2 - 78, W // 2 + 77), "the ring is not the sun's own edge"
    assert len(xs) == 24 and xs[11] == W // 2 - 67 and xs[12] == W // 2 + 66, "the ring is not 12 px thick"
    assert wall.getpixel((W // 2, H // 2)) == ground
    assert sun == Image.open(d / "lock-scene.png").convert("RGB").getpixel((W // 2, H // 2))
print("asleep ok")
PY
)
  eq "$out" "asleep ok" "$t"
done

if [[ -n $RENDER ]]; then
  mkdir -p "$HOME/.config/fedokawaii"
  for t in dark light; do
    case_ "$t: the world with no screen: asleep it is its picture and nothing over it (no shade, no air, no seal) but the ember's steps; it comes as the lock's scroll — the picture from the top down to the rod (12 rows in the lock's inks, a gold block 8 × 10 at each end), clear under it, 0.9 s; a step costs next to nothing"
    ln -sfn "themes/$t" "$HOME/.config/fedokawaii/current"
    o=$TMP/r-$t; mkdir -p "$o"
    out=$("$RENDER" "$o" --steps 48 --every 12 --fall --frames 26 --seed 3 2>&1); rc=$?
    eq "$rc" 0 "the renderer: $out"
    has "$out" "the air: 0 rects on average, 0 at most"
    res=$(python3 -I - "$o" "$REPO/configs/home/.local/share/fedokawaii/$t" <<'PY' 2>&1
import pathlib, sys
from PIL import Image, ImageChops
o, d = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
wall = Image.open(d / "saver-wall.png").convert("RGB")
W, H = wall.size
CLEAR = (255, 0, 255)
seen = set()
for s in (12, 24, 36, 48):
    box = ImageChops.difference(Image.open(o / f"step-{s:06d}.ppm").convert("RGB"), wall).getbbox()
    if (d / "saver-ember.png").exists():
        ex, ey = [tuple(map(int, l.split()[2:4])) for l in open(d / "saver-scene.txt") if l.startswith("anim ")][0]
        assert box is None or (box[0] >= ex and box[1] >= ey and box[2] <= ex + 6 and box[3] <= ey + 6), f"step {s}: more than the ember differs from the picture: {box}"
        seen.add(Image.open(o / f"step-{s:06d}.ppm").convert("RGB").getpixel((ex, ey)))
    else:
        assert box is None, f"step {s}: something lies over the picture: {box}"
assert not (d / "saver-ember.png").exists() or len(seen) == 3, f"the ember's steps seen: {len(seen)}"
falls = sorted(o.glob("fall-*.ppm"))
assert [int(f.stem[5:]) for f in falls][0] == 0 and 890 <= int(falls[-1].stem[5:]) <= 900, "the scroll does not take 0.9 s"
first = Image.open(falls[0]).convert("RGB")
assert first.getcolors() == [(W * H, CLEAR)], "its first frame is not all clear"
rod = [(63, 11, 0)] + [(150, 73, 63)] * 2 + [(127, 38, 34)] * 4 + [(116, 41, 36)] * 2 + [(74, 23, 19)] * 2 + [(32, 14, 12)]
was = -13
for f in falls[1:]:
    im = Image.open(f).convert("RGB"); px = im.load()
    y = next((y for y in range(H - 1) if px[W // 2, y] == rod[0] and px[W // 2, y + 1] == rod[1]), None)
    if y is None:                         # (the rod under the screen's foot: the picture whole)
        assert f == falls[-1] and ImageChops.difference(im, wall).getbbox() is None, f"{f.name}: no rod, and not the picture"
        continue
    assert y > was, f"{f.name}: the rod does not come down"
    was = y
    assert ImageChops.difference(im.crop((0, 0, W, y)), wall.crop((0, 0, W, y))).getbbox() is None, f"{f.name}: over the rod is not the picture"
    for k in range(min(12, H - y)):
        assert px[W // 2, y + k] == rod[k], f"{f.name}: the rod's row {k}"
        gold = 1 <= k <= 10
        assert (px[0, y + k] == (226, 181, 64)) == gold and (px[7, y + k] == (226, 181, 64)) == gold and (px[W - 1, y + k] == (226, 181, 64)) == gold and px[8, y + k] == rod[k], f"{f.name}: the gold ends, row {k}"
    if y + 12 < H:
        assert im.crop((0, y + 12, W, H)).getcolors() == [(W * (H - y - 12), CLEAR)], f"{f.name}: under the rod is not clear"
print("plain ok")
PY
)
    eq "$res" "plain ok" "$t"
    us=$(sed -n 's/^a step: \([0-9]*\) µs.*/\1/p' <<<"$out")
    ((us < 4000)) && _ok || _no "a step costs $us µs on average"
  done
  case_ "the lock's mood, not the desktop's theme (kawa-idle: KAWA_SAVER_MOOD from kawa-sun, the clock): a dark desktop by day sleeps as the sun's ring, the lock under it the day's"
  ln -sfn themes/dark "$HOME/.config/fedokawaii/current"
  o=$TMP/r-mood; mkdir -p "$o"
  KAWA_SAVER_MOOD=light "$RENDER" "$o" --steps 12 --every 12 >/dev/null 2>&1
  python3 -I -c 'import sys; from PIL import Image, ImageChops
sys.exit(ImageChops.difference(Image.open(sys.argv[1]).convert("RGB"), Image.open(sys.argv[2]).convert("RGB")).getbbox() is not None)' \
    "$o/step-000012.ppm" "$REPO/configs/home/.local/share/fedokawaii/light/saver-wall.png" && _ok || _no "KAWA_SAVER_MOOD=light did not show the day's sleep"
  KAWA_SAVER_MOOD=bogus "$RENDER" "$o" --steps 12 --every 12 >/dev/null 2>&1
  python3 -I -c 'import sys; from PIL import Image
sys.exit(Image.open(sys.argv[1]).convert("RGB").getpixel((0, 0)) != (16, 14, 13))' "$o/step-000012.ppm" && _ok || _no "a mood that is none: not the theme's"
  grep -qF '  away) KAWA_SAVER_MOOD=$(kawa-sun 2>/dev/null) exec kawa-saver --idle ;;' "$REPO/bin/kawa-idle" && _ok || _no "kawa-idle does not hand the saver the lock's mood"
fi
grep -q 'if (art.plain)$' "$SRC/world.h" && grep -q '#define PLAIN_FALL_MS 900' "$SRC/world.h" && grep -q '#define PLAIN_ROD 12' "$SRC/world.h" && _ok || _no "world.h: no plain scene"
grep -Pzq 'if \(lock_up\(\) && !falling && t >= wake_from\) \{\n\t+if \(art.plain\) \{.*\n.*\n\t+if \(held == 0\)\n\t+break;' "$SRC/kawa-saver.c" && _ok || _no "a plain scene does not leave at once over the lock, the waking key up again"

case_ "input: the keyboard held while it shows, every key and button waited out, any of them ends it"
sc=$(cat "$SRC/kawa-saver.c")
has "$sc" "zwlr_layer_surface_v1_set_keyboard_interactivity(o->layer, 1)"
has "$sc" "ZWLR_LAYER_SHELL_V1_LAYER_OVERLAY"
has "$sc" "if (t - leave_at > (idle_mode ? 15000 : 3000))" "never held for good: 3 s, 15 s waiting for the lock"
has "$sc" "if (held == 0)" "without a lock: gone once every key is up"
for f in kb_key pt_button pt_axis pt_motion; do grep -A12 "^static void $f" "$SRC/kawa-saver.c" | grep -q leave_now && _ok || _no "$f does not end it"; done

case_ "--idle: the lock started once the painting covers the screen (under it: dwl keeps the saver over the lock), so the first input only opens the painting onto a lock already up; one not up yet started at the first input, and the world wakes only once it is (no key slips through)"
m=$(sed -n '/^int main/,/^}/p' "$SRC/kawa-saver.c")
grep -A3 'if (lock_due && t >= lock_due) {' <<<"$m" | grep -q 'lock_due = 0;' && grep -A4 'if (lock_due && t >= lock_due) {' <<<"$m" | grep -q 'lock_start();' && _ok || _no "--idle does not lock as it covers the screen"
has "$m" 'if (locked() && !idle_mode)' "--idle while locked already: the saver over the lock"
has "$m" 'if (lock_up() && !falling && t >= wake_from) {' "the world wakes only over a lock that is up"
has "$m" 'if (!idle_mode && t >= next_look) {' "its own lock never ends it"
grep -A9 '^static void leave_now' "$SRC/kawa-saver.c" | grep -q 'if (idle_mode && !lock_started)' && _ok || _no "leave_now: no --idle branch"
grep -A9 '^static void leave_now' "$SRC/kawa-saver.c" | grep -q 'lock_start();' && _ok || _no "the first input does not start the lock"
b=$(sed -n '/^static void lock_start(void)$/,/^}/p' "$SRC/kawa-saver.c")
has "$b" 'execlp("kawa-lock", "kawa-lock", (char *)NULL);'; lacks "$b" "waitpid" "started, not waited for (the painting stays up meanwhile)"
has "$(sed -n '/^static bool lock_up(void)$/,/^}/p' "$SRC/kawa-saver.c")" "waitpid(lock_pid, NULL, WNOHANG)"
case_ "over the lock: opaque while it sleeps (nothing under it drawn, no frames for the lock), clear as it opens; the screens dark: no steps, no frames"
has "$sc" 'wl_surface_set_opaque_region(o->surface, r);'; has "$sc" 'wl_surface_set_opaque_region(o->surface, NULL);'
has "$(sed -n '/^static void wake_begin/,/^}/p' "$SRC/kawa-saver.c")" "opaque(false);"
has "$m" 'if (!dark && t >= next) {' "no step in the dark"
has "$m" 'dark ? 1000' "a look a second, no more, in the dark"
has "$(sed -n '/^static void leave_now/,/^}/p' "$SRC/kawa-saver.c")" 'screens_dark(leave_at) ? WOKEN_MS : 0' "screens lit by the key: the monitor finds its signal before the world wakes"

# ── kawa-idle: away 15 min the screensaver (and the lock), 30 min dark — never while playing ──
look
argv kawa-saver; argv kawa-lock
n=$TMP/n
stub playerctl 'c=$(cat "'"$n"'" 2>/dev/null || echo 0); echo $((c + 1)) >"'"$n"'"; [ "$c" -lt "${PLAYING:-0}" ] && echo Playing || echo Paused'
stub systemd-inhibit '[ -e "$FAKE_TMP/inhibit" ] && echo "helium 1000 me 4242 helium idle Playing video block"; exit 0'
argv sleep
case_ "nothing playing: away runs the screensaver (--idle), dark the screens off"
rc 0 kawa-idle away; args_eq kawa-saver 1 --idle
rc 0 kawa-idle dark; args_eq kawa-lock 1 --screens off
eq "$(ncalls sleep)" 0 "no wait"
case_ "music playing (MPRIS): it waits, a look every 30 s, and goes on once it stops"
look; argv kawa-saver; argv kawa-lock; argv sleep; n=$TMP/n
stub playerctl 'c=$(cat "'"$n"'" 2>/dev/null || echo 0); echo $((c + 1)) >"'"$n"'"; [ "$c" -lt 2 ] && echo Playing || echo Paused'
stub systemd-inhibit
rc 0 kawa-idle away
eq "$(ncalls sleep)" 2 "two looks while it played"; args_eq sleep 1 30; args_eq kawa-saver 1 --idle
case_ "an idle lock in logind (systemd-inhibit --what=idle): it waits too"
look; argv kawa-saver; argv kawa-lock
stub playerctl; : >"$TMP/inhibit"
stub systemd-inhibit '[ -e "'"$TMP"'/inhibit" ] && echo "helium 1000 me 4242 helium idle Playing video block"; exit 0'
stub sleep 'rm -f "'"$TMP"'/inhibit"'
rc 0 kawa-idle dark; args_eq kawa-lock 1 --screens off; called '^sleep 30$'
case_ "back (a key, a move): a wait still running ends there — nothing shows, nothing locks"
look; argv kawa-saver
stub playerctl 'echo Playing'; stub systemd-inhibit; stub sleep '/bin/sleep 0.1'
kawa-idle away & p=$!
for _ in {1..20}; do grep -q '^sleep' "$CALLS" && break; /bin/sleep 0.1; done
rc 0 kawa-idle back
for _ in {1..30}; do kill -0 "$p" 2>/dev/null || break; /bin/sleep 0.1; done
kill -0 "$p" 2>/dev/null && { _no "the wait outlived the return"; kill "$p"; } || _ok
eq "$(ncalls kawa-saver)" 0
case_ "one of each at a time; wrong use: exit 2"
rc 2 kawa-idle; rc 2 kawa-idle soon; rc 0 kawa-idle --help

done_
