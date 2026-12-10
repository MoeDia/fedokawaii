#!/usr/bin/env bash
# tests/look/test_wallpaper.sh — kawa-wallpaper: each theme's own wallpaper, drawn at full
# quality at every monitor's exact size; the swap (the new swaybg up before the old one goes);
# the cache drawn ahead (every screen and the picker's previews, keyed by name and SHA-256);
# the picker; its previews. ImageMagick is the real one (the pictures are checked to the
# pixel); swaybg, the monitors (wlr-randr, the kernel's list), fzf and the picker's window are
# stand-ins (the pack's fetching: test_pack.sh).
. "$(dirname "$0")/../lib/harness.sh"

# (the colours as the palette makes them today: tools/build-themes.py's colors.sh, never a copy)
TH=$REPO/configs/home/.config/fedokawaii/themes
GD=$(sed -n 's/^C_GROUND=//p' "$TH/dark/colors.sh") GL=$(sed -n 's/^C_GROUND=//p' "$TH/light/colors.sh")
AD=$(sed -n 's/^C_ACCENT=//p' "$TH/dark/colors.sh") AL=$(sed -n 's/^C_ACCENT=//p' "$TH/light/colors.sh")
DD=$(sed -n 's/^C_DESK=\([0-9a-f]*\).*/\1/p' "$TH/dark/colors.sh") DL=$(sed -n 's/^C_DESK=\([0-9a-f]*\).*/\1/p' "$TH/light/colors.sh")
srgb() { printf 'srgb(%d,%d,%d)' "0x${1:0:2}" "0x${1:2:2}" "0x${1:4:2}"; }   # (as ImageMagick names a pixel)
. "$(dirname "$0")/lib.sh"
need magick python3 flock

setup() {
  look
  unset WAYLAND_DISPLAY FAKE_SWAYBG
  SHARE=$HOME/.local/share/fedokawaii; PACK=$SHARE/wallpapers CACHE=$HOME/.cache/fedokawaii
  SCREENS=$CACHE/wallpaper-screens PREVIEWS=$CACHE/wallpaper-previews
  STATE=$HOME/.local/state/fedokawaii WP=$HOME/.local/share/fedokawaii/wallpapers
  export KAWA_SYSFS=$TMP/sys; mkdir -p "$KAWA_SYSFS/class/drm"   # (no monitor the kernel lists)
  # swaybg: keeps its arguments; loads its pictures as swaybg does (each opened, read and
  # closed — a copy kept as $TMP/seen/CALL-N.png), then waits on the compositor (in poll) for
  # ever. "up N" and "term N" go to $TMP/swap.log. FAKE_SWAYBG=dies: it ends at once; =hangs:
  # it never loads its picture
  cat >"$TMP/fake-swaybg.py" <<'PY'
import os, select, shutil, signal, sys, time
n, a, d = sys.argv[2], sys.argv[3:], os.environ["FAKE_TMP"]
def note(s):
    with open(d + "/swap.log", "a") as f:
        f.write(s + "\n")
def bye(*_):
    note("term " + n); os._exit(0)
signal.signal(signal.SIGTERM, bye)
mode = os.environ.get("FAKE_SWAYBG", "")
if mode == "dies":
    sys.exit(1)
if mode != "hangs":
    os.makedirs(d + "/seen", exist_ok=True); k = 0
    for i, x in enumerate(a):
        if x == "-i" and i + 1 < len(a):
            time.sleep(0.05)                          # (a moment to load it)
            shutil.copyfile(a[i + 1], "%s/seen/%s-%d.png" % (d, n, k)); k += 1
    note("up " + n)
select.poll().poll()
PY
  argv swaybg 'echo "swaybg $$" >>"$FAKE_PROCS"
exec python3 -I "$FAKE_TMP/fake-swaybg.py" "fake-swaybg-of-$FAKE_TMP" "$n" "$@"'
  # setsid -f CMD: CMD at once (so its arguments are there to check); plain setsid: the real one
  stub setsid '[ "$1" = -f ] && { shift; exec "$@"; }; exec /usr/bin/setsid "$@"'
  stub sleep
  screens "DP-1 1920x1080@143.981003"
  # shellcheck source=/dev/null
  . "$HOME/.config/fedokawaii/icons.sh"
}
running() { pgrep -x swaybg | wc -l; }                  # swaybg processes alive now
settled() {   # settled N — swaybg processes alive, once the killed ones are gone (5 s at most)
  local n i; for i in {1..250}; do n=$(running); ((n <= $1)) && break; /bin/sleep 0.02; done; echo "$n"
}
last() { ncalls swaybg; }
quiet() { flock "$CACHE/wallpaper-cache.lock" true 2>/dev/null; }   # the drawing in the background done
art() {   # art NAME [WxH] [GRAVITY-TEST] — a pack picture (NAME.src, as fetched: a JPEG) for the
  # current theme folder given in NAME's path; a smooth gradient, or with "split" its top
  # quarter red and the rest blue (to see which part a crop keeps)
  local f=$1 size=${2:-3840x2160}
  mkdir -p "$(dirname "$f")"
  if [[ ${3:-} == split ]]; then
    magick -size "${size%x*}x$(( ${size#*x} / 4 ))" xc:red -size "${size%x*}x$(( ${size#*x} * 3 / 4 ))" xc:blue -append "JPG:$f"
  else magick -size "$size" gradient:'#203050'-'#e0c080' "JPG:$f"; fi
}
px() { magick "$1" -format "%[pixel:p{$2,$3}]" info: 2>/dev/null; }
photo() { mkdir -p "$(dirname "$1")"; magick -size 64x40 gradient:red-blue "$1"; }   # photo FILE
shown() { printf '%s' "$TMP/seen/${1:-$(last)}-0.png"; }         # the first picture swaybg N loaded
handed() { args_of swaybg "${1:-$(last)}" | sed -n '/^-i$/{n;p}' | head -n1; }   # …the file it was given
same() { cmp -s "$1" "$2" && _ok || _no "${3:-$1 and $2 differ}"; }               # same PICTURE PICTURE [MSG]
colours() { magick "$1" -format '%k' info: 2>/dev/null; }
key_of() {   # key_of NAME [THEME] — a pack picture's key: its name, its SHA-256's first 16, its crop
  local s c; read -r s c < <(awk -v n="$1" -v m="${2:-dark}" '$1 == m && $2 == n { print $5, $4 }' "$SHARE/wallpapers.list")
  printf '%s.%s.%s' "$1" "${s:0:16}" "$c"
}
cover_of() { printf '%s' "$SCREENS/${2:-1920x1080}/$(key_of "$1").png"; }   # cover_of NAME [WxH]
choose() { mkdir -p "$HOME/.local/state/fedokawaii"; echo "pack:$1" >"$HOME/.local/state/fedokawaii/wallpaper-${2:-dark}"; }   # choose NAME [THEME]
desk_of() { printf '%s' "$SCREENS/${2:-1920x1080}/desk-${1:-$DD}.png"; }       # desk_of [RRGGBB] [WxH]: the default's drawing
list_add() { printf 'dark  %s  -  %s  %s  https://x/%s.jpg  Test\n' "$1" "${3:-center}" "${2:-0}" "$1" >>"$SHARE/wallpapers.list"; }

# ── the desktop's own pictures (art/masters: the old masters as pixel art) ──────────────
case_ "the desktop's own pictures: in the toolkit (toolkit:PATH), copied and checked by their SHA-256 as a download is; a picture 640 × 360 enlarged by whole pixels — 3 × 3 at 1080p, each one square, never smoothed"
setup
export KAWA_TOOLKIT=$TMP/tk; mkdir -p "$KAWA_TOOLKIT/art/masters/out"
# (a checkerboard of pixel art: every 3 × 3 block on the screen one source pixel, nothing between)
python3 -I -c 'import sys; from PIL import Image
im = Image.new("P", (640, 360)); im.putpalette([0x18, 0x17, 0x15, 0xeb, 0x53, 0x24] + [0] * 762)
im.putdata([(x + y) % 2 for y in range(360) for x in range(640)]); im.save(sys.argv[1])' "$KAWA_TOOLKIT/art/masters/out/own-demon.png"
sum=$(sha256sum "$KAWA_TOOLKIT/art/masters/out/own-demon.png" | cut -d' ' -f1)
printf 'dark  own-demon  -  center  %s  toolkit:art/masters/out/own-demon.png  ours (CC0 source)\n' "$sum" >>"$SHARE/wallpapers.list"
kawa-wallpaper --pack >/dev/null 2>&1
cmp -s "$PACK/dark/own-demon.src" "$KAWA_TOOLKIT/art/masters/out/own-demon.png" && _ok || _no "not fetched from the toolkit"
printf 'x' >>"$KAWA_TOOLKIT/art/masters/out/own-demon.png"; rm -f "$PACK/dark/own-demon.src"
kawa-wallpaper --pack >/dev/null 2>&1; [[ ! -e $PACK/dark/own-demon.src ]] && _ok || _no "a toolkit file that is not the listed one was taken"
python3 -I -c 'import sys; from PIL import Image
im = Image.new("P", (640, 360)); im.putpalette([0x18, 0x17, 0x15, 0xeb, 0x53, 0x24] + [0] * 762)
im.putdata([(x + y) % 2 for y in range(360) for x in range(640)]); im.save(sys.argv[1], "PNG")' "$PACK/dark/own-demon.src"
echo pack:own-demon >"$STATE/wallpaper-dark"
rc 0 kawa-wallpaper --restore
eq "$(size_of "$(shown)")" 1920x1080
eq "$(python3 -I -c 'import sys; from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB"); bad = 0
for by in range(37, 1080, 37):   # (no strip under the bar now)
    for bx in range(0, 1920, 41):
        sx, sy = bx // 3, by // 3; want = (0xeb, 0x53, 0x24) if (sx + sy) % 2 else (0x18, 0x17, 0x15)
        bad += im.getpixel((bx, by)) != want
