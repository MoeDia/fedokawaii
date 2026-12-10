#!/usr/bin/env bash
# tests/static/test_boot_sync.sh — never again (the FK1.0 proof, 10 Dec 2026): a power cut 19 s after
# setup's `grubby --update-kernel=ALL` left the only boot entry empty, and GRUB started the firmware's
# settings. grubby and grub2-mkconfig rename a new file over the old and never sync it (lib/common.sh,
# boot_sync), so every call that rewrites all the entries or grub.cfg is followed by boot_sync (or, in a
# script that does not load lib/common.sh, its sync -f /boot) within the next two lines. First shown to
# catch a planted case.
. "$(dirname "$0")/../lib/harness.sh"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT

# unsynced FILE… — FILE:LINE of each such call with no boot_sync in the two lines after it
unsynced() {
  awk '
    FNR == 1 { want = 0 }
    want && (/(^|[^_[:alnum:]])boot_sync([^_[:alnum:]]|$)/ || /sync -f ("\$R)?\/boot([^\/[:alnum:]]|"|$)/) { want = 0 }
    want && FNR > at + 2 { print file ":" at; want = 0 }
    /^[[:space:]]*#/ { next }
    /grubby[^#]*--update-kernel=ALL/ || /grub2-mkconfig[^#]*-o/ { if (want) print file ":" at; want = 1; at = FNR; file = FILENAME }
    ENDFILE { if (want) print file ":" at; want = 0 }
  ' "$@"
}

case_ "a planted grubby over every entry with no boot_sync after it is caught"
printf '%s\n' '#!/bin/bash' 'run grubby --update-kernel=ALL --args=quiet' 'echo done' 'echo more' 'echo end' >"$t/p.sh"
eq "$(unsynced "$t/p.sh")" "$t/p.sh:2" "the planted call was not reported"
printf '%s\n' '#!/bin/bash' 'run grubby --update-kernel=ALL --args=quiet' 'boot_sync' >"$t/q.sh"
eq "$(unsynced "$t/q.sh")" "" "a call followed by boot_sync was reported"

case_ "every call that rewrites all the boot entries or grub.cfg is followed by boot_sync"
cd "$REPO" || exit 1
# (every shell file: *.sh, the sourced libraries among them, and each with a shell's #! line; the tests'
# own stand-ins left out; the files walked, not asked of git: run.sh runs the tests from a copy without it)
mapfile -t SH < <(find . \( -path ./.git -o -path ./.claude -o -path ./tests \) -prune -o -type f -print0 | while IFS= read -r -d '' f; do
  f=${f#./}
  [[ $f == *.sh ]] || head -n1 "$f" 2>/dev/null | grep -qE '^#!.*\b(ba)?sh\b' && echo "$f"
done)
((${#SH[@]} > 150)) && _ok || _no "only ${#SH[@]} shell files found: the reader lost some"
bad=$(unsynced "${SH[@]}")
[[ -z $bad ]] && _ok || _no "not synced after it (boot_sync, lib/common.sh): ${bad//$'\n'/ }"
eq "$(grep -c '^boot_sync() { sync -f /boot; }$' lib/common.sh)" 1 "boot_sync syncs /boot's file system"
done_
