# Fedokawaii — the design system

One visual language for everything the desktop draws: the bar, the panels and menus, the
launcher, the terminal screens, the windows, the notices, the level display, the lock and login
screens, the screensaver, the boot, and the lessons. This file is the single truth: a surface is
built from the parts below and nothing else, every number it uses is written here, and a change
of design is made here first, then in the code (`tests/static/test_design_doc.sh` reads the
numbers back against the configs of every surface already rebuilt to it, §14).
The sections keep their numbers (scripts cite them: §7 is "text screens" wherever it is named).
Where a surface and this file disagree, the surface is wrong: it is changed to what is written here.

## 0. The world: two moods

Not one design recoloured — two places, each with its own light, art and character. The parts,
the grid and the motion are shared; the mood decides the inks, the art and the story.

| | 鬼 dark — the dungeon | 天 light — the temple |
|---|---|---|
| ground | sumi ink on stone: Wada's Black, warmed with Vandyke Brown | paper in daylight: Sulpher Yellow, cooled with Neutral Gray |
| words | parchment: Ecru → Ivory Buff → Sulpher Yellow | ink: Deep Slate Green → Black |
| the seal (vermilion) | Jasper Red | Brick Red (a softer, older red) |
| fire and metal | torchlight: Apricot Orange; old brass: Isabella | gold leaf: Yellow Ocher |
| lit | a cold teal: Venice Green toward Ecru | a deep porcelain teal |
| art (the heads and the saver are engraved paintings, everything else stays pixel art) | an engraved Hannya, carved war in a torch-lit hall | Schongauer's angel in an indigo wash over Hokusai's kind of sea |
| the desk (S206.1, his numbers, 23 Nov 2026: `DESK` in `tools/build-themes.py`, `C_DESK` in colors.sh) | one solid colour under everything — the wallpaper's default, the lock, the screensaver, the login: `100e0d` (16, 14, 13), the lock's warm black, a step under the windows' ground; nothing on it | `f1ebd7` (241, 235, 215), the cream, a step lighter than the windows |
| the lock (his card, S239, S241.1; §9; `tools/build-lock4.py`) | the desk's solid colour; his card face down (its red and gold back), the box under it frame A with no fill, a dot a key | the same on the day's desk, the card's rim a 1 px `hair` line there (S245.1) |
| asleep (the screensaver) | the lock's ground alone, still | the same |
| the ISO's castle (tools/build-lockmap.py, props in art/lockmap.txt: 640 × 360, `dark/lock-map-shiro.png`; the boot menu's art, tools/build-iso-art.py) | shiro, the castle at night, its catacombs under the hill | — |
| the typing lesson (no hands, no big keyboard) | one calm block: typed text in `text`, untyped `muted` (9.0:1), a mistake a thin `accent` line under it, a steady 1-pixel-of-the-grid caret; under it ten ring dots in an arc, the next key's finger filled `accent`, its key-cap over it after 0.9 s without a key (the one keycap, §7 Keys: no fill, frame, lip and letter `muted`); no board and no progress page (S234.4: no metric on screen) | the same, untyped `muted` (7.5:1) |
| the chess board and men (retro pixel men, the board in our colours, no wood; `art/chess-men.txt` → `tools/build-chess-men.py`, inks `tools/build-chess-inks.py`) | flat squares: black urushi and a muted stone; men drawn on a 20 × 20 grid, doubled to the board's 40: a 1 px outline, three tones lit from the top left (bone; iron with a grey edge); one hairline frame, no shadow; coordinates in Sumi UI at its one size (1 ×) on the squares' bottom line, the rank bottom left, the file bottom right, in the four grid columns every man leaves free (no man touches them, F18), the other square's ink at 3 : 1; the last move a 24 % accent wash, the picked-up man an art pixel's accent line, the keyboard's place its corners (deep lacquer on stone, where the accent is 1.1 : 1) | washi and a soft indigo-grey; porcelain and indigo-ink men; coordinates toward the text at 3 : 1 |
| the head (the browser's new tab: the bar's skull, art/icons.txt `@skull`) | the skull (classic, filled, its sockets holes), `accent_text` | the same skull in the light's `accent_text` |

Both quotes are proverbs about keeping words in — the right thing to read where a password is
typed (sources: kotobank — デジタル大辞泉, 精選版 日本国語大辞典; the earliest uses 1252 and 1729).

## 1. Palette (tools/wada-palette.py → tools/build-themes.py → themes/{dark,light}/*)

Every colour is one of Sanzo Wada's (*A Dictionary of Color Combinations*, 1933–34; the data:
github.com/mattdesl/dictionary-of-colour-combinations) or a stated mix of two in OKLab, chosen
in `tools/wada-palette.py` and nowhere else. Colours come only from these tokens; no literal
colour anywhere, in either mood. (`--doc` prints the hex columns of this table.)

