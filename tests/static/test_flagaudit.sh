#!/usr/bin/env bash
# tests/static/test_flagaudit.sh — never again (S60.2, docs/research/ai-failure-modes.md): a flag
# written from memory that the program never had, or dropped in an update (systemctl lost
# --no-legend from its documentation by systemd 259: --legend=BOOL). tests/static/flagaudit.py
# checks every literal flag our shell passes against the installed man page or --help. It is first
# shown to catch planted bad flags and to pass real ones in the same shapes.
. "$(dirname "$0")/../lib/harness.sh"
gate="$REPO/tests/static/flagaudit.py"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT

case_ "the gate catches each planted bad flag"
printf '#!/bin/bash\ngrep --frobnicate x y\n' >"$t/b1.sh"
printf '#!/bin/bash\nsystemctl list-units --plain --no-legend\n' >"$t/b2.sh"
printf '#!/bin/bash\nx=$(timeout 3 sed --in-plaace=x y)\n' >"$t/b3.sh"
printf '#!/bin/bash\ngit log --onelyne\n' >"$t/b4.sh"
printf '#!/bin/bash\nfind . -name x -exec grep --quiett y {} +\n' >"$t/b5.sh"
printf '#!/bin/bash\nsort -Q f\n' >"$t/b6.sh"
for f in b1 b2 b3 b4 b5 b6; do
  out=$(python3 -B "$gate" "$REPO" "$t/$f.sh") && _no "$f.sh passed: $(tail -1 "$t/$f.sh")" || {
    [[ $out == *"not in its man page"* ]] && _ok || _no "$f.sh failed with no finding: $out"; }
done

case_ "the gate passes real flags in the same shapes (sub-commands, wrappers, scripts' own words)"
cat >"$t/ok.sh" <<'SHEOF'
#!/bin/bash
grep -q --fixed-strings x y
systemctl list-units --plain --legend=no
x=$(timeout 3 sed --in-place=x y)
git log --oneline
find . -name x -exec grep --quiet y {} +
bash "$0" --anything-the-script-takes
tail -1 f
SHEOF
out=$(python3 -B "$gate" "$REPO" "$t/ok.sh") && _ok || _no "$out"

case_ "every flag our shell passes is documented (or waived with its source)"
out=$(python3 -B "$gate" "$REPO") && _ok || _no "$out"
n=$(python3 -B "$gate" -v "$REPO" | grep -c '^waived')
(( n <= 3 )) && _ok || _no "$n waived uses: read flagaudit.waive again"

done_
