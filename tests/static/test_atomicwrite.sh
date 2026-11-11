#!/usr/bin/env bash
# tests/static/test_atomicwrite.sh — never again (S60.2, docs/research/ai-failure-modes.md): a
# progress, save, state or config file written in place (`>FILE`, open(FILE, "w")) is left torn
# or empty when the writer dies, the disk fills or the power goes mid-write, and the next start
# reads garbage: his wallpaper pick, the night light, setup's package baseline. The rule: a temp
# file in the same folder, then mv / os.replace (write_file in lib/common.sh). tests/static/
# atomicwrite.py finds every plain write into a lasting-looking path in what we ship (tools/ and
# tests/ make files that are made again); each one left was read and judged once
# (tests/static/atomicwrite.waive). A new one fails here until it is read too. First shown to
# catch a planted plain write.
. "$(dirname "$0")/../lib/harness.sh"
S=$(cd "$(dirname "$0")" && pwd)
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT

case_ "a planted plain write into a state file is caught; its temp-and-mv form and markers pass"
cat >"$t/p.sh" <<'PLANT'
#!/bin/bash
printf '%s\n' "$pick" >"$STATE_DIR/wallpaper-dark"
printf '%s\n' "$pick" >"$STATE_DIR/wallpaper-light.$$" && mv -f "$STATE_DIR/wallpaper-light.$$" "$STATE_DIR/wallpaper-light"
: >"$STATE_DIR/done.fonts"
echo hi >/dev/null; echo "$x" >>"$STATE_DIR/log"
PLANT
cat >"$t/p.py" <<'PLANT'
#!/usr/bin/env python3
with open(PROGRESS, "w") as f: f.write(x)
with open(PROGRESS + ".tmp", "w") as f: f.write(x)
PLANT
got=$(python3 -B "$S/atomicwrite.py" "$t/p.sh" "$t/p.py" | cut -f2)
eq "$got" $'printf \'%s\\n\' "$pick" >"$STATE_DIR/wallpaper-dark"\nwith open(PROGRESS, "w") as f: f.write(x)' \
  "the reader missed the planted writes or flagged a safe one"

case_ "every plain write into a lasting path in what we ship was judged (atomicwrite.waive)"
cd "$REPO" || exit 1
# (the tree, not git ls-files: tests/run.sh reads a copy without .git)
mapfile -t F < <(find bin lib configs setup.sh theme.sh verify.sh fedokawaii.sh -name __pycache__ -prune -o -type f -print | sort)
((${#F[@]} > 200)) && _ok || _no "only ${#F[@]} files to read: the list lost some"
hits=$(python3 -B "$S/atomicwrite.py" "${F[@]}")
new='' gone=''
while IFS=$'\t' read -r f what; do
  [[ -n $f ]] || continue
  ok=0
  while IFS=$'\t' read -r wf part _; do [[ $wf == "$f" && $what == *"$part"* ]] && { ok=1; break; }; done < <(grep -v '^#' "$S/atomicwrite.waive")
  ((ok)) || new+=" $f: $what;"
done <<<"$hits"
while IFS=$'\t' read -r wf part _; do
  grep -qF -- "$part" <<<"$(awk -F'\t' -v f="$wf" '$1==f' <<<"$hits")" || gone+=" $wf: $part;"
done < <(grep -v '^#' "$S/atomicwrite.waive")
[[ -z $new ]] && _ok || _no "a plain write into a lasting file (temp + mv, or write_file; else judge it in atomicwrite.waive):$new"
[[ -z $gone ]] && _ok || _no "waived, but no such write any more (take it out):$gone"

done_
