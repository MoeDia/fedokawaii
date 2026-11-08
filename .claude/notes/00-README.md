# Notes — fedokawaii

What stays here, and why. Everything else is in `archive/` (moved with `git mv`, history kept).

- `02-LEDGER.md` every request, its status and how it was verified. Add lines at its end.
- `03-LOG.md` dated progress log (old, kept for reference).
- `01-GOAL.md`, `04-BAR-V10.md` standing goal and the bar v10 spec.
- `round27-owner-notes.md` the owner's own words of round 27; `r27-digest.md` its digest.
- `r28-*` this round: plan (`r28-plan.tsv`), questionnaire, brief, font and HTML/markdown notes.
- `master-trace.md` read by `tests/regress/test_list.sh` and `tools/regress/items.py`.
- Research the code or docs cite: `art-direction-claude.md`, `chess-research.md`,
  `design-research.md`, `typing-research.md`, `update-design.md`, `update-research.md`,
  `f45-changes.md`, `fixer-bench.md`, `iso-design.md`, `perf-before.md`.
- `lane-hardware.md`, `lane-review/`, `lane-updates.md`: cited by `configs/` and the inbox.
- `notes-notebook.md`: cited by `configs/home/.config/fedokawaii/notes.lua`.
- `master-T*-verdict-*.md`: verdicts of round 27's master reviews, not read by any tool.

Rules:
- Before moving a note, grep the tree for its path (`.claude/notes/<name>`). A path cited by code,
  docs, tests or the inbox stays put (plan.md is history and may cite archived notes).
- Archived notes are reachable at `.claude/notes/archive/`; nothing is deleted.
- Paths in old notes (`/tmp/claude-0/…`, the Mac relay, `/opt/dwltest`) no longer exist; `CLAUDE.md` has the current procedures.
