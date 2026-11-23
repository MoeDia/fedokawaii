# After the release

What the deadline of Wed 18 Nov 2026 06:50 (S174) moved behind the release, so nothing is lost. One list;
each line says what, and where its notes are (the plan's row in `.claude/notes/r29-plan.tsv` until the round's
notes leave the tree).

| What | Why it moved | Notes |
|---|---|---|
| The row-by-row live audit of the 689-row checklist beyond what the scripts cover | S174.4: the scripts (the suite, the gallery, the measuring script, the function sweep) stand for it before the release; rows about a replaced design are closed as replaced, the rest are not rechecked | rows a01 to a17, v01, i04, i10 |
| The boot and the login in the lock's scene | S174.4: they keep today's look with the new logo | row vi |
| The guide's PDFs and figures | S174.4 | rows sh00 (figures), d1c |
| The keep, simplify, remove table of every feature | S174.4 | rows s128, d05 |
| The Claude Code and herdr lesson | S174.4 | row s149 |
| The research on other projects' failures | S174.4 | row s145 |
- the iris centre from a wallpaper side file (another wallpaper set: the circle starts mid-screen, design w6); the iris on the live desktop after his next login: frame check
- Lock segment of the design tour film (nested session/VM) — after release.
- yazi/test_syncplay save_spot: the solo mpv in the test home stalls at start (cause not found: no strace/gdb symbols; bisect kawa-ipc.lua/kawa-resume.lua/mpris in a copy of the test home) — row t03

- test_lessons_course red on days 78-80/88: `tests/content/dojo-standin/browse` needs helium (not installed since Firefox-only); rewrite the stand-in on Firefox headless + marionette (found k1, 18 Nov).
- test_status "one row running" (repair, after-dnf, after-upgrade): the count sees the live asobi row (kawa-asobi-root/-session run on this PC) as a second running row; make the test's fresh home isolate asobi's state (found k1, 18 Nov; the update/repair rows themselves are right).