print(bad)' "$(shown)")" 0 "every screen pixel the colour of its source pixel, 3 × 3 (no smoothing, no shift)"

case_ "the default (S206.1): the desk's one solid colour, every pixel, both themes, the pack there or not; dark 100e0d, light f1ebd7"
eq "$DD $DL" "100e0d f1ebd7" "C_DESK in colors.sh: his numbers, (16, 14, 13) and (241, 235, 215)"
for th in dark light; do
  setup; ln -sfn "themes/$th" "$HOME/.config/fedokawaii/current"
  d=$DD; [[ $th == light ]] && d=$DL
  mkdir -p "$PACK/$th"; cp "$REPO/art/masters/out/kanji-night.png" "$PACK/$th/ink-and-insomnia.src"
  rc 0 kawa-wallpaper --restore
  eq "$(python3 -I -c 'import sys; from PIL import Image
a = Image.open(sys.argv[1]).convert("RGB"); print(a.size, sorted(a.getcolors(1 << 22)))' "$(shown)")" \
    "(1920, 1080) [(2073600, ($((16#${d:0:2})), $((16#${d:2:2})), $((16#${d:4:2}))))]" "$th: every pixel the desk's"
  same "$(shown)" "$(desk_of "$d")" "$th: not its drawing in the cache"
done

case_ "the woven ground, a pair of the pack (kanji, art/masters/out) at 1080p: every screen pixel the colour of its master pixel, 6 × 6, both themes (no smoothing, no shift, nothing laid over it)"
for th in dark light; do
  setup; ln -sfn "themes/$th" "$HOME/.config/fedokawaii/current"
  nm=ink-and-insomnia mf=kanji-night; [[ $th == light ]] && nm=ink-and-coffee mf=kanji-day
  mkdir -p "$PACK/$th"; cp "$REPO/art/masters/out/$mf.png" "$PACK/$th/$nm.src"
  choose "$nm" "$th"
  rc 0 kawa-wallpaper --restore
  eq "$(python3 -I -c 'import sys; from PIL import Image, ImageChops
a = Image.open(sys.argv[1]).convert("RGB"); m = Image.open(sys.argv[2]).convert("RGB").resize((1920, 1080), Image.NEAREST)
print(a.size, ImageChops.difference(a, m).getbbox())' "$(shown)" "$REPO/art/masters/out/$mf.png")" "(1920, 1080) None" "$th: $nm shown is its master 6 x, pixel for pixel"
done

