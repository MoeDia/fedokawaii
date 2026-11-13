ROUND 29 (S115, S116 read 13:45): the setup's phase 1 runs again (it was cut by the 13:31 reboot); the PC restarts by itself after it and the session comes back with nothing typed (the console's auto-login and hook are fixed for Fedora 45's kmscon). If a boot ever stops at a login prompt, type: dia

# Round 29 pulse, Fri 13 Nov 14:40 Dubai

Plan: 7 done, 1 now, 48 todo

- **now** z07: install again from the repo exactly as the ISO's first boot does; nothing survives from an older version (RESTARTED Fri 13 Nov 13:55 as the user unit r29-z07 (sudo -n bash fedokawaii.sh all; log ~/.local/share/r29/z07-phase1.log, appended): the first run was cut at 13:31 in step 1.4 (dnf upgrade, the helium download; no transaction begun, helium-bin still 0.21.2.1) by a reboot typed on the console; steps 1.0 to 1.3 are marked done, the resume service was not yet installed. Setup restarts the PC itself after phases 1 and 2 and carries on alone (fedokawaii-resume.service, log /var/log/fedokawaii.log); at its end greetd comes back and the PC restarts into the login screen. AFTER EACH BOOT a session of the round (r29-continue brings it): 1. sudo bash /usr/local/lib/fedokawaii/setup.sh --status (before phase 1's end: sudo bash ~/dojo/fedokawaii/setup.sh --status) and tail the log; a stopped step: read why, fix the cause in the repo with a test, run again; 2. once the phase is done: verify (fedokawaii verify), then put the installer's own baseline back (z06/var-lib-fedokawaii.before/baseline-userinstalled, 54 packages: this run recorded every package as his), mark done, z08 now. Step 3.10 moves Steam from this account into the play world (the product's own design; games and saves are copied first): a copy-on-write copy of ~/.steam* and ~/.local/share/Steam is in ~/fedokawaii-r29-backup-20261113/steam-host (13 GB, UNDO.md says how back).)

## Audit (r29-audit.tsv)

| Area | Rows | Checked | Pass | Fail | Not applicable | Fixed |
|---|---|---|---|---|---|---|
| bar | 94 | 0 | 0 | 0 | 0 | 0 |
| quick settings | 12 | 0 | 0 | 0 | 0 | 0 |
| lock and login | 85 | 0 | 0 | 0 | 0 | 0 |
| terminal and prompt | 50 | 0 | 0 | 0 | 0 | 0 |
| launcher and menus | 46 | 0 | 0 | 0 | 0 | 0 |
| windows and compositor | 49 | 0 | 0 | 0 | 0 | 0 |
| learning | 112 | 0 | 0 | 0 | 0 | 0 |
| chess | 4 | 0 | 0 | 0 | 0 | 0 |
| typing | 3 | 0 | 0 | 0 | 0 | 0 |
| Helium and apps | 22 | 0 | 0 | 0 | 0 | 0 |
| installer and ISO | 43 | 0 | 0 | 0 | 0 | 0 |
| boot and system | 26 | 0 | 0 | 0 | 0 | 0 |
| performance | 8 | 0 | 0 | 0 | 0 | 0 |
| hardening and tests | 29 | 0 | 0 | 0 | 0 | 0 |
| docs and figures | 17 | 0 | 0 | 0 | 0 | 0 |
| other | 89 | 0 | 0 | 0 | 0 | 0 |
| **all** | 689 | 0 | 0 | 0 | 0 | 0 |

## Done rows

