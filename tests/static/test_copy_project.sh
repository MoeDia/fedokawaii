#!/usr/bin/env bash
# tests/static/test_copy_project.sh — the toolkit from a git working copy takes tracked files only
# (lib/common.sh copy_project; r29 g02): an untracked file of docs/projects never reaches root's toolkit.
. "$(dirname "$0")/../lib/harness.sh"
. "$REPO/lib/common.sh" 2>/dev/null

T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/src/docs/projects" "$T/dst" "$T/plain/x" "$T/dst2"
git -C "$T/src" init -q; printf a >"$T/src/a.sh"; printf b >"$T/src/docs/b.md"
git -C "$T/src" add -A; git -C "$T/src" -c user.name=t -c user.email=t@t commit -qm t
printf u >"$T/src/docs/projects/untracked.txt"; printf c >"$T/src/.git/fedokawaii-conf-base"

case_ "a git copy: tracked files and the settings base, nothing untracked"
copy_project "$T/src" "$T/dst"
[[ -f $T/dst/a.sh && -f $T/dst/docs/b.md && -f $T/dst/.git/fedokawaii-conf-base ]] && _ok || _no "tracked files missing"
[[ ! -e $T/dst/docs/projects/untracked.txt ]] && _ok || _no "an untracked file came along"

case_ "a folder without git: all of it"
printf p >"$T/plain/x/f"; copy_project "$T/plain" "$T/dst2"
[[ -f $T/dst2/x/f ]] && _ok || _no "plain copy lost a file"
done_