case_ "a picture rebuilt under the same name (a new hash in the list): the next --pack replaces it; one that cannot be had as listed goes — never the old picture under the new one's name"
setup
export KAWA_TOOLKIT=$TMP/tk; mkdir -p "$KAWA_TOOLKIT/art/masters/out"
own=$KAWA_TOOLKIT/art/masters/out/own-demon.png
draw() { python3 -I -c 'import sys; from PIL import Image
im = Image.new("P", (640, 360)); im.putpalette([0x18, 0x17, 0x15, 0xeb, 0x53, 0x24] + [0] * 762)
im.putdata([(x * int(sys.argv[2]) + y) % 2 for y in range(360) for x in range(640)]); im.save(sys.argv[1])' "$own" "$1"; }
draw 1; old=$(sha256sum "$own" | cut -d' ' -f1)
printf 'dark  own-demon  -  center  %s  toolkit:art/masters/out/own-demon.png  ours (CC0 source)\n' "$old" >"$SHARE/wallpapers.list"
kawa-wallpaper --pack >/dev/null 2>&1
draw 2; new=$(sha256sum "$own" | cut -d' ' -f1)
sed -i "s/$old/$new/" "$SHARE/wallpapers.list"
out=$(kawa-wallpaper --pack 2>&1); rc=$?
((rc == 0)) && [[ $out == *"1 fetched, 0 already here"* ]] && cmp -s "$PACK/dark/own-demon.src" "$own" \
  && _ok || _no "the rebuilt picture was not taken (rc $rc: $out)"
kawa-wallpaper --pack 2>&1 | grep -q '0 fetched, 1 already here' && _ok || _no "the current one fetched again"
sed -i "s/$new/$old/" "$SHARE/wallpapers.list"           # (listed as the old one, the toolkit has the new)
out=$(kawa-wallpaper --pack 2>&1); rc=$?
((rc != 0)) && [[ ! -e $PACK/dark/own-demon.src && $out == *"1 failed"* ]] && _ok || _no "a picture not as listed was kept (rc $rc: $out)"

# ── --restore: the theme's choice, every monitor at its size ───────────────────
setup
case_ "before the pack is here: the default all the same, the desk's colour, nothing else"
rc 0 kawa-wallpaper --restore
eq "$(args_of swaybg | head -n 2 | tr '\n' ' ')" "-c #$GD " "the ground's colour"
eq "$(px "$(shown)" 0 0)" "$(srgb "$DD")" "a picture of the desk (shown as any other)"
eq "$(running)" 1 "one swaybg"

case_ "a pack picture: drawn at the monitor's exact size at full quality"
setup
art "$PACK/dark/ink-and-insomnia.src"; choose ink-and-insomnia
rc 0 kawa-wallpaper --restore
args_eq swaybg 1 -c "#$GD" -o DP-1 -i "$(handed)" -m fill
same "$(shown)" "$(cover_of ink-and-insomnia)" "not the cached 1080p drawing"
[[ $(handed) == "$XDG_RUNTIME_DIR"/kawa-wallpaper/*.png ]] && _ok || _no "not handed over as a copy of its own: $(handed)"
eq "$(size_of "$(shown)")" 1920x1080
# (full quality: every colour of the picture it came from kept — a smooth gradient's JPEG has
# few, ~270, and the cover drawn from it in linear light keeps them all; quantized or a
# palette's PNG would have fewer)
(( $(colours "$(shown)") >= $(colours "$PACK/dark/ink-and-insomnia.src") )) && _ok \
  || _no "only $(colours "$(shown)") colours of the picture's $(colours "$PACK/dark/ink-and-insomnia.src"): redrawn coarsely, not at full quality"

case_ "two monitors of different sizes, one turned, one switched off: each its own size"
setup
art "$PACK/dark/ink-and-insomnia.src"
screens "DP-1 2560x1440@164.998993" "HDMI-A-1 3840x2160@60.000000" "DP-2 1920x1080 turned" "DP-3 1920x1080 off"
rc 0 kawa-wallpaper --restore
a=$(args_of swaybg)
for o in DP-1:2560x1440 HDMI-A-1:3840x2160 DP-2:1080x1920; do   # (the copies the swaybg on screen shows)
  f=$(grep -A2 -x "${o%:*}" <<<"$a" | sed -n 3p)
  eq "$(size_of "$f")" "${o#*:}" "${o%:*}"
done
lacks "$a" DP-3 "a switched-off monitor is left out"

case_ "no strip under the bar (S172.2): the picture is shown untouched to its first row; the old strip's tile, masks and pictures go once"
setup; mkdir -p "$PACK/dark" "$SCREENS/1920x1080"
: >"$SCREENS/.bar-strip"; : >"$SCREENS/1920x1080/.bar-mask"; : >"$SCREENS/1920x1080/old.png"
python3 -I -c 'import sys; from PIL import Image
Image.new("RGB", (1920, 1080), (200, 100, 50)).save(sys.argv[1], "PNG")' "$PACK/dark/ink-and-insomnia.src"
choose ink-and-insomnia
kawa-wallpaper --restore
eq "$(python3 -I -c 'import sys; from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
print(sum(im.getpixel((x, y)) != (200, 100, 50) for y in range(0, 40) for x in range(0, 1920, 7)))' "$(shown)")" 0 "the top rows untouched"
[[ ! -e $SCREENS/.bar-strip && ! -e $SCREENS/1920x1080/.bar-mask && ! -e $SCREENS/1920x1080/old.png ]] && _ok || _no "the old strip's files not retired"

case_ "the crop: from the middle, or towards the side the list names"
setup
list_add tall-one 0 north; list_add tall-two 0 center
art "$PACK/dark/tall-one.src" 1920x2160 split; art "$PACK/dark/tall-two.src" 1920x2160 split
kawa-wallpaper --set pack:tall-one
[[ $(px "$(shown)" 960 40) =~ ^srgb\(2[0-9][0-9],[0-9],[0-9]\)$ ]] && _ok || _no "north: the top (red) not kept: $(px "$(shown)" 960 40)"
kawa-wallpaper --set pack:tall-two
[[ $(px "$(shown)" 960 40) =~ ^srgb\([0-9],[0-9],2[0-9][0-9]\)$ ]] && _ok || _no "centre: not the middle (blue): $(px "$(shown)" 960 40)"

case_ "a renamed picture (wallpaper-renames.tsv): its kept file and the choice saved under the old name move to the new, nothing fetched again"
setup
printf 'old-name\tnew-name\n' >"$SHARE/wallpaper-renames.tsv"
printf 'dark  new-name  -  center  %s  https://x/n.jpg  Test\n' "$(printf 'k' | sha256sum | cut -d' ' -f1)" >>"$SHARE/wallpapers.list"
mkdir -p "$PACK/dark"; printf k >"$PACK/dark/old-name.src"; choose old-name
kawa-wallpaper --pack >/dev/null 2>&1
[[ -s $PACK/dark/new-name.src && ! -e $PACK/dark/old-name.src ]] && _ok || _no "the picture not moved to its new name"
eq "$(cat "$STATE/wallpaper-dark")" pack:new-name "the saved choice follows the name"

case_ "fit: a card shown whole on the theme's desk colour at the largest whole factor — enlarged k times, or reduced to a 1/k —, centred, nothing cut"
setup
list_add card-small 0 fit; list_add card-tall 0 fit
art "$PACK/dark/card-small.src" 400x500; art "$PACK/dark/card-tall.src" 1100x1920
kawa-wallpaper --set pack:card-small
f=$SCREENS/1920x1080/card-small.0.fit-$DD.png
eq "$(magick "$f" -format '%wx%h' info:)" 1920x1080 "the screen's size"
[[ $(magick "$f" -format '%[hex:p{559,540}]' info:) == "${DD^^}" ]] && _ok || _no "left of the card (x 559): not the desk colour"
[[ $(magick "$f" -format '%[hex:p{560,540}]' info:) != "${DD^^}" ]] && _ok || _no "the card's first column (x 560 of 800 × 1000 at ×2) is the desk colour"
[[ $(magick "$f" -format '%[hex:p{960,39}]' info:) == "${DD^^}" && $(magick "$f" -format '%[hex:p{960,40}]' info:) != "${DD^^}" \
   && $(magick "$f" -format '%[hex:p{960,1039}]' info:) != "${DD^^}" && $(magick "$f" -format '%[hex:p{960,1040}]' info:) == "${DD^^}" ]] \
  && _ok || _no "the card's rows are not 40-1039 (40 of the desk over and under a ×2 card of 500 rows)"
kawa-wallpaper --set pack:card-tall
f=$SCREENS/1920x1080/card-tall.0.fit-$DD.png
[[ $(magick "$f" -format '%[hex:p{960,59}]' info:) == "${DD^^}" && $(magick "$f" -format '%[hex:p{960,60}]' info:) != "${DD^^}" ]] && _ok || _no "a card 1920 rows tall is not halved (960 rows: 60 of the desk over it)"

case_ "a custom mode with no refresh rate; no wlr-randr at all: the desk's plain colour"
setup
art "$PACK/dark/ink-and-insomnia.src"
screens "DP-1 1920x1200@none"
kawa-wallpaper --restore
eq "$(size_of "$(shown)")" 1920x1200 "16:10: covered and cut to size"
setup; art "$PACK/dark/ink-and-insomnia.src"; hide wlr-randr
kawa-wallpaper --restore
eq "$(px "$(shown)" 0 0)" "$(srgb "$DD")" "the desk's colour"

case_ "drawn once: a second restore uses the same drawing, nothing redrawn"
setup
art "$PACK/dark/ink-and-insomnia.src"; choose ink-and-insomnia
kawa-wallpaper --restore; first=$(cover_of ink-and-insomnia); t=$(stat -c %Y "$first")
/bin/sleep 1.1; kawa-wallpaper --restore
same "$(shown 2)" "$first"; eq "$(stat -c %Y "$first")" "$t" "drawn again"
case_ "a picture replaced under the same name (newer than its drawing): drawn again"
art "$PACK/dark/ink-and-insomnia.src" 3840x2160 split; touch -d '+5 seconds' "$PACK/dark/ink-and-insomnia.src"
kawa-wallpaper --restore
cmp -s "$(shown 3)" "$(shown 1)" && _no "the old drawing was shown" || _ok

case_ "the light theme: its own default (the day's desk), ground and choice"
setup
ln -sfn themes/light "$HOME/.config/fedokawaii/current"
art "$PACK/light/ink-and-coffee.src"
kawa-wallpaper --restore
eq "$(args_of swaybg | head -n2 | tail -n1)" "#$GL"
eq "$(size_of "$(shown)")" 1920x1080
eq "$(px "$(shown)" 0 0)" "$(srgb "$DL")" "the day's desk shown"
[[ ! -e $STATE/wallpaper-dark ]] && _ok || _no "the dark theme's choice was written by a light restore"

case_ "the old swaybg goes once the new one is up: one left after many changes, one copy"
setup
for _ in 1 2 3 4; do kawa-wallpaper --restore; done
eq "$(settled 1)" 1
eq "$(last)" 4
eq "$(find "$XDG_RUNTIME_DIR/kawa-wallpaper" -type f | wc -l)" 1 "only the copy the one on screen shows"

case_ "15 restores at once (quick theme switches): they queue, and one swaybg is left"
setup
pids=(); for _ in {1..15}; do kawa-wallpaper --restore & pids+=($!); done
codes=""; for p in "${pids[@]}"; do wait "$p"; codes+="$?"; done
eq "$codes" "000000000000000"
eq "$(settled 1)" 1

# ── the swap: up first, then the old one goes ───────────────────────────────────
case_ "the swap: the new swaybg has loaded its picture and waits on the compositor before the old one is told to go"
setup
art "$PACK/dark/ink-and-insomnia.src" 1920x1080; art "$PACK/dark/lone-ride.src" 1920x1080
kawa-wallpaper --restore
rc 0 kawa-wallpaper --set pack:lone-ride
eq "$(grep -E '^(up|term)' "$TMP/swap.log" | tr '\n' ',')" "up 1,up 2,term 1," "up 2 before term 1"
eq "$(settled 1)" 1
case_ "--set returns with the new one on screen (kawa-theme's switch is over then)"
rc 0 kawa-wallpaper --set pack:ink-and-insomnia
eq "$(tail -n 2 "$TMP/swap.log" | tr '\n' ',')" "up 3,term 2," "returned before it was up"
has "$(cat "$CACHE/wallpaper.log")" "kawa-wallpaper: set pack:ink-and-insomnia on screen in" "the change's time logged"
case_ "a swaybg that ends at once: exit 1, the old one stays, the choice unchanged, no copy left"
old=$(pgrep -x swaybg)
FAKE_SWAYBG=dies rc 1 kawa-wallpaper --set pack:lone-ride
alive "$old" && _ok || _no "the wallpaper on screen was taken down"
eq "$(cat "$STATE/wallpaper-dark")" pack:ink-and-insomnia
eq "$(find "$XDG_RUNTIME_DIR/kawa-wallpaper" -type f | wc -l)" 1
case_ "a swaybg that never draws: given up after 3 s, it goes, the old one stays"
s=$SECONDS
FAKE_SWAYBG=hangs rc 1 kawa-wallpaper --set pack:lone-ride
((SECONDS - s <= 6)) && _ok || _no "took $((SECONDS - s)) s"
alive "$old" && _ok || _no "the wallpaper on screen was taken down"
eq "$(settled 1)" 1 "the one that never drew is gone"

case_ "swaybg not installed: says so, exit 1, the old wallpaper stays and the choice is kept"
setup
art "$PACK/dark/lone-ride.src"
kawa-wallpaper --restore; old=$(pgrep -x swaybg)
echo "pack:ink-and-insomnia" >"$STATE/wallpaper-dark"
hide swaybg
out=$(kawa-wallpaper --set pack:lone-ride 2>&1); r=$?
eq "$r" 1
has "$out" "swaybg"
alive "$old" && _ok || _no "the wallpaper on screen was taken down"
eq "$(cat "$STATE/wallpaper-dark")" "pack:ink-and-insomnia"
rc 1 kawa-wallpaper --restore

# ── --set: a choice, remembered per theme ─────────────────────────────────────
case_ "a pack picture with a pair: both themes get the same place"
setup
art "$PACK/dark/night-shift.src" 1920x1080; art "$PACK/light/day-shift.src" 1920x1080
rc 0 kawa-wallpaper --set pack:night-shift
eq "$(cat "$STATE/wallpaper-dark")" pack:night-shift
eq "$(cat "$STATE/wallpaper-light")" pack:day-shift "the light theme: the same ridges by day"
art "$PACK/dark/slow-train-by-sea.src" 1920x1080
rc 0 kawa-wallpaper --set pack:slow-train-by-sea
eq "$(cat "$STATE/wallpaper-light")" pack:day-shift "no pair: the other theme keeps its own"

case_ "your own picture with an odd name: drawn to the screen's size (a small one enlarged to cover), remembered exactly"
setup
odd="$WP/my "'"best" it'\''s $(touch pwned) `id` ü日本 العربية -x.png'
photo "$odd"
( cd "$TMP" && kawa-wallpaper --set "$odd" ); r=$?
eq "$r" 0
eq "$(size_of "$(shown)")" 1920x1080
eq "$(cat "$STATE/wallpaper-dark")" "$odd"
[[ ! -e $TMP/pwned ]] && _ok || _no "a file name ran as a command"
kawa-wallpaper --restore
same "$(shown 2)" "$(shown 1)" "not the same drawing at login"

case_ "your own picture: keyed by its content (SHA-256, read once and remembered by size and time)"
sum=$(sha256sum <"$odd" | cut -d' ' -f1)
f=$(find "$SCREENS/1920x1080" -name "*.${sum:0:16}.center-dark.png")
eq "$(wc -l <<<"$f")" 1 "its drawing: NAME.SHA16.center-THEME.png"
[[ ${f##*/} =~ ^[A-Za-z0-9_-]+\.[0-9a-f]{16}\.center-dark\.png$ ]] && _ok || _no "an unsafe file name: ${f##*/}"
eq "$(grep -c "$sum" "$CACHE/wallpaper-sums")" 1 "remembered once"
grep -qF " $sum $odd" "$CACHE/wallpaper-sums" && _ok || _no "not remembered with its size and time"
cp "$odd" "$WP/copy.png"; kawa-wallpaper --set "$WP/copy.png"
eq "$(find "$SCREENS/1920x1080" -name "*.${sum:0:16}.center-dark.png" | wc -l)" 2 "the same picture under another name: its own drawing"
photo2() { magick -size 64x40 gradient:green-yellow "$1"; }
photo2 "$odd"; touch -d '+3 seconds' "$odd"
kawa-wallpaper --set "$odd"
cmp -s "$(shown)" "$(shown 1)" && _no "changed content, the old drawing shown" || _ok