- z01 (Fri 13 Nov 12:16): brief, checklist and plan in the tree; branch pulse on origin (first c6b9e0a3); r29-pulse.timer on since 12:27, every 5 min; main pushed 12:24; branch remote not on origin yet; sudo asks a password (z04)
- z02 (Fri 13 Nov 12:48): ~/.local/share/r29/z02/ (bin-diff.txt, theme-check.txt: the managed files equal the repo) and ~/.local/share/r29/before/: 12 live shots, dark and light: desktop, launcher, quick settings, Super+U, power, terminal with fetch (local only: the session's terminal is in view, so never on the pulse). Seen: Super+3 by wtype did not change the workspace; quick-settings sliders are blue in both themes; the launcher is a bare list
- z03 (Fri 13 Nov 12:35): ~/fedokawaii-r29-backup-20261113/: home.tar.zst (962 MB: ~/.config, ~/.local without the big stores, .bashrc*), system.tar.zst (57 MB: /etc, /var/lib/fedokawaii, /usr/local bin sbin lib/fedokawaii share), rpm-qa.txt (1938), rpm-userinstalled.txt, repolist, cargo, units, usr-local-files.txt (3687); UNDO.md there and on the pulse; whole-system undo = snapper root #441, home #246
- z04 (Fri 13 Nov 12:31): the owner gave root in the session (12:30: a test PC, no data critical); used per command, never written to the tree, the ledger or the pulse; no standing sudo rule; snapper pair before any change: root #441, home #246 ("r29 before the clean slate")
- z04b (Fri 13 Nov 12:57): Fedora 45 since the boot of 12:55 (VERSION_ID=45, kernel 7.3.3-300.fc45): the offline transaction ran 3872 steps and ended "Transaction complete", 0 failed units, 1942 fc45 packages, 11 fc44 left (to look at in z06); tty1 logged dia in and r29-continue reopened the session; greetd stays disabled until z07 ends. Never in z05/z06: his files, Steam, ~/blasphemous-save-backup-20261022, ~/.config/fedokawaii/secrets.sh, browser profiles, ~/.local/share/r29, ~/dojo, /usr/local/lib/ollama, /usr/local/bin/ollama, /etc/fstab, GRUB/snapper/zram/dnf repo files (setup rewrites those); sudo is passwordless through /etc/sudoers.d/r29-round; undo: ~/fedokawaii-r29-backup-20261113/UNDO.md
- z05 (Fri 13 Nov 13:20): ~/.local/share/r29/z05/z05-home.sh ran after the owner approved it: 301 paths removed, 0 refused (the list with sizes: z05/removed.txt). Left in ~: secrets.sh alone in ~/.config/fedokawaii, the browser profiles, gh, git, libvirt, his own tools (opencode, uncork, qBittorrent, agy, getit, httpx, game-shelf), Steam, his podman images (uncork-wine, py315, the fedora bases), ~/.local/share/fedokawaii/models (a 12 GB gguf the repo does not name), the round caches in ~/.cache, the r29 units; ~/.local/src and ~/.local/lib/fedokawaii are gone
- z06 (Fri 13 Nov 13:40): z06/z06-system.sh ran as root after the owner approved it: 118 paths removed, 0 refused (z06/removed.txt; a copy of the old /var/lib/fedokawaii in z06/var-lib-fedokawaii.before). /usr/local/bin holds ollama only; no fedokawaii or kawa file left in /etc units, /usr/local/lib, /usr/share/icons, plymouth; the network is up, 0 failed units. Decided: the packages stay (each replaced by its Fedora 45 build at 12:55, only rpm's files); kept until setup writes them whole again, compared in z08: fstab (with the updater's subvolume fk at /var/lib/fedokawaii/update, emptied), /etc/default/grub, /etc/kernel/cmdline, /boot/grub2 with the sumi menu theme, snapper, zram, the repo files, firewalld, NetworkManager; never: ollama, the asobi user and /home/asobi (Steam), /etc/ssh

## Last commits

```
3125ebf9 Fri 14:33 setup: what the last scrub found is said at the end of a build, and no longer stops it
a0607338 Fri 14:18 asobi: the system-wide Flatpak remotes the package's service made before the mask go too
811a4d47 Fri 13:41 r29: S116 read (row s116): the console auto-continue fixed for Fedora 45's kmscon; z07 phase 1 started again
232fe2f8 Fri 13:30 r29: z07 started (setup from the repo, phase 1); S115 read, its row s115 in the plan
c6eead32 Fri 13:28 r29: z06 done (118 system paths of ours out); z07 now
9bbd92a7 Fri 13:05 r29: z06: the system clean-up list is ready; its run waits for the owner's approval
694af352 Fri 13:03 r29: z05 done (301 paths of ours out of the home); z06 now
5d7bfa3f Fri 13:00 r29: z05: the home clean-up list is ready; its run waits for the owner's approval
62bd0267 Fri 12:57 r29: z04b done (the PC is on Fedora 45); z05 now
ecb6b2e6 Fri 12:49 r29: S114 read and in the plan
bddaf21b Fri 12:49 r29: z04b: rebooting into the Fedora 45 upgrade; what to do after the boot is on the row
a7fb3dd5 Fri 12:48 r29: z02 done (before shots, drift evidence); z04b ready for the upgrade reboot
c787d770 Fri 12:39 r29: z04b: the Fedora 45 upgrade is downloaded and stored for the offline reboot
76e6a657 Fri 12:35 r29: z03 done (backup and undo); z04b: the PC goes to Fedora 45, download running
ee25fe8a Fri 12:31 r29: z04 done (snapshots root #441, home #246); z02: the managed files on the PC equal the repo
```

# Round 29: undo (written Fri 13 Nov 2026 12:36, before the clean slate and the move to Fedora 45)
Everything back as it was at 12:30 (packages, /usr/local, /etc, home), from a console as dia:
    sudo snapper -c root undochange 441..0 && sudo snapper -c home undochange 246..0 && sudo systemctl reboot
(the home part also reverts anything changed in ~ after 12:30)
Only the home configs, state, scripts and sources:  tar --zstd -xf ~/fedokawaii-r29-backup-20261113/home.tar.zst -C ~
Only /etc, /var/lib/fedokawaii, /usr/local/{bin,sbin,lib/fedokawaii,share}:  sudo tar --zstd -xf ~/fedokawaii-r29-backup-20261113/system.tar.zst -C /
Package lists: rpm-qa.txt, rpm-userinstalled.txt, repolist.txt, cargo-bin.txt, units-*.txt. Not in the tarballs (in the snapshots only): the big caches and ~/.local/share/fedokawaii (12 GB).
