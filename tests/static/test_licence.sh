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

case_ "the README stays one screen: install, update, undo, learn, licence"
for h in Install Update Undo Learn Licence; do grep -qx "## $h" "$REPO/README.md" && _ok || _no "README lacks '## $h'"; done
[[ $(wc -l <"$REPO/README.md") -le 60 ]] && _ok || _no "README is longer than 60 lines"

done_
