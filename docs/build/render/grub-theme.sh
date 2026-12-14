#!/bin/bash
# shellcheck disable=SC2034  # (the values are read by the lines eval runs, from theme.sh)
# render/grub-theme.sh DIR — the boot menu's theme as theme.sh makes it for a 1920x1080 screen,
# written to DIR instead of /boot/grub2/themes/sumi (no root): theme.sh's own lines, from the
# pixel scale to theme.txt, run here with the dark theme's colours. For render/grub.sh on a
# machine whose /boot is not readable or holds an older theme: GRUB_THEME_DIR=DIR render/grub.sh.
set -euo pipefail
DIR=${1:?usage: render/grub-theme.sh DIR}
REPO_DIR=$(cd "$(dirname "$(readlink -f "$0")")/../../.." && pwd)
ink() { ( . "$REPO_DIR/configs/home/.config/fedokawaii/themes/dark/colors.sh" && for v; do printf '%s ' "${!v}"; done ); }
IFS=' ' read -r INK_DESK INK_GROUND INK_SURFACE INK_EDGE INK_EDGE2 INK_FAINT INK_TEXT INK_STRONG INK_ACCENT \
  <<<"$(ink C_DESK C_GROUND C_SURFACE C_EDGE C_EDGE2 C_FAINT C_TEXT C_STRONG C_ACCENT)"
[[ -n ${INK_ACCENT:-} ]] || { echo "render/grub-theme.sh: the dark colors.sh is incomplete" >&2; exit 1; }
MODE=1920x1080; MH=${MODE#*x}
eval "$(sed -n '/^  GS=\$((MH \/ 720))/,/^  } >"\$GT\/theme.txt"/p' "$REPO_DIR/theme.sh")"
[[ -s $GT/theme.txt ]] || { echo "render/grub-theme.sh: theme.sh's GRUB lines not found" >&2; exit 1; }
mkdir -p "$DIR"; cp "$GT"/* "$DIR"/; rm -rf "$GT"
