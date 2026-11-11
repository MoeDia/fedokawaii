#!/usr/bin/env bash
# tools/identity-guard.sh — refuse a push that carries a commit by any author or committer
# other than the three the round allows (S104, 11 Nov 2026): the owner, the pulse, the steering.
#   tools/identity-guard.sh REV-RANGE      check those commits (e.g. origin/main..HEAD)
#   tools/identity-guard.sh --install      make .git/hooks/pre-push call this (as a pre-push hook)
#   as a pre-push hook (reads "ref sha remote sha" lines on stdin): checks what is new on the remote
# Exit 0 clean · 1 a commit with another identity (each is listed).
set -u
ALLOWED=(
  'Mohamed Eldoush <49558059+MoeDia@users.noreply.github.com>'
  'fedokawaii pulse <pulse@fedokawaii.invalid>'
  'Claude <noreply@anthropic.com>'
)
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
if [[ ${1:-} == --install ]]; then
  hook=$(cd "$here" && realpath "$(git rev-parse --git-path hooks/pre-push)") || exit 1
  printf '#!/usr/bin/env bash\nexec "%s/identity-guard.sh" "$@"\n' "$here" >"$hook" && chmod +x "$hook" && echo "installed $hook"
  exit
fi
ranges=()
if [[ -n ${1:-} && ! -t 0 && $1 != *..* && $1 != *' '* && -z ${IDENTITY_GUARD_ARGS:-} && $# -eq 2 ]]; then
  # pre-push: $1 remote name, $2 url; the refs come on stdin
  zero=0000000000000000000000000000000000000000
  while read -r _ lsha _ rsha; do
    [[ $lsha == "$zero" ]] && continue
    if [[ $rsha == "$zero" ]]; then ranges+=("$lsha --not --remotes=$1"); else ranges+=("$rsha..$lsha"); fi
  done
else
  ranges=("$@")
fi
bad=0
for r in "${ranges[@]}"; do
  # shellcheck disable=SC2086  # a range is one or three words (--not --remotes)
  while IFS=$'\t' read -r sha a c; do
    for who in "$a" "$c"; do
      ok=0; for al in "${ALLOWED[@]}"; do [[ $who == "$al" ]] && ok=1; done
      ((ok)) || { echo "identity-guard: ${sha:0:8} has identity '$who' (allowed: the owner, the pulse, Claude)" >&2; bad=1; }
    done
  done < <(git log --format='%H%x09%an <%ae>%x09%cn <%ce>' $r)
done
exit $bad
