#!/usr/bin/env bash
# tools/motion-exact.sh — a move of design-system §11 frame-exact, no recording: a test build of dwl (ANIM_STEPCLOCK: the
# repository's patch and config on the pinned commit, its animation clock read from a file) in a headless dwl of its own
# (tools/hl-dwl.sh: nothing of the session touched), the clock stepped 1/60 s a frame and each frame taken by screencopy
# (tools/motion-exact.py frames), then every frame's edge compared with §11's formula (tools/motion-exact.py edge).
#   bash tools/motion-exact.sh SET [OUT] [THEME]   → OUT (default /dev/shm/r29/motion-exact/SET): the frames, edge.txt
# SET: roll   the login's last picture rolling up off the desktop on the lock's rod (nagare, 600: KAWA_LOGIN_PICTURE)
#      slide  a workspace move, Super+2 and back (de, 260): a window's right edge carried a screen's width
#      unroll a tiled window opening and closing (de, 180 and 140): its foot travelling from closed (its two stairs one
#             on the other, 12 px, S221) to its rest and back (THEME dark or light: the theme's dwl.colors, a home
#             of its own; default the session's)
# Exit 0 · 1 a frame's edge over a pixel off the formula · 2 could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=${here%/*}
st=${1:?set: roll or slide}; out=${2:-/dev/shm/r29/motion-exact/$st}
W=/dev/shm/r29/motion-exact/build exact=$here/motion-exact.py
cfgms() { sed -n "s/^static const unsigned int $1 *= *\([0-9]*\);.*/\1/p" "$repo/src/dwl/config.h"; }
case $st in
  roll) kind=rod curve=nagare ms=$(cfgms anim_unlock_ms) ;;
  slide) kind=right curve=de ms=$(cfgms anim_tag_ms) ;;
  unroll) kind=foot curve=de ms=$(cfgms anim_open_ms) ms2=$(cfgms anim_close_ms); [[ $ms2 ]] && ms=$ms/$ms2 ;;
  *) echo "motion-exact: no set $st (roll, slide, unroll)" >&2; exit 2 ;;
esac
[[ $ms ]] || { echo "motion-exact: no duration in config.h for $st" >&2; exit 2; }

# the dwl: the repository's patch on the pinned commit, its clock stepped (never the shipped build: test_dwl_anim)
build() {
  local s=$W/dwl-src v c wlr
  . "$repo/lib/manifest.sh"
  v=$(sed -n 's/^DWL_WLROOTS="\([^"]*\)".*/\1/p' "$repo/fedokawaii.conf")
  c=$(sed -n 's/^DWL_COMMIT="\([^"]*\)".*/\1/p' "$repo/fedokawaii.conf")
  wlr=/usr/local/lib/fedokawaii-wlroots-$v
  rm -rf "$s"; mkdir -p "$s"
  git -C "$HOME/.local/src/dwl" archive "$c" | tar -x -C "$s" && git -C "$s" init -q && git -C "$s" apply - <"$repo/src/dwl/dwl.patch" \
    && cp "$repo/src/dwl/config.h" "$s/" \
    && make -s -C "$s" -j"$(nproc)" "${DWL_MAKE[@]}" "XWAYLAND=-DXWAYLAND -DANIM_STEPCLOCK" "WLR_INCS=$(<"$wlr/cflags")" \
      "WLR_LIBS=-L$wlr/lib -lwlroots-$v -Wl,--disable-new-dtags,-rpath,$wlr/lib" >"$W/build.log" 2>&1 \
    || { tail -n 5 "$W/build.log" >&2; return 1; }
}

frames=$(( (${ms%/*} * 60 + 999) / 1000 + 6 ))
rm -rf "$out" "$W"; mkdir -p "$out" "$W"
build || exit 2
{
  printf 'EX=%q\nOUT=%q\nN=%q\n' "$exact" "$out" "$frames"
  cat <<'PLAY'
ex() { python3 -B "$EX" "$@"; }
PLAY
  case $st in
    roll) cat <<'PLAY'
sleep 1; ex freeze
waybar -c "$OUT/bar.json" -s "$OUT/bar.css" >/dev/null 2>&1 &
sleep 1.5; ex frames "$OUT/01-up" "$N"
kill $!
PLAY
      ;;
    unroll) cat <<'PLAY'
sleep 1; ex freeze
foot -o colors.background=c33a2c sh -c 'sleep 60' &
sleep 1.5; ex frames "$OUT/01-open" "$N"
wtype -s 300 -M logo -k q -m logo; sleep 1.2; ex frames "$OUT/02-close" "$N"
PLAY
      ;;
    slide) cat <<'PLAY'
foot -o colors.background=c33a2c sh -c 'sleep 30' & sleep 1.5
ex freeze
wtype -s 300 -M logo -k 2 -m logo; sleep 1.2; ex frames "$OUT/01-there" "$N"
wtype -M logo -k 1 -m logo; sleep 1.2; ex frames "$OUT/02-back" "$N"
PLAY
      ;;
  esac
} >"$W/play.sh"
pre=()
if [[ $st == roll ]]; then
  # a picture of strong stripes, the bar a plain one: the rod's row is all that is measured
  python3 -I - "$W/login.raw" <<'PY' || exit 2
import sys
w, h = 1920, 1080
row = b"".join(bytes((200, 80, 40, 0)) if (x // 64) % 2 else bytes((40, 80, 200, 0)) for x in range(w))
open(sys.argv[1], "wb").write(b"kawa-login %d %d\n" % (w, h) + row * h)
PY
  printf '{ "layer": "top", "position": "top", "height": 31, "modules-left": ["clock"] }\n' >"$out/bar.json"
  printf 'window#waybar { background: #00ff00; }\n' >"$out/bar.css"
  pre=(env KAWA_LOGIN_PICTURE="$W/login.raw")
fi
if [[ $st == unroll && -n ${3:-} ]]; then
  # (the theme's frame inks: a home of its own whose current theme is THEME)
  [[ -d $repo/configs/home/.config/fedokawaii/themes/$3 ]] || { echo "motion-exact: no theme $3" >&2; exit 2; }
  mkdir -p "$W/home/.config/fedokawaii"
  ln -s "$repo/configs/home/.config/fedokawaii/themes/$3" "$W/home/.config/fedokawaii/current"
  pre=(env HOME="$W/home")
fi
"${pre[@]}" bash "$here/hl-dwl.sh" "$W/play.sh" --dwl "$W/dwl-src/dwl" --time 90 >"$W/hl.log" 2>&1 \
  || { echo "motion-exact: the headless run failed: $(tail -n 2 "$W/hl.log")" >&2; exit 2; }
python3 -B "$exact" edge "$out" "$kind" "$curve" "$ms" | tee "$out/edge.txt"
exit "${PIPESTATUS[0]}"
