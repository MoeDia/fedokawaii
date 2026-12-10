# Performance — how fedokawaii is measured

The one method for every speed, frame and memory claim (owner, 9 Nov 2026, inbox S68 and
S69). A number not measured this way is a lead, never a result.

## 1. A measurement

- **Repeated.** At least 10 runs; 30 for anything that takes under a second.
- **Warm-up thrown away.** The first 3 runs of a warm series are dropped. A *cold* start
  (first after boot or `echo 3 > drop_caches`, VM only) and a *warm* start (the program ran
  before, its files in the page cache) are two separate metrics, never mixed.
- **Reported as a distribution:** median, p95 (the slowest run in 20) and spread
  (MAD: the median distance from the median; and min to max). Never one number.
- **Conditions written down** in the run's header: mood (dark/light), mode, kernel, dwl build,
  machine (PC or VM name), what else was running (`ps` count and the top 5 by CPU), load level.
- **Seeded.** Order and conditions are shuffled from a seed printed in the header (S69), so a
  run can be replayed exactly. Before/after pairs are interleaved A B B A and so on, never all of A then
  all of B.
- **Timed inside the source.** Frames from dwl's own frame log (`DWL_FRAMELOG`,
  `tools/framestat.py`), never from a recorder: wf-recorder's readback perturbs timing and is
  used only to look at frames.

## 2. Pass or fail

Every metric has a saved baseline (its runs, not only the median) and a budget.
A run **fails** when either:
1. its median exceeds the budget, or
2. its median is worse than the baseline's median by more than the noise, where
   noise = 3 × the baseline's MAD, at least 1 % of the median, and for anything seen on the
   glass at least one refresh (6.94 ms at 144 Hz): a frame cannot be late by less.

A failing run is re-measured once, interleaved with the old build (A B B A, 10 pairs). Still
failing: it is a regression, fixed or the budget changed with a reason in the ledger.

## 3. Metrics and budgets

Baseline: `~/.cache/fedokawaii-perf/r27-before/` (27 Oct 2026, the PC,
dark, idle, `tools/perf.sh` and `tools/perf-load.sh`). Each budget says why.