case_ "a name with a line break or a leading dash, set directly: still exact"
setup
nl="$WP/two"$'\n'"lines.png"; photo "$nl"
rc 0 kawa-wallpaper --set "$nl"
eq "$(size_of "$(shown)")" 1920x1080
eq "$(cat "$STATE/wallpaper-dark")" "$nl"
dash="$WP/-x.png"; photo "$dash"
rc 0 kawa-wallpaper --set "$dash"; eq "$(cat "$STATE/wallpaper-dark")" "$dash"

case_ "a choice that is gone: --set says no; --restore shows the default but keeps remembering it"
setup
art "$PACK/dark/ink-and-insomnia.src" 1920x1080
rc 1 kawa-wallpaper --set "$WP/nothing.png"
eq "$(last)" 0 "nothing was drawn"
photo "$WP/later.png"; kawa-wallpaper --set "$WP/later.png"
mv "$WP/later.png" "$TMP/away.png"                 # (on a drive not there yet, or deleted)
rc 0 kawa-wallpaper --restore
same "$(shown 2)" "$(desk_of)" "not the default (the desk) instead"
eq "$(cat "$STATE/wallpaper-dark")" "$WP/later.png" "the choice is still yours"
mv "$TMP/away.png" "$WP/later.png"
kawa-wallpaper --restore
same "$(shown 3)" "$(shown 1)" "not back with its picture"
echo "pack:retired-one" >"$STATE/wallpaper-dark"
rc 0 kawa-wallpaper --restore
same "$(shown 4)" "$(desk_of)" "a pack picture no longer there: not the default"

case_ "--set by hand with a name relative to the folder you are in: remembered in full"
setup
photo "$WP/rel.png"
( cd "$WP" && kawa-wallpaper --set rel.png ); r=$?
eq "$r" 0
eq "$(cat "$STATE/wallpaper-dark")" "$WP/rel.png" "a full path: --restore at login finds it from any folder"
out=$(kawa-wallpaper --set "$WP/nope.png" 2>&1); r=$?
eq "$r" 1
has "$out" "nope.png" "a choice that is not there is named"

case_ "an empty or garbled state file: the default"
setup
art "$PACK/dark/ink-and-insomnia.src" 1920x1080
mkdir -p "$STATE"; : >"$STATE/wallpaper-dark"
rc 0 kawa-wallpaper --restore
same "$(shown)" "$(desk_of)"
printf '\x00\xff garbage' >"$STATE/wallpaper-dark"
rc 0 kawa-wallpaper --restore
same "$(shown 2)" "$(desk_of)"
case_ "an old choice from before (the drawn Fuji, gone): the default"
echo fuji >"$STATE/wallpaper-dark"
rc 0 kawa-wallpaper --restore
same "$(shown 3)" "$(desk_of)"

case_ "HOME with a space: everything still lands where it should"
setup
mkdir -p "$TMP/my home"; cp -a "$HOME/." "$TMP/my home/"; export HOME="$TMP/my home"
SHARE=$HOME/.local/share/fedokawaii CACHE=$HOME/.cache/fedokawaii PACK=$HOME/.local/share/fedokawaii/wallpapers SCREENS=$HOME/.cache/fedokawaii/wallpaper-screens
art "$PACK/dark/ink-and-insomnia.src" 1920x1080; choose ink-and-insomnia
rc 0 kawa-wallpaper --restore
[[ -s $(cover_of ink-and-insomnia) ]] && _ok || _no "not drawn into the cache"
same "$(shown)" "$(cover_of ink-and-insomnia)"

case_ "no runtime folder: exit 1 with a plain message"
setup
export XDG_RUNTIME_DIR=$TMP/no-such-run
out=$(kawa-wallpaper --restore 2>&1); r=$?
eq "$r" 1
has "$out" "kawa-wallpaper:"
lacks "$out" "line "

case_ "--help, and a wrong option"
setup
out=$(kawa-wallpaper --help 2>&1); r=$?
eq "$r" 0; has "$out" "kawa-wallpaper --restore"; has "$out" "wallpaper-screens"
out=$(kawa-wallpaper --bogus 2>&1); r=$?
eq "$r" 2; has "$out" "usage: kawa-wallpaper"

# ── the cache, drawn ahead ────────────────────────────────────────────────────
# (three dark pictures and two light ones; the picker's preview area as it last measured it)
cachesetup() {
  setup
  printf '# test\n' >"$SHARE/wallpapers.list"
  for n in d1 d2 d3; do list_add "$n" "$(printf '%s' "$n" | sha256sum | cut -d' ' -f1)"; art "$PACK/dark/$n.src" 960x540; done
  for n in l1 l2; do
    printf 'light  %s  -  center  %s  https://x/%s.jpg  Test\n' "$n" "$(printf '%s' "$n" | sha256sum | cut -d' ' -f1)" "$n" >>"$SHARE/wallpapers.list"
    art "$PACK/light/$n.src" 960x540
  done
  mkdir -p "$PREVIEWS"; echo "12x26 86x17" >"$PREVIEWS/geometry"
}
pngs() { find "$SCREENS/${1:-1920x1080}" -name '*.png' 2>/dev/null | wc -l; }
sixes() { find "$PREVIEWS" -name '*.six' 2>/dev/null | wc -l; }
stamp() { find "$SCREENS" "$PREVIEWS" -type f \( -name '*.png' -o -name '*.six' \) -printf '%p %T@\n' | sort; }

