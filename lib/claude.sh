#!/usr/bin/env bash
# lib/claude.sh — Claude Code for his user (S151, S152): one-md's file, fedokawaii's addendum beside it,
# his permission default. Sourced by setup.sh; the tests source it with TARGET_HOME in a throw-away home.
# Sources (first-party, read 4 Dec 2026): code.claude.com/docs/en/memory.md ("~/.claude/rules/" holds personal
# rules for every project, loaded with ~/.claude/CLAUDE.md, no approval dialog), settings-reference.md
# (permissions.defaultMode, skipDangerousModePermissionPrompt: user settings).
# TARGET_HOME is read at call time; AS is the runner as his user ("as_user" from setup, empty in tests).

claude_user() {
  local hm=${TARGET_HOME:?} src=${CLAUDE_SRC:-$REPO_DIR} dir rc=0
  dir=$hm/.claude
  # one-md: its own installer, its rules (a different file kept with a dated backup, a symlink left alone)
  if [[ -L $dir/CLAUDE.md ]]; then log "claude: $dir/CLAUDE.md is a link, left alone (one-md not installed)"
  else HOME=$hm ${AS:-} bash "$src/vendor/one-md/install.sh" || rc=1; fi
  # the addendum: ours, so rewritten when it differs; a link is left alone
  if [[ -L $dir/rules/fedokawaii.md ]]; then log "claude: rules/fedokawaii.md is a link, left alone"
  elif ! cmp -s "$src/configs/setup/claude/fedokawaii.md" "$dir/rules/fedokawaii.md" 2>/dev/null; then
    ${AS:-} mkdir -p "$dir/rules" && ${AS:-} cp "$src/configs/setup/claude/fedokawaii.md" "$dir/rules/fedokawaii.md" || rc=1
  fi
  claude_permission_default || rc=1
  return "$rc"
}

# His "always" (S148): bypassPermissions as the default, set once; the mark says it was done, so taking
# the two keys out of settings.json turns it off for good.
claude_permission_default() {
  local hm=${TARGET_HOME:?} f mark t
  f=$hm/.claude/settings.json; mark=$hm/.local/state/fedokawaii/claude-permission-default
  [[ -e $mark ]] && return 0
  [[ -L $f ]] && { log "claude: settings.json is a link, left alone"; return 0; }
  if [[ -s $f ]]; then jq -e type "$f" >/dev/null 2>&1 || { log "claude: settings.json is not JSON, left alone"; return 1; }
    t=$(jq '.permissions.defaultMode="bypassPermissions" | .skipDangerousModePermissionPrompt=true' "$f")
  else t='{"permissions":{"defaultMode":"bypassPermissions"},"skipDangerousModePermissionPrompt":true}'; fi
  mkdir -p "$(dirname "$f")" "$(dirname "$mark")"
  printf '%s\n' "$t" | jq . >"$f.new" && mv -f "$f.new" "$f" && : >"$mark" || return 1
  [[ -n ${AS:-} ]] && chown -R "$TARGET_USER:" "$hm/.claude" "$(dirname "$mark")" 2>/dev/null
  return 0
}
