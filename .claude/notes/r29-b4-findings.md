# B4 — every sheet judged (lane B, Mon 23 Nov 22:14)
Fable met its limit at 21:57 (back after 02:57, past this row's midnight), so the judgment ran on Opus: three read-only judges at once,
one per group of areas, each measuring its pixel claims on the 1x whole screens with PIL. Sheets: tools/sheets.sh on the tree at
426857c5 (21:57-22:0x), 10 areas, 121 states x 2 themes, none missing; kept in ~/.local/share/r29/b4/sheets (the judges' crops were
scratch). Rules: docs/design-system.md (wins where it and v9-spec disagree), v9-spec §1's six rules, S203.2's rejected list.
Classes: B broken · U ugly · I inconsistent · P polish · KIT (the kit lacks it) · DOC (design-system contradicts itself).
Totals: 107 lines — B 6, U 5, I 44, P 25, KIT 11, DOC 16.

## The same finding seen by two judges (fix once)
- launcher's and calculator's "1/0" answered with itself: G1-02 = G3-01 (B)
- light rods' near-black row and grey ramp under/over every rod (F04): G1-20 = G2-01 (U)
- two cursors in one family (band + pointer vs bare row + rimmed yubi at 6-8 px): G1-06 = G2-02 = G3-06 (F01, F14)
- keycaps in several styles (flat notice tiles, bare footer letters, chords one tile vs split): G1-09 = G2-10 = G3-08 (F08)
- the rod-hairline desk pixel (timer, calendar): G2-05 (F29)
- placeholders and the cursor touching the ghost: G2-07 = G2-14 = G3-10 = G3-11 (F12)
- §1 "no band" vs §3's band; heading on every panel vs the family's none: G1-35 = G2-27 = G2-30 (DOC)

## Order of fixing (broken first)
1. G1-01 launcher shrinks and re-centres while typing · 2. G1-02/G3-01 "1/0" · 3. G3-03 the big keyboard on the typing page ·
4. G3-02 light finger dashes 1.1-2.0 : 1 · 5. G3-04/G3-05 Firefox's tab fill, rounded tabs, fading titles · 6. G1-20/G2-01 light rod ramp ·
then the I lines by how many surfaces they touch (cursor, keycaps, golds G1-04, frame inks G1-03, lock literals G1-05), then P; DOC lines into design-system.md.


## Judge 1 — B4 judge 1 — desktop, launcher, quick, notices, lock (Opus, read-only, Mon 23 Nov 22:1x; shots /dev/shm/r29/sheets-b4, measured at 1x with PIL, crops in /tmp/claude-1000/b4-judge-1)
Classes: B broken · U ugly · I inconsistent · P polish · KIT · DOC. Coordinates are screen pixels; hex is the measured pixel.

G1-01 B  launcher/launcher-query, launcher-sum, launcher-none, launcher-error both: the launcher shrinks and re-centres as you type: top rod's lit row at y 400 (8 rows, rods 400..678), 472 (2 rows, 472..606), 484 (1 row, 484..594): it jumps 84 px up and down per key. §4 "always ten rows tall (it never jumps while you type)", §11 nothing moves unasked.
G1-02 B  launcher/launcher-error both: typing "1/0" offers the answer row "1 / 0" (select ink f8a17a / 713724) with "copy" — the sum echoed back as its own result, Enter would copy it; no word says it cannot be done. §16 errors say what did not happen.
G1-03 I  desktop/* both: the bar's border is `rule` 60281e / b07864, an unfocused window's hairline is 80735b / 343a35 (tiles-3, x=500 y=42 and 1071); §8 calls the bar's border "an unfocused window's" — two inks for one role, glaring in light (rose bar vs slate-green windows).
G1-04 I  desktop, lock, all panels: "gold" in three inks: bar corners e2b540 dark / 986f2d light (desktop x 12..15 y 12..15); lock box corners e2b540 / aa7814; window, panel, notice kanagu c5a56e / e2b540 (= §1 `gold`). The bar's dark corner is the light theme's gold, its light corner the terminal's yellow, the lock's light one a literal. §1 tokens only, v9 rule 3.
G1-05 I  lock/lock, lock-typed, lock-wrong, lock-unroll: literal colours off the palette (tools/build-lock4.py INK): light box fill eee8d2 (no token; light ground e8e3c2, surface ecdfb3), light corners aa7814, light newest square c8401c (light accent is a84222); dark fill 1c1916 is `surface`, §9 says "the windows' ground" (181715). §1 "no literal colour anywhere".
G1-06 I  quick/dnd, sound-up vs launcher/*, quick/quick-*: two selections in one family: launcher/quick a band (242321 / d9d3b1, 214 wide) + a solid 5x9 pointer (859..863 / 1683..1687, no rim); dnd and sound a bare row + a 6x9 rimmed yubi (rim 111314 / f8f3d8, x 1508..1515), no band, 7 px of fill from the hairline (1502) against 26 in the launcher (832 → 859). One cursor per kind (F01, F14).
G1-07 I  notices/level, level-high, level-mute, level-bright, osd-low, level-bright-low both: the level display's icon is vermilion (f47b58 / a84222, x 849..861) while every notice's icon is `muted` (cab596 / 384741); §13 one ink (an icon takes its words' ink), v9 rule 3.
G1-08 I  notices/level*, osd-low (light): the meter's fill is brown-gold 986f2d with e2b540 top and 644b1e foot rows (x 875..944 at 47 %); §4 Meter: light is "Hokusai's indigo (bblue, blue, bteal)". Dark's gold (e2b540/fbe6a0/986f2d) matches §4. Either the light build or §4 is wrong (F07).
G1-09 I  notices/notice-critical, notice-three vs quick/sound: keycaps in two styles: the notice's are flat 21x20 tiles of `edge` 2d251e / dfcc9c, square corners, no frame, no lip (x 1540..1560 y 99..118); the sound panel's m and x are §4 keycaps (frame, corners out, lip). One keycap (F08).
G1-10 I  notices/notice-critical, notice-three both: "dismiss" — §16 lists it under never (the word is `close`).
G1-11 I  quick/quick* vs quick/dnd both: the same thing named twice: the quick row says "quiet", its panel's heading "do not disturb" (§16 one word for one thing).
G1-12 I  quick/brightness, brightness-down vs quick/sound both: sibling panels from the same place built two ways: sound opens with a heading (accent icon, "sound", the waku rule), brightness has no heading, only the instrument (§4 "every part of a panel opens with one").
G1-13 I  quick/dnd both: the values ("notices as they come", "until 22:58", "8:00 tomorrow", "until you turn it off") are `text` e7cfa1 / 122625, the same ink as the names; §4 Row: a value in `muted`.
G1-14 I  quick/quick* both: "wired" (a value, words to read) in `faint` 907e5d / 757e6f; §1 faint "never words to be read", §4 Row value `muted`. "no output" faint is right (absent).
G1-15 I  quick, notices: widths: quick settings 256 (1656..1911), its own sound/brightness/dnd panels 410 (1502..1911), the level display 258 (831..1088), notices 410 (F02). The 256 and 258 are a 2 px near-miss.
G1-16 I  launcher/* vs quick/quick*: two sign sizes in one family: the launcher's own icons are Sumi Icons 12 px (agents 10x12, bluetooth 7x12, dojo 12x12, rows 4..15 of the band) beside 9 px capitals; quick settings' signs are 9x9 (brightness 1697..1705 x 77..85). v9 rule 6 (every sign 9x9).
G1-17 I  launcher/* both: top and bottom air differ: rod's last row 405 → inset 431 = 25 px of paper; last band's foot 649 → bottom rod 673 = 23. Quick settings is 23 / 23 (47→71, 251→275). 2 px off-centre.
G1-18 I  desktop/terminal-error both: '"/nowhere": No such file or directory (os error 2)' — capital, jargon, error code (§16; F22).
G1-19 I  desktop/desktop, lock/lock* vs desktop/tiles-*: "built like a window" in two ways: the bar and the lock box have their corner pixel drawn (desktop (8,8) = 60281e; lock (780,520) = 60281e), a 4-3-2-1 gold stair and no shadow; windows leave the corner out (8,42 = desk) and carry 12 px kanagu and the 2-row shadow (§4 Frame, §9).
G1-20 U  launcher/*, quick/* (light): under the top rod an ink row 122625 then 8e9480, b5b69c, d3d0b2 (launcher x=960 y=405..408; mirrored over the bottom rod 670..672): a near-black line and a grey-green smudge on cream; dark's same rows (111314, 141514, 161514, 161614) vanish (F04).
G1-21 P  launcher/*, quick/* both: the rod's shadow lies over the top kanagu: rows 406..408 of the brass are blended (837762, 796848, a7967a dark; 908656, 8b7935, b7a365 light), so the top fittings read 3 px shorter than the bottom ones.
G1-22 P  notices/notice*, desktop/terminal-notice: the text column sits 2-3 px left of the panels': notice title and body from x 1540/1541 and icon 1520..1531, against the dnd heading's icon 1521..1532 and name 1543 (§4: icon centred in the column at the content's first cell, name from x 24 = 1543).
G1-23 P  notices/* vs desktop/tiles-*, notices/level*: the hairline ink drifts: notices 82745c / 343a33, windows and the level display 80735b / 343a35.
G1-24 P  launcher/launcher (all rows): icons sit 0.5-1 px high: icon middle at band row 9.0-9.5 against the capitals' 10 (e.g. backup icon 489..499 in band 485..505, caps 491..499; disk usage icon 610..618 in band 605).
G1-25 P  launcher/launcher-sum, launcher-error both: "copy" (what Enter does, a word to read) in `faint` 907e5d / 757e6f; §4 the calculator shows it as a key tile.
G1-26 P  desktop/desktop both: the weather sign is `muted` cab596 / 384741 (x 1013..1022) with "-°"; §8 the sky's sign in `accent`, §5 an absent value `faint`. Absent here (no weather in the kit), but the ink is neither rule's.
G1-27 KIT desktop/terminal-selection both: nothing is selected (play-desktop.sh only runs `echo`, never drags): the selection's look is unjudged.
G1-28 KIT desktop/terminal, terminal-selection, terminal-output, workspace-3, tiles-2 (right): the focused terminal shows no cursor: foot.ini blink=yes, shot in the off phase. Same for the lock's empty caret (lock/lock: no accent pixel).
G1-29 KIT lock/lock both: the pointer at (99..112, 100..122) is a stock black/white arrow (000000, ffffff) in both themes, not Sumi-dark / Sumi-light (tools/build-cursors.py); likely the kit's home lacks the cursor theme — check live before calling it B.
G1-30 KIT quick/quick*, brightness*, sound*: brightness 0 % with 12 empty dots and no value (F25), "no output", output/input "none", notices/level-mute 0 % (fed 0 by the script), the bar's "-°".
G1-31 DOC desktop/terminal, quick/*, notices/*: windows, quick settings' rod and notices start at y 42 (as §8 and §3 "bar" say); §3 "window gap" and §12 say the windows' tops on y 38, §6 and §9 say popups and notices on y 38.
G1-32 DOC launcher/*: §4 "a panel 47 cells wide and always ten rows tall", §6 "410 x 302, left hairline on x 755, top on y 389", §3 content row "the launcher (410…)" — the build is the §3 family's 256 (832..1087), 8 rows; the doc says both.
G1-33 DOC desktop/terminal-fetch: §0 says the logo's body 111314 with an e7cfa1 keyline (dark); the shot is the slate 485a58, no keyline, and a rule (60281e / b07864, y 124, x 200..330) under who@where — the owner's S172.4 (ledger r29-note-w2, test_fetch.sh); §0 is stale.
G1-34 DOC notices/notice-critical: §9 prescribes "dismiss" on the critical notice's last line; §16 forbids the word.
G1-35 DOC quick, launcher: §3 the family "no heading", pointer 5x9, a level's 12 pips; §4 Quick settings "the two levels as instruments first" and Heading "every part of a panel opens with one"; §5 yubi 6x9 with a rim. The shots follow §3 in the family and §4/§5 elsewhere (G1-06, G1-12).
G1-36 DOC desktop: §8 the bar's border "`rule` … an unfocused window's" vs §4 the hairline ink (text at 50 % / strong at 84 % → 80735b / 343a35) (G1-03).
G1-37 DOC desktop/terminal*, quick/quick: §1 `faint` "never words to be read" vs §7 the prompt's branch in `faint` (main* 907e5d, approved S155) and v9's network name in faint (G1-14).

## B2 status (findings in these areas)
F01 STILL — quick/dnd, quick/sound-up: no band, rimmed pointer (G1-06).
F02 STILL — quick 256, sound/brightness/dnd 410, level display 258, notices 410 (G1-15).
F03 GONE — notices and the level display carry the hairline and kanagu, rods only while moving: now §4 and §11 say exactly that (notices/notice, level).
F04 STILL — launcher/launcher light y 405..408 (G1-20); §11 now names "3 rows of shadow", the near-black ink row is the part that reads as a smudge.
F05 STILL — quick/sound, quick/dnd: heading with accent icon and studded rule; §4 Heading asks for it, §3 family forbids it (G1-35).
F06 STILL — quick/quick pips, quick/sound instrument meter, notices/level meter.
F07 STILL (light) — notices/level light brown-gold fill; dark gold is §4's (G1-08).
F08 STILL — notices/notice-critical flat caps vs quick/sound framed caps (G1-09).
F09 GONE as orange — desktop/terminal-fetch: the rule is now `rule` ink, owner-approved (G1-33).
F11 STILL — quick/dnd and quick/sound heading icons accent_text (§4 approves), notices/level icon vermilion (not approved, G1-07); dnd's chosen dot is §4's.
F13 GONE — lock/lock, lock-typed: LOCK4's box with squares, as §9 says; lock/saver: the desk's solid colour, as §9 says.
F14 STILL — quick/dnd: hairline 1502, pointer from 1508 (G1-06).
F22 STILL — desktop/terminal-error (G1-18).
F25 STILL (KIT) — quick/quick: brightness dots, no value (G1-30).
F26 GONE — notices/notice: title e7cfa1 / 122625 `text`, body cab596 / 384741 `muted`.
F29 n/a here — launcher, quick, dnd all put the hairline right after the 2 px silk (832, 1656, 1502).

## Passes (no state-specific finding beyond the systemic ones above)
desktop/desktop (bar geometry exact: box 8..1911 x 8..33, boxes at 21/37/53, clock 923..996, date ends 906, sign at 1013, arrow 1889..1898), desktop/tiles-2, tiles-3 (8 px gaps 1182..1189, 553..560), workspace-2, workspace-3, terminal-output, terminal-notice, launcher-over-terminal, workspace-2-fetch; launcher/launcher, launcher-down, launcher-up, launcher-query, launcher-query-down (band 853..1066, pointer centred 861, signs 873, labels 893, cursor 7x11, 24 px pitch, both themes identical); quick/quick, quick-down, quick-up, quick-bottom (band 1677..1890, signs 1697, labels 1717, controls end 1870); notices/notice, notice-long, notice-three (stack 8 apart: 42/144/226), osd-low, level-bright-low, level-high (fire from 80 %: x 997); lock/saver, lock-typed (box 780..1139 x 520..559, squares 10x10 pitch 16 at 915..1004 x 535..544), lock-wrong (first shake step +6), lock-unroll (rod 12 rows with §11's colours, gold ends 8 px).

## Judge 2 — B4 judge 2: menus, system, torrents (Opus, read-only, Mon 23 Nov 22:xx; shots /dev/shm/r29/sheets-b4, 1x measured with PIL; crops in /tmp/claude-1000/b4-judge-2/)
Class: B broken, U ugly, I inconsistent, P polish, KIT (headless kit lacks it), DOC (design-system.md contradicts itself or leaves out an approved thing). x/y are screen pixels. "Hairline" means the panel's left 1 px frame line.

G2-01 U menus/* system/* light: under every top rod a hard near-black line and a grey ramp: power y464..467 = (18,38,37) (142,148,128) (181,182,156) (211,208,178), and under the bottom rod y619..621 = (18,38,37) (157,149,131) (205,197,179). The same rows in dark are (17,19,20)..(22,22,20), which you cannot see. The light theme's first row is the `text` ink and the rest are off-palette greys, not §4's light shadow (umber 43 %, then 19 %). Seen on calendar, timer, drives, downloads, weather, record, help, power, Super+U and config (B2 F04).
G2-02 I menus/timer, menus/record-down, menus/downloads, system/config vs menus/power, system/system: two cursors for one job. The family (power, Super+U) has a band 214 x 21 (36,35,33) / (217,211,177) from hairline+21, and a solid 5 x 9 accent pointer at hairline+27 (x859, hairline 832). The panels have no band and a 6 x 10 yubi with a rim of (17,19,20) at hairline+6..8: timer x870 / 863, record 1654 / 1646, downloads 1693 / 1686, config 725 / 719. That pointer sits in the 16 px pad, 7 px from the frame (B2 F01, F14).
G2-03 I menus/wallpaper vs torrents/torrents vs menus/files-choose: the text screens' cursor edge comes in three sizes. Wallpaper is 2 x 20 (x531..532, y247..266). Torrents is 3 x 20 (x21..23, y155..174, both themes; its files pane x1271..1273). The file chooser is 3 x 17 (x680..682, y290..306). §7 says one `band-edge` glyph, 2 px wide and the line's 20 rows tall.
G2-04 U menus/power, system/system (both themes): the padding of the family menus is uneven. Power has 26 rows of paper between the top rod and the first band (y464..489) but 23 between the last band and the bottom rod (y591..613). Super+U is the same: 26 (y440..465) against 23 (y615..637). v9 §4 says "top and bottom padding 20", and §3 makes it symmetric.
G2-05 I menus/timer, menus/timer-running, menus/calendar (both themes): one desk pixel (16,14,13) sits between the left rod and the hairline: timer at x862 (rod 860..861, hairline 863), timer-running at x842, calendar at x778. The right side has none, and every other panel (record, downloads, drives, weather, power, help, config) puts its hairline straight on the rod. These are the odd-width boxes centred under the bar's middle (B2 F29).
G2-06 I menus/timer-running: the sand bar is gold. Dark is (226,181,64) e2b540, (251,230,160) and (152,111,45); light is (152,111,45), (100,75,30) and (226,181,64). v9 rule 3 says gold is only the frame's corners. B3 removed gold from torrents and books (F07) but not from the timer, and the `sand` that §4 names is not a §1 token.
G2-07 I menus/help, menus/help-down, menus/help-in-terminal: the search inset is a key tile, not the launcher's inset. Its fill is `key` (34,30,26) / (248,243,216) with a 1 px `edge` frame (45,37,30) / (223,204,156) at y144..167. It shows the ghost words "a key or a word" in faint and a 2 px `accent_text` bar at x593..594. §3's inset (shared with the launcher) is `inset` 0e0d0b with no frame, an `accent_lo` rule under it, a 7 x 11 block cursor in `accent` and no placeholder word (B2 F12).
G2-08 I menus/help: "Sleep key" is the only row without a keycap, and it starts with a capital. The same sheet writes "print" and "enter" on keycaps but "(no Print key)" and "(Enter copies)" in the words: two spellings of one key (§16, one word for one thing; §4 keycap).
G2-09 I system/config: the words break §16. It says "notifications" (never shown: the word is `notice`) and "autostart: programs, idle and lock times" (`app`, never `program`). Jargon: "bar look: sizes, spacing (CSS)", "what changed: the copy against the toolkit", "made on first use".
G2-10 I torrents/* footer and menus/files-choose footer: the keys are bare letters ("a add  y copy magnet ...", "space mark") with no tile. §7 Keys and Footer say a key named on a text screen is a tile of whole cells. The GUI panels now share one keycap (B2 F08 for text screens).
G2-11 I torrents/torrents (both themes): the rows do not line up with the tabs. The tabs are at y58, then two empty rows (78, 98), then the list's heading "downloading" at y118 and its first row at y158. The pane beside it puts its heading at y58 and its first fact ("state") at y98. §7 Tabs: tabs, then one row of paper, then the list, and the pane's first line level with the list's first row. Here the pane's first line is level with neither the list's heading nor its first row.
G2-12 P menus/wallpaper, menus/wallpaper-down: the preview is not centred vertically. It is bottom-anchored at y885 with 53 px below it (hairline at y939). Above it: 50 px (rest, top y616, last option ink y565) and 57 px (dark-down, top y623). Left and right are 212 / 212. §7: "centred to the pixel, both ways".
G2-13 P menus/wallpaper light: the selected "solid colour" previews as a frameless 480 x 270 block of (242,234,214) on the panel's (232,227,194), which reads as an empty box. Dark previews (15,12,12) against the desk (16,14,13), so the preview is not exactly the solid colour it shows (B2 F23, what is left of it).
G2-14 P torrents/torrents-find (both themes): the 2 px accent bar at x71..72 sits inside the cell of the ghost's first letter, touching the "w" (its ink starts at x73: 0 px of air). §7: "it stands before a ghost's first letter, never on it".
G2-15 P menus/record: rows 2 and 4 ("whole screen with sound", "a region with sound") share the speaker sign, while rows 1 and 3 show screen and region signs. The icons mix two axes (what is recorded, and whether there is sound). §4: "pictures only where they differ"; §15.3: no two icons alike.
G2-16 P system/config, system/system, torrents/torrents: icons are repeated or split. In config the heading and a row share an icon: look and colours (◐), history and history (branch), help and learn (book). "learn" has one sign in Super+U and the book in config. In torrents the tab "downloads", the heading "downloading" and every downloading row use the same arrow (§15.3).
G2-17 P menus/drives, menus/downloads: absence is "nothing plugged in" and "nothing downloading". §16 says absence uses the ABSENT words (none, offline, not set up, never, not offered).
G2-18 P menus/help: 132 px of air between the widest keycap (⌘⇧print, which ends at x687) and the words column (x819), about 16 cells where §4 asks for 2 or more. The 786 px panel could be about 110 px narrower.
G2-19 P menus/timer-running vs menus/timer: the panel is 40 px wider and moves 20 px left while a timer runs (hairline-to-hairline 194 at rest, 234 running; left rod at x860, then x840), because of the row "cancel the timer".
G2-20 P torrents/torrents-offer: while the cursor is on the clipboard offer, the details pane is empty (only the rail at x1265, so half the window is blank).
G2-21 P torrents/*: a failed row says "no space left on device", the OS's wording. §16 Errors: say what did not happen and what to do.
G2-22 I menus/file-nothing, menus/shrink-nothing: these come up as a notice frame (hairline (130,116,92) on `surface` (28,25,22) with kanagu, no rods), while every menu and panel in this area carries the lacquer rods. v9 rule 4 calls for one frame on every floating panel (B2 F03; the notices' area owns the fix).
G2-23 KIT torrents/torrents-find-empty: 'zqxwv' returns the same 7 debian results ("7 found") because the mock answers anything. The empty-result state is not shown.
G2-24 KIT torrents/torrents, torrents-down: "Tears of Steel" is still "asking the site" (no metadata yet) but its pane shows Night of the Living Dead's files and a pieces cloth. The mock gives every torrent one file list. Check live that a torrent with no metadata shows neither.
G2-25 KIT torrents/torrents-down-up: j j k lands on row 1 (Tears) and not row 2 (Sintel) in both themes, while j j alone lands on row 3. app.py's move(-1) is one row, so a j probably arrived before the list loaded. Re-shoot with a wait.
G2-26 KIT menus/downloads-full, menus/drives, menus/drives-down: three .iso files at rest are not "downloading", so the shot equals menus/downloads, and the kit has no drives. A menu with content is still not judged.
G2-27 DOC §1 (`select`: "NO band — it is the ground itself") and §5 (cursor: "the row bare (no band)") contradict §3 (the family's "band 21 tall ... `band` 242321"). The shots follow both: power and Super+U have the band, the panels do not (G2-02).
G2-28 DOC Super+U is a family menu in §4 and in the shot (256 wide, hairline x832..1087). §7 "The menus' grid" still describes an fzf sheet "88 x 15 cells, 723 x 320 px", with tabs, a 50-column pane and status groups.
G2-29 DOC accent: §4 Heading gives a panel's heading icon `accent_text`, §7 Search line gives the chevron `accent_text`, and §7 Options gives the chosen dot `accent_text`. Against that, v9 rule 3, the calendar paragraph ("one accent, today's") and Torrents ("the cursor's row alone carries it"). menus/calendar shows the flower (244,123,88) and the today seal (235,83,36). torrents-found draws its chevron in text ink, breaking the Search line rule (B2 F11).
G2-30 DOC §4 Heading (waku with brass studs on every panel: calendar, timer, drives, downloads, weather, record, help, config) contradicts v9 §4 ("no heading, no ruled lines") and v9 rule 3 (gold only at the corners). The shots follow design-system (B2 F05).
G2-31 DOC §7 Torrents says the time left takes "its unit a letter: 45 s, 12 m, 3.2 h". §16 says never `m` for time, and the shot writes "5 min" (following §16).
G2-32 DOC §6 says "a menu that pages ... the cursor kept on the key that paged", but §4 Hints says "the cursor never lands there". calendar-next and calendar-prev show no cursor after paging.

## B2 status
F01 STILL: menus/timer, menus/record-down and system/config have the pointer with no band; menus/power and system/system have band and pointer; wallpaper, files and torrents have the edge (G2-02, G2-03).
F02 GONE for the family: power and Super+U are 256 (x832..1087). The panels are sized to their content in whole cells as §4 Panel allows: timer 194, weather 210, drives 218, downloads 226, record 266, calendar 362.
F03 STILL: menus/file-nothing and menus/shrink-nothing have a notice frame with no rods (G2-22).
F04 STILL: menus/power light y464..467 and y619..621, on every rod panel (G2-01).
F05 STILL but approved by design-system §4 (DOC, G2-30): menus/calendar, timer, drives, downloads, weather, record, help; system/config.
F07 GONE for torrents: the meter is (245,236,194) `strong` with edge2 (60,47,34); the pieces are muted (202,181,150). STILL in menus/timer-running's sand bar (G2-06).
F08 GONE among the panels: help, timer, downloads and calendar share one keycap (key (34,30,26), edge2 frame, lip, 17 px tall). STILL on the text screens: torrents footer, files-choose "space mark" (G2-10).
F09 GONE: torrents/torrents and torrents-find have no underline; the tab shown is `strong` and the other tab's icon is faint (144,126,93).
F10 GONE: menus/calendar light, sa/su columns in text (18,38,37); menus/files-choose names in text/strong, no blue.
F11 GONE in torrents (the accent appears only on the cursor's row and the window hairline: scanned every row). STILL on the panels' heading icons in `accent_text`, which design-system approves (G2-29).
F12 STILL in menus/help (G2-07). Torrents-find mostly GONE (the bar is before the ghost now) but it touches the letter (G2-14).
F14 STILL: timer, record, downloads, config pointer 6..8 px from the hairline against the family's 27 (G2-02).
F20 HALF: "the arrow at the bar's right end" GONE; "Sleep key" with a capital S and no keycap STILL (menus/help, G2-08).
F21 GONE: menus/weather "sharjah", "mon 23"; menus/calendar "nov 2026", "mo tu we".
F23 PARTLY: "kanji-day current · default" GONE (now "solid colour current · default"); the row above its heading GONE; the light preview's empty-looking rectangle STILL (G2-13); the old-masters set is still listed (allowed: §16 "wallpaper: the solid desk or a picture").
F29 STILL: timer x862, timer-running x842, calendar x778 (G2-05).

## Passes
These states break no rule beyond the systemic G2-01, G2-04 and the DOC lines:
- menus: power, power-down, power-up, weather, calendar-next, calendar-prev, files-choose-down.
- system: system, system-down, system-tab1, system-tab2, system-tab3, system-tab1-down, system-tab2-down, system-up.
- torrents: torrents-down, torrents-row, torrents-found (kit content aside), torrents-offer-left.

What was measured and holds:
- The family's columns match §3: band x+21..+234, pointer centred on +29, sign at +41, label at +61, rows 24 apart, groups +8.
- Calendar rows are 24 apart, and the today seal is 24 x 24 with its corners left out.
- Every ink is on the palette: text, muted, faint, accent and text_on_select in both themes.
- Dark and light have the same geometry in every state.
- The drop panels' right hairlines are at x1911 and their rods 8 px under the bar.

## Judge 3 — B4 judge 3: apps, learning (Opus, read-only, Mon 23 Nov 22:xx). Shots: /dev/shm/r29/sheets-b4/{dark,light}/{apps,learning}/*.png at 1x, measured with PIL (scratch /tmp/claude-1000/b4-judge-3/). Dark vs light ink masks match pixel for pixel in every state checked (clipboard, books, notes, calculator-sum, asobi, git, yazi-down, lessons-page, lessons-down); the only differences are the light shadow, nvim's statusline band (G3-17), the chess squares and the kit's random typing words.
G3-01 B apps/calculator-error both: "1/0" is answered: the answer row (y 480-498) draws "1 / 0" in display size with the "enter copy" key tile (x 1064-1111) offered. There is no failed state. Breaks §5 failed (✘ accent_text in the icon column, words in text) and §4 calculator (the answer's row is for an answer).
G3-02 B learning/typing light: the finger dashes under the keys sit on ground e8e3c2 at 1.14:1 (b5ddcc), 1.27 (fcbf68), 1.43 (77ccd1), 1.81 (c4a56d) and 2.01 (f47f66). In dark they reach 6.9-12.2. Breaks §1's 3:1 floor for marks.
G3-03 B learning/typing both: the course page draws the big keyboard without Ctrl+B: 5 rows of 36 px keys at y 607-802, x 650-1258, labels at x2 (28 px) in muted. The typing block in typing-mid is also x2 (glyph rows 497-520, 24 px). Breaks §0 ("no big keyboard"; Ctrl+B gives a faint edge2 outline board), rule 1 / §2 (one size; x2 is listed only for splash, GRUB, installer and the calculator's answer). F17's keyboard half is still there.
G3-04 B apps/browser, browser-page: userChrome.css's --tab-selected-bgcolor is not applied. The selected tab fill is 3b3a38 in dark (the file says 1c1916) and ebe7cb in light (the file says ecdfb3), both off palette. Breaks §1 tokens only.
G3-05 U apps/browser*: the tabs are pills, the URL field is rounded, and the tab title fades out mid-word ("Thank you for installing P", the P faded). We ship a userChrome.css, so the radius is ours to square. Breaks rule 4 (square corners) and S203.2 (rounded corners, fading, truncation).
G3-06 I cursor, both themes, four styles across my areas:
  - a 2 px edge 24 px inside the hairline: clipboard x531, books 580, git 32, asobi 771, chess 1142;
  - a 3 px edge: yazi x 271-273 (yazi, yazi-down);
  - a 5 px chevron replacing the row's icon: typing course, x 668-672;
  - colour only, with no edge or pointer: lessons room, lessons-down.
  Breaks §7 Cursor (one 2 px band-edge glyph). F01 is still there.
G3-07 I cursor-row inks, both themes:
  - Values and key letters turn text_on_select (f8a17a / 713724) in yazi (size and age "4 54 min" at x 780-960) and the lessons room (key "s"/"r", value "3 due"). Chess, git and asobi keep values muted (cab596 / 384741).
  - The row's icon is recoloured in yazi, chess, lessons and typing, but stays muted (cab596) in clipboard, git and asobi.
  Breaks §7 Cursor: "the words text_on_select, every other ink its own".
G3-08 I keys, both themes, several styles:
  - Bare words in footers: lessons room "enter open  q close", lesson page "enter run it  s answer", and the room's bare faint key letters at x 652.
  - Tiles in footers: chess "[enter] open [tab] next [esc] close".
  - A chord as one tile with "+" inside: clipboard and books ("[ctrl+d]").
  - A chord as separate tiles: the lesson text ("[super] [enter]") and the calculator ("[ctrl] [u]", 2 px apart).
  Breaks §7 Footer/Keys (the key a tile) and the one keycap of F08. F08 is still there.
G3-09 I apps/clipboard, clipboard-query, clipboard-none both: the hints are not on the last line. They sit at y 588-605, with the preview at 616-642 and 196 px of empty window under it down to the hairline at 839. In clipboard-none the hints float with 233 px of nothing under them. Breaks §7 Footer (last line).
G3-10 I search-line cursor, both themes, three behaviours:
  - git: a 2 px bar at x 81-82 touching the ghost's "t", whose ink starts at x 83 (0 px air).
  - books: the bar at x 580-581 and the ghost pushed one cell right (x 591, against the names' column at x 581 in clipboard).
  - clipboard and clipboard-query: no cursor at all.
  Breaks §7 (the cursor stands before the ghost's first letter, never on it; the ghost sits at the names' column).
G3-11 I placeholders, both themes:
  - git "type to filter" and calculator "a sum, a percentage, a conversion" are placeholder words, which v9's inset and the launcher (§3) refuse.
  - clipboard's ghost "newest first" names an order, not what the list holds (§7 Search line).
  - books' ghost "none in ~/books yet — ctrl+a adds some" repeats its own footer key.
  F12 is still there.
G3-12 I apps/yazi, yazi-down both: the folder you are in, in the parent column, gets strong words (f5ecc2 / 121b1b) but no band (row x 20-265: ground, ink and the rail only). Breaks §7 Files ("a band of edge, its words strong").
G3-13 I apps/yazi* both: sizes in "KB" ("3.6 KB", "19 KB") against §16's kB. The footer dates use capitals ("23 Nov 21:04", "19 Nov 17:07") against §2 (lower case).
G3-14 I learning/chess-move, chess-moves both: the course text is lower case throughout ("sixty-four squares. the files run up the board…", "white sits at the bottom.", "find each square as it is named…"). Breaks §16 (the chess course is reading material: sentences, first word capitalised; the lessons do this).
G3-15 I learning/chess-moves both: the input line is marked by a magnifier icon in accent_text (f47b58 / a84222, x≈1150) instead of a chevron. Breaks §7 Chess ("the input's chevron") and the Search line.
G3-16 I apps/nvim, nvim-insert both:
  - The INSERT tile is asagi (82c1b4 / 00726a), the modified mark ✎ is yellow (e2b540 / 986f2d), and the NORMAL tile is an accent fill.
  - With the accent headings, the cursor and the line number that makes five accent uses on one surface.
  Breaks rule 3; asagi means "asking for you" (§1). Source: colorscheme.lua:74 tile("Insert", p.teal), tile("Visual", p.yellow).
G3-17 I apps/nvim*: one part takes a different token in each theme:
  - Statusline: dark 221e1a (key, invisible on ground), light dfcc9c (edge, a visible tan band).
  - Cursorline: dark 2d251e (edge = ansi0), light ecdfb3 (surface, though §1's light ansi0 is e2cfa0).
  Breaks §15.9 (the parts identical in both moods).
G3-18 I apps/btop both: the gradient meters interpolate inks that are not in the palette (dark c3b966 e68332 e59036 b9bb71, light 24725c a15427 2d7258 238377). The superscript box numbers "¹cpu" and the "menu preset ★" chrome stay. Breaks §1 (tokens only); F10 (btop) and F28 are still there.
G3-19 I apps/notes, notes-typed both: the heading's accent rule runs x 840-1259 while the ruled lines run x 860-1278. It starts 20 px left of the page's rules and ends 19 px short of them. Breaks §7 The page ("an accent rule under the whole row") and alignment.
G3-20 I apps/notes* both: the day line "2026-11-23 · Mon" sits under the heading "MON 23 NOV": the date twice in two formats, plus a capitalised weekday. Breaks §7 ("a day's line shows its date alone, faint"). F19's date half is still there.
G3-21 U learning/chess, chess-move, chess-moves both: the board is not centred in its window. Its frame (y 62-1023) is 19 px under the top hairline (y 42) and 47 px over the bottom one (y 1071). Horizontally it is 149 px from the left hairline (x 158) and 22 px from the pane. Breaks §15.1 (every gap measured, centred).
G3-22 I learning/lessons, lessons-down both: the room's icon column mixes sizes. Badges is a 6×8 star at x 703 while the others start at x 705; first tour is 14×16; progress is 12×9; the rest are 12×10-12. Breaks §15.3 (12 px beside words, on one axis).
G3-23 I learning/typing* both: the board's inks are one step off their tokens:
  - keys 3d2d21 (edge2 is 3c2f22);
  - labels c9b596 (muted is cab596), light 38473f (384741) and d6bc8c (d7bc8c);
  - dashes fcbf68, 77ccd1 and b5ddcc (paper_* are fdbf68, 78cdd0 and b5decc).
  Two dash inks are no token at all: f47f66, and c4a56d (about gold, which §1 keeps out of the UI). Breaks §1 tokens only.
G3-24 P apps/calculator, calculator-sum both: the hints leave 4 px between keycap and word ("u" ends at x 827, "clear" starts at 832). The answer row leaves 5 px ("enter" ends at 1111, "copy" starts at 1117). The hint groups are 17 px apart, not two cells (16). Breaks §4 Hints.
G3-25 P apps/git-down, clipboard-none, books-none both: a filter that finds nothing leaves an empty list with only the count. The count also takes two forms for one list: books "0", books-none "0/0". Breaks §7 ("nothing matches" in faint where a row's name would stand).
G3-26 P apps/git, clipboard, books both: one-line choosers in large windows. git is full screen (1903×1029) for one row; clipboard and books are 906×566 for 0-3 rows; books' right pane (x 1015-1411) stays blank when there are no books. F27 is still there.
G3-27 P apps/nvim both: wrap=false (configs/home/.config/nvim/lua/config/options.lua:14) cuts line 1 mid-word at the window edge ("style="image-rende", x≈1890). Links take bblue a7d4e4 in dark but blue 006eb8 in light: one role, two tokens. Breaks the no-truncation rule and §15.9.
G3-28 P learning/lessons, lessons-down both: the "start" row's value repeats the today frame's title just above it ("The first thing the machine says for you" at y≈210 and y 258). Breaks §15.12 (take it away).
G3-29 P learning/lessons-page, lessons-exercise both: an inline keycap leaves a blank cell before the punctuation that follows ("press [enter] ." and "[enter] :"). The tile's cells read as a space.
G3-30 P learning/typing, typing-mid both: the content is 5 px off centre: 102 px of air on the left and 113 px on the right (content x 650-1258, inner 548-1371).
G3-31 P learning/typing, lessons both: percentages are "0 %" and "1 %" in value slots, while the level notice writes "47%". Breaks §16 (joined in a slot). F16's percent half is still there.
G3-32 P apps/browser-page both: about: pages keep Firefox's own ground, 131215 in dark and f7f6fb in light, off palette. This is third-party content, the lowest priority.
G3-33 KIT apps/browser both: the fresh profile opens Proton Pass's onboarding tab. In light it stalls at "Loading Proton Account…" with the status "Transferring data from account.proton.me..." (no network). The onboarding tab itself is a first-run product fault (n09 handed it to lane A); F24 is still there for this.
G3-34 KIT apps/books-down, books-open: identical to books because the kit has no books, so F07 (the books meter without gold) cannot be judged here.
G3-35 KIT learning/typing-mid, typing-errors: random words and keys per run (they differ between themes), 0 wpm, 0 %/5 %. Every typed word carries the mistake line, so text vs muted for typed vs untyped cannot be judged (the block measures only c9b596 and the accent).
G3-36 DOC §7 lessons room says "the lesson's name `strong` bold", which contradicts §2 and rule 1 (never bold). The shot draws it regular, which is right.
G3-37 DOC §7's window padding (fill at x 17, column 0 at x 25, icons at x 33) dates from the 8 px cell. With 10 px cells the measured offsets from the hairline are: edge +24, icon +48, name +74 (clipboard: hairline 507, 531, 555, 581; git and asobi the same).
G3-38 DOC the chess inks are in no §1 table, although §1 says "colours only from these tokens": dark 261616/998c7c with frame 7f725b, light a3b2bf/f2edcc with frame 333a35, and the e4 target dot 4f423d/c1c9c4. §0 does not describe the target dot (chess-move, y 543-663).

## B2 status (F-numbers in apps/learning)
F01 STILL: yazi's 3 px edge, typing's chevron, the lessons room colour-only (G3-06). Clipboard, books, git, asobi and chess are unified on the 2 px edge.
F07 not judgeable: no books in the kit (books-down, G3-34).
F08 STILL: learning/lessons-page footer bare, apps/clipboard one-tile chords, calculator split chords (G3-08).
F09 GONE: typing "course" tab and chess "today" tab have no underline (only the hairline's accent in the tab rows). Notes' accent rule under the heading is now approved by §7 The page.
F10 GONE in yazi (folders strong f5ecc2/121b1b, no blue).
F10 STILL in btop (gradients, G3-18) and in the typing board (G3-23).
F10 nvim: blue and green are still visible, but they are §1's terminal 16 tokens. The light chess blue-grey is approved by §0 ("a soft indigo-grey") but missing from §1 (G3-38).
F11 GONE for the lessons room: row icons muted at rest; accent only on the heading icon and the seals.
F12 STILL: apps/git "type to filter" (cursor touching the t), apps/calculator placeholder (G3-10, G3-11).
F15 GONE as a fault: calculator-sum's 28 px answer and its faint slashed 0 at rest are approved by §2/§4.
F16 bold GONE: the lessons room name is regular. Percent STILL ("1 %", G3-31).
F17 sentence GONE: "how fast you type today: touch typing will pass it." is whole. Big keyboard STILL (learning/typing, G3-03).
F18 GONE: learning/chess coordinates sit clear of the men (a1, b1, c1, a2 zoomed at 4x).
F19 STILL: the date twice (apps/notes, G3-20). The day line is now faint (accent uses reduced). One face is approved by §7 (a terminal page).
F24 split:
  - GONE: the light toolbar is cream (e8e3c2 / ecdfb3). The sans face is approved by §2 (other people's apps).
  - STILL: rounded tabs and URL field, the fading title (G3-05), the selected tab off palette (G3-04), the Proton tab (G3-33).
F27 STILL: apps/git, clipboard, books (G3-26).
F28 STILL: apps/btop (G3-18).

## Passes
Clean: apps/asobi (dark, light). Clean apart from the systemic G3-07 and G3-08: apps/calculator-sum, apps/clipboard-down.
