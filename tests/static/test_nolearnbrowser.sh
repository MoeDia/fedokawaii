#!/usr/bin/env bash
# tests/static/test_nolearnbrowser.sh — learning lives in one TUI (kawa-learn, S63.A.5): no PDF, HTML page,
# stylesheet or renderer of it comes back, and nothing tracked refers to one. (.claude's notes are history.)
# Left out: theme.sh (retires the old stylesheet by name), the regress list and SOURCES.md (history and citations),
# docs/nitpicks.tsv (his own words, S207.1).
. "$(dirname "$0")/../lib/harness.sh"

tree_files
case_ "no tracked PDF, lesson page or lesson stylesheet"
files=$(grep -iE '\.pdf$|(^|/)lesson[^/]*\.(html|css)$|(^|/)lessonpage' <<<"$FILES" || true)
[[ -z $files ]] && _ok || _no "tracked: $files"

case_ "nothing tracked names a learning PDF, the lesson page or a PDF renderer"
pat='(Guide|Learn|Handbook|Lessons?)[-_a-z]*\.pdf|fedokawaii-(guide|learn)\.(pdf|html)|kawa-learn +(--page|-p)\b|lessonpage|lesson\.css|weasyprint|wkhtmltopdf|docs/build/(guide|learn|pdf)'
hits=$(grep -vE '^docs/nitpicks\.tsv$|^tests/static/test_nolearnbrowser\.sh$|^tests/content/test_learn\.sh$|^tests/engine/test_menu\.sh$|^tools/apps-review\.sh$|^theme\.sh$|^tools/regress/README\.md$|^docs/learn/[a-z]+/SOURCES\.md$' <<<"$FILES" | tr '\n' '\0' \
  | (cd "$REPO" && xargs -0 grep -nIiE -- "$pat" 2>/dev/null) | cut -c1-160 || true)
[[ -z $hits ]] && _ok || _no "$(wc -l <<<"$hits") line(s):
$(head -n 20 <<<"$hits")"

done_
