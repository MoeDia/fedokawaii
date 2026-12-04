#!/usr/bin/env bash
# tests/engine/test_claude.sh — S151: one-md and fedokawaii's addendum for his user (lib/claude.sh), in a throw-away
# home (never the live ~/.claude): installed, a second run changes nothing, a different file kept with a dated
# backup, a symlink left alone, the addendum in ~/.claude/rules/, the pin's hash, one-md's own test.sh, his
# permission default set once and off for good when he takes it out.
. "$(dirname "$0")/../lib/harness.sh"
sandbox
log() { :; }
. "$REPO/lib/claude.sh"
V=$REPO/vendor/one-md
TARGET_HOME=$TMP/h; REPO_DIR=$REPO; mkdir -p "$TARGET_HOME"
H=$TARGET_HOME

case_ "the vendored copy is the pinned one"
want=$(sed -n 's/^sha256 *\([0-9a-f]\{64\}\).*/\1/p' "$V/PIN")
eq "$(sha256sum "$V/CLAUDE.md" | cut -d' ' -f1)" "$want" "CLAUDE.md does not match PIN's sha256"
grep -q '^commit *[0-9a-f]\{40\}' "$V/PIN" && _ok || _no "PIN names no commit"
grep -q 'MIT License' "$V/LICENSE" && _ok || _no "LICENSE missing"
rc 0 bash "$V/test.sh"

case_ "setup installs it: one-md's file, the addendum, the permission default"
claude_user >/dev/null 2>&1; eq $? 0
rc 0 cmp "$V/CLAUDE.md" "$H/.claude/CLAUDE.md"
rc 0 cmp "$REPO/configs/setup/claude/fedokawaii.md" "$H/.claude/rules/fedokawaii.md"
eq "$(jq -r '.permissions.defaultMode, .skipDangerousModePermissionPrompt' "$H/.claude/settings.json" | tr '\n' ' ')" "bypassPermissions true "

case_ "a second run changes nothing"
before=$(cd "$H" && find . -type f -printf '%p %T@\n' | sort | sha256sum)
sleep 1; claude_user >/dev/null 2>&1
eq "$(cd "$H" && find . -type f -printf '%p %T@\n' | sort | sha256sum)" "$before"
eq "$(ls "$H/.claude" | grep -c bak)" 0 "a backup was made"

case_ "the permission default is set once: taken out, it stays out"
jq 'del(.permissions.defaultMode) | del(.skipDangerousModePermissionPrompt)' "$H/.claude/settings.json" >"$TMP/s" && mv "$TMP/s" "$H/.claude/settings.json"
claude_user >/dev/null 2>&1
eq "$(jq -r '.permissions.defaultMode // "none"' "$H/.claude/settings.json")" none

case_ "his other settings survive the first application"
H2=$TMP/h2; mkdir -p "$H2/.claude"; echo '{"model":"opus","permissions":{"allow":["Bash(ls)"]}}' >"$H2/.claude/settings.json"
TARGET_HOME=$H2 claude_user >/dev/null 2>&1
eq "$(jq -r '.model, .permissions.allow[0], .permissions.defaultMode' "$H2/.claude/settings.json" | tr '\n' ' ')" "opus Bash(ls) bypassPermissions "
echo 'not json' >"$TMP/bad"; H3=$TMP/h3; mkdir -p "$H3/.claude"; cp "$TMP/bad" "$H3/.claude/settings.json"
TARGET_HOME=$H3 claude_user >/dev/null 2>&1
eq "$(cat "$H3/.claude/settings.json")" "not json" "a file that is not JSON was changed"

case_ "a different CLAUDE.md is kept with a dated backup"
H4=$TMP/h4; mkdir -p "$H4/.claude"; echo "my own rules" >"$H4/.claude/CLAUDE.md"
TARGET_HOME=$H4 claude_user >/dev/null 2>&1
rc 0 cmp "$V/CLAUDE.md" "$H4/.claude/CLAUDE.md"
rc 0 grep -q 'my own rules' "$H4"/.claude/CLAUDE.md.bak-*

case_ "a symlinked CLAUDE.md and addendum are left alone"
H5=$TMP/h5; mkdir -p "$H5/.claude/rules"; ln -s /dev/null "$H5/.claude/CLAUDE.md"; ln -s /dev/null "$H5/.claude/rules/fedokawaii.md"
TARGET_HOME=$H5 claude_user >/dev/null 2>&1
[[ -L $H5/.claude/CLAUDE.md && -L $H5/.claude/rules/fedokawaii.md ]] && _ok || _no "a link was replaced"

case_ "the addendum is read by a session: it carries what only this machine knows"
for w in 'Super+U' snapper 'secrets.sh' Agents 'Fedora 45'; do grep -q -- "$w" "$REPO/configs/setup/claude/fedokawaii.md" && _ok || _no "addendum lacks $w"; done
rc 0 grep -q 'claude.sh' "$REPO/setup.sh"
rc 0 grep -q 's_claude$' "$REPO/setup.sh"
done_