| Metric | Where | Baseline | Budget | Why |
|---|---|---|---|---|
| Boot: firmware + loader + kernel + initrd + userspace | VM and PC (`systemd-analyze`, `critical-chain`) | 10.7 + 1.9 + 1.7 + 3.5 + 2.6 s | userspace ≤ 3 s; kernel + initrd ≤ 6 s | firmware is the board's; our part must not add a second |
| Login to a usable desktop (greeter submit → bar drawn) | VM | 0.53 s (0.52–0.55; the Enter's evdev stamp to waybar's start, 5 cold boots of the ISO install, 10 Dec 2026) | ≤ 1.5 s | the bar is the first thing he sees |
| Idle CPU after login, 30 s | PC idle, VM | 0.18 % | ≤ 0.5 % | nothing polls; a busy idle is a bug |
| Idle wake-ups per s (`/proc/*/schedstat` deltas) | VM | 10.2 for all 52 session processes, 10 min after login (10 Dec 2026) | ≤ 50 for the desktop's processes | wake-ups cost the CPU's deep sleep |
| Desktop PSS (dwl, waybar, kawa-*, foot server) | PC idle, VM | 132 MiB (VM, 10 Dec 2026: 199 MiB, 59 of them llvmpipe's LLVM and gallium in dwl, a machine with no GPU) | ≤ 160 MiB; growth after 8 h ≤ 5 % | RAM is paramount; growth is a leak |
| Terminal: press → first frame (warm) | PC idle | p50 ≈ 12 ms, max 14.7 | p95 ≤ 2 refreshes after dwl gets the key | a window must feel instant |
| Launcher, Super+U, quick settings, lock, greeter, learning TUI: press → glass (cold and warm) | PC idle (glass), VM (cold) | menus p50 8.4 · p95 25 ms | warm p95 ≤ 4 refreshes (28 ms); cold ≤ 300 ms | p95 over 4 refreshes is a visible hitch |
| Firefox first start (cold) | PC, a fresh profile each time, headless (`fedokawaii-latency --full`'s browser part), 23 Nov 2026 21:20, load 4 | p50 414 ms (360–419, n=5) | cold ≤ 1.5 s, warm ≤ 0.6 s | a browser is the heaviest thing he opens |
| Frames: bar, lock animations, learning TUI pixel art (S63) | PC idle, headless gles2 | 0 dropped (1 970 streak frames idle, 10 305 under load) | 0 dropped, interval p99 ≤ 1.01 refresh | one dropped frame at 144 Hz is visible to him |
| Frame build in dwl | every frame run; S206 motion (23 Nov 2026): headless gles2 on the PC's GPU, 20 runs of `tools/anim-check.sh` on the installed dwl | p99 405 µs (p50 239, p95 356, max 3 107; 6 188 frames; 23 Nov 21:22, load 3.6–5.8: `~/.local/share/r29/a7/anim20/summary.txt`, frame logs beside it); A7's first run, 20:47: p99 377 µs over 6 223 frames (summary kept, frame logs lost in /dev/shm, O38) | p99 ≤ 1 ms | leaves the GPU 6 of 6.94 ms |
| Motion (design-system §11): unroll 180, roll-up 140, slide 180, workspace 260, circle 640 ms | headless gles2 on the PC's GPU (its frame 6.1–6.3 ms: no vblank), 20 runs of `tools/anim-check.sh` + `tools/framestat.py --anim --strict`, 23 Nov 2026 | 20:47 (A7): 20 of 20 held, every move paced to config.h ± 0, strict exit 0 × 20. Again for O38 with the evidence kept (`~/.local/share/r29/a7/anim20`, 21:22, the PC under four round lanes, load 3.6–5.8): 19 of 20 held, run 2 skipped one workspace step (strip and window), strict exit 0 × 19; and 21:14 with three cold Firefox starts running beside it (`anim20-loaded-2114`): 13 of 20, steps skipped in every move. So a headless output with no vblank misses a step when the CPU is contended; whether HDMI-A-1 does is A9's; on HDMI-A-1: from his first login on the 23 Nov 20:43 build | a step every refresh, its length as config.h | one skipped step at 144 Hz is visible to him |
| Typing: key → glass | PC idle | p50 18.6 · p95 24 ms | p95 ≤ 4 refreshes | typing must not lag the hand |
| Super+U update time, its rollback time | VM | update 557 s for 432 packages (the ISO install, 10 Dec 2026); rollback not measured | rollback ≤ the update's time | a rollback is the rescue |
| Disk after install; growth after a week of logs | VM | not measured | journal ≤ 200 MiB a week (journald caps) | a full disk breaks everything quietly |

"not measured" rows get their baseline in their first run; the budget stands from then.

## 4. Intensity

- **Under load:** every frame and latency metric is measured again with heavy load:
  a big compile (`make -j$(nproc)` of the kernel tree or dwl in a loop), many Firefox tabs
  (`tools/perf-load.sh`'s scene), heavy disk I/O (`fio`, random 4 k read/write), CPU
  (`stress-ng --cpu 0`). Budgets under load: 0 dropped frames, input p95 ≤ 6 refreshes, the
  lock's animation unchanged.
- **Spam:** each launcher key pressed 20 times fast (`wtype`, 10 ms apart): exactly one window
  or menu opens; the 20 presses add no frame over budget.
- **Random (S69):** load level, window count, timing gaps (instant to minutes) and inputs
  drawn from the seed; the monkey and chaos runs run in the VM only.

## 5. Safety

Tests that need his hardware (the GPU, 144 Hz) run on the PC only while it is idle
(the round's own away mode), locked, and none of his apps open; nothing of his is stopped or closed.
A run stops at once if input arrives, or a temperature reaches its vendor's documented limit
(read from the hwmon `*_crit` value the driver exposes). Everything else runs in the VM.

## 6. Tools

Only what Fedora ships, checked against their own docs before use:
systemd-analyze (systemd 259, `man systemd-analyze`), `/proc` (`man 5 proc`), wtype, dwl's frame
log and `tools/framestat.py` (ours), and two new ones for load:
- `stress-ng` 0.22.01, Fedora updates (`dnf info stress-ng`, 11 Nov 2026; upstream
  https://github.com/ColinIanKing/stress-ng)
- `fio` 3.40, Fedora (`dnf info fio`, 11 Nov 2026; upstream https://git.kernel.dk/?p=fio.git)

Installed in the VM only, never on the PC.

## 7. Report

Each report has a before and after table for every metric in §3: median, p95, MAD,
runs, seed, conditions, pass or fail.
