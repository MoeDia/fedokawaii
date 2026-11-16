# Fedokawaii — the design system

One visual language for everything the desktop draws: the bar, the panels and menus, the
launcher, the terminal screens, the windows, the notices, the level display, the lock and login
screens, the screensaver, the boot, and the books. This file is the single truth: a surface is
built from the parts below and nothing else, every number it uses is written here, and a change
of design is made here first, then in the code (`tests/static/test_design_doc.sh` reads the
numbers back against the configs of every surface already rebuilt to it, §14).
The sections keep their numbers (scripts cite them: §7 is "text screens" wherever it is named).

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
| art (the heads and the saver are engraved paintings, everything else stays pixel art: the lock and the login too, LK-2) | an engraved Hannya, carved war in a torch-lit hall | Schongauer's angel in an indigo wash over Hokusai's kind of sea |
| the lock (LK-2 "dmg"; `tools/build-lk2.py`) | a Game Boy screen at night, four indigo shades (`cdd0ee` `8a8fc8` `464b8a` `14173a`): a tanuki guarding a shut, roofed temple gate, pines, two stone lanterns, the stars twinkling | the same screen by day in the old green-grey shades (`d2d9b2` `98a47c` `57634a` `1e281e`): the same tanuki, gate, pines and lanterns, no stars |
| the lock's wallpaper (`build-lk2.py` paper()) | deep lacquer: the ground `181715` at the edges, lifted OKLab L +.018 to the middle by a soft round vignette, a fine brushed grain (sd .0024 L, under 2 % peak to peak); the frame `2d251e` stands 1.18:1 above it, its lit bevel 1.59:1 | warm washi: the ground `e8e3c2` lifted +.022 to the middle, a grain and 260 faint fibres (±.007 L); the frame `36382e` 9.3:1 |
| its words | the tanuki's line in his box: "Who goes there?" | the same |
| the ISO's tanuki (the lock's world on the boot; `TANUKI`, `TTAIL`, `PAL2` of tools/lk2-parts.py, read as text by tools/build-iso-art.py) | the boot menu: the lock's guard with his tail and staff in the lock's four shades, ×3 on the castle's pixel grid, his soles on the menu plate's top edge, centred; the disk page: his outline's gaps in one ink, 3 × 2 console tiles | — (the boot is always ink) |
| the ISO's castle (tools/build-lockmap.py, props in art/lockmap.txt: 640 × 360, `dark/lock-map-shiro.png`; the boot menu's art, tools/build-iso-art.py) | shiro, the castle at night, its catacombs under the hill | — |
| the typing lesson (no hands, no big keyboard) | one calm block: typed text in `text`, untyped `faint` (4.55:1), a mistake a thin `accent` line under it, a steady 1-pixel-of-the-grid caret; under it ten ring dots in an arc, the next key's finger filled `accent`, its key-cap over it after 0.9 s without a key; Ctrl+B a faint outline board (`edge2`, a finger-paper dash per key) | the same, untyped `muted` (4.79:1) |
| the chess board and men (retro pixel men, the board in our colours, no wood; `art/chess-men.txt` → `tools/build-chess-men.py`, inks `tools/build-chess-inks.py`) | flat squares: black urushi and a muted stone; men drawn on a 20 × 20 grid, doubled to the board's 40: a 1 px outline, three tones lit from the top left (bone; iron with a grey edge); one hairline frame, no shadow; coordinates in Sumi UI (1 × on squares of 40 and 80, 2 × on 120), the other square's ink at 3 : 1; the last move a 24 % accent wash, the picked-up man an art pixel's accent line, the keyboard's place its corners (deep lacquer on stone, where the accent is 1.1 : 1) | washi and a soft indigo-grey; porcelain and indigo-ink men; coordinates toward the text at 3 : 1 |
| the head (the browser's new tab: the bar's skull, art/icons.txt `@skull`; the boot splash and the installer's crest draw the logo instead (art/logo.txt: splash ×26 in tools/build-logo.py's dark inks, its seal stamped red past the half; crest ×22 in console tiles, frame `strong`, seal `accent`, label the ground; S109.1); `fetch NAME` keeps it as `skull`) | the skull (classic, filled, its sockets holes), `accent_text`; fetch's skull in vermilion `eb5324` | the same skull in the light's `accent_text` |
| fetch's picture (no name: the logo, S109.1; `fetch inventory` keeps S108's inventory) | the logo (art/logo.txt) at 2×, 30 × 22 px in half blocks: ink `e7cfa1`, label `2c2a26`, seal `eb5324` (tools/build-logo.py's INK); the facts beside its lines 2 to 9 | ink `122625`, label `fffbe8`, seal `c8401c` (by `~/.config/fedokawaii/current`) |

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
| `faint` | `907e5d` Light Brownish Olive → Ecru 0.25 | `8b917f` text → ground 0.6 | what is not there yet ("none"), an empty workspace's numeral |
| `muted` | `cab596` Ecru → Ivory Buff 0.2 | `586459` text → ground 0.36 | secondary words: values, a key's action, the layout's mark |
| `text` | `e7cfa1` Ecru → Ivory Buff 0.9 | `122625` Deep Slate Green → Black 0.3 | names, rows, body |
| `strong` | `f5ecc2` Sulpher Yellow | `121b1b` Deep Slate Green → Black 0.7 | a heading's name, a notice's title, the time, a state that is on |
| `accent` | `eb5324` Jasper Red | `a84222` Brick Red | vermilion fill: the bar's end tiles, the workspace stamp, the focused window's hairline |
| `accent_hi` | `f47b58` Jasper Red → White 0.2 | `cb6336` Brick Red → Apricot Orange 0.45 | vermilion lit: a vermilion tile under the pointer, a key held down, a stamp's thump (§11) |
| `accent_lo` | `82241f` Vandyke Red | `953321` Brick Red → Vandyke Red 0.5 | dim vermilion: an unlit segment on a vermilion fill |
| `accent_text` | `f47b58` = `accent_hi` | `a84222` Brick Red | vermilion ink: a heading's icon, US, a failure's mark — never words to be read (no red on sumi reaches Lc 60: the words beside the mark are `text`) |
| `text_on_accent` | `111314` | `f8f3d8` | ink on vermilion |
| `select` | `181715` ground (no band) | `e8e3c2` ground (no band) | what is selected (§4): NO band — it is the ground itself; the cursor changes colour (`text_on_select`), it does not fill |
| `select_hi` | `46271d` 181715 → Jasper Red 0.24 | `dcbd9b` e8e3c2 → Brick Red 0.24 | … held down by the pointer: 24 % |
| `select_edge` | `eb5324` | `a84222` | … yubi, the cursor's pointer in the gutter left of the row (the panels; a terminal list: its 2 px edge): the seal's red |
| `text_on_select` | `f8a17a` f47b58 → f5ecc2 0.32 | `713724` a84222 → 121b1b 0.35 | … the name and picture of what is selected: a vermilion lifted to ≥ 7 : 1 on every ground (APCA Lc 60) |
| `lacquer` | `82241f` Vandyke Red | `82241f` Vandyke Red | the toolkits' own selection and default button (GTK, Qt: no edge can be drawn there): the lacquer (漆), one in both moods |
| `text_on_lacquer` | `f5ecc2` | `f8f3d8` | every ink on the lacquer |
| `asagi` | `82c1b4` Venice Green → Ecru 0.25 | `00726a` Light Porcelain Green → Dusky Green 0.45 | lit: a bar tile under the pointer or open; something asking for you (a meter's gold and indigo: `hp*`, §4 Meter) |
| `flame` | `f68c50` Apricot Orange | `a84222` Brick Red | fire: the torches and lanterns, a meter's segments over 80 % |
| `gold` | `c5a56e` Isabella Color | `e2b540` Yellow Ocher | metal and leaf in art only (rod caps, a halo, a demon's eyes, the torches' brass) — never words |
| `lit` | `e7cfa1` | `122625` | an inverted chip's fill: the editor's selection, a TUI's marked items |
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

Contrast — by APCA first (APCA-W3 0.0.98G, its Lc: light words on a dark ground read weaker than
the WCAG 2 ratio says, so the dark mood is set by Lc), and the WCAG 2 ratio beside it. Each role
has APCA's level for what it carries, on every ground words stand on (the panels', a solid
surface, a key's fill, the bar's tile): `text` and `strong` Lc ≥ 75 (words read at length),
`muted` ≥ 60 (a label, a value), `accent_text` ≥ 45 (an icon, a mark, a large glyph), `faint` ≥ 30
(words only spotted: "none", "off"). The band a TUI lays behind a selected line or a changed word —
the terminal's black, `ansi0` — carries that row's own words (`text`, `strong` ≥ 75 on it), never
muted or faint ones; in the light mood it is a step lighter than the frames' `edge` for that
(Sulpher Yellow → Isabella Color 0.4, `e2cfa0`: text 75.6 on it, 73.9 on edge). Sources:
.claude/notes/design-research.md rule 14 (APCA in a Nutshell). APCA ties Lc 75 to 16 px at weight
500 or 14 px at 700; we hold 14 px Sumi UI at regular weight to it because a pixel face draws every
stem one whole pixel at full coverage, with no smoothing to thin it — it reads as a heavier weight
does.

The steps, so the order reads at a glance: each word ink ≥ 15 Lc below the one above it on the
ground — dark: strong 94 · text 78 · muted 63 · faint 34; light: text 86 · muted 64 · faint 43, with
`strong` (87) above `text` by its hue and its place (both are ink on paper, near black: no darker
ink is left), never by lightness. The terminal's 7 and 8 (`text`, `muted`) keep the same step: 15
(dark), 22 (light).

Vermilion is a mark's ink, never a reading one — no red on sumi reaches Lc 60: an icon, a mark, a
seal, a short value that needs you (the bar's memory when high, a running timer's digits, "1 to
fix", "due"), a link (one word or two to follow, underlined by the toolkit). Words to be read — a
failure, a message, a sentence — are `text` (or `strong`), with a vermilion ✘ or icon before them
(lib/common.sh's rows, verify, the lock's message in `strong`, Neovim's diagnostics: the sign and
the underline in the severity's ink, the message `muted` at the line's end, `text` in the float).
`accent_text` is `accent_hi` in the dark mood: Jasper Red toward white (the seal's own hue, lit),
Lc ≥ 47 on every ground.

The old masters' pictures and fetch's take three art tones besides the roles — `art_umber`
(`65583f`, Light Brownish Olive → Black 0.22), `art_olive` (`9a8767`, Light Brownish Olive → Ecru
0.4), `art_kinari` (`d4bf9a`, Ecru → Ivory Buff 0.45): the dark ramp's even steps between the stone
and the cream (tools/build-masters.py reads its ramp by name); never words.

Lc · ratio:

| on | faint | muted | text | strong | accent_text | asagi |
|---|---|---|---|---|---|---|
| dark `ground` | 34 · 4.5 | 63 · 9.0 | 78 · 11.8 | 94 · 15.1 | 49 · 6.7 | 61 · 8.7 |
| dark `key` | 33 · 4.2 | 62 · 8.3 | 77 · 10.9 | 93 · 13.9 | 48 · 6.2 | 60 · 8.1 |
| dark `tile` | 33 · 4.1 | 62 · 8.1 | 77 · 10.6 | 93 · 13.6 | 48 · 6.0 | 60 · 7.9 |
| light `ground` | 43 · 2.5 | 64 · 4.8 | 86 · 12.2 | 87 · 13.5 | 62 · 4.7 | 61 · 4.5 |
| light `key` | 52 · 2.9 | 73 · 5.6 | 95 · 14.1 | 97 · 15.7 | 72 · 5.4 | 71 · 5.2 |
| light `tile` | 53 · 3.0 | 75 · 5.7 | 96 · 14.4 | 98 · 16.0 | 73 · 5.5 | 72 · 5.3 |

Ink on vermilion (`text_on_accent` on `accent`): 5.1 dark, 5.4 light — a mark's (the bar's seal), never
a row's. What is selected changes colour and has no band: its words and picture `text_on_select` on the ground, ≥ 7 : 1 (`select` is the ground; 8.7 dark,
7.1 light; the lacquer's, in the toolkits: 8.0, 8.5): `tools/contrast.py` measures every selected and highlighted state of every surface from
the files the desktop ships (words ≥ 7, icons and matched letters ≥ 4.5, a large glyph or a
meter's level or a shape ≥ 3) — and by APCA (`--apca`: the roles above, the selected states at Lc 60 for
words and 45 for marks; the workspace seal's black numeral is measured and kept by the owner's
word, Lc 41 dark, 24 light) — and tests/static/test_contrast.sh fails under any of them.

## 2. Type

| face | built from | licence | size | cell | line | where |
|---|---|---|---|---|---|---|
| **Sumi UI** | JF Dot 東雲 Shinonome Gothic 14, the regular weight, repaired; Latin Extended-A composed from its own letters; Cozette 1.30.0 for Greek, Cyrillic and the rarer signs (`tools/build-fonts.py`) | public domain + MIT | 14 px | 7 px a letter, 14 a kanji or kana | 20 (a row) | the bar, panels, menus, the launcher, notices, the level display, lock, login, saver, boot |
| **Sumi Term** | UDEV Gothic NF 2.2.0, regular, no ligatures (JetBrains Mono's letters, BIZ UDGothic's Japanese, Nerd Fonts) | OFL 1.1 | 16 px | 8 × 20 | 20 | foot: every terminal screen, the TUIs, Neovim |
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
- **Sumi Term** is UDEV Gothic NF installed as it comes (`lib/upstream.sh`, its files pinned by
  SHA-256; "UDEV Gothic" is its licence's reserved name) and named "Sumi Term" by fontconfig's
  alias (`configs/setup/60-fedokawaii-pixel.conf`), drawn smoothed in grey with light hinting. In
  foot's 20 px line (`line-height=20px`) its ascent and descent round to 16 + 4: the baseline
  16 px down, capitals on rows 4–15 (their middle the line's); foot draws box drawing itself,
  so `─` is one pixel on the line's row 10, the same row as a panel's rule (§4).
  Chosen over Iosevka, JetBrains Mono, Maple, Commit Mono and Monaspace by render trials
 : the only one with the 8 × 20 cell, Japanese and the Nerd glyphs
  in one stable file.
- **Other people's apps** keep a reading face, not ours: Noto Sans (GTK and Qt apps, mpv's
  subtitles, imv's overlay, satty's text) and UDEV Gothic NF for their monospace, set once in
  `configs/home/.config/fontconfig/fonts.conf`, dconf and qt6ct. Sumi UI and Sumi Term belong to
  the desktop's own surfaces (bar, menus, notices, lock, greeter, terminal); an app never gets Sumi
  UI, and a desktop surface never gets Noto Sans.
- No scaling anywhere at 1080p: dwl's monitors at scale 1; nothing sets GDK_SCALE,
  GDK_DPI_SCALE, QT_SCALE_FACTOR or Xft.dpi — sizes are the pixels written here.
- Words are lower case (proper names keep theirs: Fedora, Bluetooth, LG ULTRAGEAR).
- Numbers are tabular, right-aligned in a column. Nothing is ever cut with "…": a long name is
  shortened at its source, or its end goes with nothing in its place.

## 3. Grid (pixels, at 1×)

**The cell is the terminal's: 8 × 20.** Every surface — panels drawn in pixels and screens drawn
in characters alike — lays its columns on 8 px and its rows on 20 px, so a menu, a terminal
screen and the bar's paper share one rhythm.

| name | px | cells | use |
|---|---|---|---|
| cell | 8 × 20 | 1 | a column and a row |
| row | 20 | 1 row | a list row; a line of words in a panel or a notice; a terminal line; the bar's paper |
| words in a row | — | — | the em on the row's rows 3–16: capitals on 5–14 (5 rows of air above and below), the rule on 10 |
| gap | 8 | 1 | between tiles and keys; an icon's column and its words; between windows; windows from the screen's edges |
| pad | 16 | 2 | inside a panel, from its hairline to the content, all round (a terminal screen: foot's 8 + the screen's own margin of one cell) |
| hairline | 1 | — | the frame of everything that floats (§4) |
| shadow | 2 | — | two rows under a hairline (each a pixel further right), one column beside it (§4) |
| icon | 12 × 12 | — | beside words, on the em's rows 1–12 (centred on the capitals) |
| icon alone | 14 × 14 | — | where no words follow: the layouts, an icon-only key |
| emblem | 16 × 16 | — | the bar's workspace stamp (glyphs) |
| lantern | 24 × 33 | — | quick settings' button, free-standing at the bar's right end, no tile (S109.3b): a red paper lantern with a yellow bolt, 12 × 12 at 2× (tools/build-themes.py LANTERN: outline dark `e2b540` light `122625`, paper `eb5324` / `d4471c`, bolt `ffe27a`, caps `fbe6a0` / `986f2d`) on the bar's rows 9–32, hanging from the screen's top edge on a 2 px cord (rows 0–8, red and gold every 2 rows: dark `eb5324`/`e2b540`, light `a84222`/`986f2d`); it sways 0 1 2 2 2 1 0 −1 −2 −2 −2 −1 px, a step every 167 ms (kawa-bar cat names the frame f0–f11 of lantern.png, 12 × 30 × 33: 1 px more each side for the keyline), the cord a straight line from its fixed knot to the cap; at rest on x 1886–1909 (10 px from the screen's edge), 11 px after the weather's tile; a keyline runs round it and its cord (`0c0c0b` in the dark, the ground `e8e3c2` on the paper: the outline 9:1 or more against it, so on any wallpaper one of the two stands 3:1 or more; measured over the pack's 237 wallpapers, S123.2: the edge under 3:1 fell from 24 % to 3 % in the dark and from 19 % to 6 % in the light, what is left the cord's stripes and the foot's last row); lit (open, or under the pointer) its paper glows `f47b58`, in the dark its outline a paler gold `fbe6a0`, never blue (lantern-lit.png); the click opens quick settings; measured at rest under 1 % CPU (ledger r28-s109d). Its weather neighbour, the status group's last tile, 11 px before it: the sky's monoline glyph (sun, moon, the two mixed skies, cloud, fog, rain, snow, storm) and the temperature, colour on the glyph alone (the sun `gold` dark `e2b540` light `986f2d`, the moon `mauve`, every other sky `muted`; the figures in `text`), all `muted` once over an hour old; never gone: with no forecast (coming, offline, no place set) the cloud and `–°` in `faint`, the tooltip why; the clock's AM/PM in `mauve` (dark `d0aed0` Lc 62, light `845a8e` Lc 71 on the tile) |
| icon column | 16 | 2 | a row's picture (16 × 16 at most), centred in it by its ink |
| right inset | 8 | 1 | a row's value, keycap, seal or dot ends this far inside the cursor's band: as its icon starts (§4) |
| edge | 2 | — | the cursor's: the seal's red at the band's left |
| indent | 8 | 1 | a heading's rows start one cell further in than the heading |
| heading, GUI | 20 + 8 | — | its row, then 8 px of air; 20 px above it (none at the top of a panel) |
| heading, TUI | 1 + 1 lines | — | its line, then a blank line; two blank lines above it (none at the top) |
| content | 376 | 47 | a panel's inner width: the sound panel, a notice, the launcher (410 with pad and hairlines) |
| key | 20 high | 1 row | a key button: its 1 px frame inside the row |
| keycap | 16 + 1 high | — | a key named (§4): rows 2–17 of its row, a lip on 18; 14 wide (a letter, a picture), a word its letters and 4 either side; 2 apart in a chord, 4 between two |
| seal | 16 × 16 | 2 | a switch's state (§4): rows 2–17 of its row, at the right inset, or against the row's key, 2 px apart |
| meter | 158 × 10 | 20 | tairyoku, an HP bar: a 1 px rim round a trough, 3 px of brass at each end, the fill (152 px between the brass) lit from above, a notch at each quarter; one pixel of fill per 0.66 % |
| instrument | 2 rows | 40 cells of meter | a level (§4): its picture 24 × 24 centred in the first 32 columns (x 12–35) and on its two rows (8 px above and below), its name and number, the meter (318 px) on the second row, from x 50 of the content to its right inset; two instruments 8 px apart |
| quick row | 24 high | — | quick settings' rows (more air): a row's contents centred on it (the 20 px row 2 px down); 16 px of air above a section's label, 4 under it |
| seal tile | 64 × 64 | 8 | a dialog's choice (§4): 12 apart, its picture 40 × 40, the word's row 8 under it |
| stamp | 26 Ø | — | the workspace's vermilion seal on the bar (an emblem), its numeral 16 × 16 inside (thump 28) |
| app icon | 16 × 16 | — | the launcher's: an app's own icon at its native 16 px, centred in the row; one of ours (a character of the icon font) in the row's own ink — `muted` at rest, the select ink under the cursor, as quick settings' rows (S114.9: until 13 Nov 2026 every one was vermilion, the one loud column among the menus) |
| bar | 33 | — | 4 air, hairline, 24 paper, hairline, 2 shadow, 1 air (the clock's finials: rows 1–32) (§8) |
| window gap | 8 | 1 | 8 px between hairlines: window and window, window and the screen's edge, the bar and a window (the windows' tops on y 38) |

## 4. Parts

- **Frame** — one for everything that floats on the screen: the bar's tiles, windows, panels,
  menus, notices, tooltips, the level display. A 1 px hairline round it, its four corner
  pixels left out (the corner is not a sharp square), and the shadow the bar's tiles have always
  had (light from the top left): under the bottom hairline two rows — the first, deeper, from a
  pixel in to under the right hairline, the second, lighter, a pixel further right — and one
  column, lighter, right of the right hairline from its second row down. The hairline's ink: dark — `text` at 50 %; light — `strong` at 84 %; the shadow's: dark —
  Black at 67 % then 31 %; light — umber at 43 % then 19 % (`KAMI` in `tools/wada-palette.py`).
  Panels and the level display carry **kanagu**: a 12 × 12 brass chest fitting in each corner on the hairline, one arm along each edge, a 2 px rivet in the crook (`kanagu_hi`, `kanagu`, `kanagu_lo`, `kanagu_rivet` in panel.conf; `KANAGU` in kawa-panel). Windows carry them too (dwl: four 12 px scene buffers over the hairline, the brass read from dwl.colors, composed once per theme; the pointer goes through them; a dissolve and a closing ghost take them along). Notices carry them too (mako: `kanagu-color` in the theme's mako file, four colours; src/mako/mako.patch draws the same art over the corner pixels it leaves out, notices at least 24 px tall; the critical bar passes under them). Bar tiles carry a 6 px variant (`KANAGU_T` in tools/build-themes.py: arms of 5 on the hairline, a rivet pixel in the crook, the corner pixel clear), drawn into `kami-tile/red/red-lit.png` (16 wide; the picture sliced 9 7 8 6, laid 1 : 1 by `border-image-width`, the paper only in its first column, the background paints the rest).
  Never rounded, never a second frame inside (no inner rule, no bevel). On panels, notices and windows the hairline is laid opaque on the ground it frames (`solid_hair` in tools/build-themes.py; windows since S114.7: seen through, a window's hairline took the wallpaper's tone under it and no two were alike — dark `80735b`, light `343a35`): they hang with their right hairline on a window's, and a see-through one let the window's border draw a second line. One border per surface: `tools/border-check.py` fails a picture with a double, or with a tick: a line leaving a corner along a hairline and stopping within 40 px (a window's border cut off just past the corner) — the window's border running on past it is the window, not a tick (tests/static/test_single_border.sh). Designed inner lines are not doubles: the power dialog's 2 px silk (the scroll's mount), the critical notice's 3 px bar.
- **Panel**: `ground` at the terminals' see-through (kawa-glass, the owner's transparency: what
  lies under it — the wallpaper, a window and its words — shows faintly, at 4 %; everything the
  panel draws is opaque), the frame, 16 px of pad, content on the grid. Sized to its content in
  whole cells.
- **Heading**: its icon (12 px) in `accent_text` in the icon column at the content's first cell,
  its name in `strong` from cell 3 (x 24), 8 px, then the **rule** — **waku**: the
  1 px `edge2` rail on the row's row 10 (the minus's), a 1 × 3 brass stop at each end, a brass stud (a plus, 3 × 3)
  every 17 px, centred so the rule is its own mirror, in the corners' kanagu inks; never taller than 3 rows, no red —
  to the content's right edge. Only a heading carries it: a section label's rule stays plain `edge2`; the bar, the
  notices and the power menu draw none. Air: §3. Every part of a panel opens
  with one.
- **Row** — one grammar everywhere: its picture in the icon column at cell 1 (x 8–23, centred by its ink), its name
  in `text` from cell 4 (x 32); at the right end, ending on the right inset (8 px in from the content's edge — a row is
  symmetric in its band), its marks (a keycap or a seal), before them a value in `muted`, right-aligned, two cells or
  more after the widest name; nothing there (§5) `faint`. A row that only shows (a week of weather, a help line) is
  never a choice: the cursor and the pointer pass it by. Pictures only where they differ: an icon repeated on every
  row is noise (the timer's lengths have none).
- **Cursor** (the keyboard's place): the row's place — the content's width, the heading's
  own, so band and rule end on one line — tinted `select`, its first 2 px `select_edge`; the name and the picture
  `text_on_select`; everything else keeps its own ink, so a thing that is on stays so and red never fights a band. Held
  down by the pointer the ink goes strong (no band).
- **Keycap** (wherever a key is named): a small tile, `key` paper in a 1 px `edge2` frame with its corners left out, a
  lip of `edge2` under it, its label in `muted` centred by its ink. Super is the hanging scroll, Shift its arrow, 10 × 8 and 8 × 8,
  pictures of `panel-art.txt`; a letter as the sheet writes it (case is meaning); the other keys a short word (enter, tab,
  print). A row's own key stands at its right end and does the row; a menu with the sheet's words as names draws them so
  (`kawa-menu --caps`). In a text screen a key is a cell-high tile: ` key ` in `strong` on `edge`, foot's slots (§7).
- **Hints** (a panel's footer, the keys of a fixed panel): a row of keycaps and what each does in `muted`, from the rows'
  inset, two cells apart, 8 px under the content. Each is its key or a click; the cursor never lands there; the
  pointer makes it `strong`.
- **Section label**: a word in `muted` at the content's first column, 8 px of air, the rule to the content's edge — lighter
  than a heading: no icon. 8 px of air above it, none under: it belongs to the rows it heads.
- **Seal** (a switch's state, instead of the words on and off): a hanko 16 × 16. On: inked in `accent`, a ring carved out —
  maru, yes —, its rim chipped by one hand. Off: blank, its outline `faint`, the same chips. A word beside it only where it
  says more ("15 min", "4000K", "games · off").
- **Key**: one row high, `key` fill, 1 px `edge` frame inside the row; its icon and name centred
  by their ink. Two or three share a row, 8 apart, the row the content's width; an icon-only key
  is 20 × 20.
- **Quick settings** (Super+X, the lantern on the bar): a list with presence. No masthead (the panel starts with
  the brightness): the two levels as instruments first, 8 px apart. Then the rows (24 px, §3) under their labels: screen (theme, night light, do not disturb,
  screensaver, freesync, wallpaper), sound (share sound, while kawa-quick reports it), connect (network, Bluetooth, devices
  while it is on, drives, backup), capture (screenshot, record, read text), power (the lights while kawa-quick reports them,
  screen off, power). Each row its own
  picture, hand-drawn on the 16 px grid; its value in one column (x 331, right-aligned), its marks in another: every row its key at the
  right inset, the chord that does it anywhere, else a letter of its own here (never h j k l, the cursor's), its last cap in one
  column; a switch's seal against it, 2 px apart, every seal in one column. The menu teaches them. Red only for on: a seal inked, a recording's dot. Enter, its
  key or a click switches it in place or opens its own menu.
- **Instrument** (a level, where it is the point: quick settings, the sound panel, the brightness): two rows, one choice. Its
  picture alive in the first columns, 24 × 24, drawn by code from the level and yubi's clock (a pose every 150 ms, only
  while a panel shows it; kawa-panel `lantern_px`, `furin_px`) — a paper lantern (chōchin), unlit and dark at 0, its paper
  glowing warmer from the flame out as the level rises (dark: `edge` → `flame` → `strong`; light: `lo` → `gold` →
  `accent_hi`), a halo of `flame` past 70 %, its flame flickering; a fūrin, glass (`asagi`) with a painted fish (`accent`),
  its clapper (`gold`) and red paper strip swaying wider and its sound arcs (`muted`, one to three) growing with the sound,
  still and faint while muted. A click on the picture: the brightness out and back to its last level, the sound muted
  and back —; its name, and its number
  right-aligned at the top (`strong`, the unit `muted`); under them the meter, the same bar 318 px long, its notches
  under no tick of its own. A click or a drag on the meter sets the level, the wheel anywhere on it ±5; a click on its
  words does what Enter does.
- **Meter** (tairyoku): its icon and name as a row's, then the bar (158 × 10, §3),
  right-aligned before the value. Trough `hp_trough` in a 1 px `hp_rim`, 3 px of brass (`kanagu_hi`, `kanagu`, `kanagu_lo`) at each end,
  the fill 152 px between them: top row `hp_hi`, middle `hp`, two foot rows `hp_lo`, its front column `hp_hi`; past 80 % of the run
  `hp_fire`, `hp_fire_hi`, `hp_fire_lo` (it reddens as it rises). Dark: maki-e, gold (`yellow`, `byellow`, the light mood's yellow) and vermilion on
  black lacquer; light: a print, Hokusai's indigo (`bblue`, `blue`, `bteal`) and the seal's red on washed paper. A notch each quarter,
  2 px at the top and the foot of the trough: `hp_rim` where unlit, `hp_trough` where the fill passes. Muted: the fill hollow (its top and
  foot rows only). The cursor's tint changes no ink of it. A click or a drag anywhere on it sets the smallest level that lights the pixel under the
  pointer (the brass: 0 or 100). The level display (kawa-osd) draws the same bar to the pixel.
  Where a meter is glyphs, not pixels, it keeps tairyoku's inks without the brass: the downloads mark's tray in the bar
  (`C_HP`, its front column `C_HP_HI`) and the ten cells of a text screen's meter (Super+R's books, torrents: foot's 34 the
  fill, 35 the front cell, 19 `edge2` the hollow). Progress never takes the fire: nearly done is no danger.
- **The sound panel**: sound — the level as quick settings has it, mute and the mixer as rows with their keys (m, x) ·
  output and input — a row a device under its own short name and picture (a screen, a jack, headphones, a microphone),
  the one in use with the hanko's dot · at the input's foot mute microphone and test mic (n, t).
- **Dialog** (the power menu, Super+Shift+E): centred on the screen, the desktop dimmed 40 % behind it (Wada's Black, a window
  of its own, no key, no click). Five seal tiles in a row (lock, sleep, log out, restart, shut down), their pictures carved
  at 40 × 40 in 2 px strokes, the word under each and its key's keycap under the word (l s o r d, `muted`; `text`
  on the tile under the cursor). Under the cursor a tile is inked (`accent`, its picture carved out in
  `text_on_accent`); blank else (`key` paper in a 2 px `edge2` rim, its corners stepped, its picture `muted`); both chipped
  by one hand. Its foot: how long the machine has been up, `muted`, centred. What cannot be undone asks twice: the first
  press lights the seal (`accent_hi`) and says "press again to shut down" in the foot's place, `strong`; moving away takes
  it back; a held key's repeat or a double click (under 350 ms) is no second press.
- **The calendar**: the month's flower in the heading (the twelve of the hanafuda: pine, plum, cherry, wisteria, iris,
  peony, bush clover, pampas under the moon, chrysanthemum, maple, willow, paulownia), the week it is at the heading's
  end. Sunday in `accent_text`, Saturday in `ai` (indigo), as a Japanese calendar has them; today a filled seal, the row's
  height square, its corners left out, its digit `text_on_accent`; the days of the months either side `faint`. Hints in
  its footer: ← previous, → next, t today.
- **The timer**: the hourglass in the heading alone. While one runs, under it, alive, each second: a timer's sand bar (`sand`,
  running out) and its time, a stopwatch's picture and its time. Then the lengths, aligned, no icons, the unit `muted`, each
  with its key (1–5); the stopwatch with its own picture (s); cancel while one runs (c).
- **Stamp** (the bar's workspace seal): a round vermilion seal 20 px across (22 as it lands), clean-edged, its
  numeral (一 to 三, drawn 16 × 16 for it) in Black, wholly inside the circle.
- **Chosen** (one of several: an output, a mode): a vermilion dot, 6 px round, in the row's
  value column — the hanko's mark.
- **Tooltip**: a panel one row high on the solid `surface`, pad 8, words only (the bar's: GTK's
  tooltip window keeps a border of its own, so `style.css` pads the label by what is left).
- **The launcher** (Super+Space or the scroll): a panel 47 cells wide and always ten rows tall (it
  never jumps while you type): the line you type on, then the entries — each an app's own 16 px
  icon, or ours for what has none (a terminal program, a page, a helper); a sum or a conversion
  is answered live in the first row and copied by Enter.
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
| cursor (the keyboard) | the row bare (no band); yubi, a 6 × 9 px pointer (rim `yubi_rim`, body `select_edge`, lit edge `accent_hi`) 11 px left of the row, bobbing 0 1 2 1 px right, 150 ms a pose (only its 11 px of gutter drawn again); its name and picture `text_on_select`, every other ink its own; a menu opens with it on its first choice, Enter acts at once | the same (fzf: bg+ 24, fg+ 25, the pointer a 2 px glyph in 16) | — |
| chosen | the vermilion dot (§4) | `●` in `accent_text`, in the value column | — |
| on · off | §4's seal, inked or blank; a row's icon `strong` on, `muted` off | the words `strong` "on" · `faint` "off" | — |
| absent | `faint`, and the word says why ("none", "no DDC/CI") | the same | the tile is not there |
| busy | its icon moves (§13) | the same icon's frames | its icon moves |
| asking for you | — | — | the workspace's numeral `asagi`; the window's hairline `asagi` |
| high | a meter's last fifth `hp_fire` | the same | — |
| failed | its mark (✘) `accent_text` in the icon column, the words `text` (§1: red carries no words) — a wrong password asked again: the title `MARK⇥words` | the same | — |

Motion — how any of these changes over time — is §11.

## 6. Behaviour

- **One at a time**: opening any menu, panel or popup (the bar's dropdowns, quick settings, the
  launcher, Super+U/V/W/N/C/R//) closes whichever is open.
- **Where it opens**: from a bar tile — centred under it, its top hairline on y 38 (the windows'
  tops), kept 8 px inside the screen; the date's own (the calendar, the timer) centred under the
  bar's middle, a click or a key alike (`kawa-menu --drop --middle`); from a key — at its own
  place: quick settings and the bar's right-hand dropdowns under the right end (their right
  hairline on x 1911); the launcher, Super+U, N, V, W, R and / centred on the screen (the
  launcher 410 × 302 with its hairlines: left hairline on x 755, top on y 389).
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

The same grammar in characters (Sumi Term, 8 × 20 cells); columns counted from the screen's
content, inside its margin of one cell:
- **Heading**: its icon (Sumi Icons Term, two cells) at column 0 in `accent_text`, its name from
  column 3 in `strong`, a space, then `─` in `edge2` to the content's last column. A blank line
  under it; two blank lines above it (none at the top of a pane). No dashed rule anywhere.
- **Row**: its icon at column 1, its name from column 4 in `text`; a value right-aligned a column in from the
  content's last (the cursor's band reaches a column past it: two columns from the band's end, as the icon from its
  start), `muted`.
- **Text** under a heading (a statement, a question, a message) is a paragraph: at the heading's
  column (0). What it lists — the files it copied, the outcome's row (`✓ finished`) — is a list:
  one cell in (column 1), as rows; the key that closes or goes back, at column 0 again.
- **Chess** (kawa-chess, minimal): no pictures beside words. Its headings are words
  only, the name from column 1 in `strong` and the rule; no opponent's face, no "you" icon. The game's panel keeps one
  edge, column 1: the heading, the goal, the players (name and clock on a line, the level `muted` under the opponent's,
  the hourglass at the value's end while they think), the moves, the input's chevron and the keys.
- **Facts** (a key and its value: status, the backup's and the drive's panes): the key from the
  heading's name (column 3) in `muted`, padded to the longest, two columns, the value in `text`.
  A value in parts ("1 Nov 2026 · 6 days ago"): what it is in `text`, what follows — when, how long, where to
  go — `muted` unless it asks something of you (low, restart for it, repair); the dots `faint`, two columns of air
  each side where the line fits, else one.
- **Search line** (a list long enough to filter): the chevron in `accent_text` at the rows' icon
  column (1), what is typed — or the ghost words saying what the list holds, `faint` — at their
  names' (4); the count right-aligned to the last column, `muted`. A short list has none (Super+U,
  Super+W): its letters are free for its own keys.
- **Meter** (a quantity in a row: Super+R's reading, a torrent's progress): ten segments, a cell each
  (Sumi Icons' `read` and `read-off`, 6 × 10 on the cell's 8 px pitch — the panel's meter in
  characters) — done solid in `accent_text` (`muted` once complete), to do hollow in `edge2`; the
  segment part-way (`read-1` … `read-7`) keeps `read-off`'s frame and comes in by the Bayer matrix of
  every dissolve (§11), a seventh more with each; the cursor's row strips the inks, the shapes still
  say it. Nothing yet: no meter at all.
- **Torrents** (`kawa-torrents`, its two tabs): the list in parts (downloading, paused, finished: a
  heading each, how many and how much at the end of its rule; at the tabs' right end what comes and goes,
  the last 16 seconds of it in the music's columns, §8), newest first; each row its state's icon (§5: it moves while bytes come; the
  antenna television while it plays; the hourglass while it is looked for, asked of a site or
  checked; ✘ with what stopped it, in words), its name as words (a torrent's dots read as spaces, never "…"), then
  right-aligned, two columns apart, each one edge down its part so the digits stack: the meter, the percent, the
  speed, the time left (its unit a letter: 45 s, 12 m, 3.2 h, 2 d), the size — the size last on every row. Words
  that stand instead of numbers end in the time's place; a finished row keeps only what it sends, in the speed's
  column, and its size.
  Fewer columns as the window narrows: the size goes first (under 104 columns), then the time left (84), the meter
  (62), the speed (44); the percent stays. From 132 columns its details stand beside the list (a
  rail, a free column, 60 wide; the keyboard in them leaves a band of `edge` on the list's row, as
  Files does); narrower, they fill the window. Its pieces a cloth of meter segments, three lines on a
  tall window, one on a small. What could be added stands over the list in the
  magnet's icon (the clipboard's link, a .torrent just downloaded). Find: the Search line, then a
  row a result: its kind's icon, its name, then as they fit the site, its age and its size, last the
  seedling (`sprout`) and how many share it; none: `faint`, last. Opened again while its window stands
  elsewhere, the window asks for you (§5: a bell, its workspace `asagi` on the bar).
- **Cursor**: the row's cells tinted `select` (§4) from the cursor's column to the one beyond the content; that column
  holds its edge, a glyph of Sumi Icons Term (`band-edge`: 2 px of the cell's 8, the line's 20 rows, in `accent`: fzf's
  pointer); the words `text_on_select`, every other ink its own (fzf's `bg+ 24`, `fg+ 25`, `pointer 16`, no `:strip`).
- **Files** (yazi, Super+E, and the file dialog): the heading — the folder icon, the path as a
  breadcrumb, the folders above `muted`, the one you are in `strong` (the dialog: its name in `strong`,
  then the folder `muted`), the rule to its end, where what is marked or waiting to be pasted stands
  as a `muted` fact ("3 marked", "2 to move") — and a blank row; then the panes, each its own column
  of rows on this grid, one free column after each rail (`edge2`). In the list two columns at the
  row's end: how big, how old (min, h, d, w, mo, y), numbers tabular and right-aligned in `muted`, their units `faint`
  (a folder: how many it holds, at once, the cursor never been over it: `plugins/kawa-count.yazi`, more than ten thousand `10k+`; a list under 52 columns gives up the age, under 36 the
  size); a name too long for its room is cut at a word's end. The cursor's row as above, with a 2 px edge in `accent` at its first column; a place in
  another folder — the one you are in, in the parent column, and where you would land, in the
  preview's — a band of `edge`, its words `strong`. At rest a row keeps its kind's colour (folders
  `ansi4`, bold; what starts with a dot `muted`). A mark is half a cell of its ink on the rail's
  column. The preview is never empty: a folder's rows, a text, a picture; what has no picture — a
  binary, an empty file — a card of its facts on the names' column (the name `strong`, then
  **Facts**: what, size, changed, rights). The footer: the hovered file's facts, `muted`, `faint` dots
  between them — its size (a folder: how many items), when it changed, its permissions — from
  column 0, its place in the list at the right, ending where the heading's rule does; a task
  running as a `muted` fact before it ("42 %  ·  3 left"); the mode's word only when it is not the
  usual one; a narrow window drops the permissions, then the date, then the size. The dialog's
  last line is its own keys instead. What is not there yet — an empty folder, one still being read, a
  filter that finds nothing — one word in `faint` where a row's name would stand ("empty",
  "loading", "nothing matches"), in the list and in a folder's preview; never centred. Two
  folders or more open (yazi's tabs): the tabs under the heading as **Tabs** above — each the
  folder icon and its folder's name, the shown one `strong` with `▔` under its name, the others
  `muted` — then a row of paper.
- **Pop-ups in a text screen** (yazi's: rename and the other inputs, a confirm, help, which, open with, tasks, a notice;
  `src/yazi/yazi.patch`, `yazi-fm/src/frame.rs`): §4's panel in whole cells of Sumi Icons Term (`tools/build-icons.py` CELLS, at
  fixed places): a ring of foot's slot 33 (the hairline of what floats) on the cells' inner edges — x 7 of its left column, x 0
  of its right, y 3 of its top row, y 16 of its bottom — its corners left out, the content 16 px clear of it on every side; inside
  it the heading (§7, the name `strong`, nothing in the rule) and its row of paper, then the rows on this grid. It fits what it
  says. An input's field is a row: what is typed at the names' column, the icon of what it will be at the icons'; rename's lies
  exactly over the name it renames. A confirm says the folder once (`muted`), then the names; its choices are two **Keys**, the
  first the heading's first word ("y trash", "n keep"). No shadow: a cell has one ink, a terminal one ground.
  **Tab's card** (`plugins/kawa-card.yazi`, `M:spot`, yazi's table inside): the same frame and heading, then **Facts** — what, points
  to, size, changed, created, rights, owner — as tall as they are, 56 columns wide (a narrower window narrows it). The cursor's band
  starts a column clear of the ring (8 px, both sides), its edge in the first cell, the words 16 px inside it: j and k move it, c c
  copies the value it is on. Marks: "2 marked", what they are, their size together. None of yazi's rows about its own plugins.
- **Keys** (wherever a key is named on a text screen: `screen_tile`, the patched yazi): a tile of whole cells, U+FF001, then
  U+FF000 + each letter's ASCII code, then U+FF002 — its frame, corners left out, its lip under it and its letters from Sumi UI, all
  one ink (`muted`), no fill, 18 px tall on the cell's rows 1–18: on rows running, tiles stand 2 px apart; on any ground, a cursor's
  too. A letter's tile is 16 px wide, 4 px of air either side; a word after it starts a column on.
- **Options** (a setting among a few: the wallpaper picker's): a row with every value in sight — its icon at column 1, its label at
  column 4, the values from a column of their own, each in its place so the dots stand one over the other from row to row: the
  chosen one's dot (U+FF00C, 6 px round, `accent_text`) and its words `strong`, the others' ring (U+FF00D, `faint`) and their words
  `muted`; its key a tile at the row's end. The key cycles; a click on the row does too.
- **Sections** of a long list (the wallpaper picker's sets): a row of their own the cursor passes by — the words `muted` at the
  icons' column, the rule on to the values' column, how many it holds `muted`.
- **Tabs** (a screen of several sections: Super+U): two lines heading the list, at a
  heading's column (one cell out from the rows, §3 indent) — the tabs, and the line under the one
  shown (its row the air over the list: no row of paper more). The tab shown: its icon (16 × 16: a pagoda, a shoot, a camera on its legs, the storehouse,
  an open book) in `accent_text`, two columns, its name in `strong`, and under the name alone `▔` in `accent`, its
  ends flush with the letters'; the others their icon alone in `muted`. Every icon two columns, every gap three: 24 px of air
  between any two tabs. Tab / Shift+Tab, ← / → and a click change it. A pane beside the list
  starts its heading level with the tabs and its first line level with the list's first row.
- **Footer**: any screen with a key of its own shows that one on its last line — the key a tile (**Keys**), what it does
  in `muted`, its state in `strong`. Keys every list has (enter, tab, esc) are not one: a menu shut tight (Super+U,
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
- **A picture in a screen** (Super+R's cover, Super+W's preview): centred to the pixel, both ways, between what is above and
  beside it and the window's own hairline (the pane's end, fzf's margin, foot's padding counted). Super+R: as far from the pane's
  rule as from the hairline, as far under the pane's top as the last line of words over its foot; the words under it each centred
  on it, within half a cell. The terminal's cursor a thin bar where a list has a search line: it stands before a ghost's first
  letter, never on it.
- Ground: `ground` at kawa-glass's 0.99 — the wallpaper faintly through, the words never. No blur.
- Window padding: foot's 8 px; the screen keeps one cell of margin, then the cursor's column
  (fzf's pointer; two spaces where no fzf draws): the cursor's fill starts 16 px inside the
  window's hairline (x 17), column 0 one cell further (x 25), rows' icons at x 33 — a panel's pad,
  cursor and indent (§3, §4), measured in Super+U, Super+W and the job windows.
- **The page** (Super+N's notes and to-do — a notebook): portrait, 64 × 40. The heading on
  the editor's top row (the tabline), its rule running to the page's edge; under it a blank row
  that never scrolls. Every text row ruled on its cell's 19th pixel row in `edge2`, from the
  words' column to the page's edge — the page below the last line ruled to its foot, so the end
  of the notes is always a fresh page; the margin a 1 px rule in `accent` at the cursor's column,
  the old notebook's red line. At the foot an unruled row of paper (the page's bottom margin, as
  the blank row under the heading is its top), then the footer (`muted`). A day's line shows its
  date alone, in `accent_text`; everything else exactly as typed (no markdown styling, nothing
  hidden). The pen keeps three ruled rows of fresh paper ahead of it — typing, after a Return, an
  `o`, a `p`, a `:put`, a paste. The page scrolls by lines: a wrapped line leaves the top whole.
  A scroll he makes is his — Ctrl+Y, Ctrl+B, the wheel move the page and the pen yields into its
  room; a wheel while typing is a look: the page moves, the pen stays where he typed, and the
  next key — any: a letter, Return, Backspace, an arrow, a paste, a middle-button paste — acts
  from the pen, the page back to it; a click on the heading's rows puts it back at once, a click on
  a line ends the look where it points, Esc where the page is, Super+N and the page turned where
  they put the pen; a click on the foot — one or several — is swallowed whole, the look stays — and
  head, foot and margin never move, whatever the scroll
  (`tools/regress/notes-page.sh` checks every frame of 40 typed lines with an `o` and a `yy p`,
  a cold start and a to-do longer than the page). It opens on a day's line, never mid-day: the
  latest day whose line leaves the pen its rows above it too (the same five as below) on the
  page's first row — today's own when today fills them, else the day before — and a today
  longer than the page opens as the pen needs. The to-do opens typing, on a fresh item at its
  end (the first key is a word, never a command), the pen's room kept as the notes' however
  long the list; esc gives the list, where space ticks, and an item left with no words goes;
  its footer names the keys of the moment.
- **The lessons** (Super+U → learning → lessons, the launcher's Lessons: `bin/kawa-learn`, on `lib/lessons.py`'s days; a
  window tiled beside a terminal, because a lesson is done by typing, from a narrow tile to the whole screen). A day is
  one lesson of Part 1 and one of Part 2; it opens on today's pair, the one thing to do. The day: a **Heading**
  (`today`, or the date a day before was finished on; `day 4 of 120` `muted` after the rule); the pair, two **Rows**:
  the mark in the icon column (✓ `muted` done, the seal `accent_text` on the next, nothing else), the part's icon at
  column 6 (`accent_text`, done `muted`), the name from column 9 (`text`; done `muted`), the time right-aligned (`muted`;
  done `faint`). Under them, where it fits, **Heading** `next` with the next day's pair, told and not offered: no mark,
  words `muted`, no cursor reaches them (one day a date; `← →` walk the days before). From 99 columns of content
  the pane, 50 as Super+U's: the lesson's **Heading**, its **Facts** (part, takes, check, stamped, needs), the idea's first
  paragraph when it fits whole, its stamp or the ring waiting for it, and at the pane's foot three **Meters** (system,
  coding, days) and what is left; narrower, the days' Meter alone. No streak, no score: a day missed costs nothing.
  **The room** (`kawa-learn`'s first screen): under its **Heading**, **Today** — a frame `edge2` spanning the cursor's row,
  `today` `strong` beside the seal, the day's pair as seals (stamped `accent_text`, waiting `faint`) and the time on the right, the
  lesson's name `strong` bold, its idea's first sentence `muted` when two lines hold it whole; a window too short for it and the
  rows, no frame. **The week**: seven framed cells, a day he studied stamped with the seal, each day's letter under it (today
  `strong`), the counts `muted`; the belts as a ladder of segments lit to his, what the next asks; the badges as stars (won
  `accent_text`, to come `edge2`) and the next one to win.
  A lesson: a page of 88 columns at most, centred; its **Heading** (the part's icon, the name, the rule `accent` as far as
  you have read, `edge2` the rest, `day 4` `muted`), a row of paper that never scrolls, the idea, then `exercise` and
  `check` as **Headings** with their icons, a row of paper, the screen's own keys (`enter  answer it`, `enter  run it`,
  `enter  next: NAME`, `enter  the day`, `s  answer`) on the last line. Paragraphs at column 0, `**strong**` in `strong`, an
  aside (`*…*`) `muted` italic, a word of code on the band (`ansi0`, §1). A box (a new word, careful): its icon
  `accent_text` at column 0, its words from 3. A list at column 1, its words from 3. Code: a rail `│` `edge2` at column 0,
  the code from 2 in bat's colours (its theme "ansi": the palette), what you type `strong` and what the computer answers
  `muted`, a line too long going on under `↳` `faint`, nothing cut. A table: the head `muted`, the solid rule, columns two
  apart; too narrow for columns, each row a small block.
  The check: Enter at the page's end. A question: the keys' line becomes the answer's (`›` `accent_text`, the cursor),
  any case or spacing accepted. A run: in `~/dojo/FOLDER`, ten seconds at most. Wrong: a **Heading** `not yet`
  (`careful`) under the check says what you said or what it printed, nothing else changes; `s` the answer under it, its
  steps as blocks. Passed: the stamp (§11) — the mood's seal in `accent`, 56 × 56 in one ink, its halves mirrored
  (`docs/lessons/seals.txt`: the kabuto, the lotus over water; a sixel, so the theme's words reach it through foot's mode
  2031), in the ring's place under the last words. A stamp is never taken off: the record is only added to. A lesson
  opening unrolls in the window (§11): its rows come from the top behind a rod (`▂` in `select`, a row wide, in the
  characters' grain), any key ending it at once. Nothing asks the mouse of a page (the terminal's selection stays yours;
  the wheel comes as arrows).
- **The prompt** (S109.4, 12 Nov 2026): two lines on the terminal's own ground, joined by a bevelled gold corner. Line
  1: the folder (the one above it too) in the ink, then `on` (`muted`, foot's 21) and the branch bold in foot's 26
  (`text_on_select`, the vermilion made words: 8.9 and 7.1 : 1), the counts `+staged ~changed ?untracked` in `muted`,
  a failure's code in 26, the time of a command of 3 s or more and the background jobs in `muted`. Line 2: the
  symbol, `$` for a user and `#` for root (by itself, EUID): small, one cell, 5 × 9 and 5 × 7 px on the baseline, no
  taller than the lowercase letters (9 px), 1 px strokes (`art/icons.txt` @prompt-user, @prompt-root) in the accent
  (foot's 16), a space, what you type. The corner is `┌` over `└`, the first cell of each row, then a space: the
  terminal's own box drawing (foot draws it to the cell's edges: the two join at every font size and width), 1 px,
  in the gold (the palette's yellow, 3: `C_GOLD`, dark `e2b540`, light `986f2d`). S124 (13 Nov 2026) replaced the
  2× symbols and the bevelled sixel corner (highlight and shadow given up: it broke on the first prompt and lost its
  lower arm in the history). Two spaces between the parts. A text console: no corner,
  `$`/`#`, red the accent, white the rest; herdr (no sixel): the symbols, no corner. A narrow window gives up the
  time, the jobs, the counts, the branch, the folder above, then the folder's end (`configs/home/.bashrc.d/` draws it).

## 8. The bar

紙 kami: no bar — tiles of washi floating along the top of the wallpaper (fully floating, no band
behind them, ever; `style.css`; every picture drawn by `tools/build-themes.py`, per mood, exactly to its box). Each mood has
its own paper (`tile`): ink-dyed on the dark, kinari on the light. A tile is the frame (§4) round the paper and a faint
fibre in it — one frame, nothing inside it. Between tiles: 4 px inside a group, 12 between groups, whatever the group. The
workspaces: one tile each; its numeral (一–三) faint while empty, the words' ink while it holds windows, `asagi` while it
asks; the one you are on stamped with the red seal, its numeral black inside it. The clock shows the date and the time to
the second.

33 rows (the jikusaki bar), every tile alike (39 until S114.1 — "the bar is too tall and its font too bold": the line kept its 20 rows, the paper round it went from 5 rows to 2, the words from Bold to Regular):

| rows | what |
|---|---|
| 0–3 | air (the wallpaper); the clock's finials from row 1 |
| 4 | the hairline (its corners left out) |
| 5–28 | the paper: Sumi UI 16 Regular's 20-row line on 7–26, two rows of paper above it and two below |
| 29 | the hairline |
| 30–31 | the shadow, a pixel further right each row; the finials, the scroll's feet and the lantern's foot down to 32 |
| 7–26 | the icons (Sumi Icons Bar, 20 px) on the line's rows |
| 10–29 | the skies (20 × 20) on the line's rows, as an icon |

Across: the outer tiles' hairlines on x 8 and x 1911 — the windows' edges (§12); 10 px from the
paper's edge to the ink on both sides of every tile, and 10 from an icon's ink to its value's (words
that change carry their first and last letters' own air in Sumi UI 16, `width.sh`'s `air`, so the
10 px holds whatever the words); 4 px between
the tiles of a group, 12 px between groups. At the left end no tile: the launcher's hanging scroll
stands free on x 10–37 (rows 1–32: it hangs from the screen's top edge, as the lantern does), the first workspace's hairline 8 px after it, on x 46.

| part | look |
|---|---|
| the launcher | the hanging scroll (掛軸 kakejiku, S109.3a), no tile: 14 × 16 at 2× under one row of keyline (`kakejiku.png` 28 × 33, tools/build-themes.py), frame dark `cab596` / light `122625`, its written lines `6b5a45` / `122625`, paper `fbe6a0` / `fffbe8`, red band `f47b58` / `cb6336`, gold rods `e2b540` / `986f2d`; a keyline round it (`0c0c0b` / `e8e3c2`, the frame 9:1 or more against it: it holds on any wallpaper — the edge under 3:1 over the pack's 237 fell from 74 % to 0 in the dark, 13.5 % to 0 in the light, S123.2); lit (hover, open) the frame gold `e2b540` and the rods `ffe27a` in the dark, the frame vermilion `a84222` in the light, never teal |
| a workspace | a tile each, its numeral (10 × 10) `faint` when empty, `text` holding windows; the one you are on: the stamp, its numeral Black; one asking for you `asagi` |
| the layout and the title | one tile: the layout's mark (an icon alone) `muted`, the window's name `text` |
| the clock | a hanging scroll (`kami-scroll.png`: the paper between two lacquered rods, gold caps) centred on the screen (S109.3c): `Thu 12 Nov  12:35:48 PM` in the bar's words (Sumi UI 16 Bold), the date `muted`, the time `text`, AM/PM `mauve`; the date and the time two spaces (16 px) apart, each letter's own air kept; the ink 10 px from either band (a day's first letter has none before it, M 1 after); the seconds' colon blinks (there on an even second, a space as wide on an odd one; `kawa-timer bar`); while music plays its wings 10 px from the bands, 18 to the words |
| the music's wings | while something plays, inside the scroll either side of the clock: 8 columns a side (2 px wide, 4 apart, 1–10 px tall on the capitals' rows), the lowest notes nearest the clock; inked by height from `accent_lo` to `accent` — our red, rising |
| what plays | the first tile on the right: its icon moving (§13: a television with its antenna for a video, the cassette for sound), the title `text`, a red rule (1 × 10 px, `accent_text`, on the capitals' rows, 8 px either side), the channel or episode `faint`; paused: still, the title `muted` |
| the keyboard | `us` in `accent_text`, `ar` in `blue` — capitals while Caps Lock is on (dwl's `kbcaps`); a click switches |
| do not disturb | its icon (the quiet bell) only while on; a click opens its own dropdown — off · for an hour · until the morning · on, the one in force marked (§4 chosen); a timed one ends by itself |
| downloads | while something downloads: its icon moving |
| the others | timer, recording, drives, memory, volume, the weather (no brightness tile: quick settings alone) — each its own tile, icon and value; the weather's icon is a picture of its sky (20 × 20, the bar's weather icons filled: a few inks: the sun vermilion with gold rays, the moon gold with its star, clouds in two tones, rain and snow blue, lightning gold — clear and partly cloudy by day and by night, cloud, fog, rain, snow, storm), laid on the paper 10 px in on the paper's middle, the temperature 10 px after it |
| quick settings | quick settings' button, free-standing at the bar's right end, no tile (S109.3b): a red paper lantern with a yellow bolt, 12 × 12 at 2× (tools/build-themes.py LANTERN: outline dark `e2b540` light `122625`, paper `eb5324` / `d4471c`, bolt `ffe27a`, caps `fbe6a0` / `986f2d`) on the bar's rows 9–32, hanging from the screen's top edge on a 2 px cord (rows 0–8, red and gold every 2 rows: dark `eb5324`/`e2b540`, light `a84222`/`986f2d`); it sways 0 1 2 2 2 1 0 −1 −2 −2 −2 −1 px, a step every 167 ms (kawa-bar cat names the frame f0–f11 of lantern.png, 12 × 30 × 33: 1 px more each side for the keyline), the cord a straight line from its fixed knot to the cap; at rest on x 1886–1909 (10 px from the screen's edge), 11 px after the weather's tile; a keyline runs round it and its cord (`0c0c0b` in the dark, the ground `e8e3c2` on the paper: the outline 9:1 or more against it, so on any wallpaper one of the two stands 3:1 or more; measured over the pack's 237 wallpapers, S123.2: the edge under 3:1 fell from 24 % to 3 % in the dark and from 19 % to 6 % in the light, what is left the cord's stripes and the foot's last row); lit (open, or under the pointer) its paper glows `f47b58`, in the dark its outline a paler gold `fbe6a0`, never blue (lantern-lit.png); the click opens quick settings; measured at rest under 1 % CPU (ledger r28-s109d) |
| lit | under the pointer, or while what it opened is on screen: `accent_text` at once, the vermilion made for words; the scroll and the lantern by their own glow; teal stays for what asks for you (an urgent tag or window) and the meters' calm end (a vermilion tile: `accent_hi`) |

## 9. Notices, the level display, the lock, login, screensaver, boot

- **Notice** (mako): a panel 47 cells wide (410 px), at the top right — its right hairline on
  x 1911, its top on y 38 — the next one 8 below; solid `surface`; its first row the app's icon
  (12 px, `accent_text`; the bell for an app that sends none of ours) and the title in `strong`, then the body in `text` on 20 px lines,
  aligned with the title; progress: the meter (§4). Critical — it stays until dismissed: the hairline `accent`, a 3 px bar
  of it inside the left one, the title's icon `text_on_accent` in a filled seal (18 px square on the title's row, its corners
  left out), the title `strong`, and a last line with the key that takes it away: its keys as every keycap shows them, Super the scroll and Shift its arrow (Sumi UI draws both: ⛩ ⇧, art/signs.txt; ` ⛩ ` ` ⇧ ` ` n `, `strong` on `edge`), ` dismiss` `muted`
  (`src/mako/mako.patch`: left-edge, summary-icon-seal).
- **Level display** (kawa-osd): a panel of one row — the icon, the meter, the value — centred low
  on the screen; it comes with the key at once and leaves 1.2 s after the last one.
- **Lock** (gtklock + kawa-lockmod; LK-2 "dmg"; `tools/build-lk2.py`, drawing and palettes
  from `tools/lk2-parts.py`). A 480 × 270 scene shown 4 × on 1080p, pixel for pixel, the Game Boy's case colour
  round it (`ground`), its bezel `edge` (dark) / `art_ink` (light); nothing but the Game Boy screen in its middle,
  160 × 144 (no clock, no date, no power, no LED: "Focus"). Four shades a mood, nothing else, each a token (S41,
  `TOKENS` in build-lk2.py), lightest first, 0.18–0.27 apart in OKLab L: dark `text` `art_olive` `hi` `lo` (lamp-lit
  sumi, `lo` a step under the case), light `view` `art_olive` `muted` `text` (paper, olive, sage, slate). On it a roofed temple gate,
  shut, pines at the edges, two stone lanterns whose windows flicker (`anim flame0`, `flame1`: 3 × 2 lights, four
  frames, out of step), on the dark the stars twinkling (`anim stars`, eight frames); the tanuki at the gate with his
  staff (`lock-tanuki.png`/`.txt`: 17 cells of 28 × 40, nine states — idle with a blink, start, ready, three key
  reactions in turn that never tell which key, delete, right: he bows, wrong: eyes shut, he shakes his head); his box
  at the foot of the screen, a 1 px double frame, his line in it ("Who goes there?"): 3 px of air left, right and
  under the box; inside, 5 px over the words, left of them, between them and the hearts and under the hearts
  (`tools/regress/lock-geometry.sh`); the hearts drawn with the scene's filter, never smoothed. Each character a heart
  (`lock-marks.png`, 8 × 8) in the box, 8 px apart, the newest seventeen in sight, in the darkest shade (`caps`, the
  second shade, while Caps Lock is on); the caret a bar as tall as a heart, the same shade. There is no gate strip
  (`plate` of no size, no `gate` in `lock-scene.txt`): the gate stays shut while you type. A wrong password says so at
  once (the tanuki's wrong state, the hearts scatter), and the line is empty again; the right one: "Welcome home!",
  he bows, the gate's doors slide apart a pixel every 30 ms from 0.3 s (`opens`, `lock-opens.png`, 21 frames of
  40 × 50), and from 1.0 s the view walks through, the screen 130 px down in 0.6 s, smoothstep, 60 frames a second
  as a Game Boy's (`walk`, `lock-walk.png`: the open screen without the box, beyond it above); then dwl dissolves
  the scene off the desktop. What PAM says is one line of words under the screen (`words`).
  Still to come: the moon, wind in the pines.
- **Login** (greetd + kawa-greet): LK-2's twin (`tools/build-lk2.py` writes `greet-*` into
  `configs/setup/greeter/`): the same gate and tanuki, his own lines ("Ah, you are back!", "Hmm... not you.",
  "Come in, come in!"), the doors and the walk on the right one, and into the desktop by the greeter → session
  motion (§11).
- **Screensaver** (kawa-saver): the lock asleep — one world with the lock (S114.11: until 13 Nov 2026 it still showed the old lock's engraved painting, the oni and the angel). `saver-wall.png` is the lock's own scene 4× (the Game Boy, its words gone from the box), over it one patch, the tanuki's eyes shut (`saver-lids.png`), the scene's own moving parts (pines, moon, stars, the stone lanterns' flames and pools: `saver-NAME.png`), the time a pixel seal (4 × 4 px a pixel, Sumi UI 16 Bold's digits) stamped on the dark either side of the Game Boy, no smoke. `saver-scene.txt`: tools/build-saver.py, from the lock's parts. The dark lies over it, deep on the dark mood, the gold hour on the light, open round the
  fires and breathing with them, and the sleeper has its own dim light, breathing slower (a little over 7 s); the stone lanterns' own flames burn in it (saver-flame0.png, saver-flame1.png); on the dark, embers
  rise, cooling (no smoke: a lantern's flame is two pixels); on the light, gold dust hangs in the air and petals fall. Twelve steps a second, each thing a layer of its own, the
  small ones scaled up smooth by the compositor. The time is a seal, 168 × 228 px, a square of 4 px pixels with its corners cut (the worn stone went with the painting), its digits
  (12-hour, two rows of two) cut out: the painting shows faintly through them. Every minute it is struck at another third of the frame (`spot`, clear of the figure, in turn across the frame, a little aside each time) in the hot ink, and cools in a second. Away (`--idle`) the
  lock comes up under it once the painting covers the screen; the first key or move wakes the world (§11), no key reaches anything.
  The screens dark: no step, no frame, no CPU.
- **Boot**: GRUB's menu and the boot splash (plymouth) in Sumi UI ×2 on the mood's ground, the
  vermilion seal and the same frame; the installer's screens likewise.
- **The installer** (`iso/`, always the dark mood: nobody has chosen one yet): the boot menu on shiro, the castle at
  night (the lock's map, ×3, a quarter of its light), the lock's tanuki in his own light standing on the menu plate; the splash is the bloody head at ×8 (`head.png`, past the half of the boot `head-open.png`: its blood runs), the console's crest the same head at ×5 in one ink; its words PNG (Secure Boot loads no font), three
  lines, a 2 px bar counting down under a panel of the same width. Then the Linux console on a VT of its
  own: Sumi UI ×2 as a font, a 14 × 28 cell, §7's grammar in those cells on a page 72 columns wide, centred:
  the hanging scroll (7 × 4 cells) and name, a heading with its rule, rows one column in, the lacquer on the row with the
  cursor, reaching one column beyond the page each side; what must be read at once in `text`, what is not
  there yet in `faint`. One page for all the questions (the password rows in the lock's grammar: a small fire a character in the seal's red, the newest eight, the caret a bar as tall as a fire), one for the disk (the lock's tanuki, 3 × 2 console tiles in one ink, flush with the rule's end, his soles on the last key's baseline), one for each refusal; progress is the
  five stages one a row (done ✓ `muted`, the one at work its hourglass turning, words `text`, its count at the right edge;
  to come `faint`), a meter of cells, under it the package at hand (left) and the time left (right, from the pace).

## 10. The books and the lessons

There is no Learn book: the lessons (`docs/lessons`, §7) are the whole course. Each lesson shows its place
(`12 of 259`, stamped ✓). `docs/fedokawaii-guide.md`, the technical
reference, stays in the repository and has no PDF.

## 11. Motion

Fluid like water, calm, Japanese, with movement in it: **springs** where a thing flows (tiled windows making room), never a bezier; the picked motions below are
game-like, whole pixels. A window **pixelates in**, a workspace **moves** like a dungeon's
next room, a menu **unrolls** like a hanging scroll, a quiet thing **dissolves** (an ordered dither at the wallpapers'
3 px pixel), a choice is **stamped**. Each kind means one thing: a mosaic is a window arriving, the strip is a place left for
another, a scroll is something opened and put away, a dissolve is a message passing.

**Alive by a rule:** a new thing that stays alive on the screen for a long time (a flame, a creature, a screensaver's life) is a small
state stepped by a small rule, not a long drawn loop: it costs little and never repeats the same way. The motions below answer one event and stay as they are.

| what | how | ms |
|---|---|---|
| a window opens | a Super Famicom's mosaic (mozaiku): the picture in pixels of 32, 16, 8, 4, 2, a fifth of the way each, sampled, never averaged, the first 40 % coming big pixel by big pixel in Bayer order; the window stays at its place, whole pixels, no fade | 300 |
| a window closes | the same mosaic the other way, from where it stood | 220 |
| a workspace move (heya) | a dungeon's next room: both workspaces on one strip, wall to wall, the screen long: to a higher one the strip moves left, to a lower one right; one speed, in whole cells of the wallpapers, stopping dead; no rail, no wave; a switch during a move lays the next workspace beyond the last of the front one's windows and goes on from where each stands, at the strip's speed; the bar's stamp lifts and stamps down on the new numeral; the wallpaper stays | 360 |
| tiled windows making room | flow to their new places on a spring, no overshoot | 300 |
| a menu, panel or popup, a warm window (Super+U, N, V), a floating terminal (Super+R, W …) shown · put away | a hanging scroll (omori): two turned rods 6 px thick (a lit row, lacquer, a dark row, ink), a knob at each end, 3 rows of shadow where the paper goes round, 2 px of the mount's silk along the paper's edges, closed the rods lie one on the other; unrolling, the top rod stays and the other falls like a weight, bounces twice; rolls up into its top edge, pulled up gathering speed; a menu (kawa-panel) keeps its rods and silk, full, for as long as it is open (mounted; a dialog, kawa-dialog, has its own rods); a warm window's fade out over an unroll's last 22 %, in over a roll-up's first 22 % | 460 · 240 |
| a notice | its frame at once, its words dissolving in; dissolves away | 240 · 200 |
| the level display | at once with the key; dissolves away | 0 · 300 |
| the lock comes | at once | 0 |
| a key · a delete (LK-2) | a heart in the box, the tanuki's key reaction (one of three in turn) · the last heart goes, he looks round | 100 · 200 |
| the lock goes (the right password) | the tanuki bows, the doors slide open (0.3 to 0.93 s), the view walks through the gate (1.0 to 1.6 s), then dwl dissolves the scene off the desktop | 1600 · 420 |
| a wrong password | the hearts scatter, the tanuki shuts his eyes and shakes his head (1.02 s), the line is empty again | 240 |
| login → desktop | the scene dissolves into the desktop; the bar's tiles stamp in from left to right, 30 ms apart | 900 |
| a theme switch · a new wallpaper | the wash (dwl's own, asked through kawa-wash: the screen as it was laid over everything, the change made under it): five drops of the new mood's darkest ink land on the old picture and bleed out along a paper grain in 3 px pixels, a wet rim at their edge; the pointer's picture changes the moment the wash reaches it | 1200 |
| the screensaver comes | the painting closes over the desktop from the edges to the figure's place, a soft edge 150 px wide, on a spring | 1200 |
| a key wakes the world | the seal lifts, the fires leap, the dark lifts and the painting opens from the figure's place outwards, soft-edged, on a spring, onto the lock already under it: the same painting, the figure's eyes open; screens lit by that key, 1000 first while the monitor finds its signal | 440 |
| the screensaver leaves (no lock under it, the last of its air over one) | dissolves off | 180 |
| a screen back (switched on at its button, or woken after it dropped off the cable asleep) | its first picture is the whole desktop: black (the monitor is finding the signal) until its wallpaper and its bar are back and done drawing — 100 ms without a new frame of theirs — never seen being built | 1000 at most |
| a stamp (the workspace seal, a lesson stamped) | down: the seal 1 px larger all round in `accent_hi`; then as it was, in `accent` | 60 |
| icons that move (§13) | their frames in a loop, only while the state holds | 6–8 a second |

- Every frame is drawn at every refresh of the screen (144 a second here) for the moment it
  reaches the glass (the last frame's presentation time and the refresh), so each step is
  exactly a refresh apart. Movement is in whole pixels; a dissolve's threshold follows a smoothstep
  (no pop at either end).
- No hard edge sweeps across the screen without an object drawn on it — a moving cut reads as a tear: an
  unrolling scroll's edge is its rod, a moving workspace's its rail.
- Nothing holds input (§6). Only what changed is drawn again each frame.
- The dissolve is a threshold against a 4 × 4 Bayer matrix in 3 px blocks, done in the private
  wlroots' GLES2 texture shader (a flag on the scene node), so any window, panel or layer can
  dissolve at no cost.
- The lights in the case do not move (the card's logo cannot stay in step with the others, so
  no animation across devices): one steady red, a value per device so they look the same by eye, matched by the owner
  (`/etc/fedokawaii/rgb.conf`). They change on events only, a second's fade each way: the lock screen to about 30 % of
  how they look, screens off or a sleep to dark (a sleep at once), unlocked or awake back to full (`src/kawa-rgb`).

## 12. Windows

- The frame (§4): the hairline round the window, corners left out, the shadow under and right.
  The focused window's hairline `accent`; the others' the hairline ink; one asking for you
  `asagi`; a fullscreen window none.
- Gaps: 8 px between hairlines — window and window, window and the screen's edge, the bar's
  hairline and a window's (the shadows fall inside them): the windows' tops on y 38, their outer
  hairlines on x 8 and x 1911 — exactly the bar's tiles' outer edges: the windows are as wide as
  the bar.
- No title bars, no client-side decorations, no rounded corners.

## 13. Icons and art

- **The logo** (`art/logo.txt`, 15 × 11 cells, `tools/build-logo.py`) is the application icon: `Icon=fedokawaii` in hicolor (16–256 px PNG and SVG), links theme.sh makes to the mood in use and kawa-theme re-points on a switch. The README shows the dark one at 128 px.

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
- Icons that move (frames `name-0` … in icons.txt, at the rate given): the television with its
  antenna while a video plays (4 frames, 6 a second), the cassette's reels while sound plays,
  the downloads arrow dropping into its tray (6 frames, 8 a second), recording's red dot (once a
  second), the hourglass on Super+U's row of the job that runs (`hg-0` … `hg-4`: the sand
  falls, lies a beat, the glass turns; 6 a second while the menu shows — fzf told each frame,
  the pane kept meanwhile, never made again at every frame); at rest, their first frame (the
  hourglass: the plain one).
- **Art** — pixel versions of public-domain old masters, in three inks at the wallpapers' 3 px pixel
  (`tools/build-masters.py`, `art/masters`): a ramp from the mood's ink to its paper, the seal's red,
  and in the light mood gold. Demons and warriors after Kuniyoshi and Hokusai (dark), Kannon and tennin
  after Buddhist painting (light), about ten each: no cartouche, seal or poem card left, no seam
  between a triptych's sheets, no face cut by an edge, the subject in the middle where the print
  allows, and a calm top: the first 14 rows of the picture (42 px, the bar's) one ink, fading into the
  picture over the next 24, as the band a printer wiped across the top of the block (ichimonji-bokashi).

## 14. Surfaces and their owners

Every surface and what draws it. A surface
built to this file is listed in `BUILT` in `tests/static/test_design_doc.sh`, which from then on checks its
numbers here against its files.

| surface | opened by | drawn by |
|---|---|---|
| the palette, every theme file | `kawa-theme` | `tools/wada-palette.py`, `tools/build-themes.py` |
| Sumi UI, Sumi Icons, the signs, the width tables | — | `tools/build-fonts.py`, `tools/build-icons.py` |
| Sumi Term, foot, the TUIs' columns | Super+Enter | `configs/home/.config/foot/foot.ini`, `bin/kawa-term` |
| the system menu | Super+U | `configs/setup/fedokawaii` in `bin/kawa-warm` |
| quick settings, sound, the bar's dropdowns, the power dialog | the right end, Super+X, Super+A, Super+Shift+E | `bin/kawa-panel` + `panel-art.txt` (state: `bin/kawa-quick`) |
| the bar | — | `configs/home/.config/waybar/`, `bin/kawa-bar` |
| windows' frames; notices; the level display; tooltips | — | `src/dwl/`; `src/mako/mako.patch` (the desktop's mako: the frame, the title's icon ink, the hanging indent, no "…") + mako's `config`; `bin/kawa-osd` |
| neovim's font, 2 px over the terminal's (18 of 16; rows 23 px, 44 of them, 8 px left under the last at full height: only 24 px fits exactly, too big) | — | `src/foot/foot.patch` (the escape `OSC 7700;N`) + `configs/home/.config/nvim/lua/plugins/colorscheme.lua` (the notes page not) |
| books, wallpapers, clipboard, the launcher | Super+R, W, V, Space | `bin/kawa-books`, `bin/kawa-wallpaper`, `bin/kawa-clip`, `bin/kawa-menu` |
| art: wallpapers (the old masters as pixel art), the lock's scenes, quick settings' face | — | `tools/build-masters.py` (art/masters), `tools/build-art.py` |
| motion | — | `src/dwl/`, the private wlroots, `src/kawa-saver` |
| lock, login, screensaver | idle, Super+Escape, boot | `bin/kawa-lock`, `src/kawa-lockmod`, `configs/setup/kawa-greet`, `src/kawa-saver` |
| notes and the to-do list | Super+N | `bin/kawa-notes` |
| files | Super+E | yazi, built with `src/yazi/yazi.patch` (`configs/home/.config/yazi/`) |
| the calculator | the launcher's Calculator | `bin/kawa-panel` (`Calc`), `bin/kawa-calc` |
| the system monitor | the bar's memory, the launcher | btop (`configs/home/.config/btop/btop.conf`, its theme from `tools/build-themes.py`) |
| help | Super+/ | `bin/kawa-help` |
| torrents | the launcher, a magnet link, the bar's mark | `bin/kawa-torrents` (`.local/lib/fedokawaii/kawa-torrents`) |
| the prompt | every terminal | `configs/home/.bashrc.d/` |
| the lessons | Super+U → learning, the launcher | `bin/kawa-learn`, on `lib/lessons.py` and `docs/lessons/` |
| the play world's app (ASOBI, the koma; its own screen is Steam's and gamescope's) | Super+G, Super+U → asobi | `bin/kawa-asobi`, `configs/setup/asobi/` |

## 15. The grill list

What an exacting art director checks on every surface, in both moods, before it is done:
1. Every gap, pad and centre measured (`tools/px.py`) equals §3 — to the pixel.
2. Words: the capitals on their rows (§3), no letters touching, nothing cut, no "…", lower case.
3. Icons: 12 px beside words on one axis down a list, 14 alone, 16 the emblems; no kanji outside §13's three
   places; no two icons alike.
4. Inks: tokens only (§1); vermilion only where §1 gives it a role; contrast as measured.
5. Frame: one hairline and its shadow; no double frame, no inner rule, no rounded corner.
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
