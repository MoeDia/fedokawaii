# Round 29 pulse, Fri 13 Nov 12:35 Dubai

Plan: 2 done, 1 now, 47 todo

- **now** z02: before anything is removed: 2x live shots of every surface in both themes (the 'before' set) and an inventory of what the live PC runs against what the repo ships (file by file: ~ and system-wide), kept for the causes (c rows) (~/.local/share/r29/z02/: bin-diff.txt (67 bin/ scripts equal HEAD; strays kawa-browser.flood-bak, kawa-float, kawa-sketch from October), theme-check.txt (theme.sh --check as root: 8 of 788 files differ, all __pycache__/*.pyc of kawa-torrents and kawatype): the managed files on the PC ARE the repo, so the difference from the proofs is elsewhere (c01: the PC is Fedora 44 with waybar 0.15.0, foot 1.27.0, gtk3 3.24.52, the proofs ran on 45; unmanaged strays; caches); shots still to take (never with this session's terminal in view))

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
- z04 (Fri 13 Nov 12:31): the owner gave root in the session (12:30: a test PC, no data critical); used per command, never written to the tree, the ledger or the pulse; no standing sudo rule; snapper pair before any change: root #441, home #246 ("r29 before the clean slate")

## Last commits

```
ee25fe8a Fri 12:31 r29: z04 done (snapshots root #441, home #246); z02: the managed files on the PC equal the repo
9df94e75 Fri 12:27 r29: z01 note: the pulse timer is on, main pushed
db29d992 Fri 12:17 r29: z02 started: live bin/ equals HEAD, 3 October strays; i11 first finding (the saver's source is from 6 Nov)
23834865 Fri 12:16 r29: z01 round 29 opened: the brief, the 689-row checklist, the plan, CLAUDE.md's Round 29
d64de8e5 Fri 05:42 r28: ROUND 28 CLOSED (Fri 13 Nov 05:42): s66d teardown, s112e, s113c done; tools/run deleted
af6a2657 Fri 05:38 r28: s112d done (UNDO S112 on the pulse: config/toolkit tarballs, snapper undochange 418/237); s66d now
5d281250 Fri 05:36 r28: s112c done (SHOTS READY 10: live install rendered headless, screen stays off); s112d now
c902ab13 Fri 05:34 r28: s112b done (only the apply's restarts: waybar, kawa-rgb, RGB off); s112c now
c4005721 Fri 05:34 r28: s112a done (apply finished, EXIT 3 = gaming line for owner); s112b now
c1bb4422 Fri 05:33 r28: s112a still running at 05:35 (theme reload)
e9eccc63 Fri 05:32 r28: s112a still running at 05:33 (repair at Prowlarr)
01846543 Fri 05:31 r28: s112a still running at 05:31 (repair at yazi)
14a3f05d Fri 05:30 r28: s112a still running at 05:31 (past repair, ble.sh/LocalSend)
2826b22f Fri 05:30 r28: s112a still running at 05:31 (repair at flatpaks)
c0114726 Fri 05:29 r28: s112a still running at 05:30; the apply moved ~/repos to ~/dojo
```

# Round 29: undo (written Fri 13 Nov 2026 12:36, before the clean slate and the move to Fedora 45)
Everything back as it was at 12:30 (packages, /usr/local, /etc, home), from a console as dia:
    sudo snapper -c root undochange 441..0 && sudo snapper -c home undochange 246..0 && sudo systemctl reboot
(the home part also reverts anything changed in ~ after 12:30)
Only the home configs, state, scripts and sources:  tar --zstd -xf ~/fedokawaii-r29-backup-20261113/home.tar.zst -C ~
Only /etc, /var/lib/fedokawaii, /usr/local/{bin,sbin,lib/fedokawaii,share}:  sudo tar --zstd -xf ~/fedokawaii-r29-backup-20261113/system.tar.zst -C /
Package lists: rpm-qa.txt, rpm-userinstalled.txt, repolist.txt, cargo-bin.txt, units-*.txt. Not in the tarballs (in the snapshots only): the big caches and ~/.local/share/fedokawaii (12 GB).
