# This machine (fedokawaii)

Loaded beside ~/.claude/CLAUDE.md (one-md) from ~/.claude/rules/. Where the two differ, this file settles it here.

## The machine
- Fedora 45 Server with dwl (Wayland), terminal first. His home has five folders, all lower-case; his files are his.
- Updates come only from Super+U. Never run a system upgrade (`dnf upgrade`, `dnf system-upgrade`) outside it.
- Undo is snapper: `sudo snapper list`, `sudo snapper undochange N..0`. Name the undo command before a system change.
- The play world (Steam, Bottles, its user) is never touched.

## Packages
- A project's dependencies go in a container or the project's own environment first (uv, cargo, a venv).
- A system package only when nothing else works: a snapshot first (`sudo snapper create -d "why" -p`), and one line saying what and why in `~/.local/state/fedokawaii/installed-by-claude.txt`, so Super+U and the baseline know it.
- No Flatpak outside the play world. One tool per job.

## System changes
- A snapshot before any system change. The desktop's own files are changed in its repo and applied with `fedokawaii apply`, never edited live in /etc or /usr/local.

## Secrets
- API keys live in `~/.config/fedokawaii/secrets.sh` (mode 600) and nowhere else. Never print one, never commit one.

## Long work
- Long unattended work runs in an interactive session in an Agents pane (herdr), not in a `claude -p` loop.

## Permissions
- Setup set Claude Code's default to bypassPermissions for this user, once. To turn it off, remove `permissions.defaultMode` and `skipDangerousModePermissionPrompt` from `~/.claude/settings.json`; setup never sets them again.
