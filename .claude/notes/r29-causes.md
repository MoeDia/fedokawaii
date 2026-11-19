# r29 c01 — why the release differed from the proofs (read on Thu 19 Nov 04:5x, this PC)
Source: `sudo -n FEDOKAWAII_COPY=$PWD fedokawaii drift` (726 files), `ls -l /proc/<dwl>/exe`, `cmp`.
1. **Three dwl builds at once.** The running dwl is the binary of Mon 16 Nov (`/proc/PID/exe -> (deleted)`);
   `/usr/local/bin/dwl` is Wed 18 13:27; the built `~/.local/src/dwl/dwl` is Wed 18 14:49 and differs from the
   installed one (`cmp`). Shot and headless sessions ran the built one; his session runs the oldest. Fix: apply
   installs the build; only a new login takes it. Test: `theme.sh` drift check (line 771, patch applied to the tree).
2. **Drift reports 2 of 726**: `~/.local/src/dwl/config.h` and "dwl.patch not applied as it is now", although
   `git apply --reverse --check` as the user passes and `tools/dwl-patch.sh` regenerates an identical patch.
   Open: why root's check differs (config.h generated at build? read theme.sh around 764-780). Not yet a test.
3. The other 724 files (configs, fonts, icons, themes, caches in the manifest) are in sync with the repo: no stale `~` file.