case_ "--cache (a miss): every pack picture of both themes drawn for the screen, and its preview for the picker"
cachesetup
out=$(kawa-wallpaper --cache 2>&1); r=$?
eq "$r" 0
eq "$(pngs)" 5 "five drawings at 1920x1080"
eq "$(sixes)" 5 "five previews"
[[ -s $SCREENS/1920x1080/$(key_of d2).png ]] && _ok || _no "d2: no $(key_of d2).png"
[[ -s $PREVIEWS/1920x1080-12x26-$GD-framed/$(key_of d1).86x17.six ]] && _ok || _no "d1's preview: not where the picker looks (screen-cell-ground-framed/KEY.COLSxROWS.six)"
[[ -s $PREVIEWS/1920x1080-12x26-$GL-framed/$(key_of l1 light).86x17.six ]] && _ok || _no "l1's preview: on its own theme's ground"
has "$out" "wallpaper cache: drawing 5 pictures for 1920x1080"
has "$out" "wallpaper cache: 5 pictures drawn for 1920x1080 in"
eq "$(size_of "$SCREENS/1920x1080/$(key_of d3).png")" 1920x1080
case_ "--cache again (all hits): nothing drawn, nothing said"
before=$(stamp)
eq "$(kawa-wallpaper --cache 2>&1)" "" "silent"
eq "$(stamp)" "$before" "nothing drawn again"
case_ "--cache-status: complete and current"
out=$(kawa-wallpaper --cache-status); r=$?
eq "$r" 0; has "$out" "wallpaper cache: all 5 pack pictures drawn and current"; has "$out" "1920x1080 · 5 files"
case_ "keyed by SHA-256: the list's checksum changed — that one drawn again under its new key, the old one tidied away"
old=$(cover_of d2)
sed -i "s/^\(dark  d2  -  center  \)[0-9a-f]*/\1$(printf x | sha256sum | cut -d' ' -f1)/" "$SHARE/wallpapers.list"
rc 1 kawa-wallpaper --cache-status
out=$(kawa-wallpaper --cache 2>&1)
has "$out" "drawing 1 pictures"
[[ -s $(cover_of d2) && $(cover_of d2) != "$old" ]] && _ok || _no "not drawn under the new key"
[[ ! -e $old ]] && _ok || _no "the old key's drawing was kept"
eq "$(pngs)" 5; eq "$(sixes)" 5
case_ "a picture retired from the list: its drawing and preview go"
sed -i '/^dark  d3 /d' "$SHARE/wallpapers.list"
kawa-wallpaper --cache >/dev/null 2>&1
eq "$(pngs)" 4; eq "$(sixes)" 4
case_ "half-made files (a drawing killed half-way) go after a minute"
: >"$SCREENS/1920x1080/x.png.123.tmp"; touch -d '5 minutes ago' "$SCREENS/1920x1080/x.png.123.tmp"
: >"$SCREENS/1920x1080/y.png.124.tmp"
sed -i "s/^\(dark  d1  -  center  \)[0-9a-f]*/\1$(printf y | sha256sum | cut -d' ' -f1)/" "$SHARE/wallpapers.list"   # (something to do)
kawa-wallpaper --cache >/dev/null 2>&1
[[ ! -e $SCREENS/1920x1080/x.png.123.tmp ]] && _ok || _no "an old half-made file stayed"
[[ -e $SCREENS/1920x1080/y.png.124.tmp ]] && _ok || _no "one being drawn now was removed"

case_ "a new screen size (kawa-display, a monitor plugged in): --restore shows it at once, the rest drawn in the background, once"
cachesetup
kawa-wallpaper --cache >/dev/null 2>&1
echo "pack:d1" >"$STATE/wallpaper-dark"
screens "DP-1 2560x1440@164.998993"
rc 0 kawa-wallpaper --restore
eq "$(size_of "$(shown)")" 2560x1440 "shown at its size at once"
quiet
eq "$(pngs 2560x1440)" 5 "every pack picture drawn for 2560x1440 in the background"
eq "$(pngs 1920x1080)" 5 "the other size kept (a monitor that comes back)"
before=$(stamp)
kawa-wallpaper --restore; quiet
eq "$(stamp)" "$before" "nothing drawn twice"
case_ "a size unused for a month goes at the next tidy"
touch -d '40 days ago' "$SCREENS/1920x1080"
sed -i "s/^\(dark  d1  -  center  \)[0-9a-f]*/\1$(printf z | sha256sum | cut -d' ' -f1)/" "$SHARE/wallpapers.list"
kawa-wallpaper --cache >/dev/null 2>&1
[[ ! -e $SCREENS/1920x1080 ]] && _ok || _no "the month-old size stayed"
[[ -d $SCREENS/2560x1440 ]] && _ok || _no "the size in use went"

case_ "no session (theme.sh before the first login): the kernel's monitors, at their preferred mode"
cachesetup; hide wlr-randr
mkdir -p "$KAWA_SYSFS/class/drm/card1-DP-1" "$KAWA_SYSFS/class/drm/card1-HDMI-A-1"
echo connected >"$KAWA_SYSFS/class/drm/card1-DP-1/status"; printf '2560x1440\n1920x1080\n' >"$KAWA_SYSFS/class/drm/card1-DP-1/modes"
echo disconnected >"$KAWA_SYSFS/class/drm/card1-HDMI-A-1/status"; printf '3840x2160\n' >"$KAWA_SYSFS/class/drm/card1-HDMI-A-1/modes"
out=$(kawa-wallpaper --cache 2>&1)
has "$out" "for 2560x1440"
eq "$(pngs 2560x1440)" 5
[[ ! -e $SCREENS/3840x2160 ]] && _ok || _no "a monitor not connected was drawn for"
case_ "no monitor at all: says so, draws nothing"
rm -rf "${KAWA_SYSFS:?}/class/drm/"*
out=$(kawa-wallpaper --cache 2>&1); r=$?
eq "$r" 0; has "$out" "no monitor found"

case_ "the picker not opened yet (its cell unknown): the drawings only; --cache-status says so"
cachesetup; rm "$PREVIEWS/geometry"
kawa-wallpaper --cache >/dev/null 2>&1
eq "$(pngs)" 5; eq "$(sixes)" 0
has "$(kawa-wallpaper --cache-status)" "the picker not opened yet"

case_ "one at a time: a second --cache waits; one in the background leaves it to the first"
cachesetup
exec 7>"$CACHE/wallpaper-cache.lock"; flock 7
s=$SECONDS; kawa-wallpaper --cache --background; r=$?
eq "$r" 0; ((SECONDS - s < 3)) && _ok || _no "the background one waited"
eq "$(pngs)" 0 "it drew nothing"
exec 7>&-

case_ "your own pictures are tidied too: deleted or changed ones forgotten, their drawings gone"
cachesetup
photo "$WP/mine.png"; kawa-wallpaper --set "$WP/mine.png"
mine=$(find "$SCREENS/1920x1080" -name 'mine.*.png'); [[ -s $mine ]] && _ok || _no "not drawn"
kawa-wallpaper --cache >/dev/null 2>&1; quiet
[[ -s $mine ]] && _ok || _no "a picture of yours still there was tidied away"
rm "$WP/mine.png"
sed -i "s/^\(dark  d1  -  center  \)[0-9a-f]*/\1$(printf q | sha256sum | cut -d' ' -f1)/" "$SHARE/wallpapers.list"
kawa-wallpaper --cache >/dev/null 2>&1
[[ ! -e $mine ]] && _ok || _no "the drawing of a deleted picture stayed"
lacks "$(cat "$CACHE/wallpaper-sums")" "mine.png" "a deleted picture is forgotten"

# ── the picker ───────────────────────────────────────────────────────────────
# fzf: keeps the rows and its options, then answers as FZF_PICK says (a row's first field,
# or "esc"); the picker's window (kawa-term --float) runs its command in place
picker() {
  argv fzf 'cat >"$FAKE_TMP/rows"
case ${FZF_PICK:-esc} in esc) exit 130 ;; esac
grep -m1 -F "$FZF_PICK	" "$FAKE_TMP/rows" || exit 1'
  stub kawa-term 'while [ "$1" != "--" ]; do shift; done; shift; "$@"'
  stub kawa-cell 'echo 12x24'
}
rows() { cat "$TMP/rows"; }
nrows() { wc -l <"$TMP/rows"; }
pics() { grep -av '^§' "$TMP/rows"; }                               # the pictures, the sections' labels left out
plain() { pics | cut -f3 | sed 's/\x1b\[[0-9;]*m//g'; }              # the rows as they read
setup; picker
case_ "before the pack, nothing of your own: the default alone (the desk's solid colour)"
kawa-wallpaper --tui "$TMP/out"
eq "$(nrows)" 1
eq "$(cut -f1,2 "$TMP/rows")" "default	desk-$DD"
case_ "one picture of your own: listed (its key not known until it is first read)"
photo "$WP/only one.png"
kawa-wallpaper --tui "$TMP/out"
eq "$(cut -f1,2 "$TMP/rows" | tail -n1)" "$WP/only one.png	"
eq "$(plain | tail -n1)" " $ICON_FOLDER  only one.png"
rm "$WP/only one.png"

case_ "the pack and your own: the default first, the pack in list order, then yours"
# (the pack has one pair, the woven ground's: two more, of different lengths, for the ◐ column)
list_add quay-night; list_add old-pier-at-night
sed -i 's/^dark  quay-night  -/dark  quay-night  quay-day/; s/^dark  old-pier-at-night  -/dark  old-pier-at-night  old-pier/' "$SHARE/wallpapers.list"
art "$PACK/dark/ink-and-insomnia.src" 64x40; art "$PACK/dark/lone-ride.src" 64x40; art "$PACK/dark/slow-train-by-sea.src" 64x40
art "$PACK/dark/soft-focus.src" 64x40; art "$PACK/dark/quay-night.src" 64x40; art "$PACK/dark/old-pier-at-night.src" 64x40; art "$PACK/light/fuji-blushes.src" 64x40
photo "$WP/b.png"; photo "$WP/a.jpg"; photo "$WP/sub dir/c.webp"
kawa-wallpaper --tui "$TMP/out"
eq "$(pics | cut -f1,2 | head -n1)" "default	desk-$DD" "the default, with its key"
eq "$(pics | cut -f1 | tr '\n' ' ')" "default pack:lone-ride pack:ink-and-insomnia pack:soft-focus pack:slow-train-by-sea pack:quay-night pack:old-pier-at-night $WP/a.jpg $WP/b.png $WP/sub dir/c.webp "
has "$(plain)" " $ICON_FOLDER  sub dir/c.webp"
lacks "$(rows)" fuji-blushes "the other theme's pictures are not offered"

