# Round 29 — the handover for every sitting (read this, then the `now` row; nothing else of history)

> **S225-S227 (owner, Tue 8 Dec 23:27-23:49) replace everything below that contradicts them.** The final push: one Opus lane (A),
> the rows fk-a to fk-g of r29-plan.tsv in that order (cut · rebuild design from one token source + motion + torrents + notes +
> lessons by parallel subagents + update system on Fedora 45 · final visual pass judged by the lane · code pass, security scan,
> tests green · fresh FK1.0 tree, ISO twice, VM proof, 46 failure tests · push to MoeDia/FK1.0 and the release · FK1.0 DONE).
> Weekly cap 90 %, no daily pace line; the overseer is removed; no nitpick proof, no ultrareview, no reviewer rounds, no
> checkpoint with him. Subagents: Opus or Sonnet for the lessons, Sonnet for mechanical work. Never touch a secret.


**Since S211-S214 (Tue 24 Nov, the owner away until about Fri 4 Dec): `docs/RUNBOOK-r29.md` is how the run stays alive** (the gate,
the watch, the 85 % cap, his dark screen; dry tests in `~/.local/share/r29/rt/`). Sonnet by default, Opus where a row needs judgment,
one reviewer a job, lanes A and C. **Nothing on his live session** (no shot, apply, notice, lock, theme switch; the "Live shots" and
"Apply" lines below wait for his return): headless kits and the VM. What needs him is `wait` and blocks nothing.

**Since S200-S209 (O1, 23 Nov): the S174 deadline (Wed 18 Nov 06:50) is expired and the S174 order below is history.**
The order now: A the S206 design (motion section, motion build, solid ground, magnets, text voice) -> B the S203/S204/S207.2
sheets (shoot all, judge, fix, re-judge, per area) -> C nitpicks.tsv, then the audit closure -> s140 -> the security check
-> the S205 FK1.0 steps -> release -> r02 -> r03. Lanes: A and B want Opus (effort high), C Sonnet; the budget line goes in
every sitting (answers.md, read by the pulse). PROTECTED units, never stopped: r29-overseer (timer and service), r29-continue.
Tooling done (23 Nov): r29-watch waits 45 min and counts the transcript's growth; overseer timer OnCalendar hourly, the watch
restarts it if overseer.beat is older than 90 min; r29-commit's trailer is CLAUDE.md's; the pulse prints overseer.md and answers.md.
The owner's nitpicks (S207.1): `docs/nitpicks.tsv`, one row per steer block, closed only by proof (row n01).
**Three lanes at once (O15, 23 Nov):** r29-continue.service is lane C, r29-continue@A / @B lanes A and B; each sitting
takes the `now` row whose column 8 (`lane`, empty = C) is its letter, the model from column 7 (opus/fable: effort high).
Each lane: its own lock, session id (`lane-X.session`), stamp (`last-sitting-X`) and watch check; r29-commit serialises
commits (flock), commits only the named paths and prefixes `r29 X:`. Lanes touch different files; a lane edits only
its own plan rows (a small python script, the file re-read just before writing). Budget lines start `budget: lane X`.
Still to do: docs/nitpicks.tsv, the Opus pass (n01, O16), then the Fable check.
**Lane D (O31, Mon 23 Nov 20:19):** r29-continue@D on opus, the audit rows a03–a16 (O27: every empty LIVE RESULT a verdict with evidence); the same lock, session, stamp and watch scheme as A and B.
**Two lanes again (O49, S200, Tue 24 Nov 01:01):** lane A the design and FK rows (x01-x04, vi, i04, i10, v01, sh00, A9, o42c, fk1-fk3) on Sonnet; lane C (r29-continue.service, protected) the audit, nitpick and B5 fixes on Opus, its conductor and release rows on Sonnet. Lanes B and D are named in `~/.local/share/r29/lanes-off`: at the start of their next sitting (never mid-sitting) r29-continue hands their now row to lane C and stops their unit. The pulse's first line is computed (`~/.local/share/r29/r29-first`): rows left per lane, the 6 h pace, the finish hour, the nitpicks' settled-per-hour. A lane back: remove its letter from lanes-off, give it a now row, `systemctl --user start r29-continue@X`.

