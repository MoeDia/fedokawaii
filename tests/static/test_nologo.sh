#!/usr/bin/env bash
# tests/static/test_nologo.sh — never again (his decision, 10 Dec 2026, S242.1: "this project will have no logo"):
# no logo and no mascot anywhere — not the app icon, the README, the boot menu, the boot splash, the installer.
# No tracked file is a logo, a crest, a tanuki or a penguin picture; GRUB's theme, the splash script and the
# installer's console draw none; the README opens with its title. (The lock's own art is its own row, S239.)
. "$(dirname "$0")/../lib/harness.sh"

case_ "no tracked file is a logo, a crest or a penguin"
tree_files
hits=$(grep -iE '(^|/)(logo|crest|penguin|tanuki)[^/]*\.(png|svg|xpm|txt|py)$|(^|/)build-logo' <<<"$FILES" | grep -vE '^(art/lockmap\.txt|tools/lock-tanuki-proof\.sh)$' || true)
[[ -z $hits ]] && _ok || _no "still in the tree: ${hits//$'\n'/ }"

case_ "the boot menu, the splash and the installer draw none; the README opens with its title"
! sed -n '/3c. boot menu/,/rm -rf "\$GT"/p' "$REPO/theme.sh" | grep -q 'logo' && _ok || _no "theme.sh's GRUB lines still name a logo"
! grep -v '^#' "$REPO/configs/setup/plymouth/sumi/sumi.script" | grep -qE 'logo|head\.sprite' && _ok || _no "the splash script draws a head"
! grep -qE 'crest|tanuki|CREST|TANUKI' "$REPO"/iso/screens/*.py "$REPO/tools/build-iso-art.py" && _ok || _no "the installer's screens or its art builder name a crest or a tanuki"
[[ $(head -n1 "$REPO/README.md") == '# '* ]] && _ok || _no "README.md opens with something but its title"

done_
