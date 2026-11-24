# Where AI-written code and content go wrong — and the check for each (S60.1)

Read 11 Nov 2026 (Dubai). Marks: **[fetched]** = the page itself was read this day;
**[snippet]** = only a search result's abstract line was seen (a lead, not proof).
"Inference" lines are ours, kept apart from what the sources say.

## 1. What the sources say

| # | Finding | Source |
|---|---|---|
| F1 | Code LLMs invent package names: on average at least 5.2 % of packages named by commercial models and 21.7 % by open models did not exist; 205,474 unique invented names in 576,000 samples (16 models, 2 languages). | Spracklen et al., "We Have a Package for You!", USENIX Security 2025, https://arxiv.org/abs/2406.10279 (v3, 2 Mar 2025) [fetched] |
| F2 | Hallucination in generated code is its own class beside wrong function: a taxonomy of 3 primary and 12 specific categories (requirement conflicts, inconsistency with the code around it, knowledge conflicts such as wrong APIs). | Liu et al., "Beyond Functional Correctness: Exploring Hallucinations in LLM-Generated Code", https://arxiv.org/abs/2404.00971 (v3, 21 Jan 2026) [fetched: abstract counts]; the category names [snippet] |
| F3 | A 2025 survey of bugs in AI-generated code sorts them into functionality, reliability, syntax, style, hallucination, system, test and unspecified. | Gao, Tahir, Liang, Susnjak, Khomh, "A Survey of Bugs in AI-Generated Code", https://arxiv.org/abs/2512.05239 (4 Dec 2025) [fetched: metadata] ; the eight categories [snippet] |
| F4 | Unquoted expansions are split on IFS and each word is globbed; quoting prevents both, "and prevents the script from breaking when input contains spaces". | ShellCheck wiki SC2086, https://www.shellcheck.net/wiki/SC2086 [fetched] |
| F5 | `set -e` does not exit for a failing command in a `while`/`until` test, an `if` test, any but the last element of `&&`/`||`, any but the last command of a pipeline (unless pipefail), or under `!`. With pipefail, a pipeline returns the last non-zero status. | GNU Bash manual, The Set Builtin, https://www.gnu.org/software/bash/manual/html_node/The-Set-Builtin.html [fetched] |
| F6 | `systemd-analyze verify` reports unknown sections and directives, missing required dependencies, absent `Documentation=` man pages and `ExecStart=` commands that are not found or not executable. | systemd-analyze(1), https://www.freedesktop.org/software/systemd/man/latest/systemd-analyze.html [fetched] |
| F7 | Lua 5.5 changed the language: `global` is a reserved word, the `for` control variable is read only, a `__call` chain stops at 15, a nil error object becomes a string; GC options "incremental"/"generational" were replaced by "param". | Lua 5.5 Reference Manual §8, https://www.lua.org/manual/5.5/manual.html#8 [fetched]; readme "Changes since Lua 5.4", https://www.lua.org/manual/5.5/readme.html [fetched] |
| F8 | luacheck (latest v1.2.0) supports "Lua 5.1 - 5.4, and LuaJIT": no Lua 5.5. | https://github.com/lunarmodules/luacheck [fetched] |
| F9 | Mutation testing is "widely considered the strongest test criterion", subsuming coverage criteria; Google runs it on code review, for 6,000 engineers. | Petrovic & Ivankovic, "State of Mutation Testing at Google", ICSE-SEIP 2018, https://research.google/pubs/state-of-mutation-testing-at-google/ [fetched] |
| F10 | `rename()`: when *new* exists, a directory entry named *new* stays visible throughout and refers to either the old or the new file: the basis of write-temp-then-rename. | POSIX.1-2024 rename(), https://pubs.opengroup.org/onlinepubs/9799919799/functions/rename.html [fetched] |

Not reached this pass, so no claim made: the full text of F2/F3 (category frequencies), and
the repeat rate of invented packages in F1 (the abstract page does not give it).

## 2. Inferences for this project (ours, not the sources')

- F1/F2: an invented package, flag or API is the most likely AI error here. Every package
  name must resolve in Fedora's repos (already: `tools/check-packages`, `tools/packages.evidence`),
  every flag in our scripts must appear in the installed `--help`/man page. **New check
  (s60b): a flag audit for the external commands our scripts call.**
- F2 (knowledge conflicts) + CLAUDE.md's rule: outdated version facts. Already gated:
  `tests/static/test_release.sh` (Fedora 45 only), S47 newest-release rule, the lesson
  source list `docs/research/learning-sources.md`.
- F4/F5: shell quoting and unchecked exit codes. Already: `shellcheck -S style -x` on every
  shell file (`tests/static/test_syntax.sh`), `tests/static/test_pipefail.sh` (SIGPIPE under
  pipefail). Gap (s60b): `set -e` silently ignored inside a function called from an `if` or
  `&&` — ShellCheck SC2310/SC2311 are optional checks; enable and judge them.
- F6: units. Already: `tests/look/test_units.sh` runs `systemd-analyze verify`. Gap: it runs
  "when this machine has them"; on the VM/ISO it must be required, not skipped (s60c).
- F7/F8: Lua 5.5 has no linter that supports it (luacheck stops at 5.4; none of lua, luacheck,
  selene, stylua is installed here). So, per S60.3: no Lua linter; instead the parse check in
  `tests/static/parsecheck.py` and a grep gate for the 5.5 breaks: `global` used as a name and
  assignment to a `for` control variable (s60b).
- F9: tests that always pass. The answer is planting bugs: every new never-again row is first
  seen to fail on a planted bug (S60.2); a mutation sweep over the shell libs (s60e).
- F10: half-written files. Progress, save and config writers must write a temp file in the same
  directory and `mv` it over (s60b: grep every `>` into a progress/save path; the fuzz in s60e
  kills writers mid-write).
- Edge cases (empty, huge, unicode, time zones, clock changes), scripts not safe to run twice,
  silent fallbacks, layouts at one size only: no first-party study was read this pass; they are
  the owner's list (S60.1) and the break-it campaign covers them (s60d: every install step twice,
  wrong clock, full disk, no network; resolution changes).

## 3. Where this goes next

The plan rows s60b (never-again rows from §2), s60c (static checks required on VM/ISO, report of
tools used), s60d (break-it in the VM), s60e (fuzz + mutation), s60f (fresh-eyes review).
The bug knowledge for later passes: `.claude/notes/bug-knowledge.md`.

The other half, what Omarchy's users hit and what applies here: `docs/research/omarchy-lessons.md` (S144.B, read 25 Nov 2026).
