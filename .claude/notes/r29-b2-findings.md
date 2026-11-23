# B2 — the B1 sheets judged (Opus, lane B, Mon 23 Nov 17:1x–17:5x)
Against v9-spec's six rules and S203.2's rejected list. Sheets: ~/.local/share/r29/b1/sheets/AREA.png, shots under dark/ and light/ (full copy, 78 + 78, checked: same count as /dev/shm). Ground: still kanji-night/kanji-day (O19: no sheet passes until re-shot on A2's solid ground).
Class: B broken · U ugly · I inconsistent · P polish. "both" = both themes. Accent = vermilion (rule 3: one use per surface).

## Systemic (one fix each, many surfaces)
F01 I  every list: three selection styles — band+pointer (launcher, quick, power, Super+U), pointer only with no band at the frame edge (timer, record, downloads, dnd, config, wallpaper), a 2 px accent bar left of the row (clipboard, books, git, yazi, torrents, chess, asobi), colour only (lessons). One style per kind: panels band+pointer, terminal lists the bar. [menus/timer, menus/record, quick/dnd, system/config, learning/lessons-down]
F02 I  panel widths: v9 says the menu family is 256 wide; calendar ~280, timer ~150, drives ~170, power ~190, weather ~150, record ~200, help ~560, the sound/brightness/dnd panels ~410, notices ~410. [menus/*, quick/sound, notices/*]
F03 I  two frame families: menus/launcher/quick carry the lacquer rods; notices and the level display carry a tan hairline with brass kanagu and no rods (rule 4: the one frame on every floating panel). [notices/*]
F04 U  light theme only: under the top rod and over the bottom rod a 4-row grey ramp (18,38,37) (142,148,128) (181,182,156) (211,208,178) — off-palette, reads as a smudge; dark's same rows are (17,19,20)…(22,22,20), invisible. Every rod panel. [launcher/launcher light, x=900: y=405..408 and 670..672]
F05 I  sub-panel headings: sound, dnd, calendar, timer, drives, downloads, weather, record, calculator, help, config carry a heading with an accent icon and a dotted rule with accent ticks — the retired r27 panel; v9 menu family: no heading, no ruled lines. [quick/sound, menus/*, system/config]
F06 I  three level displays for one value: quick settings' 12 pips, the sound/brightness panel's brass-ended trough, the notice's gold segmented bar. [quick/quick, quick/sound, notices/level]
F07 I  gold as a fill: the level notice's bar (gold, dark; brown-gold, light) and torrents' progress cells (yellow) — rule 3: gold is only the frame corners. [notices/level, torrents/torrents]
F08 I  key hints in five styles: filled chips with a super sign (help), filled chips (calculator), outlined boxes (clipboard, books, chess), boxed single letters (timer, downloads), bare letters (torrents, lessons, yazi). One keycap. [menus/help, apps/*, learning/chess, torrents/*]
F09 B  orange underlines (S203.2 item 1): torrents "downloads" and "find" titles, typing "course" tab, chess "today" tab, notes "today" header rule, fetch "dia@fedokawaii". [torrents/torrents, torrents/torrents-find, learning/typing, learning/chess, apps/notes, desktop/terminal-fetch]
F10 B  colours outside the palette: yazi and the file chooser's directories in blue (both), nvim links blue + underlined and code green, btop's green/teal/yellow ramps, the typing keyboard's six finger colours, the light chess board's blue-grey squares, the calendar's Saturday column in blue (light). [apps/yazi, menus/files-choose, apps/nvim, apps/btop, learning/typing, learning/chess, menus/calendar light]
F11 I  accent on decoration (rule 3): heading icons (every sub-panel, config, lessons' nine menu icons), notice bell icons, the dnd "notices as they come" dot, torrents' section/state icons and pieces grid, calendar Sundays + today box + heading icon. [quick/dnd, notices/notice, learning/lessons, torrents/torrents, menus/calendar]
F12 I  placeholders and cursors: v9's search inset has no placeholder word and a 7x11 block cursor; help ("a key or a word", thin bar cursor), calculator ("a sum, a percentage, a conversion"), git ("type to filter", block cursor sits ON the "t"), torrents find ("what to find", cursor on the "w"), books (cursor between ">" and the empty text). [menus/help, apps/calculator, apps/git, torrents/torrents-find, apps/books]

## Per surface
F13 B  lock/lock, lock/lock-typed: a framed password box with typed squares on the bare ground; the approved scene (lantern and stars dark, sun light, FINAL-*-lock.png) is absent. Kit or lock: B3 runs tools/regress/saver-lock.sh to tell. lock/saver: nothing drawn, saver.log empty (O19's non-shot).
F14 I  quick/dnd, menus/timer: the pointer starts 7 px of fill inside the hairline (measured: dnd hairline x=1502, pointer x=1510; timer 863 / 872) against the launcher's 25 (hairline 832, pointer 859) — crowding the border; same look on menus/record, system/config.
F29 I  menus/timer (dark, row 100): a ground pixel (18,16,15) between the rod's red edge (x=860-861) and the hairline (x=863); launcher and dnd have the hairline right on the red (x=832 after 830-831). The frame is not built one way.
F15 U  apps/calculator-sum: the result "152.4" in a larger size (rule 1: one size); at rest a lone "∅" glyph as the empty state.
F16 I  learning/lessons: the lesson title in bold (rule 1: never bold); "1 %" here, "47%" in notices — one percent format.
F17 B  learning/typing: "how fast you are today, however you type: touch typing will" — the sentence stops mid-phrase (cut, no ellipsis, no wrap); the big keyboard (design-system: "no big keyboard") in a second, larger size.
F18 P  learning/chess: rank and file letters touch the men (a8 "8" into the rook, "a".."h" under the pawns' feet).
F19 I  apps/notes: header "MON 23 NOV" and line "2026-11-23 · Mon" say the date twice in two formats; four accent uses (title, rule, date line, pointer, cursor); v9: notes UI in the one face, here all JetBrains Mono.
F20 I  menus/help: "quick settings (also the face at the bar's right end)" — the bar's right end is the arrow now (leftover of a retired design); "Sleep key" capitalised in a menu.
F21 I  menus/weather, menus/calendar: capitals in menus ("Sharjah", "Mon 23", "Nov 2026", "Mo Tu We") — rule 1: lower case in menus.
F22 I  desktop/terminal-error: '"/nowhere": No such file or directory (os error 2)' — jargon and a capital (S206.3 voice); the ls wrapper's own wording.
F23 I  menus/wallpaper: the picker still lists the anime/old-masters packs and kanji-day as "current · default" (S206.1: one solid colour per theme); light preview is a blank cream rectangle; the dark list shows a row above its group heading (scrolled, heading cut).
F24 I  apps/browser: Firefox's toolbar stays dark in the light theme; a fresh profile opens Proton Pass's onboarding tab; rounded tabs and URL bar, a second (sans) font — the browser chrome is outside the system.
F25 P  quick/quick: the brightness row shows 12 dots at 0 % in the kit (empty pips as dots: per spec) but no value text, while sound says "no output" — check live at a real level.
F26 P  notices/notice: name and body both in ink (v9: body in muted).
F27 P  apps/git: a one-line chooser takes a full-screen tile; same for books and clipboard (large empty windows).
F28 I  apps/btop: box titles with superscript numbers and "menu preset ★" chrome; colours per F10.

## Not judgeable from these sheets (B1 lists, O19)
login, boot, theme switch, workspaces slide, bar states (DND, recording, Steam, sound red, timer), quick "more", lock wrong password and unlock roll, the saver moving, power keycaps, Firefox in use, notes/books in use, a lesson day page, chess mid-game, typing mid-test, downloads/drives/record menus with content, Jellyfin's second line and connect window, torrents' magnet offer.