case_ "the rows (design system §7): a column in, the glyph, two columns, the name; the value right-aligned in muted"
d=$(plain | head -n1)
eq "$d" " $ICON_KAKEJIKU  clean-desk$(printf '%*s' $((86 - 5 - 10 - 17)) '')current · default" "the default, shown now: 'current · default' a column in from the last"
eq "$(plain | grep -F "$ICON_THEME" | while IFS= read -r l; do printf '%s\n' "$(LC_ALL=C.UTF-8 wc -L <<<"$l")"; done | sort -u)" 85 "the ◐ marks: a column in from the last"
eq "$(grep -cF "$ICON_THEME" "$TMP/rows")" 3 "ink-and-insomnia, quay-night and old-pier-at-night have a pair"
has "$(pics | sed -n 1p)" $'\e[38;5;21mcurrent · default' "the value in muted (palette 21)"
has "$(pics | sed -n 1p)" $'\e[38;5;21m'"$ICON_KAKEJIKU" "the glyph in muted"
case_ "the sections: each under a label of its own — its words muted at the icons' column, the rule, how many; the default first on its own (no label), the old masters next, the rest in the list's order; a label the cursor passes by, nothing picked from it"
lab=$(grep -a '^§' "$TMP/rows" | cut -f3 | sed 's/\x1b\[[0-9;]*m//g')
bead=$'\xf3\xbf\x80\x8e'   # (the rule's bead: screen.sh STITCH)
eq "$(sed -E "s/ ( ?$bead)+ / /" <<<"$lab" | sed 's/ *$//' | head -n 2)" "$(printf '%s\n' ' ink and brush 1' ' woven ground 1')" "(the fetched ones' sections, counted)"
eq "$(sed -n 2p "$TMP/rows" | cut -f1)" "§" "the default's row stands over the first label"
eq "$(grep -a '^§' "$TMP/rows" | cut -f3 | head -n1 | sed 's/\x1b\[[0-9;]*m//g' | LC_ALL=C.UTF-8 wc -L)" 85 "a label's count on the values' column"
has "$(grep -a '^§' "$TMP/rows" | head -n1)" $'\e[38;5;21mink and brush' "muted"; has "$(grep -a '^§' "$TMP/rows" | head -n1)" $'\e[38;5;19m' "the rule's ink"; has "$(grep -a '^§' "$TMP/rows" | head -n1)" $'\xf3\xbf\x80\x8e' "its beads (S229.4)"
a=$(args_of fzf "$(ncalls fzf)")
has "$a" 'down:down+transform:[[ {1} == § ]] && echo down'; has "$a" 'up:up+transform:[[ {1} == § ]] && echo up'; has "$a" 'focus:transform:[[ {1} == § ]] && echo down' "whatever moved the cursor there"
out_of_label=$(FZF_PICK=§ kawa-wallpaper --tui "$TMP/out2"; cat "$TMP/out2" 2>/dev/null)
eq "$out_of_label" "" "a label is no choice"
case_ "the one shown now says so: 'current' (a pair's ◐ after it); the woven ground chosen is a pack picture like any other, not the default"
eq "$(plain | grep -c 'current')" 1 "nothing chosen yet: the default, current"
has "$(plain | head -n1)" "current · default"
choose ink-and-insomnia; kawa-wallpaper --tui "$TMP/out"
eq "$(plain | grep -c 'current')" 1; eq "$(plain | grep 'current' | sed 's/.*ink-and-insomnia *//')" "current  $ICON_THEME" "ink-and-insomnia: current, its ◐ after it"
eq "$(plain | head -n1 | sed 's/.*clean-desk *//')" "default" "the default, not current"
has "$(args_of fzf "$(ncalls fzf)")" "load:pos(5)+" "the cursor on it (the default, a label, lone-ride, its section's label, it)"
echo pack:quay-night >"$STATE/wallpaper-dark"; kawa-wallpaper --tui "$TMP/out"
eq "$(plain | grep 'current' | sed 's/.*quay-night *//')" "current  $ICON_THEME" "a pack with a pair: current, its ◐ after it"
lacks "$(plain | head -n1)" "current"
rm -f "$STATE/wallpaper-dark"; kawa-wallpaper --tui "$TMP/out"
case_ "the window (§7): the heading (its picture muted, S233 canon 8; wallpaper, the rule in edge2), the settings under the list as options, each its key's tile at its row's end, nothing obvious (enter, esc), no input line, no pointer glyph of its own"
a=$(args_of fzf "$(ncalls fzf)")
has "$a" $'\e[38;5;21m'"$ICON_PICTURE"$'\e[0m  \e[38;5;23mwallpaper'; has "$a" "wallpaper"$'\e[0m \e[38;5;19m'; has "$a" $'\xf3\xbf\x80\x8e'
lacks "$a" "╌"; lacks "$a" "壁" "no kanji (§13)"
lacks "$a" "--pointer"; lacks "$a" "--border-label"
has "$a" "--footer="$'\n'" "$'\e[38;5;21m'"$ICON_HOURGLASS" "the settings under a blank row, each a row"
has "$a" $'\e[38;5;20m\U000FF00C\e[0m \e[38;5;23moff' "off is chosen: its dot, its words strong"
has "$a" $'\e[38;5;22m\U000FF00D\e[0m \e[38;5;21m1 h' "the others' ring, their words muted"
lacks "$a" "enter set"; lacks "$a" "esc close"
has "$a" "--no-input" "nothing to type: r is the key's"
has "$a" "--with-nth=3.."

case_ "your own pictures with odd names: listed with their full path; tab and line break left out"
setup; picker
for n in "my photo.png" "ü日本 العربية.jpg" "it's \"quoted\".png" '$(touch pwned).png' '`touch pwned2`.png' \
         "-leading.png" "UPPER.PNG" $'tab\there.png' $'new\nline.png' "notes.txt" "no-ext"; do
  photo "$WP/$n" 2>/dev/null || { mkdir -p "$WP"; echo x >"$WP/$n"; }
done
kawa-wallpaper --tui "$TMP/out"
for n in "my photo.png" "ü日本 العربية.jpg" "it's \"quoted\".png" '$(touch pwned).png' '`touch pwned2`.png' "-leading.png" "UPPER.PNG"; do
  has "$(cut -f1 "$TMP/rows")" "$WP/$n"
  has "$(plain)" " $ICON_FOLDER  $n"
done
lacks "$(rows)" "tab"; lacks "$(rows)" "line.png"; lacks "$(rows)" "notes.txt"; lacks "$(rows)" "no-ext"
eq "$(nrows)" 8 "the default and the seven"
[[ ! -e $TMP/pwned && ! -e pwned && ! -e $TMP/pwned2 ]] && _ok || _no "a file name ran as a command"

case_ "1000 pictures of your own: all listed, quickly"
setup; picker
mkdir -p "$WP"; photo "$TMP/one.png"
for i in $(seq -w 1 1000); do ln "$TMP/one.png" "$WP/p$i.png"; done
start=$(date +%s%N)
kawa-wallpaper --tui "$TMP/out"
ms=$(( ($(date +%s%N) - start) / 1000000 ))
eq "$(nrows)" 1001 "the default and the thousand"
((ms < 10000)) && _ok || _no "the list took $ms ms"
eq "$(sed -n '1001p' "$TMP/rows" | cut -f1)" "$WP/p1000.png"

case_ "the cursor starts on the current choice"
FZF_PICK=esc kawa-wallpaper --tui "$TMP/out"
echo "$WP/p0500.png" >"$STATE/wallpaper-dark"
kawa-wallpaper --tui "$TMP/out"
has "$(args_of fzf "$(ncalls fzf)")" "load:pos(501)+unbind(load)" "(once the list has arrived, once only)"
lacks "$(args_of fzf "$(ncalls fzf)")" "start:pos(" "(start comes before the list: the cursor would land short)"
case_ "your own picture, shown now: 'current'"
eq "$(plain | grep -c 'current')" 1 "one row: $(plain | grep 'current')"
has "$(plain | grep 'current')" "p0500.png" "your own picture, shown now"

