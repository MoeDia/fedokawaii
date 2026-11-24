# Bug knowledge for later passes (S60.2) — sources and checks: docs/research/ai-failure-modes.md · Omarchy half: docs/research/omarchy-lessons.md (S144.B, s145)

Read this before writing or reviewing code here. Each line: the trap, then how to avoid it.
- Invented names (packages, flags, APIs) are the commonest AI error (USENIX Sec 2025): look every flag up in the installed --help/man before using it.
- set -e is off inside if/while tests, && / || (not last), ! and non-last pipeline elements: a function called from `if f; then` ignores its own failures.
- Unquoted $var splits on IFS and globs (SC2086); IFS here is often $'\n\t' (setup.sh).
- Lua 5.5: `global` is reserved, for-loop control variables are read only; no linter supports 5.5 (luacheck: 5.1-5.4).
- A file others read must be written to a temp file in the same dir, then mv (POSIX rename keeps the name visible).
- A test that never failed proves nothing: plant the bug, watch it fail, then fix.
- systemd-analyze verify skipped is not passed: on the VM/ISO it must run.
