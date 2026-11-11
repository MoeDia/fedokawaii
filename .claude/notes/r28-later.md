# Round 28: rows cut at Wed 11 Nov 18:00 Dubai, for later (inbox S106.3)

Cut because each needs the VM, which is lane B's alone until the end-game (s66c2, s59d, s66d)
is done, and none is a must for the release. None was started: nothing is half-built.
Each is written so a later round can run it as it stands.

| id | task | what it needs | where it would start |
|---|---|---|---|
| s60d3 | break-it: full disk and no network in the VM; apply, update and lesson-save fail clearly, nothing corrupt | a fresh f45 VM; fill / with fallocate, cut the net (virsh domif-setlink) | tools/vm-run.sh; results beside .claude/notes/r28-s60-report.md |
| s60d4 | break-it: wrong clock (past and future) and corrupt configs and saves; a clear message or recovery, never a crash loop | the same VM; timedatectl set-ntp false + set-time; truncate configs and the Learn saves | as above |
| s60d5 | break-it: Super+Q spam and Super+U update plus rollback in the VM session | the VM's own dwl session, wtype | as above |
| s60d6 | 8 h soak in the VM (memory, fds, journal errors sampled) | 8 h of the VM as its own systemd-run --user unit | as above |
| s68b2 | VM baselines, the rest: Helium cold and warm (10 runs), Super+U update and rollback times (10 runs, seeded) | tools/perf-vm.sh, after r28-s68b's numbers | docs/performance.md |
| s68c | intensity in the VM: stress-ng, fio, a compile and Helium tabs under load, frame and latency metrics; launcher keys 20 times each | the VM, tools/perf-vm.sh | docs/performance.md |
| s68d | PC glass runs (only idle and locked, tools/away.sh, stop on input or hwmon crit): frames and press-to-glass, then the before/after table | his PC idle; PC rules of S68.4 | docs/performance.md |
| s69 | randomised performance and robustness testing: seeds logged, shuffled order, random conditions; 4 h monkey session and chaos runs | the VM, 4 h or more | a report beside r28-s60-report.md |

Not cut (musts, in this order): s60d2b (merge two finished branches), s66c2 (VM install with
GitHub blocked), s59d (release), S103 (Fable check), s104c (the rewrite), s66d (FINAL REPORT,
S-CLOSE, teardown). s60cx, s66c1b, s66c1c are finishing in their units.
