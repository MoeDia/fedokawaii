# Cut, and where it went

What the deadline of Wed 18 Nov 2026 06:50 (S174) cut, so nothing is lost. Since S207 (23 Nov) nothing waits for
"after the release": each line names the row of `.claude/notes/r29-plan.tsv` that takes it before the release, or
goes with the commit that settled it (O46). One list; a line without a row says why it stays (S197: three tries).

| What | Why it moved | Notes |
|---|---|---|
| The row-by-row live audit of the 689-row checklist beyond what the scripts cover | S174.4 cut it; O27 put it back: every empty LIVE RESULT a verdict with evidence | rows a04 to a17 (lane D), v01, i04, i10 |
| The boot in the lock's scene (the login is, since lg1) | S174.4: it keeps today's look with the new logo; its shot in the VM | row r04 |
| The Guide's figures | S174.4 (its PDF is gone: S63.A5, test_nolearnbrowser) | rows fg1 (lane D), sh00 |
| The keep, simplify, remove table of every feature | S174.4 | rows s128, d05 |
| The Claude Code and herdr lesson | S174.4 | row s149 |
| The research on other projects' failures | S174.4 | row s145 |
- the iris centre from a wallpaper side file (another wallpaper set: the circle starts mid-screen, design w6); the iris on the live desktop after his next login: frame check
- Lock segment of the design tour film (nested session/VM): the lock is a surface the film does not show, row r04.
- yazi/test_syncplay save_spot: the solo mpv in the test home stalls at start (cause not found: no strace/gdb symbols; bisect kawa-ipc.lua/kawa-resume.lua/mpris in a copy of the test home) — row t03

- test_status "one row running" (repair, after-dnf, after-upgrade): the count sees the live asobi row (kawa-asobi-root/-session run on this PC) as a second running row; make the test's fresh home isolate asobi's state (found k1, 18 Nov; the update/repair rows themselves are right).


- The typed `fedokawaii` menu (menu_fzf, --popup, --tabs, --items, --tick) is the command-line menu, not Super+U; it stays until a row of its own retires it (tests/engine/test_menu.sh builds on it).
- film: lock/saver/Super+U/bar-click parts not all in the film (lock in img/film-lock-*.mp4; saver, menu, bar clicks missing) — row r04 (the VM film)
- bar-element clicks (vpointer) in the function sweep: tools/sweep.sh covers surfaces only — row k5 (the function sweep, break-it); a bar click is not a surface shot
- d1c (Wed 18 Nov): measured by palette arithmetic on the kanji grounds (edges 4.2-13.2:1, fills 1.07-1.09 by design); other wallpapers unmeasured, in ROUGH.md. — row B6 (the other wallpapers measured on the gallery)
- d03 leftovers: urgent state, login/boot/splash/installer shots (need the ISO VM, r01). — row r04 (the ISO VM boots)
- s128 (Thu 19 Nov): the keep table is docs/s128-keep-table.md; hiding its 5 helper entries is not yet applied live.

