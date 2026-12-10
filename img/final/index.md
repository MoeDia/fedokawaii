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

## Again, after your review of Thu 10 Dec 12:05 (S229)

Re-shot from the tree with the four fixed (`quick*`, `menus*`, `notices`, `system`, `apps*`, `learning*`,
`components.png`, `index.png`; the other sheets did not change). Before | after, both moods, 2×: `fix-s229.png`.
1. **The mixer**: no teal, no green. Its sliders and peak meters are now the panels' pips as crisp terminal cells
   (two 3 × 9 pips a cell), lit in ink (the slider `text`, the meter `muted`, past 0 dB `strong`), unlit a `faint` dot.
   The focused stream is told by the 2 px vermilion edge alone, the default device by the chosen dot. Tabs: the shown
   one `strong`, the others `faint`, no brackets. Their names stay wiremix's Title Case: its config has no key for
   them (its own wiremix.toml, 0.11.0, read 10 Dec; in docs/RELEASES.md's known limits). The meter's two gaps are
   wiremix's stereo layout (left, live, right), not settable.
2. **The level bars** (brightness, sound, the level display, the timer's sand) are quick settings' pips at length:
   `text` lit, a `faint` dot unlit. No gold, no brass ends, no red past 80 %.
3. **The panels' heading rule** is `edge2` in both moods: no brass.
4. **One rule**: beads every 20 px, a 3 px cross on the rule's row, `edge2`, everywhere: panels (headings and
   section labels), the text screens, Learn (its title's beads vermilion as far as read), yazi's headings and
   pop-ups, the clipboard's rule over its preview. In a terminal the bead is a cell of our icon font, one every other
   column. Every rule ends on its content's right edge, so the rules of one panel end in one column. Kept solid: the
   apps' own frames and pane dividers (btop, lazygit, yazi's split), which repeat a single sign; and the
   `fedokawaii` command's headings on a text console, which has no icon font.
A reviewer who did not make the fix checked these at the pixel, both moods, twice; its findings (rule ends out of
step, a dashed mixer rail, soft meter bars, a heavy default mark, stale design lines) are fixed in these sheets.

## Again, after S232 to S244 (Thu 10 Dec 19:22 to 21:20): the sheets for your review

Every sheet is shot again from the tree as a fresh install has it (a kit tree, both moods, 1:1): `desktop*`, `launcher`,
`quick*`, `menus*`, `notices`, `system`, `apps*`, `figure`, `torrents*`, `learning*`, `lock*`, `index.png`. The new ones:

1. **Torrents, before and after** (S234.2): `s234b-before-after.png`. More air, fewer things on screen, one grid for
   the whole list: the pips 4 columns after the longest name, the state one aligned column after the pips. Every
   function is kept.
2. **The three Start screens** (S234.4): `learning.png`, `learning-2.png`. Typing, chess and the lessons each open
   on `day N of T` and the Start key, and nothing else. The key is centred and the line sits on its axis (the nearest
   cell, 4 px at most). Start begins what the run chooses. No metric is shown anywhere; the record is kept and
   chooses the next session. A session ends with one quiet line, then the Start screen.
3. **The wallpaper picker** (S234.7): `s234f-picker.png`. One slot: the picture as your screen will show it (at half
   size, 960 × 540), its name under it, ‹ and › at the sides. → and ← (the wheel, a click on either half) change it in
   place, round from the last to the first. No list, no grid, no categories. The one you have now has a dot before
   its name. The last line is its one setting, change by itself.
4. **The bar with Caps Lock off and on** (S234.8): `bar-caps.png`, measured: the layout tag's ink centred on y 20.5,
   the clock's centre, in both states (capitals y 16 to 25, small letters y 18 to 23). The date, the clock and the
   weather are 24 px apart on each side (they were 16), with no separator.
5. **The selection arrow's nudge** (S234.9): `arrow-frames.png`, four frames ×8, measured on this PC's GPU in foot and
   in the panels, both moods: rest 640 ms, then +1 px for 100 ms, +2 px for 360 ms, +1 px for 100 ms. It moves only
   in the window that has the keys. With nothing open, foot and the panel wake 0 times in 10 s. The mixer and VisiData
   now draw it too. The programs whose settings take only colours (lazygit, btop, gdu, nmtui, GTK dialogs) keep the
   band, named with their own docs in RELEASES' known limits.

Fixed from what the sheets showed: the lessons still taught the old lock (squares, the box that shakes) and the old
wallpaper list; they now tell your card (a dot a character, the card shakes, then turns over), the slot, and Super+U
as it is.

The agents window and the dojo are drawn too now (`apps-agents-dojo.png`, lane B: the real herdr, and a login shell in the box's place); the screensaver is the desk's own colour, nothing to see. The sheets of S229 are in `s229/`.
The lock and the login from the final ISO in the VM (S238.8) are taken in the proof chain after your approval,
together with the release's ISO.

Two things for your eye, left as they are:
- In the light mood your card's cream rim (`f4ecd4`) sits on the light desk (`f1ebd7`) at about 1.02 : 1, so the card
  reads 12 px narrower each side than the box under it, which is the card's full width (284 px). In dark the rim shows
  and the two match. Say if the box should follow the card's visible width in light.
- Chess's Start block stands 6 px lower than the lessons': its window keeps a top pad of 26 px for the board, the
  others 20. The terminal's rows cannot move by less than a row.

A reviewer who did not make these checked every sheet at the pixel; its findings are fixed in these sheets
(961df9e0, 485dba51) or named above. fk-f waits for your "final sheets approved".
