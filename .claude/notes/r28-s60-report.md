# S60 report (Wed 11 Nov 2026, 13:4x +04)

S60.6: what the hardening block tested, what it broke and fixed, and what it could not test. From the plan rows s60b to s60f (r28-plan.tsv); each fix has its ledger line (r28-s60* / r28-note-s60*). Every fix below was seen failing on the old code first, then passing.

## Tested, held (no fault found)
- Lesson facts against first-party sources (s60e4, s60e4b): 8 F45 version facts, FIDE Laws 2023, Mayer 3rd ed., de Groot's phases, 39/39 Super keys a lesson names: all hold.
- Read cold, already bounded: kawa-menu, kawa-pick, yazi plugins (s60f6); kawa-clipkeep, kawa-saver, kawa-rgb (s60f7); installer conf, upkeep, hardware, grub, verify parsers (s60f5); review.py spacing/streak/rank (s60f3).
- 35 tracked .lua files against the Lua 5.5 gate (s60b).

## Broke and fixed
- **Static gates (new, each caught planted breaks):** Lua 5.5 grep gate (s60b); every external flag checked in the installed --help/man (s60b2: `systemctl --no-legend` undocumented -> `--legend=no`); set -e inside if/&& (s60b3: 116 functions judged, 7 guarded, `sete.waive`); atomic writes (s60b4: 10 plain writes now temp+mv, 15 waived with reason); shellcheck and systemd-analyze verify can no longer be skipped on VM/ISO (s60c).
- **Fuzzing (seeds logged):** kawa-learn kept files, 3 crashes (s60e1); panel.conf colours (s60e2a); kawa-books memory (s60e2b); backup record, a far-future record silenced the reminder (s60e2c); width.sh cut_cols hung on a negative N (s60e2d); weather and drives caches (s60e2e).
- **Fresh-eyes review:** volume bar ended on a bad pushed line (s60f1); dwlstatus and timer ended on "08" (octal) (s60f2); a run check could expect exit 256-999 (s60f3); a "²" on the panel FIFO made Super+X deaf for the session (s60f4); fedokawaii.sh read the phase file raw, a CRLF made a finished build refuse apply (s60f5); kawa-file read "08" as octal (s60f6); dwl.colors and the lock's inks took "0x12ab"/"12zz56", a removed vrr file kept the last mode (s60f7).
- **Test harness:** the installer test world lacked docs/lessons (s60b3x) and tests/ waivers, and an empty unit stub read as masked (s60cx).
- Most common fault class: numbers read with bash arithmetic or isdigit() on hand-editable files (octal "08", Unicode digits). Now 10# and ASCII-only everywhere reviewed.

## Pending (units still running at this report)
- s60cx: whole installer area after the two harness fixes (unit r28-s60cx).
- s60e3 mutation sweep, 18 of 20 mutants so far: 11 killed, 7 SURVIVED (lessons.py L4, review.py R1-R3, kawa-learn K2-K4): the tests behind them get fixed or removed in a later pass (unit r28-s60e3, /dev/shm/r27/master/s60e3/mut.log).
- s60f5: installer toolkit/torture/syntax suites (unit r28-s60f5).
- s60d1 apply twice in the F45 VM: finished, the second apply rewrote 7 files (the command, report, conf/toolkit from the copy, lock, lastlog); whether each is expected is judged on its row.
- s60d2-s60d6 (kill mid-install/update/save, full disk, no network, wrong clock, corrupt saves in the VM, Super+Q spam, update+rollback, 8 h soak): not run yet, one VM at a time.

## Untestable here
- Anything on this PC's own system (round 28: no apply, reboot, display or login change): all system-level breaks run in the F45 VM only.
- Submitting the lock screen or greeter (wtype Enter does not activate GTK 3; the owner's lock is never unlocked by us): typing is tested, submit only through a test-only build.
- Real hardware paths (RX 9060 XT VRR, 144 Hz HDMI, RGB): the VM has none; headless dwl stands in for drawing, not for the monitor.