| token | dark 鬼 | light 天 | role |
|---|---|---|---|
| `ground` | `181715` Black → Vandyke Brown 0.13 | `e8e3c2` Sulpher Yellow → Neutral Gray 0.2 | the screens' ground: terminals, panels, menus, the launcher — all at kawa-glass's see-through (0.99) |
| `surface` | `1c1916` Black → Vandyke Brown 0.2 | `ecdfb3` Sulpher Yellow → Isabella Color 0.18 | a solid ground: notices, the level display, tooltips |
| `view` | `1c1916` | `f7f1d1` Sulpher Yellow → White 0.25 | a toolkit's list or canvas ground (GTK views) |
| `key` | `221e1a` Black → Pale Raw Umber 0.2 | `f8f3d8` Sulpher Yellow → White 0.35 | a tile's or key's fill at rest |
| `edge` | `2d251e` Black → Pale Raw Umber 0.32 | `dfcc9c` Sulpher Yellow → Isabella Color 0.45 | a tile's or key's 1 px frame at rest; an unlit meter segment; the terminal's black |
| `edge2` | `3c2f22` Black → Pale Raw Umber 0.48 | `d7bc8c` Sulpher Yellow → Maple 0.62 | a heading's rule (§4, §7) |
| `hi` | `4a3826` Black → Pale Raw Umber 0.62 | `ffffff` White | pixel art's light ink (stone, paper, the files' and drives' pictures) |
| `lo` | `111314` Black | `96865e` Isabella Color → Deep Slate Green 0.25 | pixel art's shadow ink; the screensaver's dark (dark) |
| `faint` | `bea881` Light Brownish Olive → Ecru 0.25, lifted toward text 0.534 (S225.15) | `3b4a44` 122625 → e8e3c2 0.5, lifted toward text 0.563 (S225.15) | what is not there yet ("none"), not to be chosen now (an item off, the field's ghost), an empty workspace's numeral — never words to be read |
| `muted` | `d6bf9a` Ecru → Ivory Buff 0.2, lifted toward text 0.4 (S225.15) | `293936` 122625 → e8e3c2 0.2, lifted toward text 0.399 (S225.15) | secondary words: values, a key's action, the layout's mark — 7 : 1 on every ground, as every word |
| `text` | `ead5a8` Ecru → Ivory Buff 0.9, lifted toward strong 0.2 (S225.15) | `122625` Deep Slate Green → Black 0.3 | names, rows, body |
| `strong` | `f5ecc2` Sulpher Yellow | `121b1b` Deep Slate Green → Black 0.7 | a heading's name, a notice's title, the time, a state that is on |
| `accent` | `eb5324` Jasper Red | `a84222` Brick Red | vermilion fill: the bar's end tiles, the workspace stamp, the focused window's hairline |
| `accent_hi` | `f47b58` Jasper Red → White 0.2 | `cb6336` Brick Red → Apricot Orange 0.45 | vermilion lit: a vermilion tile under the pointer, a key held down |
| `accent_lo` | `82241f` Vandyke Red | `953321` Brick Red → Vandyke Red 0.5 | dim vermilion: an unlit segment on a vermilion fill |
| `accent_text` | `f88f70` Jasper Red → White 0.2, lifted toward White 0.138 (S225.15) | `733421` Brick Red, lifted toward Black 0.324 (S225.15) | vermilion ink: US, a failure's mark — never words to be read (no red on sumi reaches Lc 60: the words beside the mark are `text`) |
| `text_on_accent` | `111314` | `f8f3d8` | ink on vermilion |
| `select` | `242321` the band (design v9) | `d9d3b1` the band (design v9) | what is selected, everywhere (S233): the panels' band, under a terminal list's chosen row too (foot's 24); its words `text_on_select`, the pointer `select_edge` |
| `select_hi` | `46271d` 181715 → Jasper Red 0.24 | `dcbd9b` e8e3c2 → Brick Red 0.24 | … held down by the pointer: 24 % |
| `select_edge` | `eb5324` | `a84222` | … the one pointer in the cursor's band (the panels; a terminal list: U+FF011 in slot 16): the seal's red |
| `text_on_select` | `f8a17a` f47b58 → f5ecc2 0.32 | `5f3223` a84222 → 121b1b 0.47 | … the name and picture of what is selected: a vermilion lifted to ≥ 7 : 1 on every ground and on the band (APCA Lc 60) |
| `lacquer` | `82241f` Vandyke Red | `82241f` Vandyke Red | the lacquer (漆), one in both moods: no longer a selection (S233: GTK, Qt, Firefox select on the band like every list) — only the words selected in the lock's own field |
| `text_on_lacquer` | `f5ecc2` | `f8f3d8` | every ink on the lacquer |
| `asagi` | `82c1b4` Venice Green → Ecru 0.25 | `00726a` Light Porcelain Green → Dusky Green 0.45 | lit: a bar tile under the pointer or open; something asking for you |
| `flame` | `f68c50` Apricot Orange | `a84222` Brick Red | fire: the torches and lanterns, a lantern's halo |
| `gold` | `c5a56e` Isabella Color | `e2b540` Yellow Ocher | metal and leaf in art only (rod caps, a halo, a demon's eyes, the torches' brass) — never words |
| `lit` | `ead5a8` | `122625` | an inverted chip's fill: the editor's selection, a TUI's marked items |
| `lit_text` | `181715` | `f8f3d8` | ink on `lit` |
| `paper_folder` | `fdbf68` Cream Yellow | `fdbf68` Cream Yellow | a finger's colour in the typing game (Wada's combination #300, the same in both moods) |
| `paper_git` | `b5decc` Turquoise Green | `b5decc` Turquoise Green | a finger's colour in the typing game |
| `paper_time` | `78cdd0` Calamine Blue | `78cdd0` Calamine Blue | a finger's colour in the typing game |
| `tile` | `25201a` | `f9f5de` | the bar's paper (§8) |

The 16 terminal colours (foot, the console, every TUI) come from the same families; `ansi0` is
`edge` (the light mood's a step lighter, `e2cfa0`: the band behind a selected line, below), `ansi7`
`text`, `ansi8` `muted`, `ansi15` `strong`:

| token | dark 鬼 | light 天 | token | dark 鬼 | light 天 |
|---|---|---|---|---|---|
| `red` | `eb5324` | `a84222` | `bred` | `f58e84` | `82241f` |
| `green` | `8fa071` | `437742` | `bgreen` | `96d1aa` | `1a7444` |
| `yellow` | `e2b540` | `986f2d` | `byellow` | `fbe6a0` | `644b1e` |
| `blue` | `97acc8` | `006eb8` | `bblue` | `a7d4e4` | `005b8d` |
| `purple` | `9a72aa` | `66629c` | `bpurple` | `b5b1d8` | `4f4086` |
| `teal` | `00978d` | `004f46` | `bteal` | `62c6bf` | `064f6e` |

**Every word 7 : 1** (S206.3b, the owner's "excellent readability"; S225.15, 8 Dec 2026: "7:1 text contrast"):
`strong`, `text`, `muted`, `faint`, `accent_text` and the selected and inverted inks reach the WCAG 2 ratio 7 : 1 on
every ground words stand on, in both moods — SC 1.4.6, Contrast (Enhanced), w3.org/TR/WCAG22 (read 23 Nov 2026); 14 px
is not its "large-scale text" (18 pt, about 24 px). `faint` (what is not there yet, the bar's date) and `accent_text`
(the vermilion's words: the bar's PM) were lifted to it along their own lines (tools/wada-palette.py, S225.15); the
light `muted` with them, to 9 : 1, so faint, muted and text stay three steps. The marks (`asagi`, ink on the seal)
keep 3 : 1 and carry no words to read. Measured twice: `tools/contrast.py` on the files (the table
below, tests/static/test_contrast.sh), and by the WCAG 2 ratio on the surfaces as drawn (every pixel
of a word ink against the real ground beside it; 23 Nov: 258 shots, 37 pairs, none under its floor).

Contrast — by APCA first (APCA-W3 0.0.98G, its Lc: light words on a dark ground read weaker than
the WCAG 2 ratio says, so the dark mood is set by Lc), and the WCAG 2 ratio beside it. Each role
has APCA's level for what it carries, on every ground words stand on (the panels', a solid
surface, a key's fill, the bar's tile): `text` and `strong` Lc ≥ 75 (words read at length),
`muted` ≥ 60 (a label, a value), `accent_text` ≥ 45 (an icon, a mark, a large glyph), `faint` ≥ 30
(words only spotted: "none", "off") — floors the 7 : 1 above now clears everywhere. The band a TUI lays behind a selected line or a changed word —
the terminal's black, `ansi0` — carries that row's own words (`text`, `strong` ≥ 75 on it), never
muted or faint ones; in the light mood it is a step lighter than the frames' `edge` for that
(Sulpher Yellow → Isabella Color 0.4, `e2cfa0`: text 75.6 on it, 73.9 on edge). Sources:
docs/notes/design-research.md rule 14 (APCA in a Nutshell). APCA ties Lc 75 to 16 px at weight
500 or 14 px at 700; we hold 14 px Sumi UI at regular weight to it because a pixel face draws every
stem one whole pixel at full coverage, with no smoothing to thin it — it reads as a heavier weight
does.

The steps, so the order reads at a glance: each word ink ≥ 12 Lc below the one above it on the
ground (15 until S225.15 put faint at 7 : 1: four inks between Lc 56 and the cream leave 12 or 13 each) — dark:
strong 94 · text 81 · muted 69 · faint 56; light: text 86 · muted 81 · faint 74, with
`strong` (87) above `text` by its hue and its place (both are ink on paper, near black: no darker
ink is left), never by lightness; the light's `muted` sits 10 under `text`, not 15: 7 : 1 for every word
leaves no more room under near-black ink on paper (S206.3b wins), and its green-grey hue keeps the
two apart. The terminal's 7 and 8 (`text`, `muted`) keep the same step: 15 (dark), 10 (light).

Vermilion is a mark's ink, never a reading one — no red on sumi reaches Lc 60: an icon, a mark, a
seal, a short value that needs you (the bar's memory when high, a running timer's digits, "1 to
fix", "due"), a link (one word or two to follow, underlined by the toolkit). Words to be read — a
failure, a message, a sentence — are `text` (or `strong`), with a vermilion ✘ or icon before them
(lib/common.sh's rows, verify, the lock's message in `strong`, Neovim's diagnostics: the sign and
the underline in the severity's ink, the message `muted` at the line's end, `text` in the float).
`accent_text` is `accent_hi` in the dark mood: Jasper Red toward white (the seal's own hue, lit),
Lc ≥ 47 on every ground.

The art's three tones besides the roles — `art_umber`
(`65583f`, Light Brownish Olive → Black 0.22), `art_olive` (`9a8767`, Light Brownish Olive → Ecru
0.4), `art_kinari` (`d4bf9a`, Ecru → Ivory Buff 0.45): the dark ramp's even steps between the stone
and the cream; never words.

Lc · ratio:

| on | faint | muted | text | strong | accent_text | asagi |
|---|---|---|---|---|---|---|
| dark `ground` | 56 · 7.8 | 69 · 10.0 | 81 · 12.4 | 94 · 15.1 | 56 · 7.8 | 61 · 8.7 |
| dark `key` | 55 · 7.2 | 68 · 9.3 | 80 · 11.5 | 93 · 13.9 | 55 · 7.2 | 60 · 8.1 |
| dark `tile` | 54 · 7.0 | 68 · 9.1 | 80 · 11.2 | 93 · 13.6 | 55 · 7.0 | 60 · 7.9 |
| light `ground` | 74 · 7.2 | 81 · 9.3 | 86 · 12.2 | 87 · 13.5 | 74 · 7.2 | 61 · 4.5 |
| light `key` | 84 · 8.4 | 90 · 10.9 | 95 · 14.1 | 97 · 15.7 | 84 · 8.4 | 71 · 5.2 |
| light `tile` | 85 · 8.5 | 91 · 11.0 | 96 · 14.4 | 98 · 16.0 | 85 · 8.5 | 72 · 5.3 |

Ink on vermilion (`text_on_accent` on `accent`): 5.1 dark, 5.4 light — a mark's (the bar's seal), never
a row's. What is selected stands on the band (`select`, S233: the panels' and every terminal list's): its words and picture `text_on_select`, ≥ 7 : 1 (on the band 8.7 dark,
7.1 light; the toolkits, GTK and Qt, the same pair): `tools/contrast.py` measures every selected and highlighted state of every surface from
the files the desktop ships (words ≥ 7, icons and matched letters ≥ 4.5, a large glyph or a
meter's level or a shape ≥ 3) — and by APCA (`--apca`: the roles above, the selected states at Lc 60 for
words and 45 for marks; the workspace seal's black numeral is measured and kept by the owner's
word, Lc 41 dark, 24 light) — and tests/static/test_contrast.sh fails under any of them.

## 2. Type

| face | built from | licence | size | cell | line | where |
|---|---|---|---|---|---|---|
| **Sumi UI** | JF Dot 東雲 Shinonome Gothic 14, the regular weight, repaired; Latin Extended-A composed from its own letters; Cozette 1.30.0 for Greek, Cyrillic and the rarer signs (`tools/build-fonts.py`) | public domain + MIT | 14 px | 7 px a letter, 14 a kanji or kana | 20 (a row) | the bar, panels, menus, the launcher, notices, the level display, lock, login, saver, boot |
| **Sumi Term** | JetBrains Mono Nerd Font 3.5.1, regular (JetBrains Mono's letters, the Nerd Fonts symbols; his pick, S157.2) | OFL 1.1 | 16 px | 10 × 20 | 20 | foot: every terminal screen, the TUIs, Neovim |
| **Sumi Icons** | ours: `art/icons.txt` → `tools/build-icons.py` | ours | Sumi UI's grid | — | — | beside Sumi UI |
| **Sumi Icons Term** | the same drawings, pixel for pixel, centred in two cells | ours | — | 16 × 20 | — | beside Sumi Term |

**Sumi UI's em** (14 rows, 0–13; the baseline under row 11):

| rows | what |
|---|---|
| 0–13 | kanji and kana (a column of air at their left) |
| 2–11 | capitals, digits, ascenders (10 rows) |
| 5–11 | the x-height (7 rows) |
| 12–13 | descenders |
| 7 | the minus — and every rule drawn beside words (§4) |

- The face is drawn in 1 px strokes, both ways; nothing is ever drawn heavier beside it (icons
  too, §13), and nothing smears it: no antialiasing, no hinting, no synthetic bold
  (`configs/setup/60-fedokawaii-pixel.conf`). Its repair: no pair of letters touches (0 of the 8836
  ASCII pairs), every kana and kanji keeps a column of air; the JIS signs it draws the old way
  (`\` `~` both quotes and the grave accent) are redrawn the Western way; the desktop's signs
  and the common punctuation (‘ ’ “ ” – — … • → ◆ ● ✓ ° ± × ÷ € …) are drawn on its grid in
  `art/signs.txt`; Latin Extended-A (ā č ę ł ő ř ş ž) is composed from its own letters and
  accents; Greek, Cyrillic and the rarer signs are Cozette's 6 × 13 drawings on its baseline
  (their capitals 8 rows); Arabic comes from Noto Kufi Arabic through the toolkit.
- **One size** for words. Hierarchy by ink and place, never by size.
- **The legibility floor** (Legge & Bigelow, *Does print size matter for reading?*, Journal of
  Vision 11(5):8, 2011: fluent reading needs an x-height of about 0.2° or more; angle = 57.3 ×
  size ÷ distance). On this 24-inch 1080p panel (EDID 53 × 30 cm: 0.275 mm a pixel), at a desk's
  50–60 cm (his own distance is not measured — no one can measure it from here; both ends are
  stated): Sumi UI's 7-row x-height, 1.92 mm, is 0.22° at 50 cm, 0.20° at 55 cm, 0.18° at 60 cm;
  Sumi Term's 8.7 px (1115/2048 em at 16 px), 2.39 mm, is 0.27° / 0.25° / 0.23°. So **14 px is
  the floor for words** — nothing is ever set smaller (no "small print", no smaller second size);
  what is read at length (help, the Learn pieces, a notice's body over two lines) is set in Sumi
  Term or stays at 14 px; and a desk farther than 55 cm calls for the next whole step of Sumi UI
  (×2 is display only, so that step is a larger face, chosen and drawn, never a scaled one).
- **Display size** — the one exception: Sumi UI at a whole multiple of 14 px, never smoothed:
  ×2 (28 px) for the boot splash, the boot menu (GRUB), the installer's screens and the calculator's
  answer (§4). The lock's quote is not set in a font at all: it is lettered by hand, pixel by pixel (§9).
- **Sumi Term** is JetBrains Mono Nerd Font installed as it comes (`lib/upstream.sh`, its files pinned by
  SHA-256, from the Nerd Fonts project's release) and named "Sumi Term" by fontconfig's
  alias (`configs/setup/60-fedokawaii-pixel.conf`), drawn smoothed in grey with light hinting. In
  foot's 20 px line (`line-height=20px`) its ascent and descent round to 16 + 4: the baseline
  16 px down, capitals on rows 4–15 (their middle the line's); foot draws box drawing itself,
  so `─` is one pixel on the line's row 10, the same row as a panel's rule (§4) and a text screen's beads (§7).
  Chosen over Iosevka, JetBrains Mono, Maple, Commit Mono and Monaspace by render trials
 : the only one with the terminal's cell and the Nerd glyphs
  in one stable file.
- **Other people's apps** keep a reading face, not ours: Noto Sans (GTK and Qt apps, mpv's
  subtitles, imv's overlay, satty's text) and JetBrainsMono Nerd Font for their monospace, set once in
  `configs/home/.config/fontconfig/fonts.conf`, dconf and qt6ct. Sumi UI and Sumi Term belong to
  the desktop's own surfaces (bar, menus, notices, lock, greeter, terminal); an app never gets Sumi
  UI, and a desktop surface never gets Noto Sans.
- No scaling anywhere at 1080p: dwl's monitors at scale 1; nothing sets GDK_SCALE,
  GDK_DPI_SCALE, QT_SCALE_FACTOR or Xft.dpi — sizes are the pixels written here.
- Words are lower case (proper names keep theirs: Fedora, Bluetooth, LG ULTRAGEAR).
- Numbers are tabular, right-aligned in a column. Nothing is ever cut with "…": a long name is
  shortened at its source, or its end goes with nothing in its place.

## 3. Grid (pixels, at 1×)

**The terminal's cell is 10 × 20** (JetBrains Mono Nerd Font at 16 px, since 17 Nov 2026; 8 × 20 before it):
a screen drawn in characters lays its columns on 10 px and its rows on 20 px. The panels drawn in pixels are
on the one face's grid (v9-spec 1.2, S171): 8 px a column — a letter's advance in "Sumi Face" (`art/face.txt`,
12 px em: capitals 9 tall) — and 24 px a row. What the face lacks (·, —, kana, an accented letter) is drawn in
Sumi UI at its own 14 px, an old icon in Sumi Icons at its 14 px: each run in its own face at its own size.
**The family** (quick settings, Super+U, power, the launcher): a box 256 wide, no heading, no rule;
rows 24 apart, the selected one a band 21 tall from x 17 to the box's width less 17 (222 wide: 16 px of paper from
the hairline either side, and 16 px above the first row and under the last: the one spacing, S252), the one pointer (5 × 9) centred on x 25, a row's sign (9 × 9 at most, its ink's left edge on x 37: one icon column, S251.1) and its label from x 57, its
control ending 20 px before the band's right end —,
a level's 12 pips (3 × 9, 5 apart; an empty one a dot), a switch (an 18 × 9 outline, its 5 × 5 knob filled at
the right when on, hollow at the left and faint when off; on the band what is off or absent is `muted`, `faint` there being 2.8 : 1 in the light theme) with its words before it, the way on (a small
arrow); groups 8 px apart. Quick settings: brightness,
sound / the network (wi-fi a switch, its name before it), bluetooth, night light, quiet / more — its second
page, in the same panel: back / theme, screensaver, wallpaper / share sound / devices, drives,
backup / lights, screen off: what left the first page and has no key of its own (S167.4: fewer rows, no
function lost). The launcher: on top the field you type in, a well (Fields below: no sign, no rule, no
placeholder word) —, 12 px, then what it finds: a program's own icon (16 px
as it comes, never scaled) centred on the signs' column, its name in small letters; eight rows at most. The
selected row's band is `band` (dark `242321`, light `d9d3b1`). A row's words at its right end are read: `muted`,
`text` on the band, `faint` only where nothing is there ("none", "no output": §5 absent). A part with nothing in it (the sound panel's output or input, the downloads, the drives, a weather with no days: S246.4) is one quiet line: its heading with "none" at the end of its rule, no block under it.

| name | px | cells | use |
|---|---|---|---|
| cell | 8 × 24 | 1 | a column and a row (a panel's; the terminal's cell is 10 × 20) |
| row | 24 | 1 row | a list row; a line of words in a panel or a notice; a terminal line; the bar's paper |
| words in a row | — | — | the em on the row's rows 3–16: capitals on 5–14 (5 rows of air above and below), the rule on 10 |
| gap | 8 | 1 | between tiles and keys; an icon's column and its words; between windows; windows from the screen's edges |
| pad | 16 | — | one spacing (S252, the scale 4 · 8 · 12 · 16 · 24): 16 px of paper from a frame's hairline to a band's or a box's edge at the top and the foot, 16 at the sides to a row's band (a row's words stand 24 in: the band reaches a cell past them) — a panel's, a menu's, a notice's, the level display's; a terminal window: foot's pad 20 |
| hairline | 1 | — | the one frame, everywhere (§4): square, the stair in its corners, nothing round it |
| icon | 12 × 12 | — | beside words, on the em's rows 1–12 (centred on the capitals) |
| icon alone | 14 × 14 | — | where no words follow: the layouts, an icon-only key |
| emblem | 16 × 16 | — | the bar's workspace stamp (glyphs) |
| icon column | 16 | 2 | a row's picture (16 × 16 at most), its ink's left edge on the column's left (S251.1): one column of icons down a panel, the words 8 px after it (a heading's icon in the same column, its name on the rows' names) |
| right inset | 8 | 1 | a row's value, keycap, switch or dot ends this far inside the cursor's band: as its icon starts (§4) |
| band | 21 | — | the cursor's: from a cell left of the row to a cell right of it (8 px of paper to the hairline), the one pointer (5 × 9) centred 8 px in it, so the row's picture stands 24 px in and its name 40, as the family's |
| indent | 8 | 1 | a heading's rows start one cell further in than the heading |
| heading, GUI | 20 + 8 | — | its row, then 8 px of air; 20 px above it (none at the top of a panel) |
| heading, TUI | 1 + 1 lines | — | its line, then a blank line; two blank lines above it (none at the top) |
| content | 376 | 47 | a panel's inner width: the sound panel, a notice (426 with pad and hairlines: one column under the bar's right end) |
| key | 24 high | 1 row | a key button: its 1 px frame inside the row |
| keycap | 16 + 1 high | — | a key named (§4): rows 2–17 of its row, a lip on 18; 14 wide (a letter, a picture), a word its letters and 4 either side; 2 apart in a chord, 4 between two |
| switch | 18 × 9 | 1 | a state on or off (§4): 6 rows into the row's band, at the right inset, or against the row's key, 2 px apart |
| meter | 158 × 9 | 20 | quick settings' pips at length (S229.2): 32 pips 3 × 9, 5 px apart (an instrument's 318: 64); a level lights its share, half up |
| instrument | 2 rows | 40 cells of meter | a level (§4): its picture 24 × 24 centred in the first 32 columns (x 12–35) and on its two rows (8 px above and below), its name and number, the meter (318 px) on the second row, from x 50 of the content to its right inset; two instruments 8 px apart |
| quick row | 24 high | — | quick settings' rows (more air): a row's contents centred on it (the 20 px row 2 px down); 16 px of air above a section's label, 4 under it |
| seal tile | 64 × 64 | 8 | a dialog's choice (§4): 12 apart, its picture 40 × 40, the word's row 8 under it |
| app icon | 16 × 16 | — | the launcher's: an app's own icon at its native 16 px, centred in the row; one of ours (a character of the icon font) in the row's own ink — `muted` at rest, the select ink under the cursor, as quick settings' rows (S114.9: until 13 Nov 2026 every one was vermilion, the one loud column among the menus) |
| bar | 26 | — | the border, 7 air, the letters' 10, 7 air, the border; its box on y 8 to 33, the windows' tops on y 42 (§8) |
| window gap | 8 | 1 | 8 px between hairlines: window and window, window and the screen's edge, the bar and a window (the windows' tops on y 42) |

## 4. Parts

One form each, everywhere (S232, S233): docs/components.md maps every element to its one form and each app to it.

- **Frame, fixed** (S221, his pick A, Sun 6 Dec 2026 11:14):
  the bar and every window, **tiled or floating** (S222, Tue 8 Dec 2026: a floating app window "is an app window, so
  it takes A's frame"), and every notice (S232, Thu 10 Dec 2026: "same everywhere"), wear one frame — a 1 px hairline round it, its corner pixels **drawn** (a square
  corner), a **stair** in each corner a pixel inside the hairline (rows of 4, 3, 2 and 1 px from 2,2 of the corner,
  mirrored), **no shadow**. The stair's ink is `yellow` (dark `e2b540`, light `986f2d`) by name everywhere it is drawn
  (waybar.css `@yellow`, dwl.colors `stair`) — never `gold`, which is the brass of art; the same on a focused window
  and an unfocused one: only the hairline changes per state (below, §12). It replaces the approved picture's 7-step
  window stair (`final-bar-desktop-dark.png`, O139): his pick draws 4 … 1 on windows too. A window floating (by a
  rule of config.h: the system menu, notes, the clipboard, btop, kawa-dialog, polkit, imv; by Super+Shift+Space
  or in the floating layout, Super+Y) changes nothing of its frame. Compared pixel by pixel
  (corners, two rows under, the column right), the bar's frame, a tiled window's, a focused one's and a floating
  one's (btop over the desk) are the same.
- **Frame, floating** — for everything of the desktop's own that floats over the desk (not an app window, S222):
  panels, menus, the launcher, quick settings, the power menu, tooltips, the level display (notices wear the fixed frame, above). A 1 px hairline round it, its four corner
  pixels left out (the corner is not a sharp square), and a shadow
  (light from the top left): under the bottom hairline two rows — the first, deeper, from a
  pixel in to under the right hairline, the second, lighter, a pixel further right — and one
  column, lighter, right of the right hairline from its second row down. The hairline's ink: dark — `text` at 50 %; light — `strong` at 84 %; the shadow's: dark —
  Black at 67 % then 31 %; light — umber at 43 % then 19 % (`KAMI` in `tools/wada-palette.py`).
  Panels and the level display carry **kanagu**: a 12 × 12 brass chest fitting in each corner on the hairline, one arm along each edge, a 2 px rivet in the crook (`kanagu_hi`, `kanagu`, `kanagu_lo`, `kanagu_rivet` in panel.conf; `KANAGU` in kawa-panel). App windows never do (S222): dwl draws the fixed frame's stair on every window, four 6 × 6 scene buffers over the hairline (`stair` from dwl.colors), composed once per theme; the pointer goes through them; a window unrolling or rolling up carries them on its frame, §11. Notices carry no kanagu and no shadow (S232): mako draws the fixed frame — the hairline round the notice with its corner pixels, in a window's unfocused ink (dwl.colors `border`: a notice never holds the keyboard, so never the accent, critical ones too), and dwl's stair in each corner (`stair-color` in the theme's mako file, dwl.colors `stair`; src/mako/mako.patch, the very `stair_art` of dwl.patch, notices at least 8 px tall); the critical bar stands between the two stairs. (The bar's tiles and their 6 px variant, `KANAGU_T`, left with the bar as a window, S172: the bar wears the fixed frame above.)
  Never rounded, never a second frame inside (no inner rule, no bevel). On panels the hairline is laid opaque on the ground it frames (`solid_hair` in tools/build-themes.py); a window's and a notice's is opaque too, the thin rules' ink, the bar's own (v9-spec 2, B4 G1-03, 25 Nov 2026: dark `60281e`, light `b07864`): they hang with their right hairline on a window's, and a see-through one let the window's border draw a second line. One border per surface: `tools/border-check.py` fails a picture with a double, or with a tick: a line leaving a corner along a hairline and stopping within 40 px (a window's border cut off just past the corner) — the window's border running on past it is the window, not a tick (tests/static/test_single_border.sh); dwl hangs no rods round anything (S232), so it has no scroll mode. Designed inner lines are not doubles: the critical notice's 3 px bar.
- **Panel**: `ground` at the terminals' see-through (kawa-glass, the owner's transparency: what
  lies under it — the wallpaper, a window and its words — shows faintly, at 4 %; everything the
  panel draws is opaque), the frame, 16 px of pad, content on the grid. Sized to its content in
  whole cells.
- **Heading**: its icon (12 px) in `muted` (one accent, the cursor's row alone: O5, 25 Nov 2026; every sign alike in the panels, Learn, typing and torrents) in the icon column at the content's first cell,
  its name in `strong` from cell 3 (x 24), at least 8 px, then the **rule**: beads alone, each a cross 3 px across on
  the row's row 10 (the minus's), one every 20 px, the last one's ink ending on the content's right edge — so every rule
  of a panel ends in one column and their beads stand one over the other — `edge2` in both moods (S229.3,
  10 Dec 2026: the brass studs made it gold in the light; gold is the frame's corners alone, v9 rule 3) —
  to the content's right edge. One rule everywhere (S229.4): a section label's is the same beads, and a text screen's
  (§7) is the same to the pixel — the bead a whole cell of Sumi Icons Term, one every other 10 px column; the bar, the
  notices and the power menu draw none. Air: §3. Every part of a panel opens
  with one.
- **Row** — one grammar everywhere: its picture in the icon column at cell 1 (x 8–23, centred by its ink), its name
  in `text` from cell 4 (x 32); at the right end, ending on the right inset (8 px in from the content's edge — a row is
  symmetric in its band), its marks (a keycap or a switch), before them a value in `muted`, right-aligned, two cells or
  more after the widest name; nothing there (§5) `faint`. A row that only shows (a week of weather, a help line) is
  never a choice: the cursor and the pointer pass it by. Pictures only where they differ: an icon repeated on every
  row is noise (the timer's lengths have none).
- **Cursor** (the keyboard's place, and the pointer's: one light, never two) — one in every menu and panel (v9-spec 4): its
  band (`band`, 21 rows of the row's 24, §3), in it the one pointer (`select_edge`, 5 × 9, its tip right), the name and the
  picture `text_on_select`; everything else keeps its own ink, so a thing that is on stays so and red never fights a band.
  It jumps, never moves by itself (no bob, S163.5). Held down by the pointer the ink goes strong.
- **Fields** (a line typed on — S249, 11 Dec 2026: "make sure overall all the boxes are consistent and intentional in
  design"; it replaces S246.6's "the lock's box everywhere", which put a frame inside a frame). Two kinds, by where the
  field stands:
  1. **A surface's field** stands on the desk by itself: the lock's and the login's password box alone. It is frame A,
     because it is a surface: 40 px tall, the 1 px `accent` hairline (it holds the keys), the stair in `stair` a pixel in,
     **no fill**, no sign, no rule under it; the keys the lock's dots (8 × 8, round, `accent`, 16 apart), the caret 2 × 16
     in `accent` 12 px under the top (`build-lock4.py` BOX, `kawa-lockmod`).
  2. **A field inside a surface** is every other input — the launcher and Super+/, the calculator, the password prompt
     (a PDF's, an archive's), torrents' find and paste, yazi's inputs, git's clone, notes' and the clipboard's search:
     **a well**. A frame inside frame A would be the double border §3 forbids ("never a second frame inside"):
     - **The line:** 1 px `edge2`, its square corners drawn, **no stair**, no fill (its parent's ground through it), no
       underline. It never changes colour with focus: the caret shows where the keys go.
     - **Height:** **32 px** in the panels — a 20 px text row, 6 px above and under it. In a text screen the same line in
       the terminal's cells: three rows, its top line on y 14 of the row above, its bottom on y 5 of the row under —
       32 px, the text row in the middle (Sumi Icons Term U+FF082–FF08D, art/icons.txt).
     - **Inside:** what is typed starts **10 px** in (`text`; a prompt's own words `muted` before it, a cell apart); the
       caret is the lock's, 2 × 16 in `accent`, centred on the text row (8 px under the line), 1 px after the last
       letter, still. A password's keys are the lock's dots, the caret on the next dot's columns 2–3. Disabled: `faint`
       words. No placeholder word (v9-spec 4).
     - **Width:** exactly the surface's content: its two lines on the band's columns (where the cursor's band under it
       starts and ends; a text screen's first and last column), so nothing pokes out or falls short.
     - **Air:** the surface's own padding above it, **12 px** between the well and what follows.
     - fzf's own border (the clipboard, git, a file's contents) takes a named style only: its sharpest single line,
       `sharp`, in `edge2` (fzf.opts); where it still differs, RELEASES.md's known limits say so.
  Measured by `tools/field-box.py`: the lock and the login frame A at 40 against `lock-box.png`, every other field a well
  at 32 in `edge2` with no stair, its lines on the band's columns; it fails on any miss.
- **Keycap** (wherever a key is named): a small tile, `key` paper in a 1 px `edge2` frame with its corners left out, a
  lip of `edge2` under it, its label in `muted` centred by its ink. Super is the hanging scroll, Shift its arrow, 10 × 8 and 8 × 8,
  pictures of `panel-art.txt`; a letter as the sheet writes it (case is meaning); the other keys a short word (enter, tab,
  print, a keyboard's media keys among themselves: volume, mute). A key beside what is none keeps the words
  ("↑ / ↓ / the wheel", Super and "drag"); a heading's chord at its rule's end is caps too. A row's own key stands at its right end and does the row; a menu with the sheet's words as names draws them so
  (`kawa-menu --caps`). In a text screen a key is a cell-high tile: ` key ` in `strong` on `edge`, foot's slots (§7).
- **Hints** (a panel's footer, the keys of a fixed panel): a row of keycaps and what each does in `muted`, from the rows'
  inset, two cells apart, 8 px under the content. Each is its key or a click; the cursor never lands there; the
  pointer makes it `strong`.
- **Section label**: a word in `muted` at the content's first column, 8 px of air, the rule to the content's edge — lighter
  than a heading: no icon. 8 px of air above it, none under: it belongs to the rows it heads.
- **Switch** (a state that is on or off) — one everywhere (S232.2, 10 Dec 2026: the family's, v9-spec 4; the hanko seal
  that stood for it in the panels' rows is gone): an 18 × 9 outline 6 rows into the row's band, ending a cell before its
  words' end; on, its 5 × 5 knob filled at the right in `text`; off, hollow at the left, `faint` (`muted` on the band).
  Against a row's key it stands `CAP_GAP` before the chord, every switch in one column (kawa-panel `switch`). A word beside
  it only where it says more ("15 min", "4000K").
- **Key**: one row high, `key` fill, 1 px `edge` frame inside the row; its icon and name centred
  by their ink. Two or three share a row, 8 apart, the row the content's width; an icon-only key
  is 20 × 20.
- **Quick settings** (Super+X, the arrow on the bar): a menu of the family (§3): brightness and sound as pips, the network,
  bluetooth, night light, quiet, then more — its second page. Enter, a row's letter or a click switches it in place or opens its own menu.
- **Instrument** (a level, where it is the point: quick settings, the sound panel, the brightness): two rows, one choice. Its
  picture in the rows' icon column, on its two rows: the level's own sign of the icon set, the one the bar and the
  notice show (S246.5, 11 Dec 2026: the paper lantern and the fūrin drawn here were pictures in colour, not icons) —
  the brightness a ring whose rays come out a step a fifth of the level (`bri-0` to `bri-4`, full: the ring filled), the
  sound the speaker with its waves (`vol-0` to `vol-4`, as kawa-volume steps them; crossed out while muted), in the row's
  ink, still, the level's alone (S225.18; kawa-panel `level_sign`). A click on the picture: the brightness out and back to its last level, the sound muted
  and back —; its name, and its number
  right-aligned at the top (`strong`, the unit `muted`); under them the meter, the same pips on 318 px. A click or a drag on the meter sets the level, the wheel anywhere on it ±5; a click on its
  words does what Enter does.
- **Meter**: its icon and name as a row's, then the run (158 px, §3), right-aligned before the value: quick settings'
  pips at length (S229.2, 10 Dec 2026) — 32 pips 3 × 9, 5 px apart (an instrument's 318 px: 64), lit in the words' ink
  (`text`; `muted` while muted), each one not lit a `faint` dot at its heart; a level lights its share of them, half up, as
  quick settings' twelve. No gold, no fire, no brass. The cursor's tint changes no ink of it. A click or a drag means the
  pip under the pointer and the air after it: the smallest level that lights it, the last pip 100, the air before the run 0.
  One pitch for every bar and meter (S247, 11 Dec 2026): a pip 3 × 9, 5 px from the next, an unlit one a 1 × 1 dot at its heart, every run a whole multiple of 5 px (`tools/pips-check.py`, `tests/static/test_pips.sh`). The level display (kawa-osd) and the timer's sand (its pips running out) draw the same; in a terminal the same pips are
  whole cells of Sumi Icons Term, two a cell (U+FF00F lit, U+FF010 not): the mixer's sliders (`text`) and peak meters (`muted`,
  past 0 dB `strong`), its focused stream told by the one arrow on its name's line (U+FF011, S234.9; wiremix cannot fill a
  stream's rows, so no band), its default device by the chosen dot (§5); its dropdown's chosen line the band and the pointer (U+FF011), its
  dropdown and help framed square in the accent; yazi's tasks (twenty pips in ten cells under each task) and the pairing
  window's battery (ten in five cells, then the number, `muted`) the same. The pairing window (bluetui, its patch): its
  panes plain lines, `edge2`, the one with the keys the accent; the chosen row the band with the pointer; yes/no and on/off
  as the switch (U+FF013–FF016, §5); its pop-ups frame A in cells (the stair beside each corner; a notice in `rule`), an
  answer chosen as a list's row, a field what is typed and the caret.
  Where a meter is glyphs, not pixels (the ten cells of a text screen's meter: torrents), it takes no
  gold (v9 rule 3: gold is only the frame's corners; B3, F07, 23 Nov): the fill in `strong` (foot's 23), a paused or
  done one in `muted` or `faint`, the hollow in `edge2` (19); on the cursor's row it keeps its inks.
  Progress never takes the fire: nearly done is no danger.
- **The sound panel**: sound — the level as quick settings has it, mute and the mixer as rows with their keys (m, x) ·
  output and input — a row a device under its own short name and picture (a screen, a jack, headphones, a microphone),
  the one in use with the hanko's dot · at the input's foot mute microphone and test microphone (n, t).
- **Power** (Super+Shift+E) and **Super+U** are menus of the family (§3; `kawa-menu --family`), centred on the
  screen, nothing dimmed behind them. Power: lock, sleep / restart, shut down, each with its sign and its own
  letter (l s r d); what cannot be undone asks twice — the first press (Enter, a click or its letter, which
  takes the cursor to it) says "again to shut down" in the row's own place; moving away takes it back; a held
  key's repeat or a double click (under 350 ms) is no second press. Log out is its own key (Super+Ctrl+Shift+Q).
  Super+U: update, undo last update / learn, typing, chess (u n l t c); update and undo open the
  system's screen on that page, its other pages a Tab away.
- **The calendar**: the month's flower in the heading (the twelve of the hanafuda: pine, plum, cherry, wisteria, iris,
  peony, bush clover, pampas under the moon, chrysanthemum, maple, willow, paulownia), the week it is at the heading's
  end. Every day in `text`, no weekend in a colour of its own (v9 rule 3: one accent, today's); lower case; today a filled seal, the row's
  height square, its corners left out, its digit `text_on_accent`; the days of the months either side `faint`. Hints in
  its footer: ← previous, → next, t today.
- **The timer**: the hourglass in the heading alone. While one runs, under it, drawn again as each second passes (its state, no motion): a timer's sand (§4 Meter's pips,
  running out) and its time, a stopwatch's picture and its time. Then the lengths, aligned, no icons, the unit `muted`, each
  with its key (1–5); the stopwatch with its own picture (s); `cancel` while one runs (c), the panel as wide as at rest.
- **Chosen** (one of several: an output, a mode): a vermilion dot, 6 px round, in the row's
  value column — the hanko's mark.
- **Tooltip**: a panel one row high on the solid `surface`, pad 8, words only (the bar's: GTK's
  tooltip window keeps a border of its own, so `style.css` pads the label by what is left).
- **The launcher** (Super+Space): a menu of the family (§3), eight rows at most, its top where it opened while what it
  finds shrinks: the line you type on, then the entries — each an app's own 16 px icon, or ours for what has none (a
  terminal program, a page, a helper); a sum or a conversion is answered live in the first row and copied by Enter.
- **The calculator** ("Calculator" in the launcher: `kawa-calc`, the panel's `Calc`): hung as the launcher, 47 cells wide, its
  size fixed: a heading, 8 px, the line you type on, 8 px, the answer's row (40 px, the display size: its figures 28 px in
  `strong`, its capitals on the row's rows 10–29, what is not a figure — a unit, a currency — 14 px in `muted` on their baseline;
  nothing yet: a `faint` 0), at its right what Enter does as a key tile (or `copied`, `strong`, once done), 8 px, five rows — the
  session's sums, the newest first, their answers as values (the cursor goes down to them, Enter copies one), what it can do in
  `faint` until there are any —, 8 px, its own keys on the last row.
- **A menu typed into** (Super+/, a size, an order) keeps the size it opened with, and its details'
  column where it stood: what is found fills it from the top, cut under its last whole row.
  Super+/ finds by letters in order too ("lck": the lock screen), the best first, each under
  its part; it opens on the keys of the program in front, then the desktop's, then every other's.

## 5. States

| state | a panel or menu (GUI) | a terminal screen (TUI) | the bar |
|---|---|---|---|
| rest | §4 | §7 | §8 |
| hover (the pointer) | the cursor goes to the row under it — one light, never two | the same (a mouse click acts as Enter) | the tile lit: icon and words `accent_text`, the vermilion made for words (S115.7: no teal for an active state); a vermilion tile's fill `accent_hi` |
| cursor (the keyboard) | §4's cursor: the band, the one pointer, the name and picture `text_on_select`, every other ink its own; the power menu opens with it on its first choice, where Enter acts at once; quick settings and the panels open without it: the first arrow, Tab or Enter puts it on the first item | the same inks and the band, the arrow U+FF011 (fzf: bg+ 24, fg+ 25, the pointer U+FF011 in 16) | — |
| chosen | the vermilion dot (§4) | `●` in `accent_text`, in the value column | — |
| on · off | §4's switch, its knob filled right or hollow left; a row's icon `strong` on, `muted` off | the words `strong` "on" · `faint` "off" | — |
| absent | `faint`, and the word says why ("none", "no DDC/CI") | the same | the tile is not there |
| busy | its icon, still (§13, S225.18) | the same icon | its icon, still |
| asking for you | — | — | the workspace's numeral `asagi`; the window's hairline `asagi` |
| failed | its mark (✘) `accent_text` in the icon column, the words `text` (§1: red carries no words) — a wrong password asked again: the title `MARK⇥words` | the same | — |

Motion — how any of these changes over time — is §11.

## 6. Behaviour

- **One at a time**: opening any menu, panel or popup (the bar's dropdowns, quick settings, the
  launcher, Super+U/V/W/N/C/R//) closes whichever is open.
- **Where it opens**: from a bar tile — centred under it, the upper rod on y 42 (the windows'
  tops), its end caps from y 41 (measured Tue 8 Dec; whether the caps' 7 px under the bar stay: cp4/cp6), kept 8 px inside the screen; the date's own (the calendar, the timer) centred under the
  bar's middle, a click or a key alike (`kawa-menu --drop --middle`); from a key — at its own
  place: quick settings and the bar's right-hand dropdowns under the right end (their right
  hairline on x 1911); the launcher, Super+U, N, V, W, R and / centred on the screen (the
  launcher 256 wide, hung by its top: §3).
- **Over everything**: a popup shows over a fullscreen window too.
- The same click or key again closes it; Esc and a click outside close it.
- **Opens clean**: no remembered cursor, no remembered highlight; the pointer works the moment it
  is open (no click to wake it).
- A menu that pages (the calendar) pages in place, the cursor kept on the key that paged. A
  password asked (a locked PDF, an archive) is checked where it was typed: a wrong one keeps the
  window, its title saying "wrong password", the field empty for the next try — never a notice,
  never a second window; the right one closes it at once (`kawa-menu --stay`, then `--done`).
- Bar tooltips say the state in a word or two: "volume 40%", "muted",
  "RAM 37% of 32 GB", "do not disturb" — never what a click does.
- The lock: 5 s with nothing happening and the screens go off; any key or move lights them
  straight onto the lock, the key not lost.
- Nothing ever waits for an animation: a click or a key acts at once on where things are going.

## 7. Text screens (terminal: foot, fzf, the TUIs)

The same grammar in characters (Sumi Term, 10 × 20 cells); columns counted from the screen's
content, which starts a cell after the cursor's column (the band's first cell, the pointer in it): no margin of the
screen's own, foot's pad of 20 is the paper (S233 canon 10):
- **Heading**: its icon (Sumi Icons Term, two cells) at column 0 in `muted`, its name from
  column 3 in `strong`, a space, then the panels' beads in `edge2` to the content's last column (S229.4: one rule;
  screen.sh `screen_rule`, the bead U+FF00E a whole cell, one every other column, the last on the content's last
  column, so the rules of a screen stack as a panel's; on a text console, which has no Sumi
  Icons Term, the `fedokawaii` command's headings keep a solid `─`). A blank line
  under it; two blank lines above it (none at the top of a pane). No dashed rule anywhere. A TUI's boxes and
  dividers are `edge2` too, 1 px (btop's, cp4) — frames and dividers, not headings, so solid: the apps draw them from one
  repeated sign (yazi's `ui.Bar`, btop's and lazygit's boxes, fzf's borders), which cannot alternate a bead and air.
  Every heading's rule of our own is the beads: the text screens, Learn (its title's beads `accent` as far as read),
  yazi's headings and pop-ups, the clipboard's rule over its preview.
- **Row**: its icon at column 1, its name from column 4 in `text`; a value right-aligned a column in from the
  content's last (the cursor's band reaches a column past it: two columns from the band's end, as the icon from its
  start), `muted`.
- **Text** under a heading (a statement, a question, a message) is a paragraph: at the heading's
  column (0). What it lists — the files it copied, the outcome's row (`✓ finished`) — is a list:
  one cell in (column 1), as rows; the key that closes or goes back, at column 0 again.
- **Chess** (kawa-chess, minimal): no pictures beside words. Its headings are the one **Heading** (S233): the sign
  at column 0 in `muted`, the session's (a game the knight, a lesson the book, the puzzles the storm, a review the
  sheet), the name from column 3 in `strong`, the beads to a column in from the last; no opponent's face, no "you" icon. The game's panel keeps one
  edge, column 1: the heading, the goal, the players (name and clock on a line; no level, no rating, no material count;
  the hourglass at the value's end while they think, one still frame), the moves, the input's chevron and the keys (no menu: it opens on the
  **Start screen**, and Esc leaves a game kept for the next Start).
  The board does not move (S225.18): a move is in its new square at once, a capture takes the man off, the year's
  scroll is over the board whole or gone, a beaten king lies on his side from the moment the game ends.
  Its window's paper is 20 at the sides (every text screen's, S233), 26 above and 22 below (`kawa-term --pad`): on the
  whole screen the board's frame has 33 px of air over and under it. Its keys three columns apart, its move's caret the
  one caret (U+FF012); no level and no pips on any of its screens (S234.4).
- **Facts** (a key and its value: status, the backup's and the drive's panes): the key from the
  heading's name (column 3) in `muted`, padded to the longest, two columns, the value in `text`.
  A value in parts ("1 Nov 2026 · 6 days ago"): what it is in `text`, what follows — when, how long, where to
  go — `muted` unless it asks something of you (low, restart for it, repair); the dots `faint`, two columns of air
  each side where the line fits, else one.
- **Search line** (a list long enough to filter; any line typed on — S249, a well, §4 Fields): three rows, the well's
  top line on the row above (y 14), its walls on the row typed on, its bottom on the row below (y 5) — 32 px, as the
  panels' wells; the walls on the window's first and last columns (x 0 of the first, x 9 of the last: the band's), so
  what is typed, from column 1, stands 10 px in; square corners, no stair (Sumi Icons Term U+FF082–FF08D: screen.sh
  `screen_read`, torrents; yazi's inputs and its help's search line inside their frame, the well's top on the
  heading's paper: yazi.patch `frame::field_box`); the line `edge2` whether it holds the keys or not. No chevron, no sign. The count (or the hourglass while it is asked) right-aligned in
  the state's column, `muted`. No ghost words (S233 canon 7): what a list holds the list says — empty, one `faint` row
  where a name would stand. The caret: U+FF012, the lock's 2 × 16 on rows 2–17, in `accent`, still, foot's own cursor
  hidden. fzf draws its own: its sharp input border in `edge2` (fzf.opts), the line in the middle of the cells, no stair —
  and foot's steady block for the caret (RELEASES.md known limits). A short list has
  none (Super+U, Super+W, the backup's drives): its letters are free for its own keys.
- **Meter** (a quantity in a row: a torrent's progress, a lesson stage's, the lessons' parts and belts, a picture's
  steps, the first tour's pages): the panels' pips in characters (S233: one level, no segments) — Sumi Icons Term
  U+FF00F lit, U+FF010 not, two pips a cell, ten cells in a row's values (a level of steps or pages: a cell each);
  lit in the words' ink (`muted` while it rests: a paused download), not lit a `faint` dot. Nothing yet: no meter at all.
- **Switch** (a setting that is on or off; S233 canon 6): two cells, the panels' 18 × 9 outline from x 1 of the first and
  its 5 × 5 knob — on U+FF013 U+FF014, filled at the right, in `text`; off U+FF015 U+FF016, hollow at the left, `faint`
  (screen.sh `screen_switch`). Never on/off, yes/no as the switch itself; words beside it only where they say more.
- **Torrents** (`kawa-torrents`, one screen, S226.2; laid out again S234.2 and S246.7): the **Heading** (the magnet, `muted`, at column 0; `torrents`
  `strong` from column 3; the beads to the content's last column), one blank line, the list, one blank line, the **Footer**,
  its first key on the rows' sign column (the list's left edge).
  The **Search line** is on the screen only while you find (the keyboard on it, or a search's results): in its well under
  the heading (the well's top on the row under the heading, its bottom on the row above the list: S249). Nothing else: no tabs, no pane, no sorts, no totals. The list is
  the downloads in three groups, each under its **Section label** (the word `muted` at the content's column 0, the beads
  on the heading's columns to its last, a line of air under it as under the heading): `active` (coming, or stopped by
  something), `waiting` (queued, paused), `done`; newest first in each (done: the last finished first). After Enter a
  search's results take the list's place until Esc. **A row is two lines: the row and a line of air**; the band (§4
  Cursor) covers only the row's own line, and a list longer than the window scrolls with the cursor on the same pitch (a
  group's first row brings its label). One set of columns for the whole list, never per row, one gutter of three columns
  between every two: the pointer's cell (column 0), a space, the row's sign (§5) at column 2, still (S225.18: nothing on
  the screen moves; it changes with the state — the download arrow, the hourglass while it is looked for, asked of a
  site or checked, the pause, ✘ in `strong`, the check), two spaces, the **name** from column 5 (a torrent's dots read as
  spaces; a wide letter two cells; it has all the width the columns on the right leave it, cut at a word, never "…");
  then from the right, the values ending a column in from the content's last (§7 Row): **how far** (4 cells,
  right-aligned, `muted`: `48%`, never 100 before it is done; none while nothing is known), the **state** (18 cells, the
  longest word the screen can say, right-aligned, `muted`: while bytes come the speed, `12.4 MB/s`, else one lower-case
  word: `finding`, `asking`, `checking`, `stalled` (no bytes come), `queued`, `paused`, `finished`; a failure says what
  stopped it, in words: `the disk is full`, `could not reach it`, else `failed`) and the **pips** (the **Meter**, ten
  cells: lit in the words' ink, `muted` while paused or stopped, the rest `faint`; none, the place left empty, while
  nothing is known: asking, finding).
  Narrower, how far goes first, then the pips, then the state column shrinks; the name keeps 12 columns at least. A
  result's row, the same grid: its sign column empty until it is added (then its download's sign), its name, its size
  right-aligned in the pips' column, the seedling (`sprout`) and how many share it at the state's right end; none:
  `faint`; the best seeded first; "N found" right-aligned in the state's column on the search line. A magnet on the clipboard as the window opens stands first —
  the magnet's icon, its name in `strong`, Enter's tile and `add` in the state's column: Enter adds it, any other key leaves it
  and does its own work; the clipboard is read that once (and on Ctrl+V), never watched. `d` asks on the row itself:
  `remove NAME?`, then the tiles `y remove` `n keep`. The footer's keys: the selected download's first (`p` pause,
  resume or try again; `d` remove), then `/` find and `ctrl+v` paste; a word said (`added: NAME`) stands there until
  the next key. Its search line has no ghost words: while you type there the chevron is `accent_text` and the one caret
  (U+FF012, `accent`, still) stands after what is typed, foot's own cursor hidden. One accent (v9 rule 3; O5): the
  cursor's pointer on the list, or the search line's chevron and caret while you type there — never both. Opened again while its window stands elsewhere, the window asks
  for you (§5: a bell, its workspace `asagi` on the bar).
- **Cursor** (S233 canon 4): the row's cells on the band (`select` = `band`, foot's 24) from the cursor's column to the one
  beyond the content; that column holds the one pointer, the panels' 5 × 9 triangle, its tip right, in a cell of Sumi
  Icons Term (U+FF011: x 3–7, rows 6–14, in `accent`: fzf's pointer, screen.sh `screen_pointer`); its name and picture
  `text_on_select`, every other ink its own — a key letter, a mark, a value as at rest (fzf's `bg+ 24`, `fg+ 25`, `pointer 16`, no `:strip`; B4 G3-07: yazi, the lessons, typing, each with the edge).
- **The editor's line** (neovim; S233 canon 11, quiet): its ground `surface`, every word `muted` on it — no tile, no fill, no
  upper case; the mode's word lower case (normal, visual, command …), in `accent_text` where what is pressed is written (insert,
  replace, terminal); the place `top`, `end` or its percent; the changes' counts `muted`; an error's count `accent_text`, the
  other diagnostics' `muted`. The cursor's line number `strong`, the cursor's line the band (`band`, as a chosen row).
- **The editor's floats** (neovim): frame A in cells through `'winborder'` and `'pumborder'` (U+FF003–FF00A, eight characters:
  no stair, see Known limits), on the ground (no `surface` halo outside the hairline); `rule` for what holds no keys (a hover,
  a diagnostic), the accent for the completion menu and the finder (`PmenuBorder`, `SnacksPickerBorder`); the chosen row the band,
  `text_on_select` on it; a match `accent_text` (`PmenuMatch`, `SnacksPickerMatch`; a search's matches `accent_text` on the band,
  the one at the cursor underlined). `Title` `strong`. The first screen (snacks' dashboard): the heading's sign `muted`, its name
  `strong`, the beads; each row's key its tile; how long the start took in lower-case words.
- **Files** (yazi, Super+E, and the file dialog): the heading — the folder icon, the path as a
  breadcrumb, the folders above `muted`, the one you are in `strong` (the dialog: its name in `strong`,
  then the folder `muted`), the rule to its end, where what is marked or waiting to be pasted stands
  as a `muted` fact ("3 marked", "2 to move") — and a blank row; then the panes, each its own column
  of rows on this grid, one free column after each rail (`edge2`). In the list two columns at the
  row's end: how big, how old (min, h, d, w, mo, y), numbers tabular and right-aligned in `muted`, their units `faint`
  (a folder: how many it holds, at once, the cursor never been over it: `plugins/kawa-count.yazi`, more than ten thousand `10k+`; a list under 52 columns gives up the age, under 36 the
  size); a name too long for its room is cut at a word's end. The cursor's row as above: the band, the pointer (U+FF011) in `accent` in its first column; a place in
  another folder — the one you are in, in the parent column, and where you would land, in the
  preview's — no band, its words `strong` (sa15b). At rest a row's name is in the theme's inks alone (B3 F10:
  folders `strong`, files the words' ink, what starts with a dot `muted`, a broken link `faint` struck; never bold,
  no colour by kind: the icon says the kind). A mark is half a cell on the rail's column: `accent_text` for what you
  marked, `muted` for what waits to be pasted (no green, red, cyan or yellow). The heading's folder sign `muted` (§4 Heading). The preview is never empty: a folder's rows, a text, a picture; what has no picture — a
  binary, an empty file — a card of its facts on the names' column (the name `strong`, then
  **Facts**: what, size, changed, rights). The footer: the hovered file's facts, `muted`, `faint` dots
  between them — its size (a folder: how many items), when it changed, its permissions — from
  column 0, its place in the list at the right, ending where the heading's rule does; a task
  running as a `muted` fact before it ("42 %  ·  3 left"); the mode's word only when it is not the
  usual one, in `accent_text` (S233 canon 11: no colour a mode); a narrow window drops the permissions, then the date, then the size. The dialog's
  last line is its own keys instead. What is not there yet — an empty folder, one still being read, a
  filter that finds nothing — one word in `faint` where a row's name would stand ("empty",
  "loading", "nothing matches"), in the list and in a folder's preview; never centred. Two
  folders or more open (yazi's tabs): the tabs under the heading as **Tabs** above — each the
  folder icon and its folder's name, the shown one's icon `muted` and name `strong`, the others'
  icon `faint` and name `muted` — then two rows of paper.
- **Pop-ups in a text screen** (yazi's: rename and the other inputs, a confirm, help, which, open with, tasks, a notice;
  `src/yazi/yazi.patch`, `yazi-fm/src/frame.rs`): §4's panel in whole cells of Sumi Icons Term (`tools/build-icons.py` CELLS, at
  fixed places): frame A in cells (S233 canon 1) — its hairline on x 8 of its left column, x 1 of its right, y 3 of its top
  row, y 16 of its bottom (U+FF003–FF00A), its corners square, the windows' stair 4-3-2-1 a pixel inside each corner, in the
  cell beside it on the top and bottom rows (U+FF017–FF01A); in the accent (it holds the keys; a cell has one ink, so the
  stair takes the line's); the content 16 px clear of it on every side; inside
  it the heading (§7, the name `strong`, nothing in the rule) and its row of paper, then the rows on this grid. It fits what it
  says. An input's field is a row: what is typed at the names' column, the icon of what it will be at the icons' (else the find
  sign, `faint`), then the caret (U+FF012, `accent`, still, a cell of its own; the terminal's cursor hidden; out of typing the
  letter under the cursor on the band); no ghost words; rename's lies exactly over the name it renames. A notice holds no keys:
  its frame `rule` (foot's 33). Which's words are cut at a word's end where their column ends, an aside cut open left out. A confirm says the folder once (`muted`), then the names; its choices are two **Keys**, the
  first the heading's first word ("y trash", "n keep"). No shadow: a cell has one ink, a terminal one ground.
  **Tab's card** (`plugins/kawa-card.yazi`, `M:spot`, yazi's table inside): the same frame and heading, then **Facts** — what, points
  to, size, changed, created, rights, owner — as tall as they are, 56 columns wide (a narrower window narrows it). The cursor's band
  starts a column clear of the ring (8 px, both sides), its pointer (U+FF011) in the first cell, the words 16 px inside it: j and k move it, c c
  copies the value it is on. Marks: "2 marked", what they are, their size together. None of yazi's rows about its own plugins.
- **Keys** (wherever a key is named on a text screen: `screen_tile`, the patched yazi): a tile of whole cells, U+FF001, then
  U+FF000 + each letter's ASCII code, then U+FF002 — its frame, corners left out, its lip under it and its letters from Sumi UI, all
  one ink (`muted`), no fill: the panels' cap exactly (S233 canon 2) — its frame 16 rows from the cell's row 2, its lip on
  row 18; its sides on x 7 of U+FF001 and x 2 of U+FF002, so a letter's tile is 16 px wide, 3 px of paper either side of an
  8 px letter; Super and Shift drawn as their pictures (U+FF01B, U+FF01C: panel-art's `@key-super`, `@key-shift`), so a
  chord is one tile; on rows running, tiles stand 3 px apart; on any ground, a cursor's too; a word after it starts a
  column on. **The ink is centred in the frame (S246.2)**: left and right equal, above and below equal; where the pixels
  are odd the spare one is on the right and below (the ink up and to the left), in every keycap of the desktop, the panels'
  (`kawa-panel` cap(), centred by the label's own ink) and the notices' too. Each sign's ink is centred in its cell
  (Sumi UI's own side air left out); a tile is dropped or raised as a whole (a word of small letters, a chord, a
  punctuation mark: U+100000 + (dy + 8) · 0x80 + the sign's code, dy −8 to +5) and its two ends carry 0 to 4 px of air inside
  their wall (U+100800 + 0 or 8 + the air; 2 px are U+FF001 and U+FF002) — chosen by `screen_tile`, `keytile.py`
  (the lessons, the notices) from `keytile.tsv` (each sign's air and rows, written by `tools/build-icons.py`).
  `python3 -I tools/keycap-centre.py` measures every key the desktop names, and any screenshot, and fails on a miss.
- **Slot** (one of many, changed in place: the wallpaper picker, S234.7, owner, 10 Dec 2026): under the heading a row of
  air, then the picture as the screen will show it (a whole fraction of the screen: at 10 × 20 a 1080p one at half, 960 ×
  540, in a window of 98 × 33; its outermost pixel a `faint` hairline), 30 px of air either side; a row of air, then the
  name's line: ‹ and › `muted` (`strong` under the pointer; only while there is another picture), each 7 px inside the picture's edge, the name `strong` on the
  picture's middle (within half a cell), the chosen dot (U+FF00C, `accent_text`) before it while it is the one in use; a
  row of air, then its one setting as a **Footer** (`r` change by itself, its state `strong`; the key or a click on the
  line goes round off, 1 h, 4 h, daily). ← → (h l, ↑ ↓, the wheel, a click on either half of the picture or the name's
  line) change it in place, round from the last to the first; Enter takes it; Esc leaves everything as it was. No list,
  no grid, no categories: everything is in one ring.
- **Start screen** (typing, chess, the lessons: S234.4, owner, 10 Dec 2026): the whole window holds two lines and
  nothing else, one block in the middle of the cell grid on one axis (the key centred; the line on the cell that brings
  its ink's middle nearest the key's, 4 px at most: the tile's own air sets the key's ink a quarter cell right): `day N of T` (the words `muted`, N and T `strong`; N the calendar days
  that app was practised, today counted, 1 on the first open, never past T; T the course's planned days), a blank line,
  the Start key — the `enter` **Keys** tile, three columns, `start` `muted` (`strong` under the pointer). No heading, no
  sign, no hint, no other key. Enter or a click on the key begins at once what the run chooses from a hidden record
  (what to practise, the opponent, his colour, how long, when it ends); no briefing, menu, picker, level or setting. On
  no screen a metric: no speed, accuracy, rating, streak, progress, history or result. A session's end is **one quiet
  line** in the Start line's row, centred on the window's axis, `muted`, lower case, no number (`well played — see you tomorrow`, `today's lesson
  is done`), held 1.5 s or until a key, then the Start screen. Esc in a session leaves to it, asking nothing; Esc on it
  closes the app. Super+U's learn, typing and chess open straight onto it.
- **Tabs** (a screen of several sections: Super+U): two lines heading the list, at a
  heading's column (one cell out from the rows, §3 indent) — the tabs, and a row of paper (the air over the list).
  The tab shown: its icon (16 × 16: a pagoda, a shoot, a camera on its legs, the storehouse,
  an open book) in `muted`, two columns, its name in `strong`; the others their icon alone in `faint`. No line under
  the tab shown (S203.2 rejects the orange underline; v9 rule 3: the accent is the cursor's alone; B3, 23 Nov). Every icon two columns, every gap three: 24 px of air
  between any two tabs. Tab / Shift+Tab, ← / → and a click change it. A pane beside the list
  starts its heading level with the tabs and its first line level with the list's first row.
- **Footer**: any screen with a key of its own shows that one on its last line — the key a tile (**Keys**), what it does
  in `muted`, its state in `strong`, three columns between two. Keys every list has (enter, tab, esc) are not one: the **Start screen** and a menu shut tight (Super+U,
  ichimai) has no footer. The rest of the app's keys are in Super+/ (it knows the app).
- **The menus' grid** (ichimai, one sheet; the other menus follow it): the window is its content and
  nothing more, measured in cells (8 × 20 px) from the inside out. Super+U: **88 × 15** cells, **723 × 320 px** —
  fzf's margin row, the tab bar's 2, the longest tab's rows (system: 11), the margin row; the list **36** columns (its
  rows 33: the value a column in from the band's end), the pane **50** (the lessons' too), its last column paper. The
  window grows a row only for a row of content; the longest tab name shown (snapshots) ends 3 columns before the pane.
  Measured (kit, both moods): hairline + foot's pad 10 px top and bottom, the tab icons' ink from y 31, the last row's
  ink to y 287; the cursor's fill from x 17, the pane's rule to x 696. The pane holds 13 rows: its heading, a row of
  paper, 11 lines; the status in three groups — the release and its updates, the machine's health, your files —
  a row of paper between them where all fit, else none (the routine lines make way first: kernel, disk, release,
  support, the count under updated; never one asking for you). A pane of several items shows two and "and N more".
- **A picture in a screen** (Super+W's slot, its outermost pixel a `faint` hairline): centred to the pixel across the window
  (foot's padding counted), from a row under the heading; the words under it each centred on it, within half a cell.
- Ground: `ground` at kawa-glass's 0.99 — the wallpaper faintly through, the words never. No blur.
- Window padding (S233 canon 10): foot's pad 20 × 20, the screen no margin of its own; its first column the cursor's
  (fzf's pointer column; a space where no fzf draws): the band starts 20 px inside the window's hairline (x 21), column 0
  of the content one cell further (x 31), rows' icons at x 41; the band ends a cell past the content's last column, 20 px
  from the right hairline; the first row 20 px under the top one (screen.sh `screen_width`: the terminal's columns less
  two). Measured (kit, both moods, the clipboard and git: the band x 21–900 of a 922 px window, the pointer x 24–28, rows
  6–14 of the band). The job windows (`fedokawaii`'s own lines, also on a text console) keep their two columns in.
- **The page** (Super+N's notes — one window, write and save: the owner, S225.13, 8 Dec 2026, "a list of notes and the page,
  nothing else"; a `kawa-term --float --once` window, so the same key closes it): portrait, 64 × 41 (odd rows: centred to the pixel). Down its left, 18 columns
  wide, the notes numbered (a float over the one window: the page's margin begins after it): over it the one **Heading** (S233): the notes sign
  `muted` over the numbers, `notes` `strong` over the names, the beads to the band's last column but one; then a slot a row — the number `faint`, the name in `text`; `notes.md` first, then the
  folder's other `.md` files by name; a name too long is cut at a word, never an ellipsis —, the open one on the family's
  band (§3) with the one pointer (U+FF011, `accent`) in its first cell, its name in `text_on_select`; no margin cell before
  it (foot's paper is the margin); `+ new` in `faint` on the last row; a line in `edge2`
  between the column and the page. Tab turns to the next note, Shift+Tab to the one before, a click on a slot opens it;
  Ctrl+N, or a click on `+ new`, asks a name. More notes than rows: the open one stays in sight. A window under 42
  columns has the page alone. The page is plain text, wrapped at words, four columns in past the column, exactly as typed
  (no numbers, signs, folds, spell marks or markdown styling; the editor's colours). Its name on the editor's top row
  (the tabline) as a **Heading**: the pen `muted` three columns before the words, the name `strong` over them, the beads
  `edge2` to the last column; no underline anywhere. At the foot, on the
  window's last row, `saved`, `faint`, at the right. It opens on `notes.md` at its end, typing (the first key is a word,
  never a command). Nothing is saved by a key: every change is written at once (text changed, leaving insert, focus
  lost, the buffer left, the editor ended), and a change on disk meanwhile is read in. No swap file, no registers kept.
- **The lessons** (Super+U → learn, the launcher's Lessons: `bin/kawa-learn`, on `lib/lessons.py`'s days; a
  window tiled beside a terminal, because a lesson is done by typing, from a narrow tile to the whole screen). A day is
  one lesson of Part 1 and one of Part 2. It opens on the **Start screen** (S234.4), and nothing else: no list of days, no
  pane, no meters, no week, badges or map (the record is kept, never shown: it chooses what comes next). Enter begins
  what the run chooses: the day's review while cards are due and none was answered today (a card a screen: its question
  under the **Heading** `review`, what you type after the caret, Enter shows the answer, `y` right, `n` wrong), then the
  next lesson of the day; nothing left, the quiet line `today's lesson is done`. Esc from a lesson or the review goes
  back to the Start screen asking nothing. **The words** (`v` on a page): every term of the course, `strong` in a column
  of 20, its meaning beside it, the day that teaches it right-aligned `muted` (a term too long for its column above its
  meaning), a row of paper between two letters; a letter jumps.
  A lesson: a page of 88 columns at most, centred; its **Heading** (the part's icon, the name, the rule `accent` as far as
  you have read, `edge2` the rest; no day, no progress), a row of paper that never scrolls, its sections as **Headings** with
  their icons, in docs/lesson-standard.md's order — `remember` (hourglass), `example` (brush), `idea` (lantern), `exercise`
  (pen), `check`, `behind the scenes` (shoji), `mistakes` (cross), `quiz` (speech), `next` (chevron); a lesson of standard 1
  the idea bare, then `exercise` and `check` — a row of paper, the screen's own keys (`enter  answer it`, `enter  run it`,
  each key a tile: `enter` next: NAME, `enter` done, every fourth lesson `e` in your own words until its note is there, `s` hint, `s` answer, `space` `bksp` step 1 of 3) on the last
  line. `s` gives help a layer at a time: the nudge, the bigger hint, the answer (the quizzes' own under their questions,
  `muted`), none again. A picture: drawn from the lesson's own words for it at the terminal's pitch (its unit an eighth of a
  cell), centred by its ink, to the pixel, over its rows, every edge on a whole pixel, strokes 2 px square-cornered, its words in Sumi Term
  at the page's size a character a cell; its inks `text`, `muted`, `faint` (boxes and lines), `accent_text` (the mark; its words `text_on_select`, ≥ 7 : 1), lines under boxes under words, what
  none covers the ground. Its steps come on `space` while it is wholly in sight, `bksp` a step back, never by themselves,
  one frame and nothing moves; under it a level (**Meter**), a cell of pips a step, lit as far as it has come.
  A window too narrow for its words at 8 px a column, or a console: its description behind the picture icon, `muted`. Paragraphs at column 0, `**strong**` in `strong`, an
  aside (`*…*`) `muted` italic, a word of code on the band (`ansi0`, §1). A box (a new word, careful): its icon
  `accent_text` at column 0, its words from 3. A list at column 1, its words from 3. Code: a rail `│` `edge2` at column 0,
  the code from 2 in bat's colours (its theme "ansi": the palette), what you type `strong` and what the computer answers
  (an example's output too) `muted`, a line too long going on under `↳` `faint`, nothing cut. A table: the head `muted`, the solid rule, columns two
  apart; too narrow for columns, each row a small block.
  The check: Enter at the page's end. A question: the keys' line becomes the answer's (`›` `accent_text` at the rows' icon column, what is typed at their names', then
  the one caret U+FF012 in `accent`, foot's own cursor hidden; the review's the same, its answer under a short run of beads),
  any case or spacing accepted. A run: in `~/dojo/FOLDER`, ten seconds at most. Wrong: a **Heading** `not yet`
  (`careful`) under the check says what you said or what it printed, nothing else changes; `s` the answer under it, its
  steps as blocks. Passed: the stamp (§11) — the mood's seal in `accent`, 56 × 56 in one ink, its halves mirrored
  (`docs/lessons/seals.txt`: the kabuto, the lotus over water; a sixel, so the theme's words reach it through foot's mode
  2031), in the ring's place under the last words. A stamp is never taken off: the record is only added to. A lesson's
  page appears whole (§11). Nothing asks the mouse of a page (the terminal's selection stays yours;
  the wheel comes as arrows).
- **The prompt** (the design he approved, S155 and S166, 16 Nov 2026): one line on the terminal's own ground,
  nothing above it: `fedokawaii main $ git status`. The folder's own name (`~` at home, `/` at the root) in `muted`
  (foot's 21); in a repository its branch in `faint` (22), a `*` after it while anything is changed, staged or
  untracked; a failure's code in foot's 26 (`text_on_select`, the vermilion made words); then the sign, `$` for a
  user and `#` for root (by itself, EUID): the design's own 8 × 12 drawing, one cell, as tall as a capital
  (`art/icons.txt` @prompt-user, @prompt-root), in the accent (foot's 16); a space, what you type. One space
  between the parts; the prompt takes a third of the width at most (the branch goes first, then the folder's end).
  No corner, no second line, no time, no jobs: a command of 10 s or more ends with a notice. A text console:
  the same words, `$`/`#`, red the accent, white the rest (`configs/home/.bashrc.d/` draws it).

## 8. The bar

The bar is a window (he chose it step by step on 17 Nov 2026, S172, S173: "amazing lovely super clean"). Its box stands 8 px from the screen's top and sides like any window — x 8 to 1911,
y 8 to 33 —, filled with the windows' own ground (`ground`), a 1 px border in the thin rules' ink (`rule`:
`60281e` on the ink, `b07864` on the paper — an unfocused window's; it never takes the focus colour) and a small
corner (`yellow`) in each corner: a stair of 4, 3, 2 and 1 px, a pixel inside the border, its corner pixels drawn,
no shadow — the fixed frame every window wears too, tiled or floating (§4, S221, S222). Windows start at
y 42. Wallpapers are shown untouched: no strip under the bar, no keyline round its letters. The default is no
picture: the desk's one solid colour (§1 the desk, S206.1; Super+W's first row, "solid colour"); after it the picker lists
only the ten real public-domain cards (CREDITS.md), each whole on the desk's colour. No wallpaper is drawn or generated by this
project (S246.1).

Its face is its own, the one exception to the desktop's one face: `art/bar-face.txt`, a 3 × 5 grid drawn 2x
("Sumi Bar", written by `tools/build-icons.py`) — letters 6 px wide and 10 tall, strokes 2 px, 2 px between
letters, a space 4; capitals, digits and a few signs, a small letter drawing its capital; its signs on 5 × 5
the same way, 10 × 10 (the arrow 10 × 6). The menus keep `art/face.txt`.

26 rows:

| rows (screen y) | what |
|---|---|
| 8 | the border |
| 9–15 | air |
| 16–25 | the letters, the signs and the boxes, 10 px tall (the arrow on 18–23) |
| 26–32 | air |
| 33 | the border; the windows' tops on y 42 |

| part | look |
|---|---|
| a workspace | a 10 × 10 box, the first on x 21 (where a terminal's text starts), 16 from box to box: the one you are on filled in `accent`, the others a 2 px outline in `text` — with a 2 × 2 dot inside while it holds windows; one asking for you an outline in `accent` |
| the middle ("wings") | the clock to the second, two figures each (`07:23:05`), 6 px, AM/PM in `accent`: its ink on x 923 to 996, the screen's middle, and it never moves. The date (`MON 16 NOV`, ten characters always) ends 24 px before it, the sky's sign (`accent`) starts 24 px after it (S234.8: a little more room than the 16 between what runs, equal, no separator; measured in the kit: date ink to x 898, sky from x 1021), 6 px, the degrees — the date and the degrees in `muted` (words: 7 : 1, S206.3b; `faint` was 4.5 and 3.3). A click: the calendar, the timer's menu, the forecast |
| the right | only the arrow (10 × 6) in `accent`, its last column on x 1898, the first box's mirror: quick settings |
| what runs | before the arrow, only while it runs, 16 px from ink to ink (a letter ends in 2 px of air, a sign in none: the padding is 14 after a letter, 16 after a sign): what plays (its sign moving, the title, a dash, the artist), a timer (`accent`; a stopwatch `text`), recording (`accent`), the quiet bell or the sharing monitor, drives, downloads |
| the layout | always, while there are two to switch between (S185.2a), its ink ending 16 px before the arrow's (x 1872): small letters in `muted` while Caps Lock is off (`us`), capitals in `text` while it is on (`US`); its ink on the clock's middle (y 20.5) in both states: the capitals y 16 to 25, the small letters (the grid's rows 2 to 4) lifted 2 px to y 18 to 23 (S234.8); a click, the next |
| what changed | sound shows there for two seconds when it changes (a volume key), memory while it is above 85 %; both live in quick settings |
| lit | under the pointer, or while what it opened is on screen: `accent_text` |

One accent, the mood's vermilion; gold only in the corners. The launcher has no button (Super+Space); the
layout's mark and the window's name are not on the bar. A character the face lacks (Arabic, kana, a small
accented letter in a song's name) is drawn in Sumi UI.

## 9. Notices, the level display, the lock, login, screensaver, boot

- **Notice** (mako): a panel 47 cells wide (426 px), the sound panel's width (one column with it, S232.2), at the top right — its right hairline on
  x 1911, its top on y 42 — the next one 8 below; solid `surface`; its first row the app's icon
  (12 px, `muted`, a sign at rest; the bell for an app that sends none of ours) and the title in `text`, then the body in `muted` on 20 px lines (v9 §7: name in ink, its line muted; F26),
  aligned with the title; both on a panel heading's columns, inside the panels' pad of 20 above and under and 28 at the sides (S232.2; mako's padding 20,28,20,29: a 29th px on the left, as the icon glyph's ink stands a pixel into its advance; the icon's ink x 31–42 from the hairline, the words x 53); progress: the meter (§4). Its frame
  the fixed one (§4, S232): the hairline a window's unfocused `border`, its corner pixels drawn, the stair in each corner, no shadow, no kanagu. Critical — it stays until dismissed: the same frame, a 3 px bar
  of `accent` inside the left hairline between the two stairs (rows 7 to the 8th from the foot: a pixel of ground clear of each), the title's icon `text_on_accent` in a filled seal (18 px square on the title's row, its corners
  left out), the title `text`, and a last line with the key that takes it away: the one keycap (S232.2), the text screens' tile in `muted` — Sumi Icons Term's cells U+FF001 · U+FF000 + each letter · U+FF002 at its own 16 px, a pixel lowered (rise) to keep the 20 px row, the chord one tile as the text screens write it (`super+shift+n`: the tile font has cells for ASCII only, no Super or Shift sign) —, then ` close` `muted`
  (`src/mako/mako.patch`: stair-color, left-edge, summary-icon-seal).
- **Level display** (kawa-osd): a panel of one row — the icon (`muted`, as a notice's), the meter, the value — centred low
  on the screen; it comes with the key at once and leaves 1.2 s after the last one.
- **Lock** (gtklock + kawa-lockmod; his card, S239, S241.1, 10 Dec 2026: `tools/card/gem.py`, `tools/build-lock4.py`).
  The screen's own pixels, 1920 × 1080, drawn 1 : 1. The ground is the desk's one solid colour (§1, S206.1); no
  clock, no date. **His card** — his own drawing, face and back (the deep red and gold back he picked), resampled on its
  own pixel grid (70 × 101 the face, 71 × 101 the back) and mapped to our inks, nothing redrawn — face down, 4 screen px
  an art px (284 × 404), centred, its top at y 230. **The card keeps its own drawn border and rounded pixel corners,
  with no frame round it: the design system's one exception to frame A (§4)** — it is his drawing. On the light desk
  its cream rim would melt into the ground: there (light only, S245.1, 11 Dec 2026) its outermost screen pixels are a
  1 px `hair` line (`RULE`, a window's hairline ink; `lock-card-rim.png`), following its rounded corners step by step,
  4-connected as a window's hairline — inside its 284 px, so the box under it stays the card's full width. Dark keeps
  the card as drawn. Its inks are the
  art's own, as the chess men's (`configs/home/.local/share/fedokawaii/card/inks.txt`, exempt from the palette check).
  32 px under it the box, the back's width (284) and 40 high at 818,666: frame A only (the accent hairline: it holds
  the keys; the stair), no fill — the desk shows through (S236). Every key puts an 8 px round dot in it, the accent,
  16 px apart, the row centred, then the caret (2 × 16, the accent, still); past 14 the row stops growing. **A wrong
  password:** the card shakes sideways, −10, 10, −8, 8, −5, 5, −2, 0 px, a step every 40 ms, stepped; then the dots
  clear; it stays face down (§11). **The right one:** PAM's yes first (gtklock quits; kawa-lockmod's hook on its
  shutdown runs before the unlock), then the card turns — narrowed to its edge in 6 steps of 34 ms, every column one of
  its own sampled nearest, then widened to the face in 6 more — the face holds 1.2 s, and the desktop is there at once
  (§11). Nothing fades. What PAM says is one line of words under the box (`words`), in the desktop's face, 12 px,
  `strong`, no halo. 5 s with nothing happening and the screens go off.
- **Login** (greetd + kawa-greet): the lock itself, its own pictures (`tools/build-lock4.py`'s, copied for the
  greeter by setup) and its numbers: the desk's colour, his card, the box, a dot a key, the caret, the shake of a wrong try, the turn of the right one, the line of words
  32 px under the box in Sumi Face 12; no pointer. Typed frames of the two are the same 1920 × 1080 pixels
  (`tools/greet-proof.sh` against the lock's proof, both moods, 0 px, lg1). The right password: the card turns and its face
  holds (greetd's yes first); that last picture lies over the desktop from its first frame and is gone at once when
  the bar is drawn (§11). Boot to login to desktop is one ground.
- **Screensaver** (kawa-saver): the lock's ground alone (the desk's solid colour) (`saver-wall.png`, `saver-scene.txt`: a `plain` scene,
  `tools/build-lock4.py`), the box hidden. Away (`--idle`) the lock comes up under it once it covers the screen; the
  first key or move ends it — that key reaches nothing — and the lock is there. The screens dark: no step, no frame, no CPU.
- **Boot**: GRUB's menu and the boot splash (plymouth) in Sumi UI ×2 on the mood's ground, the
  vermilion seal and the same frame; the installer's screens likewise.
- **The installer** (`iso/`, always the dark mood: nobody has chosen one yet): the boot menu: plain words on the ink, our
  tokens only (no logo, no mascot, S242.1); the splash is our name alone on the ink, with the meter under it; the console's head is our name in letters; the menu's words PNG (Secure Boot loads no font), three
  lines, a 2 px bar counting down under a panel of the same width. Then the Linux console on a VT of its
  own: Sumi UI ×2 as a font, a 14 × 28 cell, §7's grammar in those cells on a page 72 columns wide, centred:
  the hanging scroll (7 × 4 cells) and name, a heading with its rule, rows one column in, the lacquer on the row with the
  cursor, reaching one column beyond the page each side; what must be read at once in `text`, what is not
  there yet in `faint`. One page for all the questions (the password rows in the lock's grammar: a small fire a character in the seal's red, the newest eight, the caret a bar as tall as a fire), one for the disk, one for each refusal; progress is the
  five stages one a row (done ✓ `muted`, the one at work its hourglass, still, words `text`, its count at the right edge;
  to come `faint`), a meter of cells, under it the package at hand (left) and the time left (right, from the pace).

## 10. The lessons

There is no Learn book: the lessons (`docs/lessons`, §7) are the whole course. Each lesson shows its place
(`12 of 259`, stamped ✓). `docs/fedokawaii-guide.md`, the technical
reference, stays in the repository and has no PDF.

## 11. Motion

**One move (S225.18, the owner, 8 Dec 2026: "only windows opening and closing (unroll and roll back). Every other
animation is removed … Those all appear and disappear at once. Nothing fades.")** A window shown **unrolls** from its
top edge; closed or put away, it **rolls back up** into it. Everything else on the screen is there or gone at once:
a workspace, a layout change, the lock and the screensaver, a theme switch, a new ground, a menu, a panel, a notice, a
dialog, the login's last picture, a lesson's page, a stamp, a selection's band, the focus and its hairline, a hover, the
level display, a key in the lock. Nothing on the screen loops for its own sake but the selection arrow's nudge (below) (no flame, no creature, no moving icon): a
state is drawn as it is and changes when it changes.

| move | what | curve | ms (refreshes at 144 Hz) |
|---|---|---|---|
| an app's window opens | **unrolls** in its place from its top edge: its own frame (§12: hairline and stair, tiled or floating) is the edge, its foot travelling down; closed, the frame is its two edges one on the other (its two stairs, 12 px); the picture uncovered, never scaled | de | 180 (26) |
| an app's window closes | **rolls up** into its top edge the same way, its last picture kept until it is gone | de | 140 (21) |

**The curve, p the share of the duration gone (0 … 1):** **de** (出, coming out) = 1 − (1 − p)³: it answers in the
first refresh (11 % of the way at 144 Hz in 180 ms) and settles softly. No spring, no overshoot, no bounce, no linear
move; a roll-up is the unroll's path played the other way with de again, never de reversed in time. Opening (180) is a
little slower than putting away (140): something new is looked at, something dismissed is already forgotten.

**Three moves, and only these** (S234.9, S235.5, S238.7, the owner, 10 Dec 2026): a window opening and closing (the
table above), **the selection arrow's nudge**, and **the lock card's shake and turn** (§9). Nothing else moves.

**The selection arrow's nudge** (S234.9: "it moves", the one exception to S225.18 beside the windows and the lock card).
The one pointer (§4 Cursor, §7: the 5 × 9 triangle, its tip right, `select_edge`) breathes right and back by whole
pixels, stepped — never faded, never sub-pixel — on one clock for every surface:

| frame | the triangle | held (ms) |
|---|---|---|
| rest | in its place | 640 |
| out | 1 px right | 100 |
| far | 2 px right | 360 |
| back | 1 px right | 100 |

One breath is 1.2 s: slow enough to feel alive, not busy; the far end held longest, so the eye reads a nudge, not a
shiver. A row newly reached shows the arrow at rest and the breath starts again from there. It moves **only in the
window that holds the keyboard**: a panel (kawa-panel `NUDGE`: a timer while a panel is open, only the triangle's 7 × 9
pixels redrawn) and the focused terminal (foot, patched: `src/foot/foot.patch` draws U+FF011 as itself, U+FF080 (1 px)
and U+FF081 (2 px) on a one-shot timer armed only while a pointer is on screen and the window is focused — every text
screen and TUI that draws the pointer moves with no timer of its own). An unfocused window, the locked screen (the lock
takes the keyboard) and screens off show it at rest and wake for nothing; the idle desktop runs no timer for it.

**A menu appears whole and goes whole** (S225.18; S232, 10 Dec 2026: "one frame everywhere"): a panel's menu
(kawa-panel) and the desktop's own floating windows (app-id `float`, kawa-term --float: Super+W, V, N …: popups, menus
in kind) are there or gone in one frame, never unrolled; dwl hangs nothing round them (no rods, no silk): the frame
each wears is its own.

**A theme switch or a new ground is instant**: the screen as it was is held (kawa-wash: dwl lays a still picture of it
over everything), the change is made under it, then the picture is taken off in one frame — the old mood, then the
new, with nothing half-changed ever seen; the pointer takes the new theme with it.

**The lock card** (§9, S238, S239): a wrong password shakes it sideways (−10, 10, −8, 8, −5, 5, −2, 0 px, 40 ms a step, whole pixels, stepped); the right one turns it (6 + 6 steps of 34 ms, columns sampled nearest), after PAM's yes, never before; the face holds 1.2 s, then the desktop at once.

**The rules the move keeps:**

- **The frame clock.** It is stepped by the display's own refreshes, never by a timer. Its k-th frame (k = 1 at the
  first refresh after the event) shows the curve at p = min(1, k · r / D), r the refresh interval, D the duration; a
  refresh that is missed is skipped, never waited for. The last frame is exactly at rest, at k = ⌈D / r⌉.
- **Whole pixels.** Every edge stands on a whole pixel: the start plus the distance × the curve, rounded.
- **An edge is an object**: the unroll's edge is the window's own frame.
- **A move met by another** goes on from where it stands: a window put away while still unrolling rolls up from how far
  it is open, in that share of the 140.
- **Nothing holds input** (§6): keys reach the new focus at the event, the pointer the window under it from the first
  frame.
- **Cheap.** Only scene nodes are moved and clipped: nothing is composed into a buffer
  of its own, no shader runs (dwl links no GLES). A full-screen window (a game) opens and closes at once; with
  `animations` off in dwl, windows too.
- **Proven frame by frame:** dwl's frame log through `tools/framestat.py --anim --strict` (exit 0: no refresh dropped,
  no step skipped) for the unroll and the roll-up at 144 Hz.
- The lights in the case do not move: one steady red, a value per device so they look the same by eye
  (`/etc/fedokawaii/rgb.conf`). They change on events only, a second's fade each way: the lock screen to about 30 %,
  screens off or a sleep to dark, unlocked or awake back to full (`src/kawa-rgb`). (Light in the case, not a picture on
  the screen: "nothing fades" is the screen's rule.)

## 12. Windows

- The frame (§4): the fixed frame (the bar's: square corners, the `yellow` stair, no shadow), tiled or floating
  (S221, S222).
  The focused window's hairline `accent`; the others' `rule`, the bar's border; one asking for you
  `asagi`; a fullscreen window none.
- Gaps: 8 px between hairlines — window and window, window and the screen's edge, the bar's
  hairline and a window's: the windows' tops on y 42, their outer
  hairlines on x 8 and x 1911 — exactly the bar's box's outer edges: the windows are as wide as
  the bar.
- No title bars, no client-side decorations, no rounded corners.

## 13. Icons and art

- **No logo and no mascot** (S242.1, owner, 10 Dec 2026: "this project will have no logo"): nowhere — not the app icon, the README, the boot menu, the boot splash, the installer, the login, the release notes. Our name is words in Sumi UI, nothing else. The penguin, its fetch and the ISO's tanuki are gone from the tree; `theme.sh` removes the links an older build made (`hicolor/*/apps/fedokawaii.*`, `share/fedokawaii/<mood>/logo`).

- Every icon is ours, drawn in `art/icons.txt` on Sumi UI's grid in its weight: 1 px strokes both
  ways. **12 × 12** beside words, on the em's rows 1–12, centred on the capitals (§2);
  **14 × 14** alone; the hanging scroll and Super+U's tabs **16 × 16**; the mood's head is a picture on the bar's end tile, 20 rows. Sumi Icons Term draws the same pixels,
  centred in two terminal cells. The panels' own pictures (`configs/home/.config/fedokawaii/panel-art.txt`: quick settings' rows on the
  **16 px** grid, in 1 px strokes, an instrument's 32 wide, a seal tile's 40 × 40, the seals, the keys' pictures, the months' flowers) are
  drawn by kawa-panel pixel for pixel in the theme's inks: `#` the row's ink (`muted` at rest, `strong` on or under the
  cursor), `%` a level's (lit from below), one letter a role for a second ink. Every one centred by its ink.
- One ink: an icon takes its words' ink (state colours from §5); art pieces (the head, the masters,
  the seals' numerals, the weather's pictures on the bar: tools/build-themes.py SKY) may use more,
  from the palette only. Quick settings' row pictures are art pieces too: `#` keeps the state's ink and each
  takes one second ink of its own, a few pixels with a meaning (the moon's star and the sun's disc gold, the screensaver's z's
  and the wave's curl asagi, the power stem a lit wick in flame …); red only for on (recording's lamp).
- **Kanji appear in three places only**: the workspace stamps (一–三), the bar's day kanji, and
  the lock's quote. Everywhere else — headings, menus, TUIs, the launcher — a pixel icon.
- Each thing its own picture: no two icons alike (the weather's sun is not brightness's).
- The now-playing tile does not move (S225.18): the television with its antenna (a video) and the
  cassette (sound) are one still drawing each, whether it plays or is paused, and no meter is
  drawn for the sound (the clock has no wings beside it, no cava runs).
- No icon moves (S225.18): the downloads arrow, recording's red dot (one dot while it
  records, no blink), the hourglass of a job that runs or of chess's opponent thinking
  (`hg-0`, its one frame) and the sun and the speaker of the levels are each one still
  drawing, changed only when the state they show changes.
- No caret blinks (S225.18): the terminal's block cursor (foot `blink=no`), the lock's and the
  login's caret stand still; a wrong password shakes the card (§11), it never blinks.
- **Art** — the lock's scenes and quick settings' face are pixel art made for this desktop (`tools/build-art.py`), in
  three inks at a 3 px pixel: a ramp from the mood's ink to its paper, the seal's red, and in the light mood gold.
  Wallpapers are not art of ours (S246.1): the desk's solid colour, and ten real public-domain cards, untouched.

## 14. Surfaces and their owners

Every surface and what draws it. A surface
built to this file is listed in `BUILT` in `tests/static/test_design_doc.sh`, which from then on checks its
numbers here against its files.

| surface | opened by | drawn by |
|---|---|---|
| the palette, every theme file | `kawa-theme` | `tools/wada-palette.py`, `tools/build-themes.py` |
| Sumi UI, Sumi Icons, the signs, the width tables | — | `tools/build-fonts.py`, `tools/build-icons.py` |
| Sumi Term, foot, the TUIs' columns | Super+Enter | `configs/home/.config/foot/foot.ini`, `bin/kawa-term` |
| the system menu | Super+U | `configs/setup/fedokawaii` (`bin/kawa-system`) |
| quick settings, sound, the bar's dropdowns, the power dialog | the right end, Super+X, Super+A, Super+Shift+E | `bin/kawa-panel` + `panel-art.txt` (state: `bin/kawa-quick`) |
| the bar | — | `configs/home/.config/waybar/`, `bin/kawa-bar` |
| windows' frames; notices; the level display; tooltips | — | `src/dwl/`; `src/mako/mako.patch` (the desktop's mako: the frame, the title's icon ink, the hanging indent, no "…") + mako's `config`; `bin/kawa-osd` |
| neovim's font, 2 px over the terminal's (18 of 16; rows 23 px, 44 of them, 8 px left under the last at full height: only 24 px fits exactly, too big) | — | `src/foot/foot.patch` (the escape `OSC 7700;N`) + `configs/home/.config/nvim/lua/plugins/colorscheme.lua` (the notes page not) |
| wallpapers, clipboard, the launcher | Super+W, V, Space | `bin/kawa-wallpaper`, `bin/kawa-clip`, `bin/kawa-menu` |
| art: the lock's scenes, quick settings' face | — | `tools/build-art.py` |
| motion | — | `src/dwl/`, the private wlroots, `src/kawa-saver` |
| lock, login, screensaver | idle, Super+Escape, boot | `bin/kawa-lock`, `src/kawa-lockmod`, `configs/setup/kawa-greet`, `src/kawa-saver` |
| notes | Super+N | `bin/kawa-notes` (`kawa-term --float --once`), `configs/home/.config/fedokawaii/notes.lua` |
| files | Super+E | yazi, built with `src/yazi/yazi.patch` (`configs/home/.config/yazi/`) |
| the calculator | the launcher's Calculator | `bin/kawa-panel` (`Calc`), `bin/kawa-calc` |
| the system monitor | the bar's memory, the launcher | btop, built with `src/btop/btop.patch` (its meters pips) (`configs/home/.config/btop/btop.conf`, its theme from `tools/build-themes.py`) |
| help | Super+/ | `bin/kawa-help` |
| torrents | the launcher, a magnet link, the bar's mark | `bin/kawa-torrents` (`.local/lib/fedokawaii/kawa-torrents`) |
| the prompt | every terminal | `configs/home/.bashrc.d/` |
| the lessons | Super+U → learning, the launcher | `bin/kawa-learn`, on `lib/lessons.py` and `docs/lessons/` |

**The apps we only colour** (S233: one form per element, as far as each app lets us; `tools/build-themes.py` unless
named): what is selected stands on the band (`select`), its words `text_on_select` — lazygit's row (only in the
panel you are in), btop's process, gdu's row (`themes/*/gdu.yaml`), VisiData's row and the cursor's column name
(`visidata/config.py`, foot's 24 and 25), nmtui's list, button and box (`NEWT_COLORS` in `dwl/autostart.sh`, slang's
`colorN`), zathura's completion and index, mpv's console and menu, GTK's rows, default button and selected words, Qt's
Highlight, Firefox's urlbar results, menu rows and selected words; no lacquer, no yellow, no fill of another ink. A
mark is `accent_text`, no fill, as yazi's: lazygit's copied commit, VisiData's • (its selected rows' words `strong`). The focus is the
accent's edge alone: lazygit's panel (searching too), nmtui's window, GTK's 1 px outline, Firefox's urlbar. Frames
that do not hold the keys are `edge2` (lazygit, btop, VisiData's column rules); a menu or popover of GTK or Firefox
wears the windows' frame — `rule`, square, no shadow, the stair in GTK 4's corners (GTK 3's menus none: Firefox paints
its menus from them, the stair's yellow became their ground). A field is the `inset` with the
`accent_lo` rule under it (GTK's entries, Firefox's urlbar, zathura's input line on the inset). Levels are quiet:
btop's meters the pips (U+FF00F lit `text`, U+FF010 unlit `faint`), its graphs `text`; nmtui's scale `muted` on
`edge2`. Status lines quiet: gdu's footer `muted` with its numbers `text`, VisiData's status `muted` on the ground
(the keys pressed `accent_text`), zathura's status bar `muted` on the ground, lazygit's keys line `muted`, imv's
overlay `muted`. What these apps cannot take is listed in `docs/RELEASES.md`, Known limits.

## 15. The grill list

What an exacting art director checks on every surface, in both moods, before it is done:
1. Every gap, pad and centre measured (`tools/px.py`) equals §3 — to the pixel.
2. Words: the capitals on their rows (§3), no letters touching, nothing cut, no "…", lower case.
3. Icons: 12 px beside words on one axis down a list, 14 alone, 16 the emblems; no kanji outside §13's three
   places; no two icons alike.
4. Inks: tokens only (§1); vermilion only where §1 gives it a role; contrast as measured.
5. Frame: one hairline (a window's and a notice's square with its stair, no shadow; what floats of ours its shadow and kanagu, §4); no double frame, no inner rule, no rounded corner.
6. States: hover, cursor, chosen, absent, busy drawn; one light at a time; opens clean.
7. Motion, frame by frame at 144 Hz: the timing of §11 within a frame, eased, whole pixels, no
   stray pixel, no hard edge sweeping, input never held.
8. Sizes: a narrow tile to fullscreen, none to a thousand items, the longest name — nothing cut
   or misaligned.
9. The two moods side by side: each its own world (§0), the parts identical.
10. Cost: no new process or polling where an event exists; RAM and frame time measured.
11. Whose is it: hide the name and it is still this desktop; a part that could be anybody's
    default is not finished (§0).
12. Take it away: remove each part in turn; if the surface still does its work, the part stays out.

## 16. Words: the voice and the glossary (S206.3)

The desktop speaks in one voice everywhere it shows words — the bar, notices, the panels and menus, the terminal
apps, errors, the help sheet: short, lower case (§2; proper names and the keyboard's key names keep their capitals),
plain words over jargon, a sentence only where a label will not do, and **one word for one thing**. The words of the
lessons and the chess course are reading material: sentences, their first word capitalised.

- **Errors** say what did not happen and what to do, in that order: `could not lock the screen` · `wtype is missing, so
  the bar cannot switch workspaces: fedokawaii repair puts it back`. No "error:", no code, no blame, no "!".
- **Numbers** sit in fixed slots: tabular, right-aligned, the same width at every value (the clock's seconds, a
  meter's percent, a speed, a time left), so nothing beside them moves between frames (§2, §8).
- **Units** follow a number after a space, as the SI writes them (bipm.org, the SI Brochure, 9th edition, Table 8
  and 5.4.3, read 23 Nov 2026): `45 s` · `12 min` · `3 h 10 min` · `2 d`; sizes `kB` `MB` `GB`; `%` after a space
  in sentences, joined in a meter's slot (`70%`). A column and the words beside it use the same symbol: never `m`,
  `mins`, `sec`, `secs`, `hrs` for time.
- **Absence** is said with the words of `ABSENT` in bin/kawa-panel — `none`, `offline`, `not set up`, `never`,
  `not offered` — in `faint` (§1, §5).
- `tools/voice.py` reads every string the desktop shows (its programs' literals that read as words, the help sheet,
  the bar's tooltips) and fails on a word the table says never to use, or a label that starts with a capital;
  tests/static/test_voice.sh runs it.

| word | what it is | never (shown) |
|---|---|---|
| `notice` | what mako shows for a moment (§9); Super+Shift+N clears the notices | `notification`, `notifications`, `toast`, `alert`, `popup` |
| `the level display` | the volume or brightness shown as it changes (§9) | `OSD`, `overlay` |
| `the bar` | the strip at the top (§8) | `taskbar`, `status bar`, `tray`, `dock` |
| `panel` | what opens from the bar or a key: quick settings, sound, the calendar, the timer (§4) | `flyout`, `dropdown`, `pop-up` |
| `quick settings` | the panel of the bar's right end, Super+X | `control center`, `control centre`, `action center` |
| `launcher` | Super+Space: apps, files, sums | `start menu`, `app menu`, `run dialog` |
| `app` | anything you run, a window or a terminal's | `application`, `program` |
| `workspace` | one of the bar's numbered places for windows | `tag`, `virtual desktop` |
| `theme` | dark or light (the design calls them moods; the desktop says theme) | `mood`, `colour scheme`, `color scheme` |
| `wallpaper` | what is under the windows: the solid desk or a picture (S206.1) | `background`, `backdrop` |
| `lock`, `lock screen` | locking the session; the screen that asks for the password | `screen lock` |
| `password` | what unlocks the session, a drive, the backups | `passphrase`, `passcode`, `PIN` |
| `login` | the screen you log in at; `log in`, `log out` the verbs | `greeter`, `sign in`, `sign out`, `logout`, `logon` |
| `sleep` | the machine asleep, its state kept in memory | `suspend`, `standby`, `hibernate` |
| `restart` | the machine started again | `reboot` |
| `shut down` | the machine off (the verb two words) | `shutdown`, `power off`, `poweroff` |
| `update`, `undo` | the system's new packages; going back to before them | `upgrade`, `revert`, `rollback`, `roll back` |
| `folder` | a place for files | `directory` |
| `files` | the file manager (yazi, Super+E) | `file manager`, `explorer`, `finder` |
| `picture` | a still picture: a photo, a drawing, a screenshot's file (`image` is the coding box's container image alone) | `photo` |
| `screenshot` | a picture of the screen (`~/captures`) | `screen shot`, `screengrab`, `screen grab` |
| `clipboard` | what was copied, and its history (Super+V) | `pasteboard` |
| `microphone` | the input you speak into | `mic` |
| `sound` | what you hear; its `volume` the level | `audio`, `loudness` |
| `brightness` | the monitor's light (DDC/CI) | `backlight` |
| `do not disturb` (quick settings' row: `quiet`, v9-spec 4) | notices held back | `dnd`, `DND`, `silent mode`, `focus mode` |
| `night light` | the warm screen at night | `night mode`, `blue light filter`, `redshift` |
| `delete`, `remove`, `the trash` | gone for good; taken off a list (a book, a torrent); moved to the trash (gio) | `erase`, `recycle bin` |
| `close`, `leave` | a window or a panel closed; a screen of a terminal app left (Esc) | `quit`, `dismiss` |
