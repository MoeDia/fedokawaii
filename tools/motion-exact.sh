#!/usr/bin/env bash
# tools/motion-exact.sh — a move of design-system §11 frame-exact, no recording: a test build of dwl (ANIM_STEPCLOCK: the
# repository's patch and config on the pinned commit, its animation clock read from a file) in a headless dwl of its own
# (tools/hl-dwl.sh: nothing of the session touched), the clock stepped 1/60 s a frame and each frame taken by screencopy
# (tools/motion-exact.py frames), then every frame's edge compared with §11's formula (tools/motion-exact.py edge).
#   bash tools/motion-exact.sh SET [OUT]   → OUT (default /dev/shm/r29/motion-exact/SET): the frames, edge.txt
# SET: roll   the login's last picture rolling up off the desktop on the lock's rod (nagare, 600: KAWA_LOGIN_PICTURE)
#      slide  a workspace move, Super+2 and back (de, 260): a window's right edge carried a screen's width
# Exit 0 · 1 a frame's edge over a pixel off the formula · 2 could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=${here%/*}
st=${1:?set: roll or slide}; out=${2:-/dev/shm/r29/motion-exact/$st}
W=/dev/shm/r29/motion-exact/build exact=$here/motion-exact.py
case $st in
  roll) kind=rod curve=nagare ms=$(sed -n 's/^static const unsigned int anim_unlock_ms *= *\([0-9]*\);.*/\1/p' "$repo/src/dwl/config.h") ;;
  slide) kind=right curve=de ms=$(sed -n 's/^static const unsigned int anim_tag_ms *= *\([0-9]*\);.*/\1/p' "$repo/src/dwl/config.h") ;;
  *) echo "motion-exact: no set $st (roll, slide)" >&2; exit 2 ;;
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

frames=$(( (ms * 60 + 999) / 1000 + 6 ))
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
"${pre[@]}" bash "$here/hl-dwl.sh" "$W/play.sh" --dwl "$W/dwl-src/dwl" --time 90 >"$W/hl.log" 2>&1 \
  || { echo "motion-exact: the headless run failed: $(tail -n 2 "$W/hl.log")" >&2; exit 2; }
python3 -B "$exact" edge "$out" "$kind" "$curve" "$ms" | tee "$out/edge.txt"
exit "${PIPESTATUS[0]}"
