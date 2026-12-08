# Fedokawaii — the component inventory (S220.1, row cp1)

Every part that repeats on the desktop, one spec each: its size, its inks by palette name in both moods, its line
width, padding and corners, its states — and one reference crop, measured. `docs/design-system.md` stays the truth;
this file is its parts list, read off the build by script, and says where the two disagree.

**How the numbers are made.** `bash tools/sheets.sh --out DIR` shoots every surface and state in both themes with
today's tree (a headless dwl on the GPU, nothing of his session); `python3 -B tools/components.py DIR --crops
docs/components` reads each part below off its reference shot and writes its crops: `NAME-dark.png` and
`NAME-light.png` at 1:1 (a frame: its top-left corner and its bottom-right with the shadow, 40 x 40 each; any other part
its whole box; 4 px of what is round it), `NAME-4x.png` both side by side at 4x. Inks are named from the theme files (`panel.conf`, `dwl.colors`, `waybar.css`, `colors.sh`; "no name" = an ink
in no file: a blend, a shadow, a terminal's see-through ground). Tested: `tests/static/test_components.sh`.
Measured on Sat 05 Dec 2026 17:33-17:41 from the tree at 22b0dd95 (the gallery: 134 states x 2 themes, none
missing; two states added at 17:48, `terminal-cursor` and `terminal-scrolled`, shot with today's patched foot), and on
his live desktop (light, 17:33, `grim`; corners only).

The instance finder that checks every other instance against these crops is row cp3; the border made one thing, cp2.

## Frames

**S221 (his pick A, Sun 6 Dec 2026 11:14; built Tue 8 Dec, row cp2) and S222 (Tue 8 Dec, row cp2f):** the bar and
every window, **tiled or floating**, wear one frame, the bar's (the first column below): the corner pixels drawn, the
stair 4 3 2 1 from 2,2 in `yellow`, no shadow, the hairline per state. A floating app window (btop, the mixer, books, a
rule's, Super+Shift+Space, the floating layout) is an app window: it takes the same frame (S222); the kanagu and the
shadow are the desktop's own floating things' only — notices and panels (menus, the launcher, quick settings, the
power menu), drawn by mako and kawa-panel; dwl draws no brass. The table below was measured before the builds (Sat 05
Dec): the window column holds for no window now. After the builds, from fresh galleries: `components.py --same
bar-frame,window-frame` and `…,window-frame-focus` (`~/.local/share/r29/cp2/after/sheets`, Tue 08 Dec 00:20), and
`…,window-frame-float` (btop over the desk, `~/.local/share/r29/cp2f/after`) say "the same corners, rows under and
column right" in both moods (on Saturday's gallery: 4 corners, 2 rows and the column apart; on cp2's, btop still the
same 4, 2 and the column).

| | the bar | a window | a notice | a panel (menus, quick settings) |
|---|---|---|---|---|
| reference | `desktop/desktop`, box 8,8 1904 x 26 | `desktop/tiles-2`, 8,42 1174 x 1030 (unfocused), 1190,42 722 x 1030 (focused) | `notices/notice`, 1502,42 410 x 74 | two rods above and under, hairlines at the sides: `tools/border-check.py --rods` (§11) |
| hairline | 1 px, `rule`: dark `60281e`, light `b07864` | 1 px; unfocused `border` = `rule` (`60281e` / `b07864`); focused `focus` (`eb5324` / `a84222`) | 1 px, mako's own: dark `82745c`, light `343a33` | 1 px, `hair`: dark `80735b`, light `343a35`, 2 px of silk (`4e1613`) outside it |
| corner pixels | **drawn**: a square corner (every window too: tiled S221, floating S222) | left out (no window since S222) | left out | — |
| corner fitting | **a stair** of 4, 3, 2, 1 px from 2,2 (a pixel inside the border), in `yellow` (waybar.css `@yellow`, dwl.colors `stair`; was waybar.css's `gold` until S221): dark `e2b540`, light `986f2d` | the **kanagu**, 12 x 12 over the hairline from 0,0: pixels a row 10 12 10 9 7 7 6 4 4 3 2 1; `kanagu_hi` `kanagu` `kanagu_lo`, a 2 x 2 rivet `kanagu_rivet` (dark `d6c09a c5a56e 746346 111314`, light `ebcb79 e2b540 957d38 f8f3d8`) | the kanagu, the same art and inks | the kanagu at the rods' ends (brass 14 px, `measure-shots.py` BRASS) |
| shadow | **none** | two rows under (the first from x 1 to under the right hairline, the second from x 2 a pixel further), one column right from the frame's third row (y 44); the shadow's own corner (1182,1072) empty: dark `111112`, `10100f`; light `9e9584`, `cdc6b3` | the same shape (its corner (1912,116) empty): dark `101111`, `100f0f`; light `9d9583`, `cdc5b3` | the rods' own two shade rows (§11) |
| inside | `ground` (`181715` / `e8e3c2`) | the app's own (a terminal: `171614` / `e8e3c2`) | `surface` (`1c1916` / `ecdfb3`) | `ground` at kawa-glass |
| crops | `bar-frame-{dark,light,4x}.png`, live: `live-bar-light.png` | `window-frame-*.png`, `window-frame-focus-*.png`, live: `live-window-light.png` | `notice-frame-*.png` | — (cp2) |

**Finding F1 (S220.2, O139): the bar's frame and a window's are three things apart**: its corner pixels are drawn, its
corner is the stair, not the kanagu, and it casts no shadow. The hairline (ink and width) is already one. **Closed by
S221** (above): a tiled window wears the bar's frame, and by S222 a floating one too (dwl.patch `framelayout`,
`stairpicture`; design-system §4 "Frame, fixed").

**Finding F2: one name, two inks.** `gold` is the kanagu's body in `panel.conf` (dark `c5a56e`, light `e2b540`) and the
lanterns' gold in `waybar.css` and `colors.sh` (dark `e2b540`, light `986f2d`): the bar's stair in the dark is the
light mood's brass. **Closed for the frames by S221:** the stair's ink is `yellow` by name (the palette's own,
design-system §2) in waybar.css and dwl.colors; `gold` stays the brass of art. `colors.sh`'s `C_GOLD` (the sun's ink on
the bar's weather sign, `e2b540` / `986f2d`) keeps its name: it is no frame.

**Finding F7: four hairline inks on what floats** (`rule`, mako's, `hair`, `focus`): §4 designs them (each opaque on its
own ground), but the one border spec of cp2 says which stay. **Finding F21:** §4 starts the shadow's column at the
frame's second row; dwl and mako start it at the third, and leave the shadow's own corner pixel out (in the light
mood a bright pixel inside the shadow). **Finding F22:** the shadow's inks are a step apart between dwl and mako
(`111112`/`10100f` against `101111`/`100f0f`; light `9e9584`/`cdc6b3` against `9d9583`/`cdc5b3`). The cause (row cp3, Tue 08 Dec): both lay the
same `shadow1`/`shadow2` (dwl.colors, mako's `shadow-color`) over what is under them; dwl's pixels are the blend rounded
(over the desk's `100e0d`: 16.7 17.3 17.7 → `111112`), mako's a value under it on every pixel (rounded down): `python3 -B
tools/instances.py SHEETS frame` says so on all 15 of mako's frames a theme on the gallery, on none of dwl's 201 (23
floating, 178 tiled). **S222 ends both for dwl:** no window casts a shadow now, so F21 and F22 are mako's frames' (and
kawa-panel's) alone.

**Finding F8: his desktop is behind the tree.** The live `dwl.colors` are of 13 Nov (light `border 343a35`, dark
`80735b`); the tree's are `b07864` and `60281e` (25 Nov, B4 G1-03). `live-window-light.png` shows a window's hairline the tree no longer draws. The installed `panel.conf` too (cp1p's reviewer, Tue 08 Dec): light `text_on_select` `713724` live, `5f3223` in the tree — a kit without `--repo-art` draws the old ink. An apply
(with a snapshot first) after cp2's pick.

## Gold corners

| part | size | where | inks |
|---|---|---|---|
| kanagu | 12 x 12, arms along each edge over the hairline, a 2 x 2 rivet in the crook (3,3 from the corner), the corner pixel clear | notices (mako.patch), panels (kawa-panel); no window since S222 (dwl draws none) | `kanagu_hi`, `kanagu`, `kanagu_lo`, `kanagu_rivet` (above) |
| the stair | 4, 3, 2, 1 px rows, from 2,2 of each corner, mirrored | the bar (waybar.css), every tiled window (dwl: 6 x 6 scene buffers, S221) | `yellow` (`@yellow`, dwl.colors `stair`) |
| the tile's 6 px kanagu (`KANAGU_T`, §4) | 6 x 6 | the bar's tiles, which left with the bar as a window (S172): not drawn anywhere in the gallery — cp6 confirms and §4 loses it | — |

## Separators (lines)

| part | reference | measured | spec |
|---|---|---|---|
| a heading's rule, the waku | `menus/help` 670,197 120 x 8; its end 1290,197 | the `edge2` rail (dark `3c2f22`, light `d7bc8c`) on one row (the row's row 10); a 1 x 3 stop at the start (`kanagu_hi` over `kanagu` over `kanagu_lo`); a stud, a 3 x 3 plus, every 17 px (13 from the stop to the first); the same stop at the end | §4 Heading: as built |
| a heading's rule on a text screen | `apps/books` 620,370 380 x 12 | `─` in `edge2`, one row, unbroken | §7 Heading: as built |
| the field's rule | `menus/help` field, row 23 | 1 px `accent_lo` (dark `82241f`, light `953321`) the inset's width | §4 Field: as built |
| the rules of every screen (cp4's sheet, Tue 08 Dec 05:17: `~/.local/share/r29/cp4/sep-f/separator.{png,tsv}` over a whole kit gallery of 137 states (`~/.local/share/r29/cp4/gallery-now`), `tools/instances.py SHEETS separator`: every ink, rows and rails, 1 to 3 px) | 330 lines a mood | waku `edge2` 37 (menus 17, system 10, quick 7, apps 3); a text screen's `─` rule `edge2` 100 (apps 35 with btop's boxed dividers and ├ ┤ stubs, torrents 34, learning 25, menus 6); a TUI pane's edges `edge2` 18 and its rails `edge2` 48 (btop's boxes, their titled tops and its dividers among them); the read-so-far `accent` 7 (learning 5, apps 2); the field's `accent_lo` 15 (launcher 8, menus 3, apps 3, desktop 1); the notes' ruled paper, dotted `edge2` 1 px every 2, 72 (36 rules a state); dashed tracks 20 a mood (torrents' pieces, the lessons' week) (the mixer's `edge2` dark, `edge` light: build-themes' quiet ink per mood); fetch's thin rule in `rule`, 2 (his approved look, F33). One value along every run. Not separators (the finder says why): a panel's or a window's frame, a closed frame 62 px tall or less (a key's, a word's, a field's: Firefox's url field), a picture's `faint` frame (§7), a rod's bands, a shadow row, an underline under words (the typing lesson's), a meter's lit part, a graph. OFF: F31 btop's divider through the value's space, 4 a mood (cp4b: since fixed, the value written whole); F32 the pairing window's panes, 1 px `text` and 3 px `text_on_select`, 8 a mood (cp4c: since fixed, one line, the focused pane the window's `focus`, the others `edge2`); Firefox's tab strip line (`--tabs-navbar-separator-color`, the system's ThreeDShadow: dark `37322a`, light `c7c6aa`; edge2 since 678e3d46a), its chrome/content line in `edge`, its status panel's edge (ThreeDShadow, dark) and light's selected-tab shadow (`--tab-box-shadow-selected`), 3 dark, 3 light (cp4d); F30 the notes' caret through its dotted rule, 1 a mood (cp6) | §4 Section label, §7 |

Crops: `heading-rule-*.png`, `heading-rule-end-*.png`, `rule-text-*.png`, `field-*.png`.

## The keycap (his "game-like key")

| | in a panel (`menus/help`, Super + enter) | on a text screen (`apps/books`, ctrl+a; `screen_tile`) | the typing lesson's (`learning/typing-hint`: the next key after 0.9 s without one, design-system §1; kawatype/art.py `Fingers._cap`) |
|---|---|---|---|
| face | `key` (dark `221e1a`, light `f8f3d8`) | none: the ground shows | `key`, seen through the terminal's glass a value off (dark `211e19`, light `f7f2d8`) |
| frame | 1 px `edge2` (`3c2f22` / `d7bc8c`), corners left out | 1 px in the label's ink, `muted` (`cab596` / `384741`), corners left out | **2 px** `edge` (`2d251e` / `dfcc9c`; seen `2d261e` / `ddcc9b`), its 2 x 2 corner cells left out |
| lip | one row of `edge2` under the frame | one row more of the frame's ink (the foot two rows) | two rows of `edge2` (seen `3d2d21` / `d6bc8c`), inset 2 px each end |
| height | 16 + 1 = 17 (rows 2-18 of its row) | 18 | **38**: 18 + 1 rows, every pixel drawn 2 x 2; 36 wide for a letter (18 x 2), 84 for `space` |
| label | `muted`, centred by its ink — not the calendar's ← and →: 6 px of air above, 3 below (**finding F19**) | `muted` (Sumi UI) | **`text`** (dark `e7cfa1`, seen `e8cea0`; light `122625`, seen `112626`), the typing game's own glyphs at 2x |
| chord | a tile a key, 2 px apart | one tile, `+` between the keys (F18) | a shifted key: two caps, one over each lit finger |
| crops | `keycap-*.png` | `keycap-text-*.png` | `keycap-typing-*.png` (dark `space`, light `d`: the lesson picks the next key) |

**Finding F4: the spec contradicts itself.** §4 (Keycap, last sentence) and §9 (the notices' keys) say a key on a text
screen is "` key ` in `strong` on `edge`"; §7 Keys says an outline in `muted`, no fill, 18 px — the build follows §7.
**Finding F5: five keycaps** (the third found by O151, the fourth and fifth by cp1p's reviewer, Tue 08 Dec). The
panel's key is a filled tile with an `edge2` lip; the text screen's an outline in the label's ink; the typing lesson's
hint — the one he named, "the game-like design that highlights which keyboard button to press" (S220) — a filled tile
drawn 2 x 2 with an `edge` frame, an `edge2` lip and its label in `text`; the typing board's (Ctrl+B,
`learning/typing-board`, kawatype/art.py `Fingers._outline_key`): an outline key 18 rows, its frame `edge2` and the
next key's (and a slipped one's) **`accent`**, no paper, a short dash of its finger's paper under the legend (a thicker
one in `accent` or `flame` where it wants work); the progress tab's heat board (`art.Keyboard`: face, `edge` frame,
`edge2` lip, filled by how sure each key is) — not in the gallery yet. He asked for one game-like key: cp5 puts all five
on one sheet with every instance (`tools/instances.py keycap` finds the first three; the board's and the progress
tab's keys are cp5's to find), and the mock of one key for all goes to his look. **Finding F6: the text screen's key is broken**: its top line and its two foot rows stop
for one pixel where the frame's glyph meets the letters' (books: x 549 and 610 on y 728, 744, 745) — fixed in cp5,
test first.

## At rest and pressed (S220.1; row cp1p, O151.2)

Shot on Tue 08 Dec in the kit (with stand-ins for every tool that changes the machine: tools/kit.sh `standin`) with
the pointer resting away, then on the part, then its button held (`tools/vpointer.c hold X Y S`), both themes; the
inks measured by script (`~/.local/share/r29/cp1p2/`). Where nothing is drawn for a press, where that was looked for.
"The cursor" is the pointer's place as much as the keyboard's (kawa-panel `rehot`): hovering moves it.

| part | held down | crop / where looked |
|---|---|---|
| a panel key (a hint: the calendar's ← and its word, `menus/calendar` 805,270) | **no pressed state**: the cursor (hover) lights its label and its word `strong` (dark `cab596` → `f5ecc2`, light `384741` → `121b1b`); held, the same — `look()` gives a hint no pressed ink; face `key`, frame `edge2`, no travel | `pressed-key-{dark,light,4x}.png`: rest, hover, held |
| a row (band and pointer: quick settings' bluetooth, 1660,146) | hover: the band (`band`), the pointer, icon and name `text_on_select`; **held: icon and name `strong`** until let go (`look(…, pressed)`); its action is done at the press — a switch flips then (here the stand-in refused it, so it stays) | `pressed-row-{dark,light,4x}.png`: rest, hover, held |
| a switch, the pips | no look of their own when held: their row's. Under the cursor an off switch and the empty pips go from `faint` to `muted` (kawa-panel `fam_row`'s `quiet`); a press on the pips sets the level and starts a drag (`press`, `meter_at`) | the row's crop |
| a row that asks a second press (the power menu's restart and shut down, `kawa-power`) | **armed** by the first press: the cursor comes to it and its name is replaced by "again to restart" / "again to shut down" until the second press or a move away | `armed-row-{dark,light,4x}.png`: rest, after `r` |
| a seal tile (`seal_tile`, §4 Seal) | none in the build: nothing draws `seal_tile` (F10: no seal anywhere in the gallery) | bin/kawa-panel `seal_tile`; the gallery |
| the keycap on a text screen (books' ctrl+a …) | none: a picture of a key in a TUI's hint line (letters of Sumi Icons Term), not a button | configs/home/.config/fedokawaii/screen.sh `screen_tile`: one ink, no state; no mouse reporting in it |
| the typing lesson's key-cap (the hint after 0.9 s) | **none** (finding **F24**): `Fingers._cap` draws no pressed look — the key never goes down under the finger | kawatype/art.py `Fingers._cap`; (`art.Keyboard`'s `down`, a row lower and no lip, belongs to the progress tab's heat board and is never filled: left over from the retired big keyboard) |
| the bar's tiles | none: `button:active` is reset (waybar/style.css:62); a press on a tile opens its menu, whose look is the lit one (`.active`, `:hover`: `accent-text`, style.css:102-103); a press on a workspace box switches to that workspace | style.css; config.jsonc |
| the focus line (read here as the focused window's hairline, `focus`) and window frames | none: a press focuses a window (its hairline `focus`) | dwl.patch `applyframe` |
| a notice | none: a click puts it away, or runs its action where mako's config gives one (configs/home/.config/mako/config) | src/mako/mako.patch: no pressed ink |
| separators, headings, the field, the cursor band at rest, the text cursor, the scroll indicator, the stair and the kanagu | not pressable | — |

**Finding F25: a held row leaves the accent.** Under the cursor a row's icon and name are `text_on_select` (the
vermilion family); held, they turn `strong` (dark `f5ecc2`, light `121b1b`) — the press reads as the cursor going
away, not as a press. A pressed look that deepens the hover (§4 Cursor) is a design choice for his look: cp6.

## The cursor

| part | reference | measured | spec |
|---|---|---|---|
| band | `launcher/launcher-down` 850,505 240 x 26 | `band` (dark `242321`, light `d9d3b1`), 21 rows, 214 wide: x 853-1066, 20 px of paper from either hairline (832, 1087), the family's (§3) | §3: as built |
| pointer | the same | 5 x 9, `select_edge` (`eb5324` / `a84222`), centred 8 px into the band | §4 Cursor: as built |
| name on the band | the same | `text_on_select` (`f8a17a` / `5f3223`) | as built |
| a text screen's cursor row | — | not measured: no reference yet (cp6: a list with its cursor, `apps/clipboard-down`) | §5 |

Crop: `band-*.png`.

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
| the marks' right end | every mark in the column ends on x 1870, the brightness pips on x 1869 | **finding F23** |

Crops: `pips-*.png`, `switch-on-*.png`, `switch-off-*.png`. **Finding F10: two parts for one state.** §3's table and
§4 Seal give a switch's state a 16 x 16 hanko; the family's menus draw the switch above (kawa-panel: `SWITCH_W`), other
panels the seal (`SEAL_W`, `seal_mark`); none of the gallery's shots looked at so far shows a seal. cp6 sweeps every
shot for one, and §3/§4 keep one of the two. Read in the code (row cp3, Tue 08 Dec): `seal_mark` paints the pictures `seal-on` /
`seal-off`, which no art defines (`art/icons.txt` has neither; `pic()` paints nothing for a name it lacks), and only
`item_` calls it, for a row with a seal outside the family; every row with a seal is quick settings' (`layout_quick`,
`fam=True`), drawn by `fam_row` as the switch: the seal is drawn nowhere and cannot be.

## Headings

| part | measured (`menus/help` 584,190 100 x 22: x from the band's left edge, 8 px in from the hairline; a row starts 8 px into the band, §3) | spec |
|---|---|---|
| icon | 10 x 10 of ink, `muted`, x 11-20 of the band: centred on x 16, a cell left of the rows' icon column (their pictures centred on x 24 of the band, from x 16) | §4 Heading: "in the icon column": **finding F11** |
| name | `strong` (dark `f5ecc2`, light `121b1b`), its ink from x 33 of the band: x 25 of the row, cell 3 (a row's name stands at x 40 of the band, cell 4 of the row) | §4: as built, counted from the row's start; §3 and §4 name no common origin |
| rule | its stop 9 px after the name's ink (on both of the help's headings), on the row's row 10 (y 201); its end stop 8 px before a value at the rule's end | §4: 8 px, then the rule: **finding F20** |

Crop: `heading-*.png`. A heading on a text screen: `rule-text` above (its icon and name: cp6).
Every instance (row cp3, `tools/instances.py SHEETS heading`, Tue 08 Dec, 37 headings a theme on the gallery): the
name in cell 5 from the panel's hairline and the icon's middle 24-25 px from it (the half pixel an odd width's) on all;
name to rule 9 px on 35, 10 on 2 (`system/config`'s: its last letter's ink ends a pixel earlier in its cell) — the rule
is placed from the name's advance, not its ink: F20 on every heading.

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
| heading (`apps/books` 540,364 100 x 24) | its icon 11 x 12 in `accent_text` (dark `f47b58`, light `a84222`); its name `strong`, its ink from x 571 (the antialiased "b"); the `─` rule `edge2` on the row's row 12 | §7: the icon `muted` (O5: one accent, the cursor's row alone) — **finding F16** |
| search line, torrents (`torrents/torrents-find` 40,92 50 x 24) | the chevron 5 x 10 in `muted` (ink x 49-53); `screen_caret` 2 x 20 in `accent` (x 71-72): 17 px of air after the chevron; the ghost words `faint` | §7: the chevron in `accent_text` |
| search line, Super+R (`apps/books` 552,404 40 x 24) | the chevron 5 x 10 in `accent_text` (`f47b58`; light `a84222`); the caret 2 x 20 (y 407-426), `accent`; the ghost words "none yet: ctrl+a adds some" | §7: as built — **finding F15**: the two search lines' chevrons differ (`accent_text` here, `muted` in torrents) |

Crops: `heading-text-*.png`, `caret-*.png`, `search-books-*.png`. A text key's chord (two tiles) has no reference: the
gallery's text screens write a chord as one tile (F18).

## The seal (F10)

No seal is drawn on any of the gallery's 268 shots: a search for 16 x 16 squares holding 120 to 230 px of `accent`
ink found only the terminal's cursor, the calendar's today (a seal of its own, §4 calendar), the critical notice's bar,
fetch's colour squares and neovim's cursor. kawa-panel draws a row's seal (`seal_mark`) only on panels outside the family, and none of those has an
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
20 into the band), the power menu and Super+U keep the family's 20-23; **every flyout hung under the bar has 10 to
12 px above its ink** (the calendar, the timer, record, quiet, downloads, the weather, sound, brightness, config;
the calculator, a centred window, has 10 and 11 too), several 14 px at the left against 16 at the right (**finding F14**). Eight states fail the measurer outright: the browser's words 8 px from the
window's edge in light (`apps/browser`, `apps/browser-page`), two inked rows 2 px apart (`learning/typing-board`,
`typing-errors`, `typing-mid`, `menus/files-choose-down`, `menus/wallpaper`, `menus/wallpaper-down`): cp6, one by one.

## Findings, by row

| id | what | row |
|---|---|---|
| F1 | the bar's frame and a window's differ: corner pixels, stair against kanagu, no shadow | cp2 |
| F2 | `gold` names two inks (panel.conf against waybar.css and colors.sh) | cp2 |
| F3 | design-system §3 ("window gap") and §12 put the windows' tops on y 38; §8 and the build on y 42 | closed in cp2 (Tue 08 Dec): §3 and §12 say 42 |
| F4 | §4 and §9 against §7 on a text screen's key | cp5 |
| F5 | five keycap designs (the typing hint, the Ctrl+B board, the progress board added Tue 08 Dec) | cp5 |
| F6 | the text screen's key broken a pixel at its glyphs' joins: all 184 text keys of the gallery (`tools/instances.py keycap`). The cause: its ends `key-left`/`key-right` (art/icons.txt, U+FF001/2) are still 8 px wide (`adv=8`, the 8 x 20 cell before 17 Nov); the middles are 10 (`key_cells`, TERM_CELL) | cp5 |
| F7 | four hairline inks on what floats | cp2 |
| F8 | his desktop's dwl.colors is of 13 Nov | cp2 (apply after his pick) |
| F10 | a switch's state has two specs, the 18 x 9 switch (built) and the 16 x 16 seal | cp6 |
| F11 | a heading's icon a cell left of the rows' icon column (§4: in it); §3 and §4 name no common x origin | cp6 |
| F12 | §3's seal tile, 64 x 64 and 12 apart, against kawa-panel's `TILE, TILE_GAP = 72, 8` | cp6 |
| F13 | foot drew the light mood's scroll indicator, search box and URL marks in the dark mood's inks | fixed, cp1 (src/foot/foot.patch) |
| F14 | frame-to-content air: every flyout under the bar 10-12 px above, some 14 left / 16 right; eight states failing the measurer | cp6 |
| F15 | the two search lines' chevrons: torrents `muted`, Super+R `accent_text` (§7) | cp6 |
| F16 | Super+R's heading icon `accent_text`, §7 and O5 `muted` | cp6 |
| F17 | a letter's tail (q, p, g, y) runs through a panel key's bottom line: 40 keys, the calculator's and Super+/'s (calculator `q`: x 943, y 668) | cp5 |
| F18 | a chord on a text screen is one tile with its `+` and Super spelled ("ctrl+a", "super+z"); in a panel it is a tile a key, 2 px apart, Super the scroll | cp5 |
| F19 | the calendar's ← and → keycaps: their labels 6 px from the top, 3 from the foot | cp5 |
| F20 | a heading's name to its rule: 9 px, §4 says 8 | cp6 |
| F21 | the shadow's column from the frame's third row, its corner pixel empty (§4: the second row) | cp6 (mako's and the panels' only since S222) |
| F22 | the shadow's inks a step apart between dwl and mako | gone with S222 (cp2f): dwl casts no shadow |
| F23 | quick settings' pips end on x 1869, every other mark on x 1870 | cp6 |
| F24 | the typing lesson's key-cap never goes down under the finger (`Fingers._cap` has no pressed look) | cp5 |
| F25 | a held row leaves the accent (`strong` under the press, `text_on_select` under the cursor) | cp6 |
| F26 | the calculator's field: its equals' middle on x 23 of the inset, every other field's sign on 24, the icon column's (`art/icons.txt` `@equals` is drawn in the search line's chevron box; cp3's `instances.py field`, all 3 states both themes) | cp6 |
| F27 | the lessons' review search line (`learning/lessons-review`): 18 px from its chevron to the caret, every other text screen's 17 (books, clipboard, git, torrents; cp3's `instances.py caret`, both themes) | cp6 |
| F28 | btop's dividers two-tone in the dark mood: `div_line` `edge`, its boxes `edge2`, and btop draws a divider's junction cells (├ ┤) in the box's ink: 6 px of `edge2` at each end of every divider | fixed, cp4 (`div_line` the box's ink, both moods) |
| F29 | every whole-cell glyph of Sumi Icons Term (art/icons.txt `cp=FF001`-`FF00D`: the key's two ends, the eight pieces of a text screen's pop-up ring, the two dots) is drawn 8 wide (`adv=8`, the 8 px cell before 17 Nov) and centred in the 10 px cell: a pixel clear at each cell edge, so the ring is a dashed box with open corners (a 2 px gap every cell; its top-left piece has no top line at all) and every key breaks at its ends (F6); rendered from the built font: `~/.local/share/r29/cp5/cells-8-in-10.png`. No gallery state shows a yazi pop-up (its ring's one user): cp5 adds one | cp5 |
| F30 | the notes page's caret (y 237-256, 2 px, `accent`) cuts through its row's dotted `edge2` rule at y 255 and hangs a pixel under it: it should stand on its rule, ending on y 254 (cp4's reviewer, all 4 notes states, both moods) | cp6 (the cursor); cp4's sheet lists it until then |
| F31 | btop's divider shows through the space between a value and its unit ("7.50─GiB", x 830..839 on y 596 676 756 836, both moods: btop writes the space as a cursor move over its ─) | fixed, cp4b: btop built here at v1.4.7 with src/btop/btop.patch (a memory row's value and a disk's size written whole), Fedora's forbidden; x 830..839 the ground on all four rows both moods, the finder's btop rows all ok (`~/.local/share/r29/cp4b/btop-before-after-4x.png`, `sep-apps/separator.tsv`; reviewer PASS `~/.local/share/r29/cp4b/review.md`) |
| F32 | the pairing window (bluetui): its panes 1 px in `text` and, focused, a 3 px frame (dark `f8a17a`, light `5f3223`): a second, loud frame where every other TUI's boxes are `edge2` | fixed, cp4c (his yes, S223, Tue 08 Dec 10:53, with one change): one plain line, the pane with the keys in the focused window's edge (foot's 16, dwl's `focus`: dark `eb5324`, light `a84222`), the others `edge2` (19); a title `strong` focused, `muted` not; the heads `muted`; the chosen row the menus' `band` (foot's 36: dark `242321`, light `d9d3b1`), only its icon and name `text_on_select`, a value as at rest; its seven pop-ups (rename, PIN, passkey, confirm, notices) and the unpair question one plain line in the focus colour, the panes quiet behind them (src/bluetui/bluetui.patch; `~/.local/share/r29/cp4c/before-after-{dark,light}-1x.png`: before, after, rename; reviewer PASS `~/.local/share/r29/cp4c/review2.md`) |
| F33 | fetch's rule (191,124 140 px) in `rule`, the windows' hairline ink, where §7 gives a text screen's rule `edge2`: his approved picture asks for it (bar-and-fetch.md item 2, "a thin rule 14 cells wide in the thin-rule colour", S172; v9-spec's thin rules (96, 40, 30) / (176, 120, 100) = `rule`) | kept as he approved it: §7 and the finder's THIN say so (cp4d) |
| F9 | the gallery's kit ran the real ddcutil: a brightness state could set his monitor (17:33 run: his level read 41 before and after); `tools/kit.sh` now gives the kit a stand-in | fixed, cp1 |
