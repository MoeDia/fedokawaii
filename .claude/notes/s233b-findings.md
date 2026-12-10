# s233b — one check across the system (Fri 11 Dec 01:15-02:10, lane B)
Tools (round tooling, outside the tree): ~/.local/share/r29/pf3/sheets.sh (SHEETS_REPO=the tree, the tree's mako built
from today's patch put first on the kit's PATH: /usr/local/bin/mako is older and refuses today's config, so notices drew
nothing), palette-shots.py, instances.py (retargeted to the S232 canon today; its docstring still describes the old one).
Sheets: /dev/shm/r29/s233b/sheets (228 shots, both themes, 11 areas); results inst/*.tsv.

## Palette check: 0 of 228 shots outside the tokens
Fixed in the tool, with reasons: the level's lantern glows between two tokens by level (design-system Instrument:
edge→flame→strong, lo→gold→accent_hi), a step on that ramp is no new ink; launcher-query shows app icons (PICTURES);
the fetch and lock-unroll rows are gone with fetch (S234.1) and the lock roll (fk-a).

## Instance finder
corner 1976 stairs, 0 findings · frame 494, 0 · heading 168, 0 · field 24, 0.
- FIXED: the calculator drew a heading and nothing else (no frame, no field): kawa-panel Calc's input mark had 8 fields,
  mark_ takes 7, the draw raised. e1fc387ea, test_calc 55/0 (red before).
- Known limit, kept: the text screens' band ends 2 px short of the right hairline (20 / 22 px of paper): a window's
  inner width 1862 is no multiple of foot's 10 px cell. Centring the grid (foot `pad=20x20 center`) was ruled out in
  foot.ini's own comment (the text moved by pixels with every layout change). git, torrents, every full-width screen.
- Known limits (RELEASES has them): gdu and VisiData's header band without the arrow; herdr's own cursor and its one
  light/dark colour set (Agents); the fzf screens' cursor.
- OPEN, vendor settings to look at: nmtui and VisiData's message box frame in `muted` (canon: accent when focused);
  wiremix's meters leave gaps between lit groups (cell N empty with no dot); neovim's cursor line is 23 rows, not a 20
  row cell row; bluetui's pairing band spans the window with no pointer; VisiData's input line on `band` (7 rows).
- OPEN, lane A's canon: the typing key is 19 rows at 2x against 17 (O151's own design); design-system.md contradicts
  components.md on the keycap's paper (l.324), the band's paper (l.256: 8 vs 20), empty pips muted vs faint (l.231, 337),
  the kanagu/shadow of a floating frame (l.295, l.289).
- Kit gap: apps:dojo draws nothing (the box needs podman and its image; the kit has neither): its surface is a terminal.
