# Fedokawaii — the component inventory (S220.1, row cp1)

Every part that repeats on the desktop, one spec each: its size, its inks by palette name in both moods, its line
width, padding and corners, its states — and one reference crop, measured. `docs/design-system.md` stays the truth;
this file is its parts list, read off the build by script, and says where the two disagree.

**How the numbers are made.** `bash tools/sheets.sh --out DIR` shoots every surface and state in both themes with
today's tree (a headless dwl on the GPU, nothing of his session); `python3 -B tools/components.py DIR --crops
docs/components` reads each part below off its reference shot and writes its crops: `NAME-dark.png` and
`NAME-light.png` at 1:1 (a frame: its top-left corner, 4 px of ground round it), `NAME-4x.png` both side by side at
4x. Inks are named from the theme files (`panel.conf`, `dwl.colors`, `waybar.css`, `colors.sh`; "no name" = an ink
in no file: a blend, a shadow, a terminal's see-through ground). Tested: `tests/static/test_components.sh`.
Measured on Sat 05 Dec 2026 17:33-17:41 from the tree at 22b0dd95 (the gallery: 134 states x 2 themes, none
missing; two states added at 17:48, `terminal-cursor` and `terminal-scrolled`, shot with today's patched foot), and on
his live desktop (light, 17:33, `grim`; corners only).

The instance finder that checks every other instance against these crops is row cp3; the border made one thing, cp2.

## Frames

| | the bar | a window | a notice | a panel (menus, quick settings) |
|---|---|---|---|---|
| reference | `desktop/desktop`, box 8,8 1904 x 26 | `desktop/tiles-2`, 8,42 1174 x 1030 (unfocused), 1190,42 722 x 1030 (focused) | `notices/notice`, 1502,42 410 x 74 | two rods above and under, hairlines at the sides: `tools/border-check.py --rods` (§11) |
| hairline | 1 px, `rule`: dark `60281e`, light `b07864` | 1 px; unfocused `border` = `rule` (`60281e` / `b07864`); focused `focus` (`eb5324` / `a84222`) | 1 px, mako's own: dark `82745c`, light `343a33` | 1 px, `hair`: dark `80735b`, light `343a35`, 2 px of silk (`4e1613`) outside it |
| corner pixels | **drawn**: a square corner | left out | left out | — |
| corner fitting | **a stair** of 4, 3, 2, 1 px from 2,2 (a pixel inside the border), in the bar's `gold`: dark `e2b540`, light `986f2d` | the **kanagu**, 12 x 12 over the hairline from 0,0: pixels a row 10 12 10 9 7 7 6 4 4 3 2 1; `kanagu_hi` `kanagu` `kanagu_lo`, a 2 x 2 rivet `kanagu_rivet` (dark `d6c09a c5a56e 746346 111314`, light `ebcb79 e2b540 957d38 f8f3d8`) | the kanagu, the same art and inks | the kanagu at the rods' ends (brass 14 px, `measure-shots.py` BRASS) |
| shadow | **none** | two rows under (the first from x 1 to under the right hairline, the second from x 2 a pixel further), one column right: dark `111112`, `10100f`; light `9e9584`, `cdc6b3` | the same: dark `101111`, `100f0f`; light `9d9583`, `cdc5b3` | the rods' own two shade rows (§11) |
| inside | `ground` (`181715` / `e8e3c2`) | the app's own (a terminal: `171614` / `e8e3c2`) | `surface` (`1c1916` / `ecdfb3`) | `ground` at kawa-glass |
| crops | `bar-frame-{dark,light,4x}.png`, live: `live-bar-light.png` | `window-frame-*.png`, `window-frame-focus-*.png`, live: `live-window-light.png` | `notice-frame-*.png` | — (cp2) |

**Finding F1 (S220.2, O139): the bar's frame and a window's are three things apart**: its corner pixels are drawn, its
corner is the stair, not the kanagu, and it casts no shadow. The hairline (ink and width) is already one. design-system
§8 asks for the stair, §4 for the kanagu on everything that floats: the spec itself differs, so this waits on his pick
between the mocks (row cp2) before any code.

**Finding F2: one name, two inks.** `gold` is the kanagu's body in `panel.conf` (dark `c5a56e`, light `e2b540`) and the
lanterns' gold in `waybar.css` and `colors.sh` (dark `e2b540`, light `986f2d`): the bar's stair in the dark is the
light mood's brass. One of the two gets another name in cp2.

**Finding F7: four hairline inks on what floats** (`rule`, mako's, `hair`, `focus`): §4 designs them (each opaque on its
own ground), but the one border spec of cp2 says which stay.

**Finding F8: his desktop is behind the tree.** The live `dwl.colors` is of 13 Nov (light `border 343a35`); the tree's is
`b07864` (25 Nov, B4 G1-03). `live-window-light.png` shows a window's hairline the tree no longer draws. An apply
(with a snapshot first) after cp2's pick.

## Gold corners

| part | size | where | inks |
|---|---|---|---|
| kanagu | 12 x 12, arms along each edge over the hairline, a 2 x 2 rivet in the crook (3,3 from the corner), the corner pixel clear | windows (dwl), notices (mako.patch), panels (kawa-panel) | `kanagu_hi`, `kanagu`, `kanagu_lo`, `kanagu_rivet` (above) |
| the bar's stair | 4, 3, 2, 1 px rows, from 2,2 of each corner, mirrored | the bar (waybar.css) | `gold` of waybar.css |
| the tile's 6 px kanagu (`KANAGU_T`, §4) | 6 x 6 | the bar's tiles, which left with the bar as a window (S172): not drawn anywhere in the gallery — cp6 confirms and §4 loses it | — |

## Separators (lines)

| part | reference | measured | spec |
|---|---|---|---|
| a heading's rule, the waku | `menus/help` 670,197 120 x 8; its end 1290,197 | the `edge2` rail (dark `3c2f22`, light `d7bc8c`) on one row (the row's row 10); a 1 x 3 stop at the start (`kanagu_hi` over `kanagu` over `kanagu_lo`); a stud, a 3 x 3 plus, every 17 px (13 from the stop to the first); the same stop at the end | §4 Heading: as built |
| a heading's rule on a text screen | `apps/books` 620,370 380 x 12 | `─` in `edge2`, one row, unbroken | §7 Heading: as built |
| the field's rule | `menus/help` field, row 23 | 1 px `accent_lo` (dark `82241f`, light `953321`) the inset's width | §4 Field: as built |
| a section label's rule, the TUI rules in lessons, notes, dialogs | — | not measured yet: cp4's sheet (every separator in every menu, window, panel, notes, lessons, dialog) | §4 Section label, §7 |

Crops: `heading-rule-*.png`, `heading-rule-end-*.png`, `rule-text-*.png`, `field-*.png`.

## The keycap (his "game-like key")

| | in a panel (`menus/help`, Super + enter) | on a text screen (`apps/books`, ctrl+a; `screen_tile`) |
|---|---|---|
| face | `key` (dark `221e1a`, light `f8f3d8`) | none: the ground shows |
| frame | 1 px `edge2` (`3c2f22` / `d7bc8c`), corners left out | 1 px in the label's ink, `muted` (`cab596` / `384741`), corners left out |
| lip | one row of `edge2` under the frame | one row more of the frame's ink (the foot two rows) |
| height | 16 + 1 = 17 (rows 2-18 of its row) | 18 |
| label | `muted`, centred by its ink | `muted` (Sumi UI) |
| chord | 2 px apart | 2 px apart |
| crops | `keycap-*.png` | `keycap-text-*.png` |

**Finding F4: the spec contradicts itself.** §4 (Keycap, last sentence) and §9 (the notices' keys) say a key on a text
screen is "` key ` in `strong` on `edge`"; §7 Keys says an outline in `muted`, no fill, 18 px — the build follows §7.
**Finding F5: two keycaps.** The panel's key is a filled tile with an `edge2` lip; the text screen's an outline in the
label's ink. He asked for one game-like key: cp5 puts both on one sheet with every instance, and the mock of one key
for both goes to his look. **Finding F6: the text screen's key is broken**: its top line and its two foot rows stop
for one pixel where the frame's glyph meets the letters' (books: x 549 and 610 on y 728, 744, 745) — fixed in cp5,
test first.

## The cursor

| part | reference | measured | spec |
|---|---|---|---|
| band | `launcher/launcher-down` 850,505 240 x 26 | `band` (dark `242321`, light `d9d3b1`), 21 rows, 214 wide: x 853-1066, 20 px of paper from either hairline (832, 1087), the family's (§3) | §3: as built |
| pointer | the same | 5 x 9, `select_edge` (`eb5324` / `a84222`), centred 8 px into the band | §4 Cursor: as built |
| name on the band | the same | `text_on_select` (`f8a17a` / `5f3223`) | as built |
| a text screen's cursor row | `apps/books` 552,403 40 x 22 | the 2 px edge, 18 rows, `accent` (`eb5324` / `a84222`); the chevron 5 x 10, `accent_text` (`f47b58`; light `a84222`, the same ink as the edge) | §5: as built |

Crops: `band-*.png`, `focus-line-*.png`.

## The field

| part | measured (`menus/help` 580,141 400 x 26) | spec |
|---|---|---|
| inset | `inset` (dark `0e0d0b`, light `f7f1cf`), 21 rows (y 143-163), x 584-1335: 8 px of paper from either hairline (575, 1344) | §4 Field |
| find sign | 9 x 9, `faint` (`907e5d` / `757e6f`), from x 20 of the inset | as built |
| cursor | 7 x 11 block, `accent` (`eb5324` / `a84222`), still, from x 40 of the inset | as built |
| rule | 1 px `accent_lo` under it | as built |

## Levels and switches (quick settings, `quick/quick`)

| part | measured | spec |
|---|---|---|
| pips | 12: 3 x 9 each, 5 apart (2 px of air); lit `text` (dark `e7cfa1`, light `122625`); an empty one a dot on the pips' middle row, `faint` (`907e5d` / `757e6f`) | §3: as built |
| switch, on | an 18 x 9 outline, its 5 x 5 knob filled at the right, `text` | §3: as built |
| switch, off | the outline and a hollow 5 x 5 knob at the left, `faint` | §3: as built |
| rows | the two switches 24 px apart (y 156, 180) | §3: as built |

Crops: `pips-*.png`, `switch-on-*.png`, `switch-off-*.png`. **Finding F10: two parts for one state.** §3's table and
§4 Seal give a switch's state a 16 x 16 hanko; the family's menus draw the switch above (kawa-panel: `SWITCH_W`), other
panels the seal (`SEAL_W`, `seal_mark`); none of the gallery's shots looked at so far shows a seal. cp6 sweeps every
shot for one, and §3/§4 keep one of the two.

## Headings

| part | measured (`menus/help` 584,190 100 x 22: x from the band's left edge, 8 px in from the hairline) | spec |
|---|---|---|
| icon | 10 x 10 of ink, `muted`, x 11-20: centred on the icon column (x 8-23) | §4 Heading: as built |
| name | `strong` (dark `f5ecc2`, light `121b1b`), its ink from x 33 | §4 Heading says cell 3, x 24; §4 Row puts a row's name at x 32: **finding F11**, the build has the heading's name in the rows' column |
| rule | its stop 9 px after the name's ink, on the row's row 10 (y 201) | §4: 8 px, then the rule |

Crop: `heading-*.png`. A heading on a text screen: `rule-text` above (its icon and name: cp6).

## The terminal: its cursor and its scroll indicator

| part | measured | spec |
|---|---|---|
| text cursor | foot's block, one cell: 10 x 20, `accent` (dark `eb5324`, light `a84222`), the letter under it in `ground`; blinking (`blink=yes`), so its reference (`desktop/terminal-cursor`, 221,50 30 x 30) is shot 0.15 s after a key, lit | foot.ini `[cursor]`; design-system.md names it nowhere: cp6 writes it into §7 |
| scroll indicator | foot's scrollback indicator (`indicator-position=relative`, no text; checked in `man 5 foot.ini`, foot 1.28.0): a 6 x 26 bar in `text` (dark `e7cfa1`, light `122625`), 3 px of paper from the window's right hairline, at the scroll's place (`desktop/terminal-scrolled`: 200 lines, Shift+PageUp) | foot.ini `scrollback-indicator`; design-system.md has no word: cp6 writes it into §7 |

Crops: `text-cursor-*.png`, `scroll-indicator-*.png` (the light one from the foot of `src/foot/foot.patch`'s fix, F13).
**Finding F13, fixed here: foot drew the light mood's overlays in the dark mood's inks.** Foot 1.28.0's render.c reads
the scrollback indicator, the search box, the URL marks, their jump labels and the alpha mode from `[colors-dark]`
whichever theme is active (upstream master 9666f1ae, 4 Dec 2026, still does): the light indicator was `e7cfa1` on
`e8e3c2`, all but invisible. `src/foot/foot.patch` now reads them from the active theme; verified in the kit with the
patched foot (light `122625`, dark unchanged). It reaches his PC with the next apply (setup builds foot).

## Text screens: the heading and the search line

| part | measured | spec |
|---|---|---|
| heading (`apps/books` 540,364 100 x 24) | its icon 11 x 12 in `accent_text` (dark `f47b58`, light `a84222`); its name `strong` from x 37; the `─` rule `edge2` on the row's row 12 | §7: the icon `muted` (O5: one accent, the cursor's row alone) — **finding F16** |
| search line (`torrents/torrents-find` 40,92 50 x 24) | the chevron 5 x 10 in `muted`; `screen_caret` 2 x 20 in `accent`, 11 px after it; the ghost words `faint` | §7: the chevron in `accent_text` — **finding F15**; the caret as built |

Crops: `heading-text-*.png`, `caret-*.png`.

## The seal (F10)

No seal is drawn on any of the gallery's 268 shots: a search for a 16 x 16 square of `accent` ink found only the
terminal's cursor, the calendar's today (a seal of its own, §4 calendar), the critical notice's bar and neovim's
cursor. kawa-panel draws a row's seal (`seal_mark`) only on panels outside the family, and none of those has an
on/off row today. cp6 settles whether §3/§4 keep it.

## Frame to content (F14)

`tools/measure-shots.py --sheets` on the same gallery: the air between a surface's frame and its ink, px.

| surface | left | right | top | bottom |
|---|---|---|---|---|
| the launcher | 20 | 20 | 22 | 20 |
| quick settings | 40 | 40 | 23 | 23 |
| the power menu | 26 | (words) | 23 | 23 |
| Super+U | 26 | (words) | 23 | 20 |
| the calendar | 16 | 16 | 10 | 11 |
| Super+/ | 8 (the field) | 8 | 11 | 19 |
| a notice | 19 | (words) | 21 | 20 |
| Super+R (books) | 38 | (empty) | 37 | 34 |

§3 says pad 16 inside a panel and 20 from the rods' shade in the family: the launcher, quick settings (its icons sit
20 into the band), the power menu and Super+U keep the family's 20-23; **the calendar's 10 and 11 above and below
are under any of them (finding F14)**. Eight states fail the measurer outright: the browser's words 8 px from the
window's edge in light (`apps/browser`, `apps/browser-page`), two inked rows 2 px apart (`learning/typing-board`,
`typing-errors`, `typing-mid`, `menus/files-choose-down`, `menus/wallpaper`, `menus/wallpaper-down`): cp6, one by one.

## Findings, by row

| id | what | row |
|---|---|---|
| F1 | the bar's frame and a window's differ: corner pixels, stair against kanagu, no shadow | cp2 |
| F2 | `gold` names two inks (panel.conf against waybar.css and colors.sh) | cp2 |
| F3 | design-system §3 ("window gap") and §12 put the windows' tops on y 38; §8 and the build on y 42 | cp2 (the text) |
| F4 | §4 and §9 against §7 on a text screen's key | cp5 |
| F5 | two keycap designs | cp5 |
| F6 | the text screen's key broken a pixel at its glyphs' joins: all 184 text keys of the gallery (`tools/instances.py keycap`) | cp5 |
| F7 | four hairline inks on what floats | cp2 |
| F8 | his desktop's dwl.colors is of 13 Nov | cp2 (apply after his pick) |
| F10 | a switch's state has two specs, the 18 x 9 switch (built) and the 16 x 16 seal | cp6 |
| F11 | §4 Heading's name at x 24 against the build's x 32 (the rows' column) | cp6 |
| F12 | §3's seal tile, 64 x 64 and 12 apart, against kawa-panel's `TILE, TILE_GAP = 72, 8` | cp6 |
| F13 | foot drew the light mood's scroll indicator, search box and URL marks in the dark mood's inks | fixed, cp1 (src/foot/foot.patch) |
| F14 | frame-to-content air: the calendar's 10/11 above and below; eight states failing the measurer | cp6 |
| F15 | a text screen's search chevron `muted`, §7 `accent_text` | cp6 |
| F16 | Super+R's heading icon `accent_text`, §7 and O5 `muted` | cp6 |
| F17 | a letter's tail (q, p, g, y) runs through a panel key's bottom line: 40 keys, the calculator's and Super+/'s (calculator `q`: x 943, y 668) | cp5 |
| F18 | a chord on a text screen is one tile with its `+` and Super spelled ("ctrl+a", "super+z"); in a panel it is a tile a key, 2 px apart, Super the scroll | cp5 |
| F9 | the gallery's kit ran the real ddcutil: a brightness state could set his monitor (17:33 run: his level read 41 before and after); `tools/kit.sh` now gives the kit a stand-in | fixed, cp1 |
