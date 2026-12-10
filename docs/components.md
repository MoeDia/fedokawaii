# Fedokawaii — the components: one form each, everywhere

The owner, Thu 10 Dec 2026 (S232, S233): "same everywhere, and that should apply for all design elements, FULLY
unified" · "the whole system needs to be one coherent design system FULLY". Every element below has **one** form;
nothing keeps a variant. Where it is drawn in pixels (dwl, kawa-panel, mako, the lock) and where in terminal cells (the
text screens and every app we theme) the form is the same picture: the cells are glyphs of Sumi Icons Term drawn from
the panels' own pixels. docs/design-system.md is the truth of each element's measures (§3 grid, §4 parts, §7 text
screens); this file is the map — which element, which form, and how each app takes it. What an app cannot take is in
docs/RELEASES.md "Known limits", with its reason and the vendor's own document.

## The elements

| element | the one form | pixels (dwl · kawa-panel · mako · lock) | cells (text screens, apps) |
|---|---|---|---|
| frame | a 1 px hairline, square corners drawn, the stair 4-3-2-1 in `yellow` a pixel inside each corner, nothing round it (no shadow, rods, brass); `rule` on what does not hold the keys, the accent on what does | dwl `applyframe` (windows, the bar), kawa-panel `window_frame`, mako `stair-color`, build-lock4.py's box, CSS `border` + `stair-*.png` (the bar's tooltip, the lock without its scene) | a pop-up: the corner and edge cells U+FF003–FF00A, in the accent; panes: their app's lines in `edge2`, the focused pane's in the accent (S223) |
| spacing | 20 px of paper from a frame to its content's box, all round (a row's band reaches a cell past its words: words 28 px in at the sides) | kawa-panel `PAD_X` 28, `PAD_Y` 20, the family's `FAM_PAD` 20; mako `padding` | foot's pad 20; a screen draws from its first cell |
| keycap | no fill; a 1 px frame, its corners left out, a lip under it, the label centred; all `muted` (`strong` under the pointer); a letter as the sheet writes it, a key a short lower-case word | kawa-panel `cap`, `caps` | `screen_tile`: U+FF001 · U+FF000 + the letter · U+FF002; 3 columns between two keys |
| rule | beads: a 3 px cross every 20 px, `edge2`, the last on the content's edge | kawa-panel `waku` | U+FF00E every other column, the last on the last column |
| heading | its sign `muted`, its word `strong`, then the rule; a menu's title is a heading | kawa-panel `heading` | `screen_heading` |
| selection | the band (`band`: dark `242321`, light `d9d3b1`) and the one pointer (5 × 9, tip right, `select_edge`); the row's words `text_on_select` | kawa-panel `cursor`; it nudges (design-system §11: 0, 1, 2, 1 px right, 640/100/360/100 ms) in the window that holds the keys: kawa-panel `NUDGE`, foot's patch (U+FF011 → U+FF080, U+FF081) | the band (slot 24) and U+FF011 in the row's first cell; an app's own list that cannot hold the pointer: the band as its selection's ground, and the app in RELEASES known limits (S234.9: the arrow is the one mark; no other arrow, bracket, inverted or coloured-only row) |
| level | pips: 3 × 9, 5 apart, lit `text` (`muted` while muted), unlit a `faint` dot | kawa-panel meters, the level display, the timer's sand | U+FF00F lit, U+FF010 unlit, two a cell |
| switch | an 18 × 9 outline and a 5 × 5 knob: on, filled at the right in `text`; off, hollow at the left, `faint` | kawa-panel `switch` | U+FF013 U+FF014 (on), U+FF015 U+FF016 (off) |
| field and caret | the inset, a 1 px `accent_lo` rule under it, the find sign `faint`, what is typed, the caret: a 7 × 11 block in `accent`, still; no placeholder words; matches in `accent_text` | kawa-panel's field | U+FF012 in slot 16, foot's own cursor hidden |
| focus edge | the accent: the focused window's hairline, a focused pane's line, a panel while it holds the keys; the cursor's pointer `select_edge`; nothing else lit for focus | dwl `focus`, panel.conf `hair_focus` | the app's focused-border colour = slot 16 |
| status line | quiet: `muted` and `faint` words, the accent only where the keys go; lower case | — | each app's status colours |
| voice | lower case, the desktop's words (docs/design-system.md §16) | — | wherever the app lets us set it |

## The apps