case_ "the settings: keys r, o, s (or a click on their row) each go round its values, their block says so at once — no row of the list"
lacks "$(cut -f1 "$TMP/rows")" rotate "a setting is no row"
a=$(args_of fzf "$(ncalls fzf)")
K=$(printf '%q' "$(command -v kawa-wallpaper)")
has "$a" "r:execute-silent($K --rotate cycle)+transform-footer("; has "$a" "o:execute-silent($K --order cycle)+transform-footer("; has "$a" "s:execute-silent($K --from cycle)+transform-footer("
has "$a" 'click-footer:transform:case "$FZF_CLICK_FOOTER_LINE" in 2)' "a click on a setting's row (the block's first row is the blank one), nowhere else"
foot() { kawa-wallpaper --keys | sed "s/\x1b\[[0-9;]*m//g"; }
eq "$(foot | sed -n 1p)" "" "(a blank row over them)"
for v in off 1h 4h daily off; do
  case $v in off) w="● off"; ;; 1h) w="● 1 h"; ;; 4h) w="● 4 h"; ;; daily) w="● daily"; ;; esac
  w=${w/●/$'\U000FF00C'}
  has "$(foot | sed -n 2p)" "$w" "$v chosen"
  [[ $v == off && -n ${seen_off:-} ]] && break; seen_off=1
  rc 0 kawa-wallpaper --rotate cycle
done
eq "$(kawa-state get wallpaper-rotate)" off "round to off again"
eq "$(foot | sed -n 2p | LC_ALL=C.UTF-8 wc -L)" 85 "a setting's tile ends on the values' column"
kawa-state set wallpaper-rotate on; has "$(foot | sed -n 2p)" $'\U000FF00C 4 h' "an earlier version's on: every 4 hours"; kawa-state unset wallpaper-rotate
has "$(foot | sed -n 3p)" $'\U000FF00C in turn'; rc 0 kawa-wallpaper --order cycle; has "$(foot | sed -n 3p)" $'\U000FF00C shuffle'; rc 0 kawa-wallpaper --order cycle; eq "$(kawa-state get wallpaper-order)" turn
has "$(foot | sed -n 4p)" $'\U000FF00C both'; rc 0 kawa-wallpaper --from masters; has "$(foot | sed -n 4p)" $'\U000FF00C old masters'; rc 0 kawa-wallpaper --from cycle; has "$(foot | sed -n 4p)" $'\U000FF00C scenes'; rc 0 kawa-wallpaper --from both
col() { foot | sed -n "$1p" | python3 -I -c 'import sys; print(sys.stdin.read().index("\U000FF00C"))'; }
rc 0 kawa-wallpaper --rotate 1h; rc 0 kawa-wallpaper --from scenes; rc 0 kawa-wallpaper --order shuffle
eq "$(col 2)" "$(($(col 4) - 0))" "the second value's dot under the second's, row to row"; eq "$(col 3)" "$(col 2)"
rc 0 kawa-wallpaper --rotate off; rc 0 kawa-wallpaper --from both; rc 0 kawa-wallpaper --order turn
rc 2 kawa-wallpaper --rotate maybe; rc 2 kawa-wallpaper --order maybe; rc 2 kawa-wallpaper --from maybe

case_ "--next (its timer, every hour): nothing while off; on, when its time has passed, the next picture after the one shown, round again at the end"
setup
art "$PACK/dark/ink-and-insomnia.src" 1920x1080; art "$PACK/dark/lone-ride.src" 1920x1080; art "$PACK/light/ink-and-coffee.src" 1920x1080
kawa-state set wallpaper-rotate off; rm -f "$STATE/wallpaper-dark"
rc 0 kawa-wallpaper --next; [[ ! -e $STATE/wallpaper-dark ]] && _ok || _no "changed while off"
kawa-state set wallpaper-rotate 4h
rc 0 kawa-wallpaper --next; eq "$(cat "$STATE/wallpaper-dark")" pack:ink-and-insomnia "after the default (the desk, no picture of the pack): the first one fetched, in the list's order"
eq "$(cat "$STATE/wallpaper-light")" pack:ink-and-coffee "it has a pair: the light theme follows"
rc 0 kawa-wallpaper --next; eq "$(cat "$STATE/wallpaper-dark")" pack:ink-and-insomnia "its time not passed: it stays"
kawa-state set wallpaper-changed $((EPOCHSECONDS - 3 * 3600)); rc 0 kawa-wallpaper --next; eq "$(cat "$STATE/wallpaper-dark")" pack:ink-and-insomnia "three hours of four"
kawa-state set wallpaper-changed $((EPOCHSECONDS - 4 * 3600)); rc 0 kawa-wallpaper --next; eq "$(cat "$STATE/wallpaper-dark")" pack:lone-ride "four: the next"
kawa-state set wallpaper-rotate 1h; kawa-state set wallpaper-changed $((EPOCHSECONDS - 3600)); rc 0 kawa-wallpaper --next; eq "$(cat "$STATE/wallpaper-dark")" pack:ink-and-insomnia "every hour; after the last: the first again"
kawa-state set wallpaper-rotate daily; kawa-state set wallpaper-changed $((EPOCHSECONDS - 3600)); rc 0 kawa-wallpaper --next; eq "$(cat "$STATE/wallpaper-dark")" pack:ink-and-insomnia "daily: not yet"
grep -q 'OnUnitActiveSec=1h' "$REPO/configs/home/.config/systemd/user/kawa-wallpaper-next.timer" && _ok || _no "the timer: not every hour"
grep -q 'kawa-wallpaper-next.timer' "$REPO/configs/home/.config/dwl/autostart.sh" && _ok || _no "the timer is not started with the session"
case_ "--next from a set: the old masters only, or all but them; shuffled: never the one shown"
art "$PACK/dark/hot-take.src" 1920x1080; art "$PACK/dark/drum-solo.src" 1920x1080
kawa-state set wallpaper-rotate 1h; kawa-state set wallpaper-from masters; kawa-state unset wallpaper-changed
rc 0 kawa-wallpaper --next; eq "$(cat "$STATE/wallpaper-dark")" pack:hot-take "the first old master"
kawa-state unset wallpaper-changed; rc 0 kawa-wallpaper --next; eq "$(cat "$STATE/wallpaper-dark")" pack:drum-solo "the next"
kawa-state set wallpaper-from scenes; kawa-state unset wallpaper-changed; rc 0 kawa-wallpaper --next; [[ $(cat "$STATE/wallpaper-dark") != pack:@(hot-take|drum-solo) ]] && _ok || _no "scenes: an old master"
kawa-state set wallpaper-from masters; kawa-state set wallpaper-order shuffle
for _ in 1 2 3 4; do was=$(cat "$STATE/wallpaper-dark"); kawa-state unset wallpaper-changed; rc 0 kawa-wallpaper --next; now=$(cat "$STATE/wallpaper-dark"); [[ $now != "$was" && $now == pack:@(hot-take|drum-solo) ]] && _ok || _no "shuffled: $was then $now"; done
kawa-state set wallpaper-rotate off; kawa-state set wallpaper-from both; kawa-state set wallpaper-order turn
case_ "a pick of yours counts: the time runs from it"
kawa-state unset wallpaper-changed; rc 0 kawa-wallpaper --set pack:lone-ride; v=$(kawa-state get wallpaper-changed); ((EPOCHSECONDS - v < 60)) && _ok || _no "wallpaper-changed: $v"

case_ "Super+W, Enter on an odd name: set exactly, in one frame (no fade, nothing in between)"
setup; picker
odd="$WP/\$(touch pwned) it's.png"; photo "$odd"
FZF_PICK="$odd" kawa-wallpaper; r=$?
eq "$r" 0
lacks "$(grep -v '^ *#' "$REPO/bin/kawa-wallpaper")" "kawa-veil"
eq "$(size_of "$(shown)")" 1920x1080
eq "$(cat "$STATE/wallpaper-dark")" "$odd"
[[ ! -e $TMP/pwned ]] && _ok || _no "the name ran as a command"

case_ "Esc, or the current one again: nothing changes"
reset_calls
FZF_PICK=esc kawa-wallpaper; r=$?
eq "$r" 0; eq "$(last)" 1
FZF_PICK="$odd" kawa-wallpaper
eq "$(last)" 1 "the same one: not drawn again"

case_ "Super+W again while the picker is open (kawa-term --float --once says 3): nothing"
stub kawa-term 'exit 3'; reset_calls
rc 0 kawa-wallpaper
not_called '^fzf'

