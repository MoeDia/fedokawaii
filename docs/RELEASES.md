# FK 1.0

The first release of fedokawaii as **FK 1.0** (github.com/MoeDia/FK1.0, one fresh first commit; MIT). One ISO,
`FK-1.0.iso`, installs it on a wiped disk: Fedora 45 (minimal), the patched dwl compositor and the desktop's own
programs, in a dark and a light mood. Everything below was tested on the release's own tree; the proof in a fresh
virtual machine from the final ISO is at the end.

## What it is

A complete desktop for one PC, keyboard first, one program for each job, drawn by hand in retro-Japanese pixel art.

| Part | What you get | Key |
|---|---|---|
| The bar | three workspaces, the date, the clock with its seconds dead centre, the weather, the arrow to quick settings; the keyboard layout (us / ar, capitals while Caps Lock is on), sound and memory appear beside the arrow when they change | — |
| Windows | dwl, patched: a golden spiral, columns or floating; 8 px gaps; a window unrolls as it opens and rolls up as it closes | Super+J/K, Super+S/T/Y |
| Launcher | every program by name, what it does and its keywords; sums and unit conversions on the same line | Super+Space |
| Quick settings | brightness, sound, network, Bluetooth, night light, do not disturb, the lights | Super+X |
| The system | update, undo the last update, the daily lessons, typing, chess | Super+U |
| Terminal | foot with the desktop's face and colours and a one-line prompt | Super+Return |
| Files | yazi, also as every program's file dialog; archives and PDFs: unpack, pack, merge, sign | Super+E, Super+D |
| Browser | Firefox in the moods' colours, its own layout and font kept | Super+B |
| Notes | your notes down the left, the page beside them, saved as you type | Super+N |
| Clipboard | text and pictures, kept after the app is gone; shrink or convert what you copied | Super+V, Super+Z |
| Screenshots and recording | a region, the screen, annotate, read its text (English and Arabic); record the screen | Print, Super+Shift+R |
| Torrents | search through Prowlarr, a magnet link from anywhere (a click, the paste key, the clipboard at open), the list with pause, resume and remove; files to ~/downloads; port 6881 for the home network only | the launcher |
| Steam | Flathub's, as a plain app; Proton per game, controllers' rules, ntsync | the launcher |
| The lights | the case's RGB and the cooler's display, one steady colour, dimmed on lock, out in sleep | quick settings |
| Learning | the daily lessons (163 days, 210 lessons: the system, Python, Bash, Lua, git, neovim, SQL, the web, Textual, C, Rust, and a project each week), typing practice, chess | Super+U |
| Updates | every 90 days a notice; the update is tried in a copy of the system first after a snapshot, a bad package held back, a local AI fixer mends our own configs a new version refuses (checked by the program itself, or held), undo in one press | Super+U |
| The lock | a hand-drawn card, its red and gold back up, on the mood's solid ground, a dot per key in the box under it; a wrong password shakes the card, the right one turns it over and the desktop is there; the login the same card; the screensaver the ground alone | Super+Escape |
| Both moods | dark (sumi ink) and light (washi paper), every app included; the switch is instant | Super+Shift+W |
| Wallpapers | the mood's solid colour by default; ten public-domain playing and tarot cards (CREDITS.md), fetched at install and checked by SHA-256, shown whole on the desk's colour, each with a short name, in one slot that changes in place; change by itself if you like | Super+W |

## What changed in this release

- **Cut** (the owner, 8 Dec 2026): the Asobi play world and its Proton handling (Steam stays, as an app), the books
  window (Super+R), Jellyfin with its connect window and ports, the warm windows, the bar's music meter (cava),
  migration from older installs (every install is fresh).
- **Rebuilt design, one source of tokens**: every word ink at 7 : 1 contrast on every ground; the accent vermilion
  only for focus, selection and what needs you; one keycap, one separator, one band; the pane that has the keys
  framed in the accent, the others quiet (lazygit, the mixer, pairing, torrents); one frame on everything — the
  bar, every window, notices, menus, panels, dialogs, the lock's box: a square hairline with a small yellow stair in
  each corner, the accent on what holds the keys, nothing round it (no shadow, no rods, no brass). One exception: the
  lock's card keeps its own drawn border. One selection arrow everywhere, a small accent triangle at the row's left.
- **Motion**: three moves and only these: a window unrolling as it opens and rolling up as it closes, the selection
  arrow's nudge (a pixel or two right and back, only where the keys are), and the lock card's shake and turn. A
  workspace, a layout change, a theme switch, a menu, a notice appear and disappear at once; nothing fades.
- **Torrents** made one screen (search, add, the list), every feature kept and tested.
- **Notes** made one window: the list and the page.
- **Updates, checked against Fedora 45** (its man pages, units and sources, read 9 Dec 2026): the release move's
  start counting left to Fedora's own grub-boot-indeterminate service, the restart hint by `dnf needs-restarting`,
  the fixer's 12 GB model fetched only when a fix first needs it. The fixer's bench on Fedora 45 with the real
  model on the real card: 22 fixed and proven, 7 held as they must be, 0 wrong.

