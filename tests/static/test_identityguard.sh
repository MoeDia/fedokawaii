#!/usr/bin/env bash
# tests/static/test_identityguard.sh — tools/identity-guard.sh refuses any author or committer but the three allowed (S104).
. "$(dirname "$0")/../lib/harness.sh"
G=$REPO/tools/identity-guard.sh
sandbox
mk() { git -C "$TMP/r" -c user.name="$1" -c user.email="$2" commit -q --allow-empty -m "$3"; }
git init -q "$TMP/r"; git -C "$TMP/r" config commit.gpgsign false
OWNER=(Mohamed\ Eldoush 49558059+MoeDia@users.noreply.github.com)
mk "${OWNER[@]}" base
cd "$TMP/r" || exit 1

case_ "the owner's, the pulse's and Claude's commits pass"
mk "${OWNER[@]}" a; mk "fedokawaii pulse" pulse@fedokawaii.invalid b; mk Claude noreply@anthropic.com c
rc 0 "$G" HEAD~3..HEAD

case_ "each placeholder identity is refused (seen failing first)"
for id in "x x@x" "ME a@b.c" "trial trial@x" "x 49558059+MoeDia@users.noreply.github.com"; do
  mk "${id%% *}" "${id#* }" bad
  out=$("$G" HEAD~1..HEAD 2>&1); r=$?
  eq "$r" 1 "refused: $id"; has "$out" "identity-guard:" "names the commit: $id"
done

case_ "a good author with a bad committer is refused"
GIT_COMMITTER_NAME=x GIT_COMMITTER_EMAIL=x@x git -c user.name="${OWNER[0]}" -c user.email="${OWNER[1]}" commit -q --allow-empty -m mixed
rc 1 "$G" HEAD~1..HEAD

case_ "the pre-push hook reads the refs on stdin"
git init -q --bare "$TMP/remote.git"; git remote add origin "$TMP/remote.git"
h=$(git rev-parse HEAD)
r=0; echo "refs/heads/main $h refs/heads/main 0000000000000000000000000000000000000000" | "$G" origin "$TMP/remote.git" || r=$?
eq "$r" 1 "a push of the bad history is refused"
git reset -q --hard HEAD~1; git reset -q --hard "$(git rev-list --max-parents=0 HEAD)"
mk "${OWNER[@]}" ok
r=0; echo "refs/heads/main $(git rev-parse HEAD) refs/heads/main 0000000000000000000000000000000000000000" | "$G" origin x || r=$?
eq "$r" 0 "a clean push passes"
done_
