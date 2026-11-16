# fedokawaii design v9: the approved design, refined (S171, Tue 17 Nov 2026)

The owner approved the design on 16 Nov 2026 and handed over the refinement (17 Nov 01:40 and 01:45: "take control, you decide… refine, minimal, fast but smooth… arranged like an ocd person… make big changes, you fully decide"). This file is the design to build. It replaces `v8-spec.md`.

- The film `fedokawaii-final-design-v9.mp4` (60 frames a second) and the `FINAL-*.png` stills in this folder show it.
- `art/` holds every glyph and sign as grids: `face.txt`, `signs.txt`, `lock.txt`, `logo-prompt.txt`, and `proof.png` to compare a build against.
- All sizes are real pixels on a 1920 x 1080 screen. Where this file and the film disagree, the film is what the owner saw.

## What changed from v8, and why

| Change | Why |
|---|---|
| The face is redrawn: the square pixel letters he agreed in S154 and S159, thin, 7 wide and 9 tall. v8's tall narrow letters are gone. | Owner, 17 Nov 01:40, on the live bar: "i dont like the font of the top bar this isnt the font we agreed on". |
| Letters and digits are all one width, so everything sits on an 8 px grid and nothing shifts when a value changes. | "arranged like an ocd person". |
| The bar: everything on it is exactly 9 px tall; the clock is zero-padded and centred on the screen's middle; values sit in fixed slots; the dividers are short ticks. | "refine the topbar design and alignment and minimalism even more". |
| The lantern stands alone: no disc of light around it. | "simplify the cluster around the lamp". |
| Power is its own menu. Super+U has no power row. | "the power menu should be in a separate menu no shortcut for it". |

## 1. The rules that make it one thing

Every surface follows these six rules. A surface this file does not name takes them too.

1. **One face, one size.** The bar, every menu, notices, labels, the login and the boot use the face in `art/face.txt`: capitals 9 px tall, 1 px strokes, drawn 1:1, never scaled, never bold. Capitals on the bar, lower case in menus. The terminal and anything typed at length (the notes page) use JetBrains Mono Nerd Font at 16 px.
2. **One grid: 8 px.** Every letter and digit is 7 px wide plus 1 px of space, so text advances 8 px a character. Windows sit 8 px apart and 8 px from the screen edges. Menu columns, widths and the bar's items start on multiples of 8. Rows are 24 px apart.
3. **One accent, used for one thing per surface.** Vermilion marks the thing in focus: the selected row, the focused window's border, the current workspace, the cursor, the prompt's `$`. On the bar it also marks AM/PM, the weather sign and the arrow. Gold is only the frame corners. Nothing else in the interface is coloured; app icons keep their own colours.
4. **One shape.** Square corners everywhere, 1 px lines, the existing frame (lacquer rods, thin red border, gold corners) on every floating panel, the existing decorated border on every window.
5. **One motion: the scroll.** Things open by unrolling from their top edge and close by rolling back. The lock is the biggest scroll. Nothing fades, anywhere.
6. **One sign set.** Every sign is 9 x 9, the same height as a capital, drawn 1:1, from `art/signs.txt`.

## 2. Colours (dark / light)

