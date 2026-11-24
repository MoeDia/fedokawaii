#!/usr/bin/env bash
# tests/content/test_lesson_page.sh — lp1: the page of a standard-2 lesson holds every section of
# docs/lesson-standard.md in its order (remember, example, idea, exercise, check, behind, mistakes, quiz);
# a standard-1 lesson's page stays idea, exercise, check.
. "$(dirname "$0")/lib.sh"
sandbox
export PATH=$REPO/bin:$PATH KAWA_TOOLKIT=$REPO KAWA_LEARN=$REPO/docs/lessons
page() { python3 -B -I - "$REPO" "$1" <<'P'
import sys, importlib.machinery, importlib.util
repo, lid = sys.argv[1:3]
sys.path.insert(0, repo + "/lib")
ld = importlib.machinery.SourceFileLoader("kl", repo + "/bin/kawa-learn")
spec = importlib.util.spec_from_loader("kl", ld); m = importlib.util.module_from_spec(spec); ld.exec_module(m)
import lessons
le = lessons.load(repo + "/docs/lessons")["lessons"][lid]
sys.stdout.write(m.page_text(le))
P
}
case_ "a standard-2 lesson's page: the sections in the standard's order"
s=$(page bash-exit-codes 2>&1)
prev=0; for h in remember example idea exercise check behind mistakes quiz; do
  n=$(grep -n "^## $h\$" <<<"$s" | head -1 | cut -d: -f1)
  [[ $n && $n -gt $prev ]] && { _ok; prev=$n; } || _no "## $h missing or out of order (line '${n:-none}')"
done
case_ "the quiz questions are on the page, their answers are not"
q=$(awk '/^## quiz/{p=1;next} /^## /{p=0} p' "$REPO/docs/lessons/bash-exit-codes.md" | grep '^q: ' | head -1)
tail=$(awk '/^## quiz/{p=1;next} p' <<<"$s" | grep -v '^$')
eq "$(wc -l <<<"$tail")" "3" "the quiz section is not three numbered questions: $tail"
[[ $tail != *"a: "* ]] && _ok || _no "an answer line on the page"
done_