## Known limits

- Spacing to even up (S252, found by `tools/align-check.py` on the sheets, the rest of S250's scale): the rows are still
  24 px (the scale's 20), a heading's first row is 8 px under it (12), sections stand 24 apart (16); the notices'
  and the text screens' own drawing were not re-measured; the calendar's days, the key sheet's long lines and the file
  picker's panes are grids, not columns, so their edges are not held to one icon and one right column; a program's own
  icon keeps its own art (its ink is aligned, not redrawn); the instruments' meters (40 segments) end on the right inset
  and start where their run starts, not on the name column.
- A frame drawn in a terminal's cells (a pop-up in files, the pairing window) has its stair in the frame's own ink,
  not the windows' yellow: a cell takes one colour, and the stair shares its cell with the hairline.
- Firefox's first start shows the Proton Pass extension's own welcome tab.
- The mixer's tab names are wiremix's own, in Title Case: its configuration has no key for them (only their order
  and their marks), per its own `wiremix.toml` (wiremix 0.11.0, Fedora 45's package, `/usr/share/doc/wiremix`, read
  10 Dec 2026). The tab shown is marked as every tab here: by its ink alone.
- The boot splash's meter (a 320 × 10 line with a glint, plymouth's script) and GRUB's timeout bar (an image-styled bar)
  are not the desktop's pips: every bar and meter drawn by the desktop, a panel, a text screen or a notice is one
  form (3 × 9 pips, 5 px apart, a dot unlit: `tools/pips-check.py`, `tests/static/test_pips.sh`), the two of the boot
  are drawn before it runs.
- Disk usage (gdu 5.32.0) draws each folder's share as a filled bar: its settings offer only that or `#` marks
  (`style.use-old-size-bar`, `/usr/share/doc/gdu/configuration.md`, read 10 Dec 2026), never the desktop's pips.
- Agents (herdr 0.9.5) takes one set of colours for both moods, by name or hex (`[theme.custom]`; a set per mood only
  with `auto_switch`, which follows what the terminal reports: herdr's own config template, `strings
  ~/.local/bin/herdr`, read 10 Dec 2026): the band has no name among the terminal's 16, so the row you are on stays
  on the palette's black, and its mode badge (PREFIX) is a filled vermilion.
- lazygit's panel titles and its `Filter:` line, and bat's `File:` header, are their own words in their own case: no
  setting names them (`lazygit --config`, lazygit 0.66.3; `bat --help`, `--style`, bat 0.26.1; read 10 Dec 2026).
- In a list's search line (fzf: the clipboard, git, a file's contents, the together form) the caret is the terminal's
  own steady block in the accent, a whole cell, not the lock's 2 × 16 caret: fzf draws the terminal's cursor and has
  no option to hide it or draw another (`fzf --help` and `man fzf`, fzf 0.74.5, Fedora 45's package, read 10 Dec
  2026), and foot's cursor is a block, a beam or an underline (`man foot.ini`, [cursor], foot 1.28.0, read 10 Dec
  2026). A field a screen draws itself (git's address, a password, the torrents' search) has the lock's caret.
- That search line's box is fzf's own sharp input border (`--input-border=sharp`; fzf takes a named border style only,
  `man fzf`, fzf 0.74.5, read 11 Dec 2026), in `edge2` as every field inside a surface (S249), its lines drawn by foot
  in the middle of the cells: 41 px tall where a well is 32, its walls 4 px inside the band's columns, the words 16 px
  in where a well's are 10. Every field the desktop draws itself — the panels', the text screens' (`screen_read`, the
  torrents, yazi's inputs) — is a well to the pixel, and the lock's box frame A (`tools/field-box.py`).
- The notes' search and their new-note line are Neovim's own command line: Neovim 0.12's message UI opens it with no
  border (`runtime/lua/vim/_core/ui2.lua`, its `cfg.border`; `ui2/cmdline.lua`, Neovim 0.12.6, read 11 Dec 2026), so
  in this release it has no box, and its caret is the terminal's.
- Neovim's floats and completion menu are framed by eight characters, one for each side and corner: the pop-up frame's
  stair, which needs the cell beside each corner, is left out, and the left hairline stands 2 px from the text because
  a float has no padding. The completion menu's chosen row is on the band with no pointer, because the menu has no
  column for one (`:help 'winborder'`, `'pumborder'`, `hl-PmenuSel`, Neovim 0.12.6, read 10 Dec 2026).
- Some programs keep their own words: disk usage (gdu 5.32.0) its header line with the folder and its footer
  ("Total disk usage", KiB, "Sorting by"), as its configuration.md at v5.32.0 has keys for colours only; the network
  (nmtui) its Title Case words, as newt takes colours only (`NEWT_COLORS`, newt.c at r0-52-25); VisiData its own
  messages box in its own frame; Firefox a page's own words and the fade of a long tab title. Read 11 Dec 2026.
- The one selection arrow is drawn wherever a list lets something be drawn before its row: the panels, every list in
  the terminal (fzf), the files, the pairing window, VisiData, the mixer. Git (lazygit 0.66.3), the system monitor
  (btop 1.4.7), disk usage (gdu 5.32.0), the network (nmtui, newt 0.52.25) and the GTK dialogs mark the row you are
  on with the band alone, because their settings take only the selected row's colours: lazygit's
  `gui.theme.selectedLineBgColor` (docs/Config.md at v0.66.3), btop's theme keys `selected_bg` and `selected_fg`
  (src/btop_theme.cpp at v1.4.7), gdu's `style.selected-row` (configuration.md at v5.32.0), newt's `NEWT_COLORS`
  pairs (newt.c and listbox.c at r0-52-25), and GTK 4's CSS has no `content` property
  (docs.gtk.org/gtk4/css-properties.html). All of these were read 11 Dec 2026. Firefox's menus and address-bar
  results also use the band alone in this release: its own chrome could draw the arrow, but it is not drawn yet.
- The mixer's dropdown and help are framed square in the accent, but not with the cells' frame or its stair: wiremix
  only takes one of its named borders ("Plain", "Rounded" …). Its help lists its own words for its actions, in Title
  Case. A focused stream is marked by the arrow alone, with no band under it, because no style fills a stream's rows
  (`/usr/share/doc/wiremix/wiremix.toml`, wiremix 0.11.0, read 10 Dec 2026).

## The proof

This release was proven before it was published. From this commit: the ISO built twice, byte for byte the
same; in a fresh virtual machine from that ISO, an install through the installer's own screens, then a drive of
files brought back, a real update with Super+U from start to finish, the lock, logging out and in, and the
checks of `fedokawaii verify`; the installer's refusals (no UEFI, too little memory or disk, no network) and an
install over a finished one. On a test machine with this code, the update's failure cases one by one (a cut
power, a full disk, a bad package, a broken library, a refused config the local fixer mends or holds, the undo).
The numbers of each step, the ISO's sha256 among them (an ISO cannot hold its own), are on the release page:
[github.com/MoeDia/FK1.0/releases/tag/v1.0](https://github.com/MoeDia/FK1.0/releases/tag/v1.0).

**The lights, on the owner's own PC** (10 Dec 2026, this release's `kawa-rgb` under its own service's sandbox): 20
times on and off, every transfer to the devices read back from the USB (usbmon) and the card's I2C in the service's
trace. From the switch to the last device: 6 to 109 ms, every time. The keyboard goes dark in one 382-byte frame, all
96 keys at once. The cooler's display is told every 200 ms, its maker's own pace (left alone longer it shows a 99 of its
own): 1 592 frames, never more than 210 ms apart, its digits following the CPU (48 to 52 shown, 47.5 to 50.5 °C read).
Every write was acknowledged by its device. A switch made while a device's memory is being written is answered within
0.24 s. At rest the service uses 0.23 % of one core, the display's five frames a second, and 1.2 MB.

**Performance, measured** (10 Dec 2026, against the last measurements: k6 of 5 Dec, A7's motion of 23 Nov, the
baseline of 27 Oct). At rest on the owner's PC (its RX 9060 XT; a desktop of its own beside his), ten minutes after it
came up, then a minute measured: 22 processes, 0.15 % of one core, 16 wake-ups a second, 144 MiB together; the
desktop's own part (dwl, the bar, its scripts, the terminal server) 127 MiB against 132, dwl alone 47 MB against 49.6:
better. Opening and closing a window, the only motion left, 20 times each on the same card: every step drawn, none
skipped, none twice; the roll down 29 frames in 176 ms, the roll up 23 in 138 (asked: 180 and 140); a frame built in
0.29 ms (half), 0.47 ms (99 in 100), 0.83 ms at worst, inside the 1 ms budget (A7: 0.24, 0.41, 3.1; that run also drew
the two motions since removed). In a virtual machine installed from this ISO, five cold starts (medians): the kernel
0.61 s, the start image 1.25 s, the system 2.59 s (27 Oct: 1.7, 3.5 and 2.6 s); from the password's Enter to the bar
on screen 0.53 s (asked: 1.5 s at most). Ten minutes later, at rest: 0.2 % of one core, 10 wake-ups a second, the
desktop's own part 199 MiB, of which 59 MiB is the software renderer a machine without a graphics card loads into dwl
(LLVM's llvmpipe, read in dwl's memory map): 140 MiB without it, under the 160 asked. The update: 432 packages with
Super+U, start to finish, in 557 s.