- s131: cursor check (needs a foot run with blink off and a marked cursor cell) and per-text contrast of the 16 LOOK shots are not built. — row cp6 (the text cursor, O157.4)
- i04 (Thu 19 Nov): notes light air L26 R9 (ragged text, his window never opened); terminal pad FAILs read a stale foot --server: re-measure after his next login. — row cp6 (frame to content, O157.4)
- s186 left: kawatype keyboard-picture cut and chess 8 px padding need mocks and his approval (r29-note-s186, test_learn 265/0). — row cp5 (the keycap sheet, S220.3; O157.4)
- s193: games list screen unseen in a shot (no games existed); feature-list line (S153) goes in with the release notes.
- s86a, s94d: figure shots (img/hi/now-bar-*, jump-*-v2) are not in the tree; re-shot with the Guide's figures, row fg1.
- s60d4 (break-it: wrong clock, corrupt configs and saves in the VM) was cut at 18:00 (S106.3) and never run; audit row says fail (Sat 21 Nov). — row k5 (VM break-it)
- s68b, s97b (bar audit): evidence gone, not re-run — row B6 (re-shot on the gallery, judged once)
- s100d, s107b, s109h, s111a (bar audit): shots, video and clips not in the tree; their audit rows get a verdict on today's shots (lane D's a-rows, O27).
- a01 light bar shot: not taken on the live desktop; the k2 gallery holds both themes (Sat 21 Nov). — row B6
- suite 22 Nov (final): 11 of 194 files red. Known: lessons_course 88-90 (the browser stand-in, on Firefox since O14), greeter (LOCK4 asserts), report (fixed since). Fixed 22 Nov (stale asserts of the old browser): test_verify, test_autostart, test_keybinds_meaning, test_torture. The rest fixed 22-23 Nov (t08).
- s79d (audit 174): greeter wallpaper CPU measure not run live — row k6 (live measurement)

- s68d (glass runs, before/after table): never started, needs the PC idle; plan: row k6 (frame times under load), the notes of r28-later.md are in git history (O124).
- s59f (CSI 8 t sender at login): not found on the PC; needs `foot --server -d info` journal from a VM login. — row r04 (a VM login)
- s66c (VM install with GitHub blocked): not run; needs s66c1 (bundle the release-asset downloads) first. — row k5 (VM runs), after s66c1
- s87b: round-28 shot folder gone; learn TUI shots both themes to redo live (r29 audit) — row B6
- d3 (audit r254): power-menu keycaps not shot live; the new-tab keycaps went with the old browser — row cp5 (O157.4)

- audit row su09 (GRUB scene never seen in a VM boot): S207.4's cold boot in the VM, rows k5 and x04 (O8).

- r29 audit sa09 (row 352): deployment-basics and security-basics-1 ship since 24 Nov (row lp4).

- r29 audit s60d5 s60d6 s69 (S60.3 break-it, 8 h soak, randomised monkey runs): a ship condition since S207.4, row k5 (the soak running since 23 Nov 18:08), x04.
- rm03: docs/memtest86plus-boot.md written (x04, Tue 24 Nov 02:54); not run on the PC
- r29 audit s60d3 (a03): break-it with a full disk and no network in the VM (apply, update, lesson save fail clearly, nothing corrupt): never run. — row k5 (VM break-it)
- r29 audit (a03): VM proofs whose round-28 logs were in /dev/shm and are gone, to re-run once against the release ISO: su13 su13c su13e (Super+U inject rows), su14 (fixer-candidate), s60d1 (apply twice), m10n (portscan, net-proof), s57i (apply-removal list). — row k5 (the VM runs against the release ISO, r04)
- lazygit 0.66.3 (staging view): with delta as the renderer the selected line is marked only on the cells delta leaves unstyled (a block at each edge): the selection bg stops at the first colour reset of the pager text (red selectedLineBgColor tried in the kit, 24 Nov 13:10: same two blocks). Raw git colour shows the same. A product fault upstream; to patch or work round (a renderer without colour for staging); the Guide figure lazygit-stage and its caption say what is drawn (O96, x01). — stays: delta is the renderer and the selection colour is its pager text (S197, three tries in the kit); no row
- r03 (Tue 24 Nov): docs/RUNBOOK-r29.md (how the run stays alive, S212) goes with the round's tooling, r29-presence.service and r29-inhibit.service too.
- bluetui 0.8.3 (the pairing window): a device's name past 22 cells is cut mid-word ("Xbox Wireless Controll", quick/pairing in tools/sheets.sh, Tue 24 Nov 23:12): its own column width, no setting: row bt1.
- row vi (O111, Wed 25 Nov): vi's dialogs are in v01's text; the boot shot is nobody's until r04, where the VM boots: shoot grub, plymouth and the greeter there.
