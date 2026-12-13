#!/usr/bin/env bash
# tests/static/test_licence.sh — S219.2: LICENSE is MIT with the owner as holder, and the README names it.
. "$(dirname "$0")/../lib/harness.sh"

case_ "LICENSE is the MIT text, held by Mohamed Eldoush"
head -1 "$REPO/LICENSE" | grep -qx 'MIT License' && _ok || _no "LICENSE does not start with 'MIT License'"
grep -qE '^Copyright \(c\) 20[0-9]{2} Mohamed Eldoush$' "$REPO/LICENSE" && _ok || _no "no 'Copyright (c) YEAR Mohamed Eldoush' line"
grep -q 'Permission is hereby granted, free of charge' "$REPO/LICENSE" && _ok || _no "the permission grant is missing"

case_ "the README names the licence and points to the file"
grep -qE '^## Licence$' "$REPO/README.md" && _ok || _no "README has no Licence section"
grep -q 'MIT.*Mohamed Eldoush.*LICENSE' "$REPO/README.md" && _ok || _no "README's licence line must say MIT, the holder and LICENSE"

case_ "the README is super minimal (S255): name, one shot, install, use, licence; 25 lines, no table, no badge"
for h in Install Use Licence; do grep -qx "## $h" "$REPO/README.md" && _ok || _no "README lacks '## $h'"; done
[[ $(grep -c '^## ' "$REPO/README.md") -eq 3 ]] && _ok || _no "README has headings beyond Install, Use and Licence"
[[ $(wc -l <"$REPO/README.md") -le 25 ]] && _ok || _no "README is longer than 25 lines"
[[ $(grep -c '!\[' "$REPO/README.md") -eq 1 ]] && grep -q 'figures/desktop-dark.png' "$REPO/README.md" && _ok || _no "README's one picture is the dark desktop"
! grep -qE '^\|' "$REPO/README.md" && ! grep -qiE 'shields\.io|badge' "$REPO/README.md" && _ok || _no "README has a table or a badge"
[[ $(grep -c '^[0-9]\. ' "$REPO/README.md") -eq 3 ]] && _ok || _no "README's install is not three numbered lines"

done_
