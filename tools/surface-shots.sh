#!/usr/bin/env bash
# tools/surface-shots.sh [OUT] [ID…] — every surface of docs/surfaces.tsv that can be shown on the live session,
# shot whole (grim, the screen's own size) in the dark and in the light: OUT/ID-dark.png, OUT/ID-light.png
# (OUT: /dev/shm/surfaces). A row's "show" and "close" are words of this script, ';' between them:
#   chord MODS KEY (logo, logo+shift) · key KEY · text 'WORDS' · nap SECONDS · run COMMAND… · quick (shot at
#   once: what shows for a second) · ':' nothing
# A row with '-' there is shot elsewhere (the lock, the login, the boot: never on the owner's session).
# The theme it found is put back. Exit 0 · 1 a surface left no shot (named) · 2 no session.
set -u
here=$(cd "$(dirname "$0")" && pwd); list=$here/../docs/surfaces.tsv
out=${1:-/dev/shm/surfaces}; shift 2>/dev/null || true
export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-0} PATH=$HOME/.local/bin:$PATH
[[ -S ${XDG_RUNTIME_DIR:?}/$WAYLAND_DISPLAY ]] || { echo "surface-shots: no session on $WAYLAND_DISPLAY" >&2; exit 2; }
mkdir -p "$out"
chord() { local m=() r=(); IFS=+ read -ra mods <<<"$1"; for x in "${mods[@]}"; do m+=(-M "$x"); r=(-m "$x" "${r[@]}"); done; wtype "${m[@]}" -k "$2" "${r[@]}"; }
key() { wtype -k "$1"; }
text() { wtype -- "$1"; }
nap() { /usr/bin/sleep "$1"; }
run() { "$@" >/dev/null 2>&1; }
quick() { QUICK=1; }                    # (what shows for a second: shot at once)
play() { local step; local -a steps; IFS=';' read -ra steps <<<"$1"; for step in "${steps[@]}"; do eval "$step" || true; ((QUICK)) || nap 0.3; done; }   # (no wait after a quick step: the notice is already fading)
was=$(kawa-theme get); fail=0
for th in dark light; do
  if [[ $(kawa-theme get) == "$th" ]]; then kawa-wallpaper --restore >/dev/null 2>&1; nap 2   # (a wallpaper left from the other theme: seen S182)
  else kawa-theme "$th" >/dev/null 2>&1; nap 6; fi
  while IFS=$'\t' read -r id _ _ show close _; do
    [[ $id == id || $show == - ]] && continue
    (($#)) && [[ " $* " != *" $id "* ]] && continue
    QUICK=0; play "$show"; ((QUICK)) && nap 0.15 || nap 2.5
    grim "$out/$id-$th.png" || { echo "surface-shots: no shot of $id ($th)" >&2; fail=1; }
    play "$close"; nap 1.2
  done <"$list"
done
[[ $(kawa-theme get) == "$was" ]] || kawa-theme "$was" >/dev/null 2>&1
exit "$fail"
