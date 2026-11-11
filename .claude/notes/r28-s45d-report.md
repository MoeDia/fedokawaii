# Round 28 — report for the owner (s45d), written Wed 11 Nov 2026 16:15 Dubai

Not the final report: that is s66d, after the last ISO proof. This is the state of the work now.

## Numbers (from git, the plan and tools/regress)
- Plan rows: 596 done, 11 blocked, 23 todo, 3 running, 13 split (rows are never deleted).
- 909 commits since 6 Nov. Regress: 59 check scripts in `tools/regress/`, 188 rows in `tools/regress/README.md`
  (every item you reported has a row; `tests/regress/test_list.sh` green, 24/0).
- Geometry checks added by the s45c audit (each fixed finding became an automatic check):
  notice-geometry, quick-geometry, menu-geometry, drop-geometry, splash-geometry, grub-geometry,
  prompt-geometry, inventory-geometry, lock-geometry (plus the older bar, launcher, learn and lessons ones).

## Findings fixed in s45c (all measured in pixels, both moods)
- Notices: another app's title had no icon (words 21 px right, a seal over the first letter) → mako.patch gives it the bell.
- Quick settings, Super+U, bar dropdowns (DND, calendar): brought to spec and to the menus' grid.
- Boot splash: the disk's ◆ 6 px left and 6 px high; password words 1 px left → fixed in sumi.script / build-art.py.
- Boot menu: box held 4 rows over a dead 22 px strip, 16 px air above and 38 below, trough 7 px off, hint 1 px left → theme.sh.
  Derived from GRUB 2.12 sources, not yet seen in a VM.
- Prompt: seal, papers, slip on the cell grid; head and › centred, both moods.
- Inventory: missing heading, descriptions cut mid-clause, two with an open "(".
- Launcher: a Steam game with no 16 px icon showed a plain rectangle → our @gamepad (s45c1).
- Bar light clock gaps (17 vs 18) and glass cells (light) fixed in s45a6; four test files fixed at the cause in dtue2a.
- Lock and greeter: rebuilt by s79a/s85b and measured in s82a.

## Open rows and why
- Need the VM or system-level work (barred on this PC): m09 (regress needs `dbus-run-session`; f45 has dbus-broker only), m11 (performance numbers), s45a2 (prepush end to end), su13d, su14.
- External: sb13q (helium.computer FAQ gives 404), s67h (Helium's 1 px lines are Chromium's own mix, 1.29–1.51:1), s67d6b, s67d6c7 (not reproducible here).
- End game, still to run: s60d2–d6 (break-it and soak in the VM), s68b2–d, s69, s59d, s66c/s66c2 (install with GitHub blocked), s66d, s104a–c.
- 25 README rows are kept open with one line each (system-level work barred this round).
