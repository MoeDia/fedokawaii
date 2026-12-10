# FK 1.0 — the final sheets (S228.3), for your look

Every surface and state, dark | light side by side, at 1:1, shot from the final tree (dojo 26379d04: the tree with
nothing applied, tools/kit-tree.sh, on this PC's GPU), headless; 134 states × 2 moods.

- `desktop*.png` the bar, the terminal, fetch, errors, output, selection, 2 and 3 tiled windows, workspaces, a notice over a window
- `launcher.png` the launcher: at rest, a choice, a search, a sum, nothing found
- `quick*.png` quick settings, sound, brightness, do not disturb, the mixer, the pairing window
- `menus*.png` calendar, timer, drives, downloads, power, weather, record, Super+/ help, wallpaper, the file picker
- `notices.png` the level display and notices (plain, long, critical, three)
- `system.png` Super+U and the desktop's settings menu
- `apps*.png` clipboard, notes, calculator, git, yazi, btop, disk usage, tables, network, nvim, Firefox
- `torrents*.png` the torrents window, every state · `learning*.png` lessons, chess, typing · `lock*.png` lock and login
- `components.png` keycaps, separators and headings, frames, bands, focus edges: each part at 1:1 and 4×, both moods
- `index.png` every sheet halved, one long page

Found in this pass and fixed (each in the sheets now):
1. A notice lying on a window's corner showed one pixel of the window's red line at three of its corners: that
   pixel now takes the desk's ground (`fix-notice-corner.png`: before and after, 4×).
2. The pairing window spoke its own voice (Title Case, Yes/true, a two-line help of pipes): now lower case,
   yes/no, on/off, and one line of keys as every text screen draws them.
3. Disk usage (gdu) had its own header line and a black footer strip: header gone, footer on the window's ground.
4. Tables (VisiData) opened with its version and a link to its author's sponsors page: gone.
5. The lock and login moods followed Sharjah's sunrise on every PC: now the PC's own place and clock.

Left as they are, said: the mixer's tab names and nmtui's words are those programs' own; terminal lists mark the
chosen row by colour and a red edge (no fill, sa15b) while panels and the pairing window fill a band; a critical
notice's keys are filled (mako's markup); Firefox's first start shows Proton Pass's welcome tab. Not shot: the
agents window (herdr is installed at setup, not in the tree's kit), the dojo (a podman box), the screensaver (the
desk's own colour: nothing to see).

fk-f (the push) waits for "final sheets approved" in steer.md.