| app | frame / panes | selection | level · switch | keys · field | headings · status · voice |
|---|---|---|---|---|---|
| the text screens (screen.sh: clipboard, git, files, together, backup, wallpaper, stick) | the window's | band + U+FF011 | `screen_pips`, `screen_switch` | `screen_tile` (Super, Shift their cells), `screen_read` with U+FF012 | `screen_heading`: muted sign, beads; lower case |
| fzf (every list) | no margin | band (24), words 25, the pointer U+FF011 | — | no ghost words; matches 20 | header the screen's heading |
| typing | the window's | — (no list: the Start screen, S234.4) | — (no meter: no metric on any screen, S234.4) | the Start key and the hint key: the one keycap | `day N of T`, the quiet line; a lesson's beads carry no progress |
| chess | the window's | band + pointer | — (no meter: no metric on any screen, S234.4) | tiles 3 apart; U+FF012 in every line typed on | muted sign at column 0, word at 3, beads; `day N of T`, the quiet line |
| the lessons (kawa-learn) | the window's | — (no list: the Start screen, S234.4) | pips under a stepped picture (its steps, never progress) | page keys tiles; answer lines with U+FF012 | beads, the review's heading too; lower case; `day N of T`, the quiet line |
| torrents | the window's | band + pointer | pips (muted while paused) | the search line: U+FF012, no ghost | quiet |
| notes | the window's | band + pointer, name `text_on_select` | — | — | muted sign, strong word, beads; no underline |
| yazi | pop-ups frame A in cells (the stair cells beside the corners), accent | band + pointer (files, help, open with, the card, tasks, drives) | tasks: pips | tiles 3 apart; the field's U+FF012, no ghost | muted signs; the mode word `accent_text`, the rest muted |
| neovim | floats and completion in frame A's line (`winborder`, `pumborder`): `rule`, the accent where they hold the keys | band, `text_on_select` | — | dashboard keys tiles | dashboard: muted sign, strong name, beads; status line lower case, quiet |
| bluetui | panes `edge2`, the focused one's line the accent; pop-ups frame A in cells | band + pointer | battery pips; switch cells for yes/no, on/off | the field's caret | lower case |
| wiremix | dropdown and help square, the accent | the dropdown's band + pointer; the focused stream's arrow (no band) | pips | — | — |
| lazygit | `edge2`, the focused pane's line the accent | band | — | the keys line muted | panel titles without numbers |
| btop | `edge2` | band, `text_on_select` | pips (src/btop/btop.patch) | — | graphs in `text` |
| gdu | — | band | — | — | footer muted |
| VisiData | column rules `edge2` | band (24, 25) + U+FF011 in the row's first cell (its row draw wrapped: no option for a mark) | — | — | headings strong; status muted, no strip |
| nmtui | its window's frame the accent | band (24, 25) | scale muted on `edge2` | fields on `edge` | words muted |
| zathura · mpv · imv | — | band | — | zathura's input on `inset` | status muted |
| GTK 3/4 | menus and popovers a 1 px `rule`, square (GTK 4: the stair); focus a 1 px accent edge | band, `text_on_select` | — | fields on `inset`, an `accent_lo` rule under them, the caret accent | — |
| Qt | — | band | — | — | — |
| Firefox (its own layout and font kept) | menus and panels square in `rule`, no shadow | band | — | the urlbar on `inset`, its rule `accent_lo`, the accent while focused | — |
| foot (every terminal app) | pad 20, no frame of its own: the window's hairline; cursor steady and hidden where a screen draws U+FF012 | the cells' band; the arrow nudges only in the focused window (our patch) | — | — | colours from the one token source; Sumi Term |
| the calculator | hung as the launcher, one frame, 20 px paper | band + pointer on the session's sums | — | the line typed on: the launcher's field, caret accent | heading, answer in `strong`, `copied` once done (design-system §7) |
| the file picker (kawa-pick) | yazi in foot `kawa-dialog`: the window's hairline, pop-ups frame A in cells | band + pointer | — | tiles 3 apart; the field's U+FF012 | muted signs, lower case |
| mako (notices) | frame A, `rule` | — | — | the critical hint one tile | — |

What none of these can take is in docs/RELEASES.md "Known limits" (a cell has one ink: the stair in cells takes its
frame's; fzf's and neovim's finder caret is the terminal's own cursor; wiremix's borders and words; gdu's size bar;
lazygit's and bat's own words).

A menu's `--title` is a note (a line of `muted` words above the list), not a heading: it says what to do ("type a
size, or pick one"); a heading names a part.
