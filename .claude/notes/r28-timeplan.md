ROUND 28 CLOSED (Fri 13 Nov 05:42 Dubai): teardown done; [you] list in ~/fedokawaii-YOU.md.

SHOTS READY 10
S112 live check (s112c, Fri 13 Nov 05:37): v2026.11.13 applied to his PC (apply EXIT 3 = the gaming line for him only). Shots img/hi/s112-live-bar.png, s112-live-terminal.png: installed dwl+waybar+foot rendered headless on the real GPU, as HDMI-A-1 is off and the screen stays off. Seen: scroll launcher, clock with seconds in the scroll, lantern on cord, skull fetch, two-line prompt. Widevine: /usr/local/lib/fedokawaii-widevine = WidevineCdm 4.10.3112.0, Helium's hint file points at it. Helium's start page not opened (his profile left untouched; opening it headless would lock the profile).

UNDO S112 (s112d, Fri 13 Nov 05:40): snapshots taken right before the apply (05:24:59) — snapper root #418, home #237 ("before s112a apply v2026.11.13"); tarballs ~/.local/share/r28/config-before-s112a.tgz (his ~/.config) and /var/tmp/fk-before-s112a-toolkit.tgz (old /usr/local/lib/fedokawaii).
- Only the configs back: `tar -xzf ~/.local/share/r28/config-before-s112a.tgz -C ~` then log out/in.
- Only the old toolkit/menu back: `sudo tar -xzf /var/tmp/fk-before-s112a-toolkit.tgz -C /`
- Everything back (packages, dwl, /usr/local, home incl. ~/dojo → ~/repos move): `sudo snapper -c root undochange 418..0 && sudo snapper -c home undochange 237..0`, then log out/in (old dwl). Note: home undochange also reverts anything he changed in ~ after 05:25.

FINAL REPORT re-posted Fri 13 Nov 00:52 (S110.4): waiting for S-CLOSE

## Release proof S110.4 (r28-s110d, Fri 13 Nov)
- Two builds of 30353c9a byte-identical: sha256 978dec1eedf052aa93e3c2b174577281dbefada87b15179f4a7e47b843b40be9 (1777139712 B).
- That file installed in a clean VM (r27-iso-s66c2): verify exit 0, 278 checks passed, 0 unknown boot lines, RUN-EXIT 0 (00:46).
- Shots: img/hi/s110-splash.png (S109.1 logo on the splash), s110-fetch-dark.png, s110-fetch-light.png (fetch draws the logo, no oni).
- Tagged v2026.11.13 at 30353c9a (S-CLOSE, r28-s113a); ISO in ~/fedokawaii-installer-v2026.11.13/.


# Round 28 — FINAL REPORT (s66d, Thu 12 Nov 03:56)

Round 28 ran from Fri 6 Nov 00:30 to Thu 12 Nov (Dubai). Plan: 627 rows done, 10 blocked, 13 split into child rows, 4 standing or after-round (counted Thu 12 Nov 02:47).

