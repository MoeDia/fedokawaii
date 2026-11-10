# Round 28: the final questionnaire

For the owner when he is back; Phase E applies his answers as the last edit of the repo.
Each question says what the run assumed, so no answer means the assumption stands.
New questions go at the end of their topic with the next number; `f16` began this file.
The sheets are in `~/.local/share/r28/img/`, on branch `pulse` under `img/`, captions in `captions.txt`.

## A. The options pack (plan line o01)
Nothing here is applied to this PC; a build lands in the tree and the ISO, the other options one switch away.

- A1. Window open and close (`a1-window.jpg`): the hop, seal, shoji or kasumi?
  assumed: shoji, 190/150 ms. Whole pixels and a part of the world; seal reads as a plain fade, kasumi as noise over text.
- A2. The workspace move (`b1-workspace.jpg`): the strip, hayate, kakejiku or fusuma?
  assumed: hayate, 220 ms. The move made most often gets the fastest motion, and sideways keeps the rooms' order readable.
- A3. Menus, panels and warm windows coming and going (`c1-scroll.jpg`): the rod, kakejiku, omori or makimono?
  assumed: kakejiku, 380/280 ms. It is the real hanging scroll you asked for, rods and silk edges.
- A4. The prompt (`d1-prompt.jpg`): tanzaku, obi or rakkan?
  assumed: rakkan. The carved seal says most with least.
- A5. The dark lock (`e1-lock.jpg`): hengaku, mon or hashira?
  assumed: 3, hashira, the letters cut straight into the battle reliefs.
- A6. The light lock (`e2-lock.jpg`): hengaku, mon or hashira? Need the two moods match?
  assumed: 1, hengaku, the stone beam; the moods need not match, they are two moods.
- A7. The bar (`f1-bar.jpg`): jiku, makimono or jikusaki?
  assumed: jikusaki, the boldest, though it costs 11 rows of height (windows from y 44, today y 33).
- A8. The power menu (`g1-power.jpg`): jiku, tanzaku or umebachi?
  assumed: jiku, the row you know, one family with the scroll and the bar.
- A9. Super+U (`h1-menus.jpg`): ichimai or daifuku?
  assumed: ichimai, 707 by 280.
- A10. Super+R (`h2-menus.jpg`): hon or okuzuke?
  assumed: hon, 707 by 360, as wide as Super+U's ichimai.
- A11. Helium's theme (`i1-helium.jpg`): tsuitate, mokuroku or noren?
  assumed: tsuitate. It follows the mood switch live, 2 keys each side; noren would have to be swapped.
- A11b. Helium's square address bar, its hairlines and square tab and hover cards (sa20e): Helium draws these itself (no preference, no GTK CSS reaches them); only a Helium built from source would, a Chromium build for every release (hours on this PC) and no more self-updating. Want it anyway?
  assumed: no; closed as a known limit (S27), the theme's colours and the rest of tsuitate stay.

## B. Known flaws in the sheets
Mock-ups, to be fixed in whichever option is built; say if any of them is worse than it looks.

- B1. The dark lock, options 1 and 2: mane strands still cross 禍.
  assumed: fixed if either is picked; the assumed option 3 does not have them.
- B2. The light lock: the wall gained stonework only, the pillars themselves are no richer yet.
  assumed: the build enriches the pillars too (plan line sa31).
- B3. The bar, makimono: the light rolls read slate.
  assumed: a colour slip, they would be paper.
- B4. The bar: Latin at 16 px has none of Sumi UI's repairs, and "." and ":" were kerned by hand.
  assumed: the build repairs 16 px the way Sumi UI repairs its own size.
- B5. Helium, noren: the blue ring is a slip; the ring and the "new tab" card on the third tab in all three are from the shot.
  assumed: neither is part of the design.

## C. The first login on a new install
- C1. The first report waits for the first login with no time limit, however late it comes. Right?
  assumed: yes (f06h).
