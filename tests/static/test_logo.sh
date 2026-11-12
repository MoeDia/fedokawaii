#!/usr/bin/env bash
# tests/static/test_logo.sh — the fedokawaii logo (owner, S109.1): the icon set in the repository is what
# tools/build-logo.py makes from art/logo.txt today, byte for byte, both themes, every size.
. "$(dirname "$0")/../lib/harness.sh"

case_ "the icon set is built from art/logo.txt (16 … 256 px, SVG), dark and light"
out=$(mktemp -d)
python3 -B "$REPO/tools/build-logo.py" "$out" >/dev/null && _ok || _no "build-logo.py failed"
for t in dark light; do
  for f in fedokawaii-16.png fedokawaii-32.png fedokawaii-48.png fedokawaii-64.png fedokawaii-128.png fedokawaii-256.png fedokawaii.svg; do
    cmp -s "$out/$t/logo/$f" "$REPO/configs/home/.local/share/fedokawaii/$t/logo/$f" \
      && _ok || _no "$t/logo/$f differs from a fresh build: run python3 tools/build-logo.py"
  done
done
cmp -s "$out/logo.xpm" "$REPO/art/grub/logo.xpm" && _ok || _no "art/grub/logo.xpm differs from a fresh build: run python3 tools/build-logo.py"
rm -rf "$out"

case_ "every logo asset is the owner's S109.1 rows, pixel for pixel (icon set, SVG, splash, GRUB, installer crest)"
if out=$(python3 -B "$REPO/tests/static/logo-rows.py" "$REPO" 2>&1); then _ok; else _no "$(printf '%s\n' "$out" | grep -v '^ok ')"; fi

case_ "the app icon: theme.sh links hicolor fedokawaii.* to the logo; kawa-theme re-points them on a switch"
grep -q 'hicolor/${LOGO_FILE}x${LOGO_FILE}/apps/fedokawaii.png' "$REPO/theme.sh" && grep -q 'apps/fedokawaii' "$REPO/bin/kawa-theme" && _ok || _no "theme.sh or kawa-theme lacks the hicolor links"

done_
