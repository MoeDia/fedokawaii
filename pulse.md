LIVE PAGE (answers on this PC; not yet opened from a second device): http://10.62.79.106:8029
ROUND 29, Fri 18:35: built clean (verify 285 of 286; the one red is his: a damaged video in ~/downloads, Death Note 05). Done today: the session returns by itself after a boot; the prompt (small $ and #, a plain gold corner that cannot break; shots p00-*); the suite's red tests; the lessons on Python 3.15. Now: the clean-up of the repo (1809 files to 1610 so far).

# Round 29 pulse, Fri 13 Nov 16:30 Dubai

Plan: 18 done, 1 now, 56 todo

- **now** c0d: tools: 197 files: each asked three times; dead ones out, near-duplicates folded, one naming rule written in one paragraph and applied; tools/README-tools.md follows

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
- z07 (Fri 13 14:50): Built from the repo, phase done 14:21, login (greetd) enabled, the resume unit gone; verify 264 of 265. Three stops on the way, each fixed with a test: 1. a system Flatpak remote made before the mask (a0607338); 2. 1244 files of a round-27 test under ~/.cache/r27-main owned by a sub-id (removed: ours); 3. the build's end died on the last scrub's errors and would start again at every boot (3125ebf9). STILL RED, and his: one checksum error in ~/downloads, Death Note 05 .mkv (scrub 14:38, csum=1; the two damaged round VM disks pf-45 and r27-updates removed, 63 GB). Not mine to delete or re-fetch; verify stays red on it by design. The installer's baseline is back (54 packages). The restart into the login screen is s116's test.
- s116 (Fri 13 14:46): Cause and first fix: commit 811a4d47's note (kmscon: the getty auto-login never ran, the hook's tty test false on pts/0). The boot of 13:43 showed the next hole: setup held tty1, he had to press Alt+F2 and log in (14:14); and with greetd back there is no console login at all. SO NOW: r29-continue.service on the lingering user manager, no login and no screen (r29-pty gives the terminal; proven 14:43 with a throw-away session that wrote /tmp/r29-proof), --resume of the id in ~/.local/share/r29/session, Restart=always after 5 min, r29-watch.timer restarts one silent for 30 min. TEST: real reboots; each must leave a 'continue from service' line in continue.log with nothing typed. Reboot 1 at 14:52. RESULT: reboot at 14:44, continue.log 'Fri 13 14:45 continue from service (boot 8 s up)', nothing typed, greetd's greeter on tty1, page and pulse up. Every later reboot of the round is one more proof (the log keeps the lines). For the 30-reboot stress: take ~/.local/share/r29/continue away for its length, or each boot starts a session.
- f01 (Fri 13 17:50): Cause: under set -e the `have=$(sed … "$rb")` of theme.sh's root block exits 2 when /root/.bashrc is not there (a root home with no file yet: the installer tests' fake machine; any machine whose root never had one): the theme run died there. Test first (test_shell: red 2, then 220/0), fix: an empty `have` and the file is made by the lines below. The three 'first theme run failed' lines of test_asobi are gone.
- z08 (Fri 13 16:05): tools/vm-smoke.sh f45 from the fresh Fedora 45 (14:46 to 15:13, 27 min): built, verify 280 of 280, desktop up; 'red' only for 2 unknown log lines (ACPI IRQ 4 override; ddcutil's sleep cache), both the VM's hardware. Manifests of both machines (/etc, /usr/local, the home's configs, unit states, packages; ~/.local/share/r29/z08/): 4455 files in the VM, 53 only there, 118 differ, almost all identity (keys, ids, passwd), hardware (grub, btop's gpu box, mpv's profile) or his own (browser profiles, Ollama: ledger line 4233, his tools). REAL DIFFERENCES, each a row: g01 a fresh install keeps what the PC does not have (avahi, passim, systemd-networkd, nilfs, f2fs and udf tools, the modem firmware plugin: 27 packages) and Fedora 45's new sockets on (systemd-report*, journalctl-metrics), while the PC keeps getty@ and systemd-tpm2-clear on: one state for both, set by setup; g02 the toolkit copy on the PC carries 228 untracked files of the working copy (docs/projects).
- p00 (Fri 13 15:50): WHY IT BROKE (live 1:1 shot, pixels counted): the $ was 14 x 20 px, two cells, against lowercase letters of 9 px; the sixel corner was missing on a window's first prompt and lost its lower arm on every prompt in the history. NOW: $ 5 x 9 and # 5 x 7 px, one cell, 1 px strokes, last row on the baseline (rows 140 to 148, the same as the letter a beside it); the corner is the terminal's own box drawing, a 1 px gold bracket (the palette's yellow: e2b540 dark, 986f2d light), one cell on each row, joined with no gap, on every prompt. GIVEN UP: the bevel's highlight and shadow and the 2 px stroke (the heavy box glyph is 3 px and outweighs the small $; index 34, tried first, is blue in light). Out of the tree: build-prompt-corner.py, prompt-corner.sh. Live 1:1 shots, both themes, as user, as root, after a failure, in a path of 150 characters: ~/.local/share/r29/p00/cond-*.png (img: p00-before-dark, p00-after-both). test_shell 218/0. Open: q01.
- q01 (Fri 13 16:45): 16:25: applied to the PC (fedokawaii apply, snapshot 447 before); verify 285 of 286 (the one red: his damaged video). On the way: verify named 7 packages outside the manifest after the old baseline came back: qbittorrent is his own install of 28 Oct (dnf history 74; added to the baseline), flatpak-selinux and xdg-dbus-proxy marked as dependencies, wireless-regdb removed (a fresh install has none). MY MISTAKE: I also removed the three libayatana packages as leaves; LocalSend (an upstream binary, so dnf sees no need) lost its tray library, verify said so, fedokawaii repair put them back (libs_for) and records them in /var/lib/fedokawaii/needs. Left: the sweep shots (resize, clear, scrollback, narrow tile, font sizes), the pixel test, and as root an extra blank line after a command with no output in foot (root-crop.png; the shell itself prints one, measured in a pty: the terminal side adds the other). DONE 16:45: the pixel test is tools/regress/prompt-geometry.sh, rewritten (headless, both themes: a corner at every prompt, 21 rows, 1 px, unbroken, arms 4 px; the symbol 5 x 9 at most, on the baseline): fails on the round-28 prompt (0 corners), holds on this one (4aec9b09). Live sweep (~/.local/share/r29/p00/sw-*.png): tiled to a third and back, 60 lines of scrollback, clear, three font steps up and three down: every prompt keeps its corner, joined. Not tried: ssh (no sshd on this PC) and tmux (not installed, not in the manifest). The root blank line is row q02.
- t01 (Fri 13 17:05): tests/content/test_tiles.sh 141/0 (was 102/36 since round 28's two-line prompt): the layout at each width, the real prompts at every tile width, the redraw under ble.sh and __kawa_reflow's rows now read the two-line prompt (the first line counted above the line typed on; a new case: a first line that wraps). The code needed no change: __kawa_reflow already counted the first line. The suite's other two red files are row l01.
- l01 (Fri 13 17:40): 1. Nine lessons said python 3.14, Fedora 45 has 3.15.2: their 7 documentation links exist for 3.15 with the same anchors (docs.python.org, fetched 13 Nov 2026), their examples run on 3.15 (the course check): version line and links moved to 3.15. 2. The course check failed from day 68 on because the lessons' image localhost/dojo:f45 was gone with the clean-up (z05): `dojo build` made it again (setup does not build it: the first lesson that needs it says so). 3. harmony-c-abi printed a symbol's address, which differs with the linker's layout (0389 written, 10f9 here): the example now lists the name alone (nm -D --defined-only --just-symbols; sourceware.org/binutils/docs/binutils/nm.html read 13 Nov, replacing a man7.org link). test_lessons_course 5/0, test_lesson_versions 10/0, test_lessons 74/0, test_lesson_wording 8/0.
- c00 (Fri 13 18:00): split into c0a to c0i. BEFORE (18:00, ~/.local/share/r29/c00-before.txt): 1809 tracked files in 187 folders, about 290 000 lines (configs 68 499, tests 52 184, docs 50 402, .claude 34 400, tools 28 341, bin 18 455, src 13 701, art 8 987, lib 4 623), README 94 lines, a fresh VM install 27 min.
- c0a (Fri 13 18:15): in ~/.local/share/r29/c00-before.txt: Super+U shows 11 entries in its first 15 rows (status, verify, repair, drift, change the desktop, asobi, the theme anew, settings, reminders, log, inventory); fedokawaii.sh 12 actions; 26 settings; 73 key bindings; 67 scripts in bin; 37 desktop entries; 55 setup steps; 286 verify checks; 201 packages; boot 24.99 s (firmware 10.7, loader 6.0, kernel 1.6, initrd 3.8, userspace 2.8). Launcher, menu and theme-switch times: with d00 (the timing harness).
- i08 (Fri 13 16:45): done as p00 and q01 (S124 replaced the mock: smaller than prompt-bevel.png, the corner plain); tmux, ssh not tried (neither is on this PC); su and sudo -i: the # shown, row q02 for its blank line.

## Last commits

```
67c485dc Fri 16:27 r29: c0a done (the before numbers), c0b partly (199 notes out); c0d now
fa210732 Fri 16:27 notes: 199 files of rounds 27 and 28 that nothing refers to leave the tree; the regress list whole again
912572bf Fri 16:24 r29: c00 measured and split into c0a to c0i; i08 done by p00
3422712e Fri 16:24 r29: the plan's ids put right (my new rows had taken x01, x02, p01, p02, which exist: now g01, g02, q01, q02; the report row p01 is todo again)
93c5e4ed Fri 16:23 theme: a root home with no ~/.bashrc no longer stops the run
bd456569 Fri 16:22 lessons: Python 3.15 where 3.14 was taught; the C library example lists the name, not an address
c1364516 Fri 16:06 tests: the tile test reads the two-line prompt (36 cases were red since round 28)
8a91b75b Fri 16:01 r29: p01 done (the prompt's pixel test and live sweep); p02 (root's blank line); t01 now
4aec9b09 Fri 16:00 regress: the prompt to the pixel, for the new corner and symbol (it measured the round-28 seal)
f0b6d533 Fri 15:56 r29: p01: the prompt applied to the PC, verify 285 of 286
5918fcd1 Fri 15:50 r29: z08 done (a fresh VM install, verify 280 of 280, compared with the PC); rows x01, x02; p01 now
afa04b39 Fri 15:42 prompt: the sixel corner's builder and file leave the tree
9f71b7f1 Fri 15:41 prompt: the $ and # small, one cell, on the baseline; the corner the terminal's own box drawing (S124)
c4810dcf Fri 14:45 r29: s116 done (the session came back by itself after a real reboot); S124, S125 in the plan; z08 now
655ad702 Fri 14:44 r29: z07 done (built, verify 264 of 265); S117 to S123 in the plan; s116 now (reboot proof)
```

# Round 29: undo (written Fri 13 Nov 2026 12:36, before the clean slate and the move to Fedora 45)
Everything back as it was at 12:30 (packages, /usr/local, /etc, home), from a console as dia:
    sudo snapper -c root undochange 441..0 && sudo snapper -c home undochange 246..0 && sudo systemctl reboot
(the home part also reverts anything changed in ~ after 12:30)
Only the home configs, state, scripts and sources:  tar --zstd -xf ~/fedokawaii-r29-backup-20261113/home.tar.zst -C ~
Only /etc, /var/lib/fedokawaii, /usr/local/{bin,sbin,lib/fedokawaii,share}:  sudo tar --zstd -xf ~/fedokawaii-r29-backup-20261113/system.tar.zst -C /
Package lists: rpm-qa.txt, rpm-userinstalled.txt, repolist.txt, cargo-bin.txt, units-*.txt. Not in the tarballs (in the snapshots only): the big caches and ~/.local/share/fedokawaii (12 GB).
