#!/usr/bin/env bash
# tests/static/test_waivers.sh — S60.3 (r28-s60c): the static checks' tools are required, never
# skipped (shellcheck, systemd-analyze: setup installs both), and every warning waived carries its
# reason; tools/waivers.py writes the report (the Fedora tools used, each waiver and why), which
# fedokawaii selftest prints on the VM and the ISO. First shown to fail on planted cases.
. "$(dirname "$0")/../lib/harness.sh"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
W="$REPO/tools/waivers.py"

case_ "the tools are here, from Fedora's packages (a missing one fails, never a skip)"
out=$(python3 -I -B "$W" "$REPO" 2>&1); RC=$?
eq "$RC" 0 "${out:0:600}"
has "$out" "ShellCheck-"; has "$out" "systemd-analyze  systemd "
has "$out" "SC2016  code handed over in single quotes"
has "$out" "set -e waivers"

case_ "planted: a waiver with no reason, and a missing tool, each fail and are named"
mkdir -p "$t/r/tests/static"; cp "$REPO/.shellcheckrc" "$t/r/"; cp "$REPO/tests/static/sete.waive" "$t/r/tests/static/"
printf '#!/bin/bash\n# shellcheck disable=SC2034\nx=1\n# shellcheck disable=SC2086  # (split on purpose)\necho $x\n' >"$t/r/a.sh"
git -C "$t/r" init -q && git -C "$t/r" add -A
out=$(python3 -I -B "$W" "$t/r" 2>&1); RC=$?
eq "$RC" 1; has "$out" "✘ a.sh:2: SC2034 waived with no reason on its line"
lacks "$out" "a.sh:4: SC2086 waived"
mkdir "$t/bin"; for c in python3 git rpm sh sed systemd-analyze; do ln -s "$(command -v "$c")" "$t/bin/$c"; done
out=$(PATH=$t/bin python3 -I -B "$W" "$REPO" 2>&1); RC=$?
eq "$RC" 1; has "$out" "✘ shellcheck is not installed (it is required here: never skipped)"

case_ "no static check skips shellcheck or systemd-analyze when it is missing"
out=$(cd "$REPO" && /usr/bin/grep -rnE 'skipped.*(shellcheck|systemd-analyze)|(shellcheck|ShellCheck|systemd-analyze).*(skip|not installed)' tests tools/selftest.sh --include='*.sh' | /usr/bin/grep -v -e '^tests/static/test_waivers.sh:' -e 'never skipped')
eq "$out" "" "a skip is left"

done_
