#!/usr/bin/env bash
# tests/static/test_superseded.sh — S57.3: what the design replaced stays replaced. Every piece docs/superseded.md
# lists as "remove" is named below; the test fails while a tracked file carries that name or a tracked file refers
# to it (allowed: docs/superseded.md, .claude's notes, this test). A row that becomes "removed" keeps its names here,
# so the old piece cannot come back. The dwl motions (s57f) are code enums, checked by test_dwlconfig.sh.
. "$(dirname "$0")/../lib/harness.sh"

names=(
  lock-samurai greet-samurai art/samurai.txt build-samurai.py          # the samurai lock and boot menu (s57c, s57e)
  head-bar head-32 head-48 head.six browser/head-   # the Fedora head in the bar, fetch, Helium (s57c)
  fedora-head.txt build-head.py docs/art/heads.md plymouth/sumi/head   # its sources and the splash's pictures (s57c2)
  kawatype/hands.txt build-typing-art.py                                # the typing hands (s57d)
  bar-options.py lock-options.py lk-options.py menu-options.py pixel-options.py helium-options.py   # option sheets (s57c)
)

case_ "docs/superseded.md still lists every name below as a row"
for n in "${names[@]}"; do
  [[ $n == *-options.py ]] && n=options.py       # (the doc writes them as tools/{bar,lock,…}-options.py)
  grep -qF -- "${n%.py}" "$REPO/docs/superseded.md" && _ok || _no "$n is not in docs/superseded.md"
done

files=$(git -C "$REPO" ls-files | grep -vE '^\.claude/|^docs/superseded\.md$|^tests/static/test_superseded\.sh$')
for n in "${names[@]}"; do
  case_ "nothing tracked is named or refers to $n"
  hit=$(grep -F -- "$n" <<<"$files" | head -n 3 || true)
  refs=$(cd "$REPO" && tr '\n' '\0' <<<"$files" | xargs -0 grep -lIF -- "$n" 2>/dev/null | head -n 5 || true)
  [[ -z $hit && -z $refs ]] && _ok || _no "still there: ${hit//$'\n'/ } ${refs//$'\n'/ }"
done

done_
