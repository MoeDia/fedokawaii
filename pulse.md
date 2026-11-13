ROUND 29 OPEN (Fri 13 Nov 12:16 Dubai; S114 read 12:30): read fedokawaii-fix-round-new.md (15 items, step 0, the audit rules), fedokawaii-audit-checklist.tsv (689 rows) and steer.md S114. Now: backup and snapshots taken (undo below), the PC is rebooting into Fedora 45 (owner, 12:38), then the clean reinstall, then the audit.

# Round 29 pulse, Fri 13 Nov 13:15 Dubai

Plan: 6 done, 1 now, 44 todo

- **now** z06: remove everything fedokawaii installed system-wide (/usr/local, /etc, units, plymouth, greeter, GRUB theme, packages it added), after z04 (13:35: inventory in ~/.local/share/r29/z06/ (unowned.txt: 2419 system files no package owns); the list is ready as z06/z06-system.sh (logs to z06/removed.txt; a copy of /var/lib/fedokawaii stays in z06/). Goes: /usr/local bin, lib/fedokawaii*, wlroots, widevine, fonts, share; our units, drop-ins and masks; /etc/fedokawaii and every fedokawaii-/kawa- file in /etc; /var/lib/fedokawaii*; the Sumi icon themes, the plymouth theme, root's prompt block. Decided: the packages stay (each was replaced by its Fedora 45 build at 12:55 and holds only rpm's files); kept until setup writes them whole again, then compared in z08: fstab, /etc/default/grub, /etc/kernel/cmdline, /boot/grub2 with the sumi menu theme, snapper, zram, the repo files, firewalld, NetworkManager (the PC must boot and reach the network unattended); never: ollama, the asobi user and /home/asobi (Steam), /etc/ssh. WAITING FOR THE OWNER: the permission check refused the run ("Irreversible Local Destruction"); he approves it in /permissions, then: sudo -n bash /home/dia/.local/share/r29/z06/z06-system.sh. z07 after it: setup from ~/dojo/fedokawaii as iso/screens/post.sh prepares it (toolkit in /usr/local/lib/fedokawaii, phase 1, the resume unit))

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

## Last commits

```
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
9df94e75 Fri 12:27 r29: z01 note: the pulse timer is on, main pushed
db29d992 Fri 12:17 r29: z02 started: live bin/ equals HEAD, 3 October strays; i11 first finding (the saver's source is from 6 Nov)
23834865 Fri 12:16 r29: z01 round 29 opened: the brief, the 689-row checklist, the plan, CLAUDE.md's Round 29
d64de8e5 Fri 05:42 r28: ROUND 28 CLOSED (Fri 13 Nov 05:42): s66d teardown, s112e, s113c done; tools/run deleted
af6a2657 Fri 05:38 r28: s112d done (UNDO S112 on the pulse: config/toolkit tarballs, snapper undochange 418/237); s66d now
```

# Round 29: undo (written Fri 13 Nov 2026 12:36, before the clean slate and the move to Fedora 45)
Everything back as it was at 12:30 (packages, /usr/local, /etc, home), from a console as dia:
    sudo snapper -c root undochange 441..0 && sudo snapper -c home undochange 246..0 && sudo systemctl reboot
(the home part also reverts anything changed in ~ after 12:30)
Only the home configs, state, scripts and sources:  tar --zstd -xf ~/fedokawaii-r29-backup-20261113/home.tar.zst -C ~
Only /etc, /var/lib/fedokawaii, /usr/local/{bin,sbin,lib/fedokawaii,share}:  sudo tar --zstd -xf ~/fedokawaii-r29-backup-20261113/system.tar.zst -C /
Package lists: rpm-qa.txt, rpm-userinstalled.txt, repolist.txt, cargo-bin.txt, units-*.txt. Not in the tarballs (in the snapshots only): the big caches and ~/.local/share/fedokawaii (12 GB).