| Use | Dark | Light |
|---|---|---|
| ink | (231, 207, 161) | (18, 38, 37) |
| muted (signs at rest) | (202, 181, 150) | (64, 76, 72) |
| faint (off states, hints, numbers) | (144, 126, 93) | (124, 118, 100) |
| accent | (235, 83, 36) | (200, 64, 28) |
| selected text and pointer | (244, 123, 88) | (200, 64, 28) |
| panel fill (from the real launcher) | (23, 22, 20) | (233, 227, 193) |
| selected row band | (36, 35, 33) | (217, 211, 177) |
| search inset | (14, 13, 11) | (247, 241, 207) |
| thin rules and unfocused borders | (96, 40, 30) | (176, 120, 100) |
| bar ink | (245, 232, 196) | (10, 24, 24) |
| bar keyline | (8, 7, 9) | (254, 250, 236) |
| bar tick | (150, 136, 110) | (110, 104, 90) |
| ground (lock sky, the bar's strip) | (16, 14, 13) | (240, 234, 214) |

## 3. The top bar

- **Height 23:** 7 px of air, 9 px of content, 7 px of air. Every letter, sign and box on it is exactly 9 px tall. Windows start at y = 23.
- **No background of its own.** When a wallpaper is set, its top 23 rows are mixed 80 % toward the theme's ground colour and rows 23 to 30 fall away by an ordered 4 x 4 dither, not by transparency; the result is cached per wallpaper and theme. Nothing is drawn at run time.
- **Keyline:** every letter and sign is drawn first in the keyline colour at the 8 offsets one pixel around it, then in ink.
- **Left:** three 9 x 9 workspace boxes at x = 8, 24, 40; the current one filled in the accent, the others a 1 px outline.
- **Centre:** the clock, zero-padded (`07:23:05`), then 8 px, then AM/PM in the accent; this block is centred on the screen's middle and never moves. The date (`MON 16 NOV`, the day zero-padded) ends 24 px to its left. The weather sign (in the accent) starts 24 px to its right, the degrees 16 px after the sign's left edge.
- **Right,** ending at x = 1912, read from the right: the down arrow in the accent (it opens quick settings); the sound value; the speaker sign; the memory value; the memory sign; the layout. Each value is right-aligned in a slot four characters wide (31 px) and its sign starts 16 px left of the slot, so nothing moves when a value changes.
- **Ticks:** between groups there are 24 px, with a tick 1 px wide and 5 px tall in the middle of them.

## 4. The menus (one family): launcher, quick settings, Super+U, power

- The existing frame. **Width 256.** No heading, no numbers, no ruled lines.
- **Columns:** the selected band runs from x = 16 to width - 17; the pointer (5 x 9) is centred on x = 24; signs (9 x 9) and app icons (18 px) are centred on x = 40; labels start at x = 56; controls end at x = width - 24.
- **Rows:** 24 px apart. A row is 21 px tall: 6 px, the 9 px label, 6 px. The selected row has the band, the one pointer, and its label and sign in the selected colour. Selection moves at once, with no animation.
- **Groups** are 8 px apart, with no line. Top and bottom padding 20.
- **Quick settings:** brightness and sound are 12 pips (3 x 9, pitch 5; an empty pip is one dot); wi-fi, bluetooth, night light and quiet are switches (18 x 9 outline; on = a filled 5 x 5 knob at the right, off = a hollow knob at the left in faint); the network name ends 8 px left of the wi-fi switch in faint. It opens with its right edge at x = 1912, 8 px under the bar.
- **Super+U:** update, undo last update / learn, typing, chess, play. Nothing about power.
- **Power** is a menu of its own, opened the way it is opened today, in the same family: lock, sleep / restart, shut down. No dimmed layer behind it.
- **Launcher:** a search inset 21 px tall (the find sign in faint, a 7 x 11 block cursor in the accent, no placeholder word, a 1 px rule under it), 8 px of space, then the apps with their own icons.

## 5. Notes (the design he approved, in the one face)

- The existing frame, 560 wide. Left column 176 wide: the word notes in faint over a thin rule, then numbered slots (number in faint at x = 32, name at x = 56, the band and pointer on the selected one), and "+ new" in faint at the foot. A 1 px line divides the columns.
- Right page from x = 192: the note's name in the selected colour and the date in faint on one line, an accent rule under it, then lines 24 px apart on dotted rules, each with a 3 x 3 accent mark. The text of a note is JetBrains Mono 16. "saved" in faint at the foot.

## 6. The lock, the screensaver, and the way in and out

**Dark.** Ground (16, 14, 13). 54 stars of 2 to 3 px in (66, 59, 50), placed at random, none within 230 px of the centre; about one in ten at a time shows in (104, 94, 78). The stone lantern (`art/lock.txt`, drawn 6x) centred, alone: no glow, no disc, nothing around it. It rises and falls slowly by one 6 px step. No clock, no text.

**Light.** Ground (240, 234, 214). One sun, a disc of radius 78 px in (206, 72, 30), centred. Nothing else.

**Typing.** Each key lights one new star (4 x 4 px in (255, 244, 214), with a cross flash for 0.3 s) or, in the light theme, adds one small bird that hovers in place. They land at random, at least 210 px from the centre and 150 px from each other.

**Right password.** The stars (or birds) travel into the lantern (or sun) in 0.5 s, the flame fills the light box in 0.2 s, then the scene rolls up like a hanging scroll: its bottom edge, carried by a 12 px lacquer rod with gold ends, rises from the bottom of the screen to the top in 0.9 s, uncovering the desktop that is already there. The picture on the scroll does not move, scale or fade.

**Wrong password.** The typed stars (or birds) drop away and the lantern (or sun) shakes once from side to side. No text.

**Going to sleep.** The rod comes down from the top and unrolls the scene over the desktop in 0.9 s.

**Asleep (the screensaver).** The same scene: the lantern dimmed, its light off but for one ember pixel that pulses slowly, the stars still. In the light theme the sun is a ring about 10 px thick.

**The rod,** 12 rows, full width, top to bottom: (63, 11, 0), (150, 73, 63) x 2, (127, 38, 34) x 4, (116, 41, 36) x 2, (74, 23, 19) x 2, (32, 14, 12); an 8 x 10 gold block (226, 181, 64) at each end.

## 7. What he did not name, decided here

Each is built in the family above and shown on the review page; none may cost a function.

| Surface | Decision |
|---|---|
| Boot | The lock's dark scene: the same ground and the lantern, unlit. As the boot goes on its flame lights and stars come on one by one; the stars are the progress. No bar, no logo, no text unless something fails. |
| Login | The lock itself, the same picture the boot ended on, so boot to login is one scene with no cut. With more than one account, the name sits under the lantern in the face, in faint. |
| Calendar and timer | The same frame and face from the bar's middle; today is the selected band. |
| Notices | The frame, 256 wide, at the quick-settings place, unrolling from their top edge; name in ink, one line of text in muted; 8 px apart when stacked. |
| Dialogs and GTK apps | Square corners, 1 px lines in the thin-rule colour, focus as a 1 px accent line, the table's colours. Where a toolkit cannot use the face, Sumi UI at its nearest size. |
| Windows | Border 1 px, the accent when focused and the thin-rule colour when not, gold corners on all four; it changes at once, never animated. |
| Terminal | JetBrains Mono Nerd Font 16, 12 px padding, a block cursor; the prompt on one line with the `$` (or `#` for root) grid in the accent. |
| Fetch | The chick penguin exactly as its grid, the text beside it on the terminal's own lines. |
| Wallpapers | Defaults `road-dusk-pines` (dark) and `sketch-street` (light). Every wallpaper gets the bar's strip when it is set. |

## 8. Motion

| What | Move | Time |
|---|---|---|
| A menu or notice opens | unrolls from its top edge | 200 ms |
| A menu or notice closes | rolls back up | 130 ms |
| The selection moves | jumps | none |
| A window opens or closes | as S154 decided, the same family as the workspace change | 200 ms |
| The workspace changes | the windows slide sideways | 300 ms |
| Unlock, sleep | the scroll, section 6 | 900 ms |

- One curve for small things (ease out, cubic) and one for full-screen moves (smootherstep).
- Every move is driven by the compositor's frame clock at the display's own refresh rate, never by a timer, and every position is a whole pixel.
- The measure of smooth is `tools/framestat.py` on a recording of the real desktop: no dropped or doubled frame in any of the moves above. A move that cannot meet that is made shorter or simpler, not left to stutter.
- Nothing fades.
