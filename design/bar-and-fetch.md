# The top bar and fetch, final (S172, Tue 17 Nov 2026)

The owner chose these on 17 Nov 2026 (13:14 "i like the bar is a window", 13:18 "lets do the tiny chunky font", 13:21 "1 we will go with wings and dont forget the seconds… in your fetch renders the alignment and spacing is all [bad] deal with that"). This file replaces section 3 of `v9-spec.md` (the top bar) and its rows for fetch and the terminal's padding. Everything else in `v9-spec.md` stands. The pictures are `final-bar-and-fetch.png`, `final-bar-desktop-dark.png` and `final-bar-desktop-light.png`.

## The bar is a window

- **Its box:** x 8 to 1911, y 8 to 33 (26 rows with its border), 8 px from the screen's top and sides like any window, filled with the windows' own ground, a 1 px border in the unfocused-border colour, and a 4 px gold corner in each corner. It never takes the focus colour.
- **Windows start at y = 42** (8 px under it).
- **No wallpaper strip any more.** The bar has its own ground, so the darkened strip of S169.2 and the letters' keyline are removed; wallpapers are shown untouched.
- **Its face is its own:** `art/bar-face.txt`, a 3 x 5 grid drawn 2x (letters 6 wide, 10 tall, 2 px strokes). This is the one exception to "one face": the menus keep `art/face.txt`.
- **Rows inside:** 7 px, the 10 px letters (y 16 to 25), 7 px.
- **Left:** three workspace boxes, 10 x 10, pitch 16, the first at x = 21, the same x where a terminal's text starts. The current one is filled in the accent; the others have a 2 px outline in ink; one that holds windows has a 2 x 2 dot in its middle.
- **Middle ("wings"):** the clock with its seconds, zero-padded (`07:23:05`), then 6 px, then AM/PM in the accent. This block is centred on x = 960 and never moves. The date (`MON 16 NOV`, the day zero-padded) ends 16 px to its left, in faint. The weather sign (10 x 10, in the accent) starts 16 px to its right, then 6 px, then the degrees in faint.
- **Right:** only the down arrow (10 x 6, in the accent), ending at x = 1899 (the mirror of the left). It opens quick settings.
- **What left the bar** (he asked for more minimal): sound, memory and the layout are not shown all the time. Each appears left of the arrow, in ink, for two seconds when it changes (a volume key, a layout switch), and memory also while it is above 85 %. All three stay in quick settings. Nothing loses its click: the date opens the calendar, the clock the timer, the weather its panel.

## Fetch

Everything sits on the terminal's own cells (10 x 20 with JetBrains Mono 16), and the terminal's padding is 12 px.

- Row 0 the prompt, row 1 empty, rows 2 to 9 the block, row 10 empty, then the next prompt.
- **The penguin** starts in column 0, exactly where the prompt starts. Each of its pixels is 20 x 20 (two cells wide, one row tall), so it is 14 cells wide and exactly the 8 rows of the block. No keyline in the terminal: in the dark theme its body is a slate (72, 90, 88) that shows on the dark ground; in the light theme it is (18, 38, 37).
- **The text** starts in column 17, one item a row, so its first line is level with the penguin's head and its last with the penguin's feet:
  1. `dia@fedokawaii` (name and host in the accent, the @ in faint)
  2. a thin rule 14 cells wide in the thin-rule colour, in the middle of the row
  3. `os` `fedora 45`
  4. `kernel` `7.3.3`
  5. `uptime` `3h 13m`
  6. `wm` `dwl`
  7. `shell` `bash 5.3`
  8. six colour squares, 10 x 10, one every two cells
- Labels are in faint and start in column 17; values are in ink and all start in column 25.
