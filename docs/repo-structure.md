# Repo structure — the target (su01, 8 Nov 2026)

Nothing is moved yet; this page is what the next rows (su02 on) move toward. Rule: **one folder, one kind of thing**; a file's place says what it is.

## Top level: only what a person runs or reads first
Stays: `fedokawaii.sh` (the command), `setup.sh`, `theme.sh`, `verify.sh`, `check.sh`, `fedokawaii.conf` (the only file the user edits), `README.md`, `PACKAGES.md`, `CLAUDE.md`, the lint settings (`ruff.toml`, `.shellcheckrc`), `.gitignore`.
Goes: `.ruff_cache/` (stray, ignored, never committed).

## Folders
| Folder | Belongs | Goes out |
|---|---|---|
| `bin/` | `kawa-*`: the desktop's own scripts, installed to `/usr/local/bin` or `~/.local/bin` | build or test helpers |
| `lib/` | shell and Python modules sourced by the top scripts and `bin/` (`common.sh`, `manifest.sh`, `lessons.py` …) | anything run directly |
| `src/` | code that is compiled or patched: dwl, foot, mako, yazi, syncplay, `kawa-saver`, `kawa-lockmod`, `kawa-rgb`, `kawa-clipkeep` | scripts |
| `configs/home/` and `configs/system/` | files `theme.sh` installs; `system/` mirrors `/` | |
| `configs/setup/` | (su03b, done) what was `system/`: units, helpers and files installed outside `$HOME` (`fedokawaii-*`, `kawa-dnf-guard`, `kawa-fixer`, `kawa-greet`, `kawa-snap`, `start-dwl`, `plymouth/`, `fonts/`, `asobi/`, sysctl, tuned, pam). Helpers that are executables go to `bin/` when they are `kawa-*`, to `configs/system/usr/local/bin/` otherwise; `configs/system/` stays the mirror of `/` that theme.sh walks, so these files sit beside it, not in it | the second "system" name |
| `art/` | pixel sources only: `icons*.txt`, `signs.txt`, `cursors.txt`, heads, `ink/`, `masters/`, `grub/` | generated output (fonts, PNGs) |
| `iso/` | kickstart, grub.cfg, inputs, `screens/` | |
| `docs/` | `design-system.md` (the truth), `performance.md` (how speed is measured), Guide and Learn sources and PDFs, `lessons/`, `learn/`, `build/`, `art/`, and this page | notes of a round (→ `.claude/notes/`) |
| `tests/` | `tests/<area>/test_*.sh`, `lib/`, `run.sh` | tools that are not tests |
| `tools/` | builders and proofs, in **sub-folders by job** (below) | |
| `.claude/` | `notes/`, `inbox.md`, `plan.md`, `review/`, conductor units | nothing the product needs at run time |

## `tools/` — 122 loose files become six groups
- `tools/build/` — every `build-*.py`, `ink_*.py`, `art-pack.py`, `yazi-patch.sh`, `dwl-patch.sh`, `build-iso.sh`, `iso-final.sh`.
- `tools/kit/` — the headless visual kit: `kit*.sh`, `kit-keys.py`, `shot.sh`, `vkbd.c`, `vpointer.c`, `uinput-key.py`, `gallery.sh`, `px.py`, `framestat.py`, `motion-*`.
- `tools/vm/` — `vm-*.sh`, `vm-inject/`, `container-trial.sh`, `net-proof.sh`.
- `tools/review/` — `*-review.sh/py`, `*-options.py/mock`, `design-review*`, `*-pick*`, `*-explore.py`, `*-proof.*`, `contrast.py`, `audit-pads.py`: one-off looks and option sheets (candidates for deletion once decided).
- `tools/perf/` — `perf*.sh`, `ram-check.c`, `proc-load.py`, `nvim-bench.py`, `torrent-stress.py`, `portscan.sh`, `vrr-proof.sh`.
- `tools/regress/` (already), `tools/run/` (already, the conductor's scripts), `tools/protocols/`, `tools/share-sound/` stay.
- Stay at the top of `tools/`: `selftest.sh`, `prepush.sh`, `check-packages`, `packages.evidence`, `deadcode.sh`, `away.sh`, `README-tools.md`; `claude-loop.sh` stays uncommitted.
- Goes: `tools/__pycache__/` (stray, ignored).
Every move updates the callers (grep first), `README-tools.md`, and the static tests that name paths.

## What goes (delete, not move)
Stray caches; option sheets and mocks whose design is decided (`*-options.*`, `*.mock`); duplicate generated outputs in `docs/build/` once the PDFs are rebuilt by the build script; anything `tools/deadcode.sh` shows unreferenced.

## Order of work
1. su02: delete strays and decided option tools. 2. Merge `system/` into `configs/system/` (theme.sh paths, tests, ISO). 3. Sub-folder `tools/` one group per pass, running `bash tests/run.sh static` after each. Nothing under `src/dwl/` or boot/login paths changes on this PC: repo-only, and the PC's install is not touched.