# ── the preview pane ─────────────────────────────────────────────────────────
# (the picker's previews always have the cell the window measured: --tui exports it; fzf
# gives the pane's size)
export KAWA_CELL=12x26 FZF_PREVIEW_COLUMNS=86 FZF_PREVIEW_LINES=17
pane() {   # pane CHOICE — what the picker's preview command shows (fzf's own command line, run)
  local cmd; cmd=$(args_of fzf "$(ncalls fzf)" | sed -n 's/^--preview=//p')
  [[ -n $cmd ]] || { echo "no --preview"; return 1; }
  cmd=${cmd//\{1\}/$(printf %q "$1")}
  cmd=${cmd//\{2\}/$(printf %q "$(awk -F'\t' -v c="$1" '$1 == c { print $2 }' "$TMP/rows")")}
  bash -c "$cmd"
}
case_ "a preview: a sixel picture; broken or missing pictures just say 'no preview', quietly"
setup
photo "$WP/ok.png"
out=$(kawa-wallpaper --preview "$WP/ok.png" 2>"$TMP/err")
[[ $out == $'\eP'* ]] && _ok || _no "no sixel came out: ${out:0:40}"
eq "$(cat "$TMP/err")" ""
head -c 200 "$WP/ok.png" >"$WP/cut.png"; echo "not a picture" >"$WP/fake.jpg"
for f in "$WP/cut.png" "$WP/fake.jpg" "$WP/missing.png" pack:not-there ""; do
  out=$(kawa-wallpaper --preview "$f" 2>"$TMP/err")
  eq "$out" "  "$'\e[38;5;21m'"$ICON_PICTURE"$'\e[0m'"  no preview" "[$f]"
  eq "$(cat "$TMP/err")" "" "[$f]: nothing on stderr"
done
art "$PACK/dark/lone-ride.src" 1920x1080
out=$(kawa-wallpaper --preview pack:lone-ride 2>/dev/null); [[ $out == $'\eP'* ]] && _ok || _no "no pack preview"
out=$(FZF_PREVIEW_COLUMNS=1 FZF_PREVIEW_LINES=1 kawa-wallpaper --preview pack:lone-ride 2>"$TMP/err")
eq "$(cat "$TMP/err")" "" "a tiny pane: no error"
case_ "--preview notes the pane's size (the cache draws ahead for it)"
eq "$(cat "$PREVIEWS/geometry")" "12x26 86x17"
case_ "the preview's own size: a whole fraction of the screen, centred across the pane and down to the window's hairline (as far as it lets: clear of its last line)"
f=$PREVIEWS/1920x1080-12x26-$GD-framed/$(key_of lone-ride).86x17.six
[[ -s $f ]] && _ok || _no "not kept where the picker's command looks"
eq "$(head -c 40 "$f" | grep -ao '"1;1;[0-9]*;[0-9]*')" '"1;1;836;385' "640×360 (a third of 1080p) at 196,51 in a 1032×442 pane — centred between its top and the hairline under foot's 20 px (no margin row of fzf's: S233) — the row of the pane's first line above the sixel"

read -r r g b < <(sed -n 's/^C_FAINT=\(..\)\(..\)\(..\).*/0x\1 0x\2 0x\3/p' "$TH/dark/colors.sh")
has "$(grep -ao '#[0-9]*;2;[0-9;]*' "$f" | sed 's/^#[0-9]*;2;//')" "$(((r * 100 + 127) / 255));$(((g * 100 + 127) / 255));$(((b * 100 + 127) / 255))" "a hairline in the theme's faint ink round it"

case_ "in the picker (a cache hit): the preview is a cat of its sixel — no kawa-wallpaper run, under 100 ms"
setup; picker
# (the picker run from a copy of its own: its preview command names that copy, which can then
# be swapped for a stand-in that only says it ran)
mkdir -p "$TMP/kbin"; cp "$REPO/bin/kawa-wallpaper" "$TMP/kbin/"
art "$PACK/dark/ink-and-insomnia.src" 960x540; art "$PACK/dark/lone-ride.src" 960x540
mkdir -p "$PREVIEWS"; echo "12x24 86x17" >"$PREVIEWS/geometry"
kawa-wallpaper --cache >/dev/null 2>&1
"$TMP/kbin/kawa-wallpaper" --tui "$TMP/out"
KAWA_CELL=12x24 kawa-wallpaper --preview pack:lone-ride >"$TMP/want"
printf '#!/bin/sh\necho RAN\n' >"$TMP/kbin/kawa-wallpaper"
s=$EPOCHREALTIME; out=$(pane pack:lone-ride); e=$EPOCHREALTIME
pic=${out#$'\n'}
[[ ${out:0:1} == $'\n' ]] && _ok || _no "the pane's first line: an empty one at once (fzf's \"Loading ..\" never over it)"
[[ $pic == $'\eP'* ]] && _ok || _no "no sixel: ${pic:0:40}"
lacks "$out" RAN "kawa-wallpaper ran: not a hit"
cmp -s <(printf '%s\n' "$pic") "$TMP/want" && _ok || _no "not the same picture as --preview draws"
has "$(args_of fzf "$(ncalls fzf)")" "--preview-window=down,17,border-none,noinfo"
(( (${e/./} - ${s/./}) < 100000 )) && _ok || _no "took $(( (${e/./} - ${s/./}) / 1000 )) ms"
case_ "in the picker (a miss): --preview draws it"
rm -f "$PREVIEWS"/*/"$(key_of lone-ride)".*.six
eq "$(pane pack:lone-ride | sed 1d)" "RAN" "(under the pane's first line)"
case_ "your own picture not read yet: --preview (which reads it); once read, the next picker opens on a hit"
cp "$REPO/bin/kawa-wallpaper" "$TMP/kbin/"; photo "$WP/mine.png"
"$TMP/kbin/kawa-wallpaper" --tui "$TMP/out"
eq "$(awk -F'\t' -v c="$WP/mine.png" '$1 == c { print $2 }' "$TMP/rows")" "" "no key yet"
KAWA_CELL=12x24 pane "$WP/mine.png" >/dev/null
"$TMP/kbin/kawa-wallpaper" --tui "$TMP/out"
k=$(awk -F'\t' -v c="$WP/mine.png" '$1 == c { print $2 }' "$TMP/rows")
[[ $k =~ ^mine\.[0-9a-f]{16}\.center-(dark|light)$ ]] && _ok || _no "no key after it was read: [$k]"
[[ -s $PREVIEWS/1920x1080-12x24-$GD-framed/$k.86x17.six ]] && _ok || _no "its preview not kept"

case_ "--warm (while the picker is open): every preview drawn ahead, nearest the cursor first"
setup
for n in a b c d e; do photo "$WP/$n.png"; done
mkdir -p "$PREVIEWS"; echo "12x26 86x17" >"$PREVIEWS/geometry"
printf '%s\0' "$WP/c.png" "$WP/d.png" "$WP/b.png" "$WP/e.png" "$WP/a.png" >"$TMP/order"
kawa-wallpaper --warm "$TMP/order"
eq "$(find "$PREVIEWS" -name '*.six' | wc -l)" 5 "the five pictures"
before=$(find "$PREVIEWS" -name '*.six' -printf '%f %T@\n' | sort)
kawa-wallpaper --preview "$WP/a.png" >/dev/null
eq "$(find "$PREVIEWS" -name '*.six' -printf '%f %T@\n' | sort)" "$before" "showing one draws nothing new: it was ready"
case_ "--warm waits for the pane's size (the first preview notes it); none for this cell: nothing"
echo "9x21 86x17" >"$PREVIEWS/geometry"; rm -f "$PREVIEWS"/*/*.six
rc 1 kawa-wallpaper --warm "$TMP/order"
eq "$(find "$PREVIEWS" -name '*.six' | wc -l)" 0

case_ "a preview killed half-way (fzf kills one you moved on from): its half-made file cleared next time"
setup
photo "$WP/a.png"; mkdir -p "$PREVIEWS/x"; echo "12x26 86x17" >"$PREVIEWS/geometry"
: >"$PREVIEWS/x/abc.six.4242.tmp"; touch -d '5 minutes ago' "$PREVIEWS/x/abc.six.4242.tmp"
: >"$PREVIEWS/x/def.six.4343.tmp"                    # (one being drawn right now: left alone)
printf '%s\0' "$WP/a.png" >"$TMP/order"
kawa-wallpaper --warm "$TMP/order"
[[ ! -e $PREVIEWS/x/abc.six.4242.tmp ]] && _ok || _no "the half-made preview stayed"
[[ -e $PREVIEWS/x/def.six.4343.tmp ]] && _ok || _no "a preview being drawn was removed"

case_ "another session's wallpaper (another runtime folder or display: a nested or headless dwl, a second login) is never taken down; this display's old one is"
setup
art "$PACK/dark/lone-ride.src" 1920x1080
kawa-wallpaper --restore; here=$(pgrep -x swaybg)
mkdir -p "$TMP/other-run"
XDG_RUNTIME_DIR=$TMP/other-run swaybg -c '#000000' >/dev/null 2>&1 &
WAYLAND_DISPLAY=wayland-9 swaybg -c '#000000' >/dev/null 2>&1 &
for i in {1..250}; do (($(grep -c '^up' "$TMP/swap.log") >= 3)) && break; /bin/sleep 0.02; done
there=$(pgrep -x swaybg | grep -vxF "$here")
eq "$(wc -w <<<"$there")" 2 "the two other sessions' swaybg are up"
rc 0 kawa-wallpaper --set pack:lone-ride
for i in {1..250}; do alive "$here" || break; /bin/sleep 0.02; done
alive "$here" && _no "this display's old one stayed" || _ok
for p in $there; do alive "$p" && _ok || _no "swaybg $p of another session was taken down"; done

quiet
done_
