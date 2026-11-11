#!/usr/bin/env bash
# tests/static/test_sete.sh — never again (S60.2, docs/research/ai-failure-modes.md): a function
# that counts on set -e, called in a condition (`f || x`, `if f`, `$(f)`), where bash turns
# errexit off for the whole call: a step inside fails, the next runs, the function says it went
# well. ShellCheck finds every such call (SC2310/SC2311, -o check-set-e-suppressed); each function
# called that way was read and judged once (tests/static/sete.waive). A new one fails here until
# it is read too. First shown to catch a planted case.
. "$(dirname "$0")/../lib/harness.sh"
S=$(cd "$(dirname "$0")" && pwd)
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
command -v shellcheck >/dev/null || { _no "shellcheck is not installed (required, never skipped)"; done_; exit; }

# called FILE… — the name of each function ShellCheck finds called in a condition, one a line
called() {
  shellcheck -S style -x -f gcc -o check-set-e-suppressed --include=SC2310,SC2311 "$@" 2>&1 \
    | while IFS=: read -r f l c _; do
        [[ $l =~ ^[0-9]+$ ]] || continue
        sed -n "${l}p" "$f" | cut -c"$c"- | grep -oE '^[A-Za-z_][A-Za-z0-9_]*'
      done | sort -u
}

case_ "a planted function called under || is caught (its failed step would go unseen)"
cat >"$t/p.sh" <<'SHEOF'
#!/bin/bash
set -euo pipefail
put() { cp /nonexistent /tmp/x; echo "put: done"; }
put || echo "put failed"
SHEOF
eq "$(called "$t/p.sh")" put "the planted put() was not reported"

case_ "every function our errexit scripts call in a condition was judged (sete.waive)"
cd "$REPO" || exit 1
mapfile -t SH < <(python3 "$S/parsecheck.py" shell "$REPO")
mapfile -t seen < <(called "${SH[@]}")
mapfile -t judged < <(sed -n 's/^\(one\|guarded\): //p' "$S/sete.waive" | tr ' ' '\n' | sed '/^$/d' | sort -u)
((${#seen[@]} > 80)) && _ok || _no "only ${#seen[@]} functions found (116 on 11 Nov 2026): the reader lost some"
new=$(comm -23 <(printf '%s\n' "${seen[@]}") <(printf '%s\n' "${judged[@]}"))
[[ -z $new ]] && _ok || _no "not judged yet (read each, guard what matters, then list it): ${new//$'\n'/ }"
gone=$(comm -13 <(printf '%s\n' "${seen[@]}") <(printf '%s\n' "${judged[@]}"))
[[ -z $gone ]] && _ok || _no "listed, but no condition calls it any more (take it out): ${gone//$'\n'/ }"

done_