- C2. The first report runs as `--quick`: no theme flip, no FreeSync round, no menu opening by itself in front of the first login, and nothing timed. The full checks stay `fedokawaii verify`'s and the report's own full run. Right?
  assumed: yes (f06j).

## D. Before the install (plan lines o02 to o06)
- D1. The RAM is still at 5600 MT/s and wrong bits were measured (ledger r27-note-flips-2). Will you set DDR5-4800 and run ram-check before installing anything built here?
  assumed: yes, before the ISO; the run touches nothing on this PC.
- D2. triad, your private repo fluvia4ai/triad: may a read-only deploy key be added, its public key posted for you?
  assumed: yes, with your OK when you are back; until then it is not in the tree.

- **d1, the Fedora logo altered (bloody, lighty).** Fedora's trademark terms for a changed mark were not read in this pass. Assumed: it is your own desktop, on your own PC, as you asked. If the ISO is ever published, read Fedora's logo rules first (since d1c it also carries the mark on the boot splash and the installer's crest).

- c1b: with the PC dark, is the cooler's display fully dark now, no 99 blinking? assumed: yes (it gets the blank once a second since 6 Nov 18:3x; nothing here can see it).

sa09: pytest is not in the manifest; tests-pytest uses 'uvx pytest -q' (works from uv's cache here). assumed: uvx is fine; if he wants pytest installed, it is a manifest row.

o02 (8 Nov 01:28): the RAM at 5600 still returns wrong bits under load: 10 wrong words in 35.5 TB in 60 min (bits 28, 29, 60, 61, same as 5 Nov). Lower the memory speed in the BIOS (or test one stick at a time, Memtest86+)? assumed: nothing changes until you decide; the RAM is not mentioned again in passes.

rb01 (8 Nov): after your BIOS restart every surface I can read is on the same theme as before: dark everywhere (theme link, login screen, pointers since 5 Nov, Plymouth sumi), the same wallpaper (sakurada-rain, logged at every login), the same system and kernel (subvol root, the only kernel). Which screen looked different to you? assumed: what you saw is the installed desktop of 4 Nov (round 28 applies nothing to this PC; the picks you chose since live in the repo and the VMs, not on the PC yet) and the login screen, which you had not seen since Friday.

rm03 (8 Nov): install Fedora memtest86+ 9.00 (adds a boot entry) and run it by hand? Dropped 9 Nov by his word (inbox S43: "Give up the memtest idea"); docs/memtest86plus-boot.md removed. Nothing installed.

## E. Batch 1: desktop, motion, bar, lock (plan line m12)
Each says what the run assumed; no answer leaves it standing. Numbers continue in batches 2 to 4 (apps, learning, install).

Desktop
- E1. Gap between windows and from the screen's edge is 8 px (design system, "gap"). Tighter (4) for more density on the one monitor, or keep 8? assumed: 8.
- E2. The focused window's hairline is vermilion in both themes. Keep one colour for both moods? assumed: yes.
- E3. Workspaces: how many do you use daily? assumed: the current count; none added.
- E4. Wallpaper: should it change by itself (per hour, per day) or only when you pick one? assumed: only when you pick.
- E5. Notices (mako): stay until dismissed, or fade after a few seconds? assumed: the current timing.
- E6. Do Not Disturb: should it end by itself (at a time you set), or only by you? assumed: only by you.
- E7. Pointer: hide it while typing? assumed: as now.

Motion
- E8. Total motion budget: any animation longer than 400 ms is cut to 400 ms, except the lock's samurai (0.71 s dark, 1.14 s light). Right? assumed: yes.
- E9. A "reduce motion" switch on the bar menu (everything snaps, nothing moves)? assumed: no; one more control the design does not need.
- E10. Idle animations (the bar's icons that move while something runs): always on, or only while the screen has had input in the last minute? assumed: always on while the thing runs; they cost nothing measurable.
- E11. Game mode: with a full-screen game, all desktop animation off and the bar hidden? assumed: yes where it already is; nothing new.

Bar
- E12. Clock: 24 h with seconds on hover only. Right? assumed: as now.
- E13. Bar order, left to right: workspaces, window title, modules, tray. Anything you never look at that could go (density)? assumed: nothing removed.
- E14. Meters go gold then red when high (memory, disk, temperature). Thresholds as now (75 % and 90 %)? assumed: yes.
- E15. The tray: one icon per app, never a menu of icons that hides the rest. Right? assumed: yes.
- E16. Bar height after your A7 pick: if jikusaki, windows start at y 44; if you want to keep y 33, say so. assumed: follows A7.

Lock
- E17. Idle time before the lock: and before the screen sleeps? assumed: the current times.
- E18. The lock shows the time and date. Anything else (battery is none on a desktop, weather, the next calendar item)? assumed: nothing else.
- E19. A wrong password: the samurai kneels. After three wrong, should the lock wait a few seconds before the next try? assumed: PAM's own delay only.
- E20. Notices on the lock: show their count only, never their text? assumed: yes, nothing readable.
- E21. Both lock moods (A5, A6): should the lock follow the theme switch at the moment you lock, or the clock (dark at night, light by day)? assumed: the theme you have when you lock.
- E22. A sound at unlock (the samurai's cut)? assumed: no sound.

## F. Batch 2: menus, prompt, fonts, Helium, Stoat, Syncplay (plan line m13)
Each says what the run assumed; no answer leaves it standing. Numbers continue from E22.

Menus
- E23. Menus (Super+Space launcher, bar menus, kawa-menu): type-to-filter with the best match first, Enter runs it. Should the launcher also remember what you pick most and put it on top? assumed: yes, by use count, nothing shown about it.
- E24. Menu width and rows: one width for every menu (no menu wider than its neighbours)? assumed: yes, as the design system says.
- E25. Menus open at the pointer or fixed under the bar item they belong to? assumed: fixed under the bar item.
- E26. Escape and a click outside both close a menu, with no animation on close? assumed: yes; open is 120 ms, close is instant.

Prompt
- E27. The shell prompt: one line, directory and git state only, vermilion on error. Anything else (time, command duration over 2 s, Python or Node version)? assumed: duration over 2 s only.
- E28. Transient prompt (older prompts collapse to a bare mark)? assumed: no; scrollback stays readable and copyable as it was.

Fonts
- E29. Sumi UI for the desktop, Sumi Term (UDEV Gothic NF) for terminals, one size per place. Is the terminal size right for 1080p, or do you want it a step larger or smaller? assumed: the current size.
- E30. Ligatures in the terminal and in Neovim: on or off? assumed: off (one cell, one character; nothing that changes what you typed).
- E31. Browser page fonts: leave pages their own fonts, or force Sumi on pages with no font set? assumed: leave pages alone; only the browser's own interface uses Sumi.

Helium
- E32. Helium is the only browser; the others stay out of the manifest. Right? assumed: yes.
- E33. Helium's own interface (tabs, address bar) in the retro theme through its theme, dark and light following the desktop switch? assumed: yes where Helium allows; nothing patched into the browser.
- E34. Hardware video decode (VA-API) on: the RX 9060 XT does it; keep on? assumed: yes.
- E35. Extensions: only an ad blocker, nothing else preinstalled? assumed: yes, and no account sign-in prompt.

Stoat
- E36. Stoat (the chat app, ex-Revolt) as a Helium app window, like Spotify, with its icon in the bar tray showing and hiding it? assumed: yes, same behaviour as Steam's icon.
- E37. Stoat notices go through mako and respect DND, with the unread count on the tray icon only? assumed: yes.

Syncplay
- E38. Syncplay (watching together, kawa-together) stays the command-line client with mpv, no Qt GUI (the PySide6 package is 27 Qt modules). Right? assumed: yes, the TUI route.
- E39. The server: always the public one, or one you host later? assumed: the public one; a room name is asked once and remembered.
- E40. A shared-room name that is your username by default, or a random one? assumed: random, shown once so you can send it.

## G. Batch 3: learning, Neovim, home, repo, ISO, updates (plan line m14)
Each says what the run assumed; no answer leaves it standing. Numbers continue from E40.

Learning
- E41. Super+U's daily lessons: one new lesson a day plus a short review of the ones you missed? assumed: yes, never more than 15 minutes.
- E42. A missed day: the streak resets, or it pauses and the lesson waits? assumed: it waits; nothing punishes a day off.
- E43. Chess and typing practice: the difficulty follows your results by itself, or you choose it? assumed: follows by itself, and you can pin it.
- E44. The Learn book and the Guide: updated by the run whenever behaviour changes, so they are always correct? assumed: yes (your standing rule).
- E45. Lua track (for Neovim and the config): after the Neovim lessons, as its own track in the same Learning screen? assumed: yes.

Neovim
- E46. One config, minimal, no plugin manager beyond what the manifest lists; a plugin only where it earns its RAM? assumed: yes.
- E47. Start time target under 50 ms with the colours following the desktop theme switch live? assumed: yes.
- E48. Relative line numbers on, mouse off, system clipboard shared? assumed: relative on, mouse off, clipboard shared.
- E49. LSP: only for languages you use (shell, Python, Lua, C), started on demand? assumed: yes.

Home
- E50. The home folder stays flat and quiet: no Desktop, Templates, Public or Music folders created by default? assumed: yes; only Downloads, Documents, Pictures, Videos and repos.
- E51. Dotfiles live in the repo and apply copies them; nothing in home is a symlink into the repo? assumed: copies, so a moved repo never breaks the desktop.
- E52. Screenshots go to ~/Pictures/Screenshots with a dated name, and a notice with a small preview? assumed: yes.

Repo
- E53. The repo stays on GitHub under MoeDia, branch main, no pull requests (you are the only owner)? assumed: yes.
- E54. Branches r27 and pulse: remove after the run ends? assumed: r27 stays as the mirror until you say; pulse is deleted at T62.
- E55. The licence: private notes stay in .claude/, and the repo carries one licence file (MIT) for your own code? assumed: MIT for your code; upstream patches keep their own licences.

ISO
- E56. The ISO is Fedora 45 Server minimal plus Fedokawaii, built with the project's own script, one image, no variants? assumed: yes.
- E57. The ISO boots to the installer with the retro theme and asks only for disk, user name and password? assumed: yes; the password is typed by you and never stored.
- E58. Secure Boot: the ISO boots with Fedora's signed shim as is? assumed: yes, nothing re-signed.
- E59. After install, the first login shows the welcome sheet once (section C), then never again? assumed: yes.

Updates
- E60. dnf updates: you run fedokawaii update yourself, nothing updates in the background? assumed: yes, manual only.
- E61. Before an update, a snapshot (Btrfs/LVM, whatever the install uses) and a rollback line printed afterwards? assumed: yes where the disk layout allows it.
- E62. Kernel updates: keep the last two kernels only? assumed: yes (installonly_limit=2).
- E63. After an update that touches dwl or wlroots, the bar shows a small mark "new session needed" until you log out and in? assumed: yes.
- E64. A broken update (verify fails): repair offers the previous state first, never a half-way state? assumed: yes.
- E65. docs/known-messages.md lists the harmless upstream boot lines (TDX, REG_WAIT, WQ_NAME_LEN, NGUID); ok to leave them? assumed: yes, they are upstream's and harmless.
- E66. Helium's 1 px lines reach only 1.3-1.5:1: Chromium mixes them itself (kColorToolbarContentAreaSeparator), no GTK rule reaches them. For 7:1: a one-line patched Helium build, or a theme extension instead of GTK mode (loses live dark/light following)? assumed: neither until you say; lines stay as they are (row s67h blocked).
- s53 (Q): the cooler test is built; after the next apply he runs 'kawa-cooler-test' once in a terminal (8 s per method, answers y/n). assumed: until then the display shows digits it does not know (static 99).