## The release
- Tag: v2026.11.13 (https://github.com/MoeDia/fedokawaii/releases/tag/v2026.11.13, sha256 only) at 30353c9a. ISO: ~/fedokawaii-installer-v2026.11.13/fedokawaii-20261112-30353c9.iso (sha256 978dec1eedf052aa93e3c2b174577281dbefada87b15179f4a7e47b843b40be9). Two builds of 30353c9a came out byte-identical and that exact file's clean VM install green: verify 278 passed, 0 unknown boot lines, RUN-EXIT 0 (r28-s110d, ~/VM/iso/s110d/run.log; copied and checked r28-s113a).
- Previous: v2026.11.11 (37361d83), kept in ~/fedokawaii-installer-v2026.11.11/ (sha256 8713020e98d4c86302d68a17e0b2ce10262be11d193100814c72d3f7dc782829; r28-s59e, r28-s59f).
- Install proven offline too: the same commit, built before its tag, installed in a VM with GitHub blocked (r28-s59d). Records: ~/VM/iso/final/47ec3dd/.

## History rewrite (s104c, s107a)
Thu 12 Nov 07:07: 56 of 58 remote refs force-pushed; trees unchanged; a fresh clone shows only the three allowed identities. Tag v2026.11.11 now at 37361d83, tree 207fcc40 = the tree of 47ec3dd.

## Musts (owner asks S59-S106; row ids in brackets)
- S59 release, purge, README, ISO sha256, install from that file: done (s59a-s59e, s59f line is s67d6c7 below)
- S60 research + break-it + fuzz + fresh-eyes review: done (s60a-s60cx, s60e/e2/f); the VM-only break-its (full disk, wrong clock, Super+Q spam, 8 h soak) are written up for later (r28-later.md: s60d3-s60d6, S106.3)
- S61 Learning TUI (Balatro-like pixel art): done (s61*)
- S66 ISO free of round machinery, install proven with GitHub blocked: done (s66c2, s59d); teardown after S-CLOSE (s66d)
- S67 every boot/session error and warning: done except the three below
- S68 performance method + baselines: done (s68, docs/performance.md); VM baselines, intensity runs and PC glass runs written up for later (s68b2, s68c, s68d)
- S69 randomised performance/robustness testing: first round done; the 4 h monkey session written up for later (r28-later.md s69)
- S73-S77 lock and greeter handheld, BW2 clock, Learning look: done (s73-s77, s79a-s79d, s81, s82, s85)
- S86-S87 shots, S90-S92 quick settings lights, typing redesign, finger line: done (s86a, s87a-c, s90*, s91*, s92)
- S94 chess/qs/bar fixes: done (s94a-d)
- S96-S102 bar skull (cracked, five teeth, 17x15, open colours), prompt, weather, chess: done (s96, s97, s99-s102); shots below
- S103 Fable check: done; S104 identity guard and rewrite: done (s104a-c)
- S105-S106 lanes and the cut: done (s105, s106a, s106b); s106c and s98 are process rows with no deliverable
- S107: s104c, s107a done; s67d6c7, s67d6b, s67h below; this report is s107b

## Still blocked, with an outcome per row
- s67d6c7 (foot "resize window in chars"): written up for later. Not reproduced headless on the real GPU with notes, clip, system and kawa-warm through foot --server (no CSI 8 t); nvim in a pty at 0x0, 1x1, 24x80 sends none. Seen once, in a VM journal at login (10 Nov 02:39:31). It is a real boot line, listed in docs/known-messages.md, not called harmless. Next step: a foot --server -d info journal from a VM login to see the client.
- s67d6b (mako D-Bus name): fixed at the cause in packaging: rpm %_netsharedpath (/etc/rpm/macros.fedokawaii), mako_dbus in build_mako, verify check and NOTE-05 updated; proven in a throw-away rpm root, test_setup 245/0, test_upkeep 327/0.
- s67h (Helium look): written up for later. The 1 px toolbar and tab-list lines (1.29-1.51:1) are Chromium's own colour mix (kColorToolbarContentAreaSeparator, tag 157.0.8103.38), not a GTK node; GTK overrides cannot reach them. Before shots: /dev/shm/s67h/before.
- su13d, su14 (VM update/fixer proofs): written up for later, one VM slot each; su14's red is in the dnf replay copy, not the fixer.
- m09 (44 regress kits): needs dbus-daemon in the f45 kits (m09b), then re-run.
- s45a2 (prepush full suite red): superseded by the later green runs (s60cx, s66c1b); follow-ups s45a3-s45a5.
- sb13q (Helium FAQ): helium.computer/faq 404; written up for later.
- s66c: superseded by s66c2, green. t04: folded into this report.



## [you] list
1. FIRST: copy ~/fedokawaii-installer-v2026.11.13/ (ISO + sha256) to a USB stick and a backup drive BEFORE you wipe the PC. ~/fedokawaii-installer-v2026.11.11/ is the previous release: keep it until v2026.11.13 has installed on the PC.
2. Fill in .claude/notes/r28-questionnaire.md (each line says what was assumed).
3. Teardown items the run cannot do without sudo: listed at teardown.


SHOTS READY 9 (S111: img/hi/s111-tour.mp4 139 s 1080p60 H.264 CRF 20, no sound: the 12 scenes in order, each dark then light, 5-6.5 s each (long ones sped up): 1 GRUB, splash with the logo, greeter (VM, dark only); 2 lock then unlock (VM demo account); 3 bar; 4 launcher opens, launches the terminal; 5 quick settings; 6 terminal: prompt, a command, sudo -i #, fetch logo; 7 Learning Today + a lesson; 8 chess board + a move; 9 typing with the finger line; 10 Helium empty start page; 11 tiled windows, 3 workspaces; 12 installer (VM, dark only). img/hi/s111-tour-sheet.png: 4 x 4, one frame per scene (16 tiles, all 12 scenes), timestamps on each. The lock draws its night gate in both themes at night (time-driven art).)
SHOTS READY 8 (S110.4: img/hi/s110-splash.png, s110-fetch-{dark,light}.png)
SHOTS READY 7 (S109.8: img/hi/s109-tour.mp4 65 s 1080p H.264 CRF 20, no sound: dark 32 s then light 32 s (bar, quick settings, terminal with fetch logo, ls, a failed command, git); stills s109-{bar,qs,prompt}-{dark,light}.png, s109-splash.png, s109-installer-{start,progress}.png; not in it: root prompt (sudo needs a password, VM proof s109f4), Helium start page, splash and installer drawn headless not from a VM; captions in img/captions.txt)
SHOTS READY 6 (S102: img/hi/s107-bar-{dark,light}.png: the cracked skull with five teeth at the right end of the bar, 8x crop; captions in img/captions.txt)
SHOTS READY 5 (S99+S100: img/hi/s100-{bar,qs,weather,prompt,chess}-{dark,light}.png + -2x: bar 1920 x 40 at rest, quick settings open, weather tile day (sun) over night (moon) from a fixture, prompt whole screen (-2x the top-left quarter), chess game; captions in img/captions.txt)
SHOTS READY 4 (S96+S97: img/hi/s97-bar-{dark,light}.png 1920 x 40 at 1:1 + -2x, img/hi/s97-prompt-{dark,light}.png the whole 1920 x 1080 screen + -2x (top-left quarter at 2x): ls, a failed cat, git status in a repo with changes; captions in img/captions.txt)
SHOTS READY 3b (S94: img/hi/jump-chess-dark-v2, jump-qs-{dark,light}-v2, jump-bar-{dark,light}-v2 (bar identical to v1), each + -2x, captions in img/captions.txt)
SHOTS READY 3 (S91: img/hi/jump-{bar,qs,typing,chess}-{dark,light}.png + -2x, before | after, captions in img/captions.txt; the bar stacked: 1920 wide at 1:1. S90 fixes not in them yet: s90 is next)
## TIME PLAN (S80, posted Tue 10 Nov 01:5x Dubai) · deadline Wed 11 Nov 23:59 (Thu 12 23:59 only if a must needs it)
State: S51 ended (weekly limit reset 00:01); 14 weekly-limit rows unblocked 01:43; two passes at a time (conductor tools/claude-loop.sh, uncommitted, not ours: the monitor reads it from the PC, not from git); model split per S70.1.
Order (S80.3), estimate in pass-hours of work, two lanes in parallel:
1. s47b1 1.5 · s67 3 · s45b 3 · s45c 4 · s53 1 · s46/s47c 2 = 14.5 h (Tue day)
2. s47a 2 · s47b2 2.5 · s47b4 1 · s48a-c 2.5 = 8 h
3. s61 learning TUI 10 h (the biggest block) = 10 h (Tue night to Wed morning)
4. s50 3 · s79a-d lock (LK2, koi pond, typing ripples, measure) 8 · s73a-l 7 = 18 h
5. s57/s58 3 · s60 3 · s68 3 · s69 2 = 11 h; soak 8 h and monkey 4 h run as background units from the first stable build (about Wed 06:00)
6. s59/s66 4 · t02-t04, su11, m01, m02 (ISO twice, VM install) 3 · s45d 0.5 = 7.5 h
Total about 69 h of work over two lanes = about 35 h wall, plus 12 h of background soak/monkey overlapping steps 5-6.
ETA: Wed 11 Nov about 16:00 for the build, about 20:00 with the ISO proof and final report. Margin about 4 h before 23:59. Risk: s61 and s79 (opus, large) and the VM slots (one VM at a time).
Rule: zero defects first; if Wed 18:00 shows s61 or s79 behind, the cut is written up for later, never half-built.