(History, the S174 round:)
**The deadline (S174, his words of Tue 17 Nov 14:50): Wed 18 Nov 06:50 Dubai — the release tagged, the ISO
built, his PC on it.** Sonnet does the work; Haiku what a script or test checks afterwards; Opus only after
Sonnet failed twice on the same thing; Fable twice more only (a read-only review of the design surfaces' diff
before the release; once if the release is blocked). He is not asked anything (S173.4): decide by the design
files and the rules, write what was decided, go on. Only S140's ultrareview waits for his word.

## The order (S174.3) — the plan's rows in this order, each with its time box
1. **The design, on his desktop and in the tree** (tests green, committed, applied, READY TO TRY current):
   `w3` the wallpaper strip and keyline removed · `w2` fetch on the cells, padding 12 · `w5` the lantern-lake
   wallpapers as defaults · `vf` no fading anywhere · `vg` the decorated borders · `vh` fewer options.
   (Done already: the bar as a window `w1`, the lock and its scroll `vd`, the notes' column `vn`.)
2. **`w6` the theme switch's circle: 90 minutes.** Not clean by then: the roll (dwl's `lockroll`, built for the
   lock) and the circle goes on the after-release list.
3. **`s117` Firefox as the default browser, its policy and two extensions: 90 minutes.** Share sound not
   proven in that time: Firefox the default, Helium left installed, said so.
4. **The checks, by script on the PC and in the VM** (`k1` to `k4`): the whole suite; every surface of the
   registry shot in both themes into one gallery (S125's deliverable too); the measuring script over the
   shots; the function sweep (every menu entry and bar element). Fix in the order broken, glitching,
   inconsistent; stop polishing when the release step is due.
5. **The release** (`r01`, `s153`, `p01`): tag, ISO, a scripted VM install from it, the notes, the feature list
   from the registry, the short report (checked, failed, fixed, moved). A second identical ISO build only if
   the clock allows.
6. **His PC updated the Super+U way with the undo path (`r02`), then the round's tooling removed (`r03`).**

Moved to after the release: `docs/ROUGH.md` (one list; add to it whenever a time box cuts something).
What never moves: tests green before a commit; nothing buggy shipped (a part that is not clean ships in its
last clean state and goes on the list); the undo path; never a password, never his lock; no fading.

## How to work (what the earlier sittings learned — do not rediscover it)
- **The PC does the work, the model reads the result** (S174.2): a script, run as `systemd-run --user
  --unit=NAME …` when it takes over a minute, its summary read (failures, a count, one contact sheet). Never
  page logs, shots or diffs through the model. Touch `~/.local/share/r29/last-sitting` in long commands (the
  watch restarts a sitting silent for 10 minutes).
- **Commit:** `R29_URL=<your Claude-Session link> ~/.local/share/r29/r29-commit "MESSAGE" PATH…` (since O89, 24 Nov 10:38: it
  builds a worktree of HEAD with only the named paths, runs `tests/run.sh static` there, commits it as him, moves
  `main` on and pushes; another lane's half-written file no longer refuses it; anything staged beforehand does (O69), so
  never `git add` first. Dry run: `rt/commit-test.sh`). An untracked file nothing names fails
  `tests/static/test_unused.sh`. `python3 tools/regress/items.py check` must say "the list is whole" (a
  reworded test case: fix its row in `tools/regress/README.md`). Before the commit, run the tests of the area you touched (O40.3:
  r29-commit names every test that reads a committed file; a run still going is said so in the message, never "green").
- **The conductor (24 Nov 10:40):** `r29-row` (dry run `rt/row-test.sh`): a row whose last two sittings committed nothing but notes moves
  on to the lane's next `todo` (O70.2); a usage limit lifts at its own named reset (O61.1). A row that waits is `wait`.
- **Times (O23):** every time written into the ledger, the plan, a commit or answers.md is `date +%H:%M` (or
  `date '+%a %d %b %H:%M'`) run in that sitting, never estimated or written ahead.
- **Another lane's hunks in your file:** stage only yours (`git diff -U1 FILE`'s hunks → `git apply --cached`), take the
  commit lock (`flock ~/.local/share/r29/commit.lock`), run the static area, commit the index; never commit theirs.
  Build those blobs from the HEAD read *inside* the lock, in a separate index (`GIT_INDEX_FILE=… git read-tree HEAD`): a8310891 was built from a HEAD two seconds old and reverted lane B's 6dab8a39 hunks (173efac5 put them back); the shared index may hold another lane's staged hunks, never overwrite them.