- k1 (Wed 18 Nov 06:46): test_report (3) and test_torture (3) red alone: the foot probe "installed but broken (exit 3)", SPOT-06 web-player entry (spotify.desktop is a plain Firefox tab now, the report's check still expects the old form), and a stopped bash left by the shell probe. test_report_rows is green alone (282/0). Cut at the deadline; fix after the release.

- The typed `fedokawaii` menu (menu_fzf, --popup, --tabs, --items, --tick) is the command-line menu, not Super+U; it stays until a row of its own retires it (tests/engine/test_menu.sh builds on it).
- film: lock/saver/Super+U/bar-click parts not all in the film (lock in img/film-lock-*.mp4; saver, menu, bar clicks missing)
- bar-element clicks (vpointer) in the function sweep: tools/sweep.sh covers surfaces only
- d1c (Wed 18 Nov): measured by palette arithmetic on the kanji grounds (edges 4.2-13.2:1, fills 1.07-1.09 by design); other wallpapers unmeasured, in ROUGH.md.
- d03 leftovers: urgent state, login/boot/splash/installer shots (need the ISO VM, r01).
- s128 (Thu 19 Nov): the keep table is docs/s128-keep-table.md; hiding its 5 helper entries is not yet applied live.

- s131: cursor check (needs a foot run with blink off and a marked cursor cell) and per-text contrast of the 16 LOOK shots are not built.
- i04 (Thu 19 Nov): notes light air L26 R9 (ragged text, his window never opened); terminal pad FAILs read a stale foot --server: re-measure after his next login.
- s186 left: kawatype keyboard-picture cut and chess 8 px padding need mocks and his approval (r29-note-s186, test_learn 265/0).
- s193: games list screen unseen in a shot (no games existed); feature-list line (S153) goes in with the release notes.
- pm02: panel-review dark pass keeps the light ground in 14 shots (kit --theme dark); panel-measure quick() IndexError. After release.
- r29 a01 (Sat 21 Nov 18:10): bar-geometry.sh harness stale (shots.py:111 wants themes/dark/kami-fibre.png, gone); lessons days 89 js-fetch, 90 htmx-first example fail in test_lessons_course (day 88 flaky). Fix after release.
- s45c: bar geometry harness stale (kami-fibre.png gone from shots.py); bar not re-measured
- s86a, s94d: figure shots (img/hi/now-bar-*, jump-*-v2) are not in the tree; re-shoot after release
- s60d4 (break-it: wrong clock, corrupt configs and saves in the VM) was cut at 18:00 (S106.3) and never run; audit row says fail (Sat 21 Nov).
- s68b, s97b (bar audit): evidence gone, not re-run
- s100d, s107b, s109h, s111a (bar audit): shots, video and clips not in the tree; re-shoot after release
- a01 light bar shot: not taken on the live desktop; the k2 gallery holds both themes (Sat 21 Nov).
- suite 22 Nov: test_lessons_course days 88-90 fail on this PC only (helium, the dojo-standin browser, is not installed here; the VM has it): run there. test_greeter has 3 stale asserts (tanuki twin, markscale, words line) from before the lock became LOCK4 (s185, s188, no tanuki): the greeter twin of the new lock needs its asserts rewritten, after release.
- suite 22 Nov (final): 11 of 194 files red. Known: lessons_course 88-90 (no helium here), greeter (LOCK4 asserts), report (fixed since). Fixed 22 Nov (stale Helium asserts): test_verify, test_autostart, test_keybinds_meaning, test_torture. Still to sort: test_toolkit_move (project folder could not be copied), test_setup_wait (2 repair cases: "still needs you: release binaries, fonts, Syncplay, ble.sh"), test_hotplug (NULL monitor guards), test_term_float (40x6 asobi popup width/height parity). Each: three attempts, then here.
- 22 Nov sitting: test_hotplug fixed (animstart patch lost its `int o` line). Still red, one look each: test_term_float (bin/kawa-asobi:53 popup 40x6 is an even height; 40x7 changes the window's look, needs his approval); test_toolkit_move 16 fails ("the project folder could not be copied": copy_project's git ls-files path in the test's stand-in tree); test_setup_wait 2 repair cases (not looked at).
- s79d (audit 174): greeter wallpaper CPU measure not run live

- s68d (glass runs, before/after table): never started, needs the PC idle; plan in .claude/notes/r28-later.md.
- s59f (CSI 8 t sender at login): not found on the PC; needs `foot --server -d info` journal from a VM login.
- s66c (VM install with GitHub blocked): not run; needs s66c1 (bundle the release-asset downloads) first.
- s87b: round-28 shot folder gone; learn TUI shots both themes to redo live (r29 audit)
- d3 (audit r254): power-menu keycaps and the new-tab keycaps not shot live; Helium gone
- docs/lessons: 53 mentions of Helium remain (browser is Firefox since s117); rewrite each from the installed Firefox (audit row sb04c).

- audit rows su09 (GRUB scene never seen in a VM boot) and m05d (torrents kit shots gone, re-shoot): to be re-checked after the release.

- r29 audit sa09 (row 352): deployment-basics and security-basics-1 lessons are still in docs/lessons/wip, not shipped.

- r29 audit s60d5 s60d6 s69 (S60.3 break-it, 8 h soak, randomised monkey runs): never run, cut; after the release.
- rm03: docs/memtest86plus-boot.md absent from the tree (audit fail, S Mon 23 Nov)
- h02b: strace and lua are not in lib/manifest.sh (the Harmony 2 lesson uses them); add with evidence, PACKAGES.md, programs.txt (audit row 399).
- S201 (23 Nov): torrents window shot live-kit in both moods (r29/s201/torrents-*.png), follows design-system §4 (Torrents, Meter); the accent also colours state icons (downloading, failed, finished-now) and section icons, beyond rule 3's "one thing": his look to decide with shots, not changed. Still unshot against the six rules: yazi, notes, books, clipboard, calculator, help (m05, m05b, m07 stay empty).