- **The plan:** `.claude/notes/r29-plan.tsv`, 8 tab columns (the 8th `lane`), exactly one `now` per lane
  (`awk -F'\t' '$3=="now"' …`); edit it with a small python script (never sed across tabs); a row's note says
  what is done, measured, and next. The ledger: a line at the end of `.claude/notes/02-LEDGER.md`
  (`r29-note-<id>`, how verified).
- **Apply:** a snapshot first (`sudo -n snapper create -d "r29 before …" -p`), then
  `sudo -n FEDOKAWAII_COPY=$PWD /usr/local/bin/fedokawaii apply` (rc 0). It kills the running bar: start it
  again with the session's environment (`systemd-run --user --unit=r29-waybar-$(date +%s) --setenv=… waybar`,
  the variables from `/proc/$(pgrep -xu $UID dwl)/environ`: WAYLAND_DISPLAY, PATH, DBUS_SESSION_BUS_ADDRESS,
  XDG_CURRENT_DESKTOP, LANG; dwl's environ has no WAYLAND_DISPLAY: take it from his waybar's, wayland-0). A new dwl binary and `kawa-dwlstatus` take effect at his next login only —
  never restart his session, never lock it, never open `~/notes` or his notes window.
- **Anything started for his session lives outside the sitting (O33b, 23 Nov 21:05):** a sitting's shell is in its
  lane's unit (KillMode=control-group), so a swaybg, panel or bar started from it dies when the sitting ends (his desk
  went bare at 21:03:47 that way). Start it in a scope of its own: `systemd-run --user --scope --unit=r29-X-$(date +%s)
  env -i WAYLAND_DISPLAY=wayland-0 XDG_RUNTIME_DIR=/run/user/1000 HOME=$HOME PATH=… DBUS_SESSION_BUS_ADDRESS=… CMD`
  (desk: `kawa-wallpaper --restore`; panel: `setsid -f sh -c 'exec kawa-panel …'`), then check its cgroup.
- **Live shots:** `XDG_RUNTIME_DIR=/run/user/1000 WAYLAND_DISPLAY=wayland-0 grim FILE` (1x for exact pixels,
  `-s 2` to look); the other theme: `kawa-theme light`, shoot, `kawa-theme dark` (with DBUS and PATH from dwl's
  environ). Measure with a python/PIL script that prints numbers, not by looking.
- **Headless:** `bash tools/hl-dwl.sh SCRIPT [--dwl ~/.local/src/dwl/dwl] [--time S] [--keep DIR]` — a dwl
  of its own on the GPU, nothing of his session; a scratch `HOME` with `configs/home/.config/…` copied,
  `ln -s themes/dark …/fedokawaii/current`, fonts in `.local/share/fonts`; `wtype -s 300 text`; grim inside.
  The lock there: `LD_PRELOAD` a PAM stand-in and a scratch module copy that presses Enter on SIGUSR2 (the
  lock's row `vd` says how) — never his password, never the real lock.
- **dwl:** edit `~/.local/src/dwl/dwl.c`, build with CLAUDE.md's make line, then `bash tools/dwl-patch.sh`;
  `tests/session/test_dwl_anim.sh` pins patch lines.
- **Fonts and themes:** `python3 tools/build-icons.py` (Sumi Bar from `art/bar-face.txt`, Sumi Face from
  `art/face.txt`, `icons.sh`), `python3 tools/build-themes.py` (every theme file; `waybar.css` tokens: surface
  text ground faint rule gold accent accent-text), `python3 tools/build-lock.py` (lock and saver art).
- **Design files:** `~/.local/share/r29/design/` (`v9-spec.md`, `bar-and-fetch.md`,
  `wallpapers/wallpapers-and-theme-switch.md`, stills, `art/`); refresh with
  `git fetch -q origin remote && git archive origin/remote design | tar -x -C ~/.local/share/r29/`.
- **The pulse's first line** (`~/.local/share/r29/first-line`, S174.6): the hours left to Wed 06:50, the
  step of the order in work, whether the deadline holds — and, if not, the smallest further cut, taken at once.
  READY TO TRY and UNDO lines stay under it.
