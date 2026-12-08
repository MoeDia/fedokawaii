# Fedokawaii — the design system

One visual language for everything the desktop draws: the bar, the panels and menus, the
launcher, the terminal screens, the windows, the notices, the level display, the lock and login
screens, the screensaver, the boot, and the books. This file is the single truth: a surface is
built from the parts below and nothing else, every number it uses is written here, and a change
of design is made here first, then in the code (`tests/static/test_design_doc.sh` reads the
numbers back against the configs of every surface already rebuilt to it, §14).
The sections keep their numbers (scripts cite them: §7 is "text screens" wherever it is named).
Its parts list, measured off the build in both themes with a reference crop each, is `docs/components.md`
(S220.1: `tools/components.py`); where the two disagree, that file names the finding and the row that settles it.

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
| the lock (design LOCK4, he approved it 19 Nov 2026, S185; `tools/build-lock4.py`) | the desk's solid colour (the weave it had went into the wallpaper pack, S206.1); one box 360 × 40 built like a window, one 10 × 10 square per key (the bar's workspace boxes: ink, the newest in the accent; S188.2), an accent caret | the same on the day's desk, and its window box |
| a key on it | a star lit somewhere (`fff4d6`, 4 × 4, a cross for 0.3 s) | a small bird that hovers there (`343e3c`) |
| asleep (the screensaver) | the same night, its stars still, the lantern's stone dimmed (`564c3c` `40382c` `786a54`), its light out but for one ember | the sun a ring 12 px thick |
| the ISO's tanuki (`TANUKI`, `TTAIL`, `SHADES` of tools/build-iso-art.py: the guard of round 28's lock, the boot's now) | the boot menu: the guard with his tail and staff in four shades, ×3 on the castle's pixel grid, his soles on the menu plate's top edge, centred; the disk page: his outline's gaps in one ink, 3 × 2 console tiles | — (the boot is always ink) |
| the ISO's castle (tools/build-lockmap.py, props in art/lockmap.txt: 640 × 360, `dark/lock-map-shiro.png`; the boot menu's art, tools/build-iso-art.py) | shiro, the castle at night, its catacombs under the hill | — |
| the typing lesson (no hands, no big keyboard) | one calm block: typed text in `text`, untyped `muted` (9.0:1), a mistake a thin `accent` line under it, a steady 1-pixel-of-the-grid caret; under it ten ring dots in an arc, the next key's finger filled `accent`, its key-cap over it after 0.9 s without a key; Ctrl+B a faint outline board (`edge2`, a finger-paper dash per key: the paper itself, 6.9–12.2 : 1) | the same, untyped `muted` (7.5:1); the board's dashes each paper toward a deep Wada ink of its own hue by the least step to 3 : 1 (a mark: `dash_*` in kawatype/inks.txt, tools/build-typing-inks.py; B4 G3-02, 24 Nov) |
| the chess board and men (retro pixel men, the board in our colours, no wood; `art/chess-men.txt` → `tools/build-chess-men.py`, inks `tools/build-chess-inks.py`) | flat squares: black urushi and a muted stone; men drawn on a 20 × 20 grid, doubled to the board's 40: a 1 px outline, three tones lit from the top left (bone; iron with a grey edge); one hairline frame, no shadow; coordinates in Sumi UI at its one size (1 ×) on the squares' bottom line, the rank bottom left, the file bottom right, in the four grid columns every man leaves free (no man touches them, F18), the other square's ink at 3 : 1; the last move a 24 % accent wash, the picked-up man an art pixel's accent line, the keyboard's place its corners (deep lacquer on stone, where the accent is 1.1 : 1) | washi and a soft indigo-grey; porcelain and indigo-ink men; coordinates toward the text at 3 : 1 |
| the head (the browser's new tab: the bar's skull, art/icons.txt `@skull`; the boot splash and the installer's crest draw the logo instead (art/logo.txt, the penguin in its keyline: splash ×26 in tools/build-logo.py's dark inks, its beak and feet taking the accent past the half; crest ×28 in console tiles, two a cell: keyline, eyes and belly `strong`, beak and feet `accent`, the body the ground); `fetch NAME` keeps it as `skull`) | the skull (classic, filled, its sockets holes), `accent_text`; fetch's skull in vermilion `eb5324` | the same skull in the light's `accent_text` |
| fetch's picture (no name: the logo; `fetch inventory` keeps S108's inventory) | the logo (art/logo.txt, the chick penguin) 16× with square pixels in foot, 144 × 160 px with its keyline: body `111314`, eye, belly and keyline `e7cfa1`, beak and feet `eb5324` (tools/build-logo.py's INK); the facts beside it in plain words: who@where in the accent, the system, the kernel, the uptime, the session, bash, six dots | body `122625`, eye and belly `fffbe8`, beak and feet `c8401c`, no keyline (by `~/.config/fedokawaii/current`) |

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
| `faint` | `907e5d` Light Brownish Olive → Ecru 0.25 | `757e6f` text → ground 0.5 | what is not there yet ("none"), not to be chosen now (an item off, the field's ghost), an empty workspace's numeral — never words to be read |
| `muted` | `cab596` Ecru → Ivory Buff 0.2 | `384741` text → ground 0.2 | secondary words: values, a key's action, the layout's mark — 7 : 1 on every ground, as every word |
| `text` | `e7cfa1` Ecru → Ivory Buff 0.9 | `122625` Deep Slate Green → Black 0.3 | names, rows, body |
| `strong` | `f5ecc2` Sulpher Yellow | `121b1b` Deep Slate Green → Black 0.7 | a heading's name, a notice's title, the time, a state that is on |
| `accent` | `eb5324` Jasper Red | `a84222` Brick Red | vermilion fill: the bar's end tiles, the workspace stamp, the focused window's hairline |
| `accent_hi` | `f47b58` Jasper Red → White 0.2 | `cb6336` Brick Red → Apricot Orange 0.45 | vermilion lit: a vermilion tile under the pointer, a key held down, a stamp's thump (§11) |
| `accent_lo` | `82241f` Vandyke Red | `953321` Brick Red → Vandyke Red 0.5 | dim vermilion: an unlit segment on a vermilion fill |
| `accent_text` | `f47b58` = `accent_hi` | `a84222` Brick Red | vermilion ink: US, a failure's mark — never words to be read (no red on sumi reaches Lc 60: the words beside the mark are `text`) |
| `text_on_accent` | `111314` | `f8f3d8` | ink on vermilion |
| `select` | `181715` ground (no band) | `e8e3c2` ground | what is selected where no band can be drawn (a terminal's list, a toolkit): the ground itself; the words change colour (`text_on_select`) |
| `select_hi` | `46271d` 181715 → Jasper Red 0.24 | `dcbd9b` e8e3c2 → Brick Red 0.24 | … held down by the pointer: 24 % |
| `select_edge` | `eb5324` | `a84222` | … the one pointer in the cursor's band (the panels; a terminal list: its 2 px edge): the seal's red |
| `text_on_select` | `f8a17a` f47b58 → f5ecc2 0.32 | `5f3223` a84222 → 121b1b 0.47 | … the name and picture of what is selected: a vermilion lifted to ≥ 7 : 1 on every ground and on the band (APCA Lc 60) |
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

**Every word 7 : 1** (S206.3b, the owner's "excellent readability"): `strong`, `text`, `muted` and the selected and
inverted inks reach the WCAG 2 ratio 7 : 1 on every ground words stand on, in both moods — SC 1.4.6, Contrast
(Enhanced), w3.org/TR/WCAG22 (read 23 Nov 2026); 14 px is not its "large-scale text" (18 pt, about 24 px). `faint` is
not a reading ink: it is the ink of what is not there or not to be chosen now, which 1.4.6 leaves without a requirement
("part of an inactive user interface component"); it keeps 3 : 1 (1.4.11's floor). The marks (`accent_text`, `asagi`,
ink on the seal) keep 3 : 1 and carry no words to read. Measured twice: `tools/contrast.py` on the files (the table
below, tests/static/test_contrast.sh), `tools/text-contrast.py` on the gallery's shots (`tools/sheets.sh`: every pixel
of a word ink against the real ground beside it; 23 Nov: 258 shots, 37 pairs, none under its floor).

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
ground — dark: strong 94 · text 78 · muted 63 · faint 34; light: text 86 · muted 76 · faint 52, with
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
| light `ground` | 52 · 3.3 | 76 · 7.5 | 86 · 12.2 | 87 · 13.5 | 62 · 4.7 | 61 · 4.5 |
| light `key` | 62 · 3.8 | 85 · 8.8 | 95 · 14.1 | 97 · 15.7 | 72 · 5.4 | 71 · 5.2 |
| light `tile` | 63 · 3.9 | 86 · 8.9 | 96 · 14.4 | 98 · 16.0 | 73 · 5.5 | 72 · 5.3 |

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
  so `─` is one pixel on the line's row 10, the same row as a panel's rule (§4).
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
rows 24 apart, the selected one a band 21 tall from x 21 to the box's width less 21 (214 wide: 20 px of paper from
the hairline either side, and 20 px above the first row and under the last, from the rods' shade: the rods and their
two rows of shade are 8 px of the box's top and of its foot (S186.2, measured to the pixel in both moods)), the one pointer (5 × 9) centred on x 29, a row's sign (9 × 9) from x 41, its label from x 61, its
control ending on x 215 — 20 px before the band's right end, the mirror of the sign's 20 px after its left —,
a level's 12 pips (3 × 9, 5 apart; an empty one a dot), a switch (an 18 × 9 outline, its 5 × 5 knob filled at
the right when on, hollow at the left and faint when off; on the band what is off or absent is `muted`, `faint` there being 2.8 : 1 in the light theme) with its words before it, the way on (a small
arrow); groups 8 px apart. Quick settings: brightness,
sound / the network (wi-fi a switch, its name before it), bluetooth, night light, quiet / more — its second
page, in the same panel: back / theme, screensaver, wallpaper / share sound / devices, drives,
backup, jellyfin (where the media server is installed) / lights, screen off: what left the first page and has no key of its own (S167.4: fewer rows, no
function lost). The launcher: on top its search inset, a row's band 21 tall in `inset` — the find sign
`faint` in the signs' column, what is typed from the labels', a 7 × 11 block cursor in `accent` after it, no
placeholder word, a 1 px rule (`accent_lo`) under it —, 8 px, then what it finds: a program's own icon (16 px
as it comes, never scaled) centred on the signs' column, its name in small letters; eight rows at most. The
selected row's band is `band` (dark `242321`, light `d9d3b1`), the inset `0e0d0b` / `f7f1cf` (design v9's). A row's words at its right end are read: `muted`,
`text` on the band, `faint` only where nothing is there ("none", "no output": §5 absent).

| name | px | cells | use |
|---|---|---|---|
| cell | 8 × 24 | 1 | a column and a row (a panel's; the terminal's cell is 10 × 20) |
| row | 24 | 1 row | a list row; a line of words in a panel or a notice; a terminal line; the bar's paper |
| words in a row | — | — | the em on the row's rows 3–16: capitals on 5–14 (5 rows of air above and below), the rule on 10 |
| gap | 8 | 1 | between tiles and keys; an icon's column and its words; between windows; windows from the screen's edges |
| pad | 16 | 2 | inside a panel, from its hairline to the content, all round (a terminal screen: foot's 8 + the screen's own margin of one cell) |
| hairline | 1 | — | the frame of everything that floats (§4) |
| shadow | 2 | — | two rows under a hairline (each a pixel further right), one column beside it (§4) |
| icon | 12 × 12 | — | beside words, on the em's rows 1–12 (centred on the capitals) |
| icon alone | 14 × 14 | — | where no words follow: the layouts, an icon-only key |
| emblem | 16 × 16 | — | the bar's workspace stamp (glyphs) |
| icon column | 16 | 2 | a row's picture (16 × 16 at most), centred in it by its ink |
| right inset | 8 | 1 | a row's value, keycap, seal or dot ends this far inside the cursor's band: as its icon starts (§4) |
| band | 21 | — | the cursor's: from a cell left of the row to a cell right of it (8 px of paper to the hairline), the one pointer (5 × 9) centred 8 px in it, so the row's picture stands 24 px in and its name 40, as the family's |
| indent | 8 | 1 | a heading's rows start one cell further in than the heading |
| heading, GUI | 20 + 8 | — | its row, then 8 px of air; 20 px above it (none at the top of a panel) |
| heading, TUI | 1 + 1 lines | — | its line, then a blank line; two blank lines above it (none at the top) |
| content | 376 | 47 | a panel's inner width: the sound panel, a notice, the launcher (410 with pad and hairlines) |
| key | 24 high | 1 row | a key button: its 1 px frame inside the row |
| keycap | 16 + 1 high | — | a key named (§4): rows 2–17 of its row, a lip on 18; 14 wide (a letter, a picture), a word its letters and 4 either side; 2 apart in a chord, 4 between two |
| seal | 16 × 16 | 2 | a switch's state (§4): rows 2–17 of its row, at the right inset, or against the row's key, 2 px apart |
| meter | 158 × 10 | 20 | tairyoku, an HP bar: a 1 px rim round a trough, 3 px of brass at each end, the fill (152 px between the brass) lit from above, a notch at each quarter; one pixel of fill per 0.66 % |
| instrument | 2 rows | 40 cells of meter | a level (§4): its picture 24 × 24 centred in the first 32 columns (x 12–35) and on its two rows (8 px above and below), its name and number, the meter (318 px) on the second row, from x 50 of the content to its right inset; two instruments 8 px apart |
| quick row | 24 high | — | quick settings' rows (more air): a row's contents centred on it (the 20 px row 2 px down); 16 px of air above a section's label, 4 under it |
| seal tile | 64 × 64 | 8 | a dialog's choice (§4): 12 apart, its picture 40 × 40, the word's row 8 under it |
| app icon | 16 × 16 | — | the launcher's: an app's own icon at its native 16 px, centred in the row; one of ours (a character of the icon font) in the row's own ink — `muted` at rest, the select ink under the cursor, as quick settings' rows (S114.9: until 13 Nov 2026 every one was vermilion, the one loud column among the menus) |
| bar | 26 | — | the border, 7 air, the letters' 10, 7 air, the border; its box on y 8 to 33, the windows' tops on y 42 (§8) |
| window gap | 8 | 1 | 8 px between hairlines: window and window, window and the screen's edge, the bar and a window (the windows' tops on y 42) |

## 4. Parts

- **Frame, fixed** (S221, his pick A, Sun 6 Dec 2026 11:14; the border sheet `img/components/border-sheet.png`):
  the bar and every window, **tiled or floating** (S222, Tue 8 Dec 2026: a floating app window "is an app window, so
  it takes A's frame"), wear one frame — a 1 px hairline round it, its corner pixels **drawn** (a square
  corner), a **stair** in each corner a pixel inside the hairline (rows of 4, 3, 2 and 1 px from 2,2 of the corner,
  mirrored), **no shadow**. The stair's ink is `yellow` (dark `e2b540`, light `986f2d`) by name everywhere it is drawn
  (waybar.css `@yellow`, dwl.colors `stair`) — never `gold`, which is the brass of art; the same on a focused window
  and an unfocused one: only the hairline changes per state (below, §12). It replaces the approved picture's 7-step
  window stair (`final-bar-desktop-dark.png`, O139): his pick draws 4 … 1 on windows too. A window floating (by a
  rule of config.h: the system menu, notes, the clipboard, books, btop, kawa-dialog, polkit, imv; by Super+Shift+Space
  or in the floating layout, Super+Y) changes nothing of its frame. `tools/components.py --same
  bar-frame,window-frame` (and `…,window-frame-focus`, `…,window-frame-float`: btop over the desk) compares them
  pixel by pixel on the gallery (corners, two rows under, the column right).
- **Frame, floating** — for everything of the desktop's own that floats over the desk (not an app window, S222):
  panels, menus, the launcher, quick settings, the power menu, notices, tooltips, the level display. A 1 px hairline round it, its four corner
  pixels left out (the corner is not a sharp square), and a shadow
  (light from the top left): under the bottom hairline two rows — the first, deeper, from a
  pixel in to under the right hairline, the second, lighter, a pixel further right — and one
  column, lighter, right of the right hairline from its second row down. The hairline's ink: dark — `text` at 50 %; light — `strong` at 84 %; the shadow's: dark —
  Black at 67 % then 31 %; light — umber at 43 % then 19 % (`KAMI` in `tools/wada-palette.py`).
  Panels and the level display carry **kanagu**: a 12 × 12 brass chest fitting in each corner on the hairline, one arm along each edge, a 2 px rivet in the crook (`kanagu_hi`, `kanagu`, `kanagu_lo`, `kanagu_rivet` in panel.conf; `KANAGU` in kawa-panel). App windows never do (S222): dwl draws the fixed frame's stair on every window, four 6 × 6 scene buffers over the hairline (`stair` from dwl.colors), composed once per theme; the pointer goes through them; a window unrolling or rolling up carries them on its frame, §11. Notices carry them too (mako: `kanagu-color` in the theme's mako file, four colours; src/mako/mako.patch draws the same art over the corner pixels it leaves out, notices at least 24 px tall; the critical bar passes under them). (The bar's tiles and their 6 px variant, `KANAGU_T`, left with the bar as a window, S172: the bar wears the fixed frame above.)
  Never rounded, never a second frame inside (no inner rule, no bevel). On panels and notices the hairline is laid opaque on the ground it frames (`solid_hair` in tools/build-themes.py: a notice's ground is the warm `surface`, so its ink is a step or two from a panel's, dark `82745c`, light `343a33`); a window's is opaque too, the thin rules' ink, the bar's own (v9-spec 2, B4 G1-03, 25 Nov 2026: dark `60281e`, light `b07864`): they hang with their right hairline on a window's, and a see-through one let the window's border draw a second line. One border per surface: `tools/border-check.py` fails a picture with a double, or with a tick: a line leaving a corner along a hairline and stopping within 40 px (a window's border cut off just past the corner) — the window's border running on past it is the window, not a tick (tests/static/test_single_border.sh); a scroll's frame (`--rods`, §11): both rods alike row by row from knob to knob, the shade rows the same beside either rod, each silk 2 px of one ink between the rods (never over a rod's ends: x02, 24 Nov), no second line past the shade rows or inside a hairline. Designed inner lines are not doubles: the power dialog's 2 px silk (the scroll's mount), the critical notice's 3 px bar.
- **Panel**: `ground` at the terminals' see-through (kawa-glass, the owner's transparency: what
  lies under it — the wallpaper, a window and its words — shows faintly, at 4 %; everything the
  panel draws is opaque), the frame, 16 px of pad, content on the grid. Sized to its content in
  whole cells.
- **Heading**: its icon (12 px) in `muted` (one accent, the cursor's row alone: O5, 25 Nov 2026; every sign alike in the panels, Learn, typing and torrents) in the icon column at the content's first cell,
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
- **Cursor** (the keyboard's place, and the pointer's: one light, never two) — one in every menu and panel (v9-spec 4): its
  band (`band`, 21 rows of the row's 24, §3), in it the one pointer (`select_edge`, 5 × 9, its tip right), the name and the
  picture `text_on_select`; everything else keeps its own ink, so a thing that is on stays so and red never fights a band.
  It jumps, never moves by itself (no bob, S163.5). Held down by the pointer the ink goes strong.
- **Field** (a line typed on: the launcher, Super+/, the calculator, a size, a password): the launcher's inset everywhere — a
  band's place filled with `inset`, a 1 px `accent_lo` rule under it, the find sign `faint` in the icon column (the
  calculator's equals, a password's lock; none where words of its own lead: "under "), what is typed from the names' column,
  a 7 × 11 block cursor in `accent` after it, still. No placeholder word (v9-spec 4).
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
- **Seal** (a switch's state, instead of the words on and off): a hanko 16 × 16. On: inked in `accent`, a ring carved out —
  maru, yes —, its rim chipped by one hand. Off: blank, its outline `faint`, the same chips. A word beside it only where it
  says more ("15 min", "4000K", "games · off").
- **Key**: one row high, `key` fill, 1 px `edge` frame inside the row; its icon and name centred
  by their ink. Two or three share a row, 8 apart, the row the content's width; an icon-only key
  is 20 × 20.
- **Quick settings** (Super+X, the arrow on the bar): a menu of the family (§3): brightness and sound as pips, the network,
  bluetooth, night light, quiet, then more — its second page. Enter, a row's letter or a click switches it in place or opens its own menu.
- **Instrument** (a level, where it is the point: quick settings, the sound panel, the brightness): two rows, one choice. Its
  picture alive in the first columns, 24 × 24, drawn by code from the level and a clock (a pose every 150 ms, only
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
  black lacquer; light: the same gold, deepened, and the seal's red on washed paper (no blue for what is filled: S115.7). A notch each quarter,
  2 px at the top and the foot of the trough: `hp_rim` where unlit, `hp_trough` where the fill passes. Muted: the fill hollow (its top and
  foot rows only). The cursor's tint changes no ink of it. A click or a drag anywhere on it sets the smallest level that lights the pixel under the
  pointer (the brass: 0 or 100). The level display (kawa-osd) draws the same bar to the pixel.
  Where a meter is glyphs, not pixels (the ten cells of a text screen's meter: Super+R's books, torrents), it takes no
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
  Super+U: update, undo last update / learn, typing, chess, play (u n l t c p); update and undo open the
  system's screen on that page, its other pages a Tab away.
- **Jellyfin's connect window** (quick settings' "jellyfin", `kawa-jellyfin --connect`; S204.3) is a menu of the family,
  centred: the QR code of this PC's address on a plate the band's width and as tall (214 × 214 from x 21, as a band
  is set, a group's air under it) — 25 × 25 modules of 6 px, 32 px of plate round them (more than the code's 4-module
  quiet zone); dark: the plate `text` (the paper lit, a talisman in the dungeon), the modules `ground`; light: no
  plate, the modules `text` on the ground — dark modules on light in both, as every phone camera reads a code —;
  the address centred on the band in `text` (`http://` dropped past 26 letters), the server's name under it
  `faint`; then copy address (c, "copied" after) and quick connect (q). Quick connect pages in place to the
  launcher's inset (the key sign, the faint words "six characters" after the cursor until a key) over a `faint`
  line that says what to type, then what went wrong ("no such code: try again") until a code signs in.
- **The calendar**: the month's flower in the heading (the twelve of the hanafuda: pine, plum, cherry, wisteria, iris,
  peony, bush clover, pampas under the moon, chrysanthemum, maple, willow, paulownia), the week it is at the heading's
  end. Every day in `text`, no weekend in a colour of its own (v9 rule 3: one accent, today's); lower case; today a filled seal, the row's
  height square, its corners left out, its digit `text_on_accent`; the days of the months either side `faint`. Hints in
  its footer: ← previous, → next, t today.
- **The timer**: the hourglass in the heading alone. While one runs, under it, alive, each second: a timer's sand bar (`sand`,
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
| cursor (the keyboard) | §4's cursor: the band, the one pointer, the name and picture `text_on_select`, every other ink its own; the power menu opens with it on its first choice, where Enter acts at once; quick settings and the panels open without it: the first arrow, Tab or Enter puts it on the first item | the same inks, no band: the 2 px edge (fzf: bg+ 24, fg+ 25, the pointer a 2 px glyph in 16) | — |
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
content, inside its margin of one cell:
- **Heading**: its icon (Sumi Icons Term, two cells) at column 0 in `muted`, its name from
  column 3 in `strong`, a space, then `─` in `edge2` to the content's last column. A blank line
  under it; two blank lines above it (none at the top of a pane). No dashed rule anywhere. A TUI's boxes and
  dividers are `edge2` too, 1 px (btop's, cp4). The one text-screen rule in another ink: fetch's, 14 cells in the
  thin rules' `rule` as his approved picture draws it (bar-and-fetch.md item 2, S172; F33).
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
  Its window's paper is 12 at the sides, 26 above and 22 below (`kawa-term --pad`): on the whole screen the board's
  frame has 33 px of air over and under it.
- **Facts** (a key and its value: status, the backup's and the drive's panes): the key from the
  heading's name (column 3) in `muted`, padded to the longest, two columns, the value in `text`.
  A value in parts ("1 Nov 2026 · 6 days ago"): what it is in `text`, what follows — when, how long, where to
  go — `muted` unless it asks something of you (low, restart for it, repair); the dots `faint`, two columns of air
  each side where the line fits, else one.
- **Search line** (a list long enough to filter): the chevron in `accent_text` at the rows' icon
  column (1), what is typed — or the ghost words saying what the list holds, `faint` — at their
  names' (4), a column in, the terminal's cursor a thin bar before them (`screen_caret`); the count right-aligned to the last column, `muted`. A short list has none (Super+U,
  Super+W): its letters are free for its own keys.
- **Meter** (a quantity in a row: Super+R's reading, a torrent's progress): ten segments, a cell each
  (Sumi Icons' `read` and `read-off`, 6 × 10 on the cell's 8 px pitch — the panel's meter in
  characters) — done solid in `accent_text` (`muted` once complete), to do hollow in `edge2`; the
  segment part-way (`read-1` … `read-7`) keeps `read-off`'s frame and fills by a 4 × 4 Bayer
  matrix, a seventh more with each; the cursor's row strips the inks, the shapes still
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
  magnet's icon (the clipboard's link, a .torrent just downloaded), each one line ending `enter adds it` (`muted`):
  Enter adds it, any other key leaves it and does its own work; a link clicked anywhere is added with one notice,
  no window put in front (S206.2, A5). Find: the Search line, then a
  row a result: its kind's icon, its name, then as they fit the site, its age and its size, last the
  seedling (`sprout`) and how many share it; none: `faint`, last. Opened again while its window stands
  elsewhere, the window asks for you (§5: a bell, its workspace `asagi` on the bar).
  One accent (v9 rule 3; O5, B3, 23 Nov): the cursor's row alone carries it. The tab shown is its name in `strong`,
  no line under it, the other tab's icon `faint`; the headings', rows' and lines' signs `muted` (they still move);
  ✘ and the check of a torrent just finished in `strong`; the speed's columns `muted`; the pieces `muted` on `edge2`.
- **Cursor**: the row's cells tinted `select` (§4) from the cursor's column to the one beyond the content; that column
  holds its edge, a glyph of Sumi Icons Term (`band-edge`: 2 px of the cell's 8, the line's 20 rows, in `accent`: fzf's
  pointer); its name and picture `text_on_select`, every other ink its own — a key letter, a mark, a value as at rest (fzf's `bg+ 24`, `fg+ 25`, `pointer 16`, no `:strip`; B4 G3-07: yazi, the lessons, typing, each with the edge).
- **The editor's line** (neovim): its ground `surface`, its words `muted`, the branch and the place on `key`; the mode's tile lit
  (`accent`) where what is pressed is written (INSERT, REPLACE, TERMINAL), `muted` for a selection, `edge2` with `strong` words else:
  one accent; the changes' counts `muted`; only a diagnostic keeps its severity's ink. The cursor's line number `strong`.
- **Files** (yazi, Super+E, and the file dialog): the heading — the folder icon, the path as a
  breadcrumb, the folders above `muted`, the one you are in `strong` (the dialog: its name in `strong`,
  then the folder `muted`), the rule to its end, where what is marked or waiting to be pasted stands
  as a `muted` fact ("3 marked", "2 to move") — and a blank row; then the panes, each its own column
  of rows on this grid, one free column after each rail (`edge2`). In the list two columns at the
  row's end: how big, how old (min, h, d, w, mo, y), numbers tabular and right-aligned in `muted`, their units `faint`
  (a folder: how many it holds, at once, the cursor never been over it: `plugins/kawa-count.yazi`, more than ten thousand `10k+`; a list under 52 columns gives up the age, under 36 the
  size); a name too long for its room is cut at a word's end. The cursor's row as above, with the 2 px edge (`band-edge`) in `accent` at its first column; a place in
  another folder — the one you are in, in the parent column, and where you would land, in the
  preview's — no band, its words `strong` (sa15b). At rest a row's name is in the theme's inks alone (B3 F10:
  folders `strong`, files the words' ink, what starts with a dot `muted`, a broken link `faint` struck; never bold,
  no colour by kind: the icon says the kind). A mark is half a cell of its ink on the rail's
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
  folder icon and its folder's name, the shown one's icon `muted` and name `strong`, the others'
  icon `faint` and name `muted` — then two rows of paper.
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
- **Tabs** (a screen of several sections: Super+U, torrents, chess, typing): two lines heading the list, at a
  heading's column (one cell out from the rows, §3 indent) — the tabs, and a row of paper (the air over the list).
  The tab shown: its icon (16 × 16: a pagoda, a shoot, a camera on its legs, the storehouse,
  an open book) in `muted`, two columns, its name in `strong`; the others their icon alone in `faint`. No line under
  the tab shown (S203.2 rejects the orange underline; v9 rule 3: the accent is the cursor's alone; B3, 23 Nov). Every icon two columns, every gap three: 24 px of air
  between any two tabs. Tab / Shift+Tab, ← / → and a click change it. A pane beside the list
  starts its heading level with the tabs and its first line level with the list's first row.
- **Footer**: any screen with a key of its own shows that one on its last line — the key a tile (**Keys**), what it does
  in `muted`, its state in `strong`, three columns between two. Keys every list has (enter, tab, esc) are not one: the room of the lessons and a menu shut tight (Super+U,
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
- **A picture in a screen** (Super+R's cover, Super+W's preview, its outermost pixel a `faint` hairline): centred to the pixel, both ways, between what is above and
  beside it and the window's own hairline (the pane's end, fzf's margin, foot's padding counted). Super+R: as far from the pane's
  rule as from the hairline, as far under the pane's top as the last line of words over its foot; the words under it each centred
  on it, within half a cell. The terminal's cursor a thin bar where a list has a search line: it stands before a ghost's first
  letter, never on it.
- Ground: `ground` at kawa-glass's 0.99 — the wallpaper faintly through, the words never. No blur.
- Window padding: foot's 8 px; the screen keeps one cell of margin, then the cursor's column
  (fzf's pointer; two spaces where no fzf draws): the cursor's fill starts 16 px inside the
  window's hairline (x 17), column 0 one cell further (x 25), rows' icons at x 33 — a panel's pad,
  cursor and indent (§3, §4), measured in Super+U, Super+W and the job windows.
- **The page** (Super+N's notes and to-do — a notebook; the design he approved, S163.4, v9-spec 5, as a
  terminal holds it): portrait, 64 × 40. Down its left, 18 columns wide, the notes numbered (a float over the
  one window: the page's margin begins after it): the word `notes` in `faint` on a thin rule in `edge2` over
  it, then a slot a row — the number `faint`, the name in `text`; today's notes, the to-do, then the folder's
  other notes by name; a name too long is cut at a word —, the open one on the family's band (§3) with the
  pointer in `accent`, its name in `accent_text`; `+ new` in `faint` on the last row; a line in `edge2`
  between the column and the page, 174 px in. Tab turns to the next page, Shift+Tab to the one before, a click
  on a slot opens it; Ctrl+N, or a click on `+ new`, asks a name. More notes than rows: the open one stays in
  sight. A window under 42 columns has the page alone. (The still's column is in the pixel face and 176 wide
  with rows 24 apart: a terminal has one face and its own cell, 10 × 20.) The heading on the editor's top row (the tabline): the page's
  name in `accent_text`, today's date `faint` at the right (as the bar writes it), an `accent` rule under
  the row, from the words' column to the page's edge as the paper's rules; under it a blank row that never scrolls. Every text row on a dotted rule in `edge2`, from
  the words' column to the page's edge — the page below the last line ruled to its foot, so the end of
  the notes is always a fresh page; before a written line's first row a small square in `accent`, in the
  margin. At the foot an unruled row of paper (the page's bottom margin, as the blank row under the
  heading is its top), then `saved`, `faint`, at the right (the to-do: its keys, `muted`). A day's line shows its
  date alone, `faint` (a date, as the heading's: the accent is the heading's rule and the marks, F19); everything else exactly as typed (no markdown styling, nothing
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
  lesson's name `strong`, its idea's first sentence `muted` when two lines hold it whole; a window too short for it and the
  rows, no frame. Its rows are few (S154.5: nine until 24 Nov): start, lessons, review, progress, handbook, and the first
  tour until it was seen — each its sign and its value, no bare key letter, no footer; the week, the badges, the concept
  map and the words are their letters' (w b m v, f the tour again: Super+/ has them). Start opens the day's
  review first while cards are due (S19.0b; at its end `enter` next: NAME). A part of it longer than the window
  scrolls, its **Heading**'s rule `accent` as far as you have seen; its keys are tiles on the last line. **The concept map**:
  a lesson a row, its mark, its name (`muted` while new), at the right its state `muted`, or while new the day it comes on
  `muted`; it opens with today's pair in sight. **The words**: every term of the course, `strong` in a column
  of 20, its meaning beside it, the day that teaches it right-aligned `muted` (a term too long for its column above its
  meaning), a row of paper between two letters; a letter jumps. **The week**: seven framed cells, a day he studied stamped with the seal, each day's letter under it (today
  `strong`), the counts `muted`; the belts as a ladder of segments lit to his, what the next asks; the badges as stars (won
  `accent_text`, to come `edge2`) and the next one to win.
  A lesson: a page of 88 columns at most, centred; its **Heading** (the part's icon, the name, the rule `accent` as far as
  you have read, `edge2` the rest, `day 4` `muted`), a row of paper that never scrolls, its sections as **Headings** with
  their icons, in docs/lesson-standard.md's order — `remember` (hourglass), `example` (brush), `idea` (lantern), `exercise`
  (pen), `check`, `behind the scenes` (shoji), `mistakes` (cross), `quiz` (speech), `next` (chevron); a lesson of standard 1
  the idea bare, then `exercise` and `check` — a row of paper, the screen's own keys (`enter  answer it`, `enter  run it`,
  each key a tile: `enter` next: NAME, `enter` the day, every fourth lesson `e` in your own words until its note is there, `s` hint, `s` answer, `space` `bksp` step 1 of 3) on the last
  line. `s` gives help a layer at a time: the nudge, the bigger hint, the answer (the quizzes' own under their questions,
  `muted`), none again. A picture: drawn from the lesson's own words for it at the terminal's pitch (its unit an eighth of a
  cell), centred by its ink, to the pixel, over its rows, every edge on a whole pixel, strokes 2 px square-cornered, its words in Sumi Term
  at the page's size a character a cell; its inks `text`, `muted`, `faint` (boxes and lines), `accent_text` (the mark; its words `text_on_select`, ≥ 7 : 1), lines under boxes under words, what
  none covers the ground. Its steps come on `space` while it is wholly in sight, `bksp` a step back, never by themselves,
  one frame and nothing moves; under it a piece of rule a step, 4 columns and 2 between, `accent` as far as it has come, `edge2` the rest.
  A window too narrow for its words at 8 px a column, or a console: its description behind the picture icon, `muted`. Paragraphs at column 0, `**strong**` in `strong`, an
  aside (`*…*`) `muted` italic, a word of code on the band (`ansi0`, §1). A box (a new word, careful): its icon
  `accent_text` at column 0, its words from 3. A list at column 1, its words from 3. Code: a rail `│` `edge2` at column 0,
  the code from 2 in bat's colours (its theme "ansi": the palette), what you type `strong` and what the computer answers
  (an example's output too) `muted`, a line too long going on under `↳` `faint`, nothing cut. A table: the head `muted`, the solid rule, columns two
  apart; too narrow for columns, each row a small block.
  The check: Enter at the page's end. A question: the keys' line becomes the answer's (`›` `accent_text`, the cursor),
  any case or spacing accepted. A run: in `~/dojo/FOLDER`, ten seconds at most. Wrong: a **Heading** `not yet`
  (`careful`) under the check says what you said or what it printed, nothing else changes; `s` the answer under it, its
  steps as blocks. Passed: the stamp (§11) — the mood's seal in `accent`, 56 × 56 in one ink, its halves mirrored
  (`docs/lessons/seals.txt`: the kabuto, the lotus over water; a sixel, so the theme's words reach it through foot's mode
  2031), in the ring's place under the last words. A stamp is never taken off: the record is only added to. A lesson
  opening unrolls in the window (§11). Nothing asks the mouse of a page (the terminal's selection stays yours;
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

The bar is a window (he chose it step by step on 17 Nov 2026, S172, S173: "amazing lovely super clean"; its
design: `bar-and-fetch.md`). Its box stands 8 px from the screen's top and sides like any window — x 8 to 1911,
y 8 to 33 —, filled with the windows' own ground (`ground`), a 1 px border in the thin rules' ink (`rule`:
`60281e` on the ink, `b07864` on the paper — an unfocused window's; it never takes the focus colour) and a small
corner (`yellow`) in each corner: a stair of 4, 3, 2 and 1 px, a pixel inside the border, its corner pixels drawn,
no shadow — the fixed frame every window wears too, tiled or floating (§4, S221, S222). Windows start at
y 42. Wallpapers are shown untouched: no strip under the bar, no keyline round its letters. The default is no
picture: the desk's one solid colour (§1 the desk, S206.1; Super+W's first row, "solid colour"); the woven ground
that was the default (`kanji-night`, `kanji-day`) is one pair of the pack.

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
| the middle ("wings") | the clock to the second, two figures each (`07:23:05`), 6 px, AM/PM in `accent`: its ink on x 923 to 996, the screen's middle, and it never moves. The date (`MON 16 NOV`, ten characters always) ends 16 px before it, the sky's sign (`accent`) starts 16 px after it, 6 px, the degrees — the date and the degrees in `muted` (words: 7 : 1, S206.3b; `faint` was 4.5 and 3.3). A click: the calendar, the timer's menu, the forecast |
| the right | only the arrow (10 × 6) in `accent`, its last column on x 1898, the first box's mirror: quick settings |
| what runs | before the arrow, only while it runs, 16 px from ink to ink (a letter ends in 2 px of air, a sign in none: the padding is 14 after a letter, 16 after a sign): what plays (its sign moving, the title, a dash, the artist), a timer (`accent`; a stopwatch `text`), recording (`accent`), the quiet bell or the sharing monitor, drives, downloads |
| the layout | always, while there are two to switch between (S185.2a), its ink ending 16 px before the arrow's (x 1872): small letters in `muted` while Caps Lock is off (`us`), capitals in `text` while it is on (`US`); a click, the next |
| what changed | sound shows there for two seconds when it changes (a volume key), memory while it is above 85 %; both live in quick settings |
| lit | under the pointer, or while what it opened is on screen: `accent_text` |

One accent, the mood's vermilion; gold only in the corners. The launcher has no button (Super+Space); the
layout's mark and the window's name are not on the bar. A character the face lacks (Arabic, kana, a small
accented letter in a song's name) is drawn in Sumi UI.

## 9. Notices, the level display, the lock, login, screensaver, boot

- **Notice** (mako): a panel 47 cells wide (410 px), at the top right — its right hairline on
  x 1911, its top on y 42 — the next one 8 below; solid `surface`; its first row the app's icon
  (12 px, `muted`, a sign at rest; the bell for an app that sends none of ours) and the title in `text`, then the body in `muted` on 20 px lines (v9 §7: name in ink, its line muted; F26),
  aligned with the title; both on a panel heading's columns (the icon's ink x 19–30 from the hairline, the words x 41: B4 G1-22); progress: the meter (§4). Critical — it stays until dismissed: the hairline `accent`, a 3 px bar
  of it inside the left one, the title's icon `text_on_accent` in a filled seal (18 px square on the title's row, its corners
  left out), the title `text`, and a last line with the key that takes it away: its keys as every keycap shows them, Super the scroll and Shift its arrow (Sumi UI draws both: ⛩ ⇧, art/signs.txt; ` ⛩ ` ` ⇧ ` ` n `, `strong` on `edge`), ` close` `muted`
  (`src/mako/mako.patch`: left-edge, summary-icon-seal).
- **Level display** (kawa-osd): a panel of one row — the icon (`muted`, as a notice's), the meter, the value — centred low
  on the screen; it comes with the key at once and leaves 1.2 s after the last one.
- **Lock** (gtklock + kawa-lockmod; design LOCK4, he approved it 19 Nov 2026, S185: `tools/build-lock4.py`).
  The screen's own pixels, 1920 × 1080, drawn 1 : 1. The ground is the desk's one solid colour (§1, S206.1); no
  clock, no date, no art. In the middle, at y 520, a box 360 × 40 built like
  a window: the windows' ground, the 1 px unfocused border, the 4 px stair in `yellow` in its corners (§4 Frame, fixed). Every key puts one square in it,
  the bar's workspace boxes (S188.2, 19 Nov): 10 × 10, filled, 16 px apart, the row centred, in `ink`, the newest one
  in the accent; past 14 it stops growing (kawa-lockmod's PITCH 16; measured on the proof's frame: six at x 915–1004,
  rows 535–544, O29); empty, a 2 × 14 accent bar blinks (0.6 s on, 0.6 s off). A wrong password: the box shakes
  with its squares, which are gone with its last step (§11).
  The right one: the scene rolls up off the desktop (§11). Nothing fades. What PAM says is one line of words low on
  the screen (`words`), in the desktop's face, 12 px, `strong`, no halo. 5 s with nothing happening and the screens go off.
- **Login** (greetd + kawa-greet): the lock itself, its own pictures (`tools/build-lock4.py`'s, copied for the
  greeter by setup) and its numbers: the desk's colour, the box, a square a key, the caret, the shake, the line of words
  32 px under the box in Sumi Face 12; no pointer. Typed frames of the two are the same 1920 × 1080 pixels
  (`tools/greet-proof.sh` against the lock's proof, both moods, 0 px, lg1). The right password: its last picture rolls
  up off the desktop on the lock's rod (§11). Boot to login to desktop is one ground.
- **Screensaver** (kawa-saver): the lock's ground alone (the desk's solid colour) (`saver-wall.png`, `saver-scene.txt`: a `plain` scene,
  `tools/build-lock4.py`), the box hidden. Away (`--idle`) the lock comes up under it once it covers the screen; the
  first key or move ends it — that key reaches nothing — and the lock is there. The screens dark: no step, no frame, no CPU.
- **Boot**: GRUB's menu and the boot splash (plymouth) in Sumi UI ×2 on the mood's ground, the
  vermilion seal and the same frame; the installer's screens likewise.
- **The installer** (`iso/`, always the dark mood: nobody has chosen one yet): the boot menu on shiro, the castle at
  night (×3, a quarter of its light), the guard (a tanuki) in his own light standing on the menu plate; the splash is the logo, the chick penguin (`art/logo.txt`, §1), at ×26 (its beak and feet take the accent past the half), the console's crest the same penguin at ×28 in console tiles; its words PNG (Secure Boot loads no font), three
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

One family, new for S206 (the owner, 23 Nov 2026: "all animations fresh, brand new, nothing at all from the old ones,
smooth, complementing each other"), built to it in dwl, kawa-lockmod and the greeter (plan rows A2 and A4, proven
headless on the real GPU; installed 23 Nov 20:43, on his screen from the first login after that, plan row A7). Calm, Japanese,
whole pixels, nothing fades. Five moves, each meaning one thing:

- **the unroll**: something opened (a menu, a panel, a notice, a dialog, a window); **its roll-up**, the same
  move back the other way: that thing put away;
- **the slide**: a place left for another (a workspace; tiled windows making room);
- **the roll**: the desk covered and uncovered (the lock, the screensaver, the login);
- **the circle**: the light changing (a theme switch, a new ground).

Everything else changes at once: a selection, the focus and its hairline, a hover, the level display, a key in the
lock, the bar's workspace seal. **Alive by a rule** stays apart from the family: a thing that stays alive on the screen
for a long time (a flame, a creature, the screensaver's life, the icons that move, §13) is a small state stepped by a
small rule, not a long drawn loop: it costs little and never repeats the same way.

**Two curves, p the share of the duration gone (0 … 1):**

| curve | formula | for | why |
|---|---|---|---|
| **de** (出, coming out) | 1 − (1 − p)³ | the things on the desk: the unroll, the roll-up, the slide | it answers in the first refresh (11 % of the way at 144 Hz in 180 ms) and settles softly; nothing waits for its own start |
| **nagare** (流れ, the stream) | p³ (6p² − 15p + 10) | the whole screen covered or changed: the roll, the circle | gentle at both ends, so a whole screen never lurches into motion or stops with a jolt |

No springs, no overshoot, no bounce, no linear moves; a roll-up is the unroll's path played the other way with de
again (it leaves at once and comes to rest in its top edge), never de reversed in time.

| move | what | curve | ms (refreshes at 144 Hz) |
|---|---|---|---|
| a menu, panel, popup, notice or dialog shown | **unrolls** from its top edge: two turned rods 6 px thick (a lit row, lacquer, a dark row, ink), a knob at each end, the two rows of every frame's shadow (§4) where the paper goes round, 2 px of the mount's silk along the paper's edges; closed, the rods lie one on the other; the top rod stays, the other travels down carrying the paper's edge; the picture never moves or scales, it is uncovered | de | 180 (26) |
| …put away | **rolls up**: the lower rod travels back up into the top one, then both are gone | de | 140 (21) |
| a menu (kawa-panel) open | keeps its rods and silk, full, for as long as it is open (mounted); a dialog (kawa-dialog) and a notice show theirs only while they move | — | — |
| the desktop's own floating windows (kawa-term --float: Super+R, W …; the warm windows Super+N, V) shown · put away | as a menu: they are scrolls, with rods | de | 180 · 140 |
| an app's window opens | **unrolls** in its place from its top edge: its own frame (§12: hairline and stair, tiled or floating) is the edge, its foot travelling down; closed, the frame is its two edges one on the other (its two stairs, 12 px); the picture uncovered, never scaled | de | 180 (26) |
| an app's window closes | **rolls up** into its top edge the same way, its last picture kept until it is gone | de | 140 (21) |
| tiled windows making room (a window opening or closing beside them, a layout change) | **slide** to their new places and sizes, starting with the event that caused it, so they land with the new window | de | 180 (26) |
| notices making room (one put away above them) | slide up to their new place | de | 180 (26) |
| a workspace move (Super+1 … 3) | **slides**: the next workspace lies a screen's width beyond the last one, to a higher one on the right; every window of both moves as one body, by the same pixels in each refresh, each with its frame; the ground and the bar stay; a window on both stays; the bar's seal on the new numeral at once | de | 260 (38) |
| the lock comes | **rolls down** over the desktop: a lacquer rod 12 rows thick (`3f0b00`, `96493f` × 2, `7f2622` × 4, `742924` × 2, `4a1713` × 2, `200e0c`; a gold block 8 × 10, `e2b540`, at each end) travels from over the screen's top to under its foot, the lock unrolled above it, the desktop still there below; the lock's picture never moves or scales | nagare | 720 (104) |
| the lock goes (the right password) | **rolls up**: the rod rises from under the foot to over the top, the desktop under it | nagare | 600 (87) |
| a wrong password | the box and its squares shake: 6, −5, 4, −3, 2, −1, 0 px right of its place, a step at the first refresh of each 40 ms; the squares gone with the last step | steps | 280 |
| the screensaver comes · leaves | as the lock: rolls down · rolls up (no lock under it); over the lock (the same ground, awake): at once | nagare | 720 · 600 |
| login → desktop | the login's last picture **rolls up** off the desktop on the lock's rod; the bar is already there under it | nagare | 600 (87) |
| a theme switch · a new ground | **the circle** (dwl's own, asked through kawa-wash: the screen as it was laid over everything, the change made under it): the new mood grows from the screen's centre (960, 540 at 1920 × 1080: the lock box's centre) until it covers the farthest corner; each pixel wholly old or new by its centre, its rim 2 px of the new mood's `accent`; the pointer's picture changes the moment the circle reaches it | nagare | 640 (93) |
| a lesson's page opening (§7) | its rows come from the top behind a rod (`▂` in `select`, a row wide, in the characters' grain), whole rows; any key ends it at once | de | 180 |
| a stamp (a lesson passed, §7) | down: the seal 1 px larger all round in `accent_hi`; then as it was, in `accent` | steps | 60 |
| a screen back (switched on at its button, or woken after it dropped off the cable asleep) | not a move: black (the monitor finding the signal) until its ground and its bar are back and done drawing (100 ms without a new frame of theirs), never seen being built | — | 1000 at most |

**How the durations fit:** a key's moves share one beat. Opening (180) is a little slower than putting away (140):
something new is looked at, something dismissed is already forgotten. What makes room takes the opening's 180, so a
new window and its neighbours arrive in the same refresh. The slide (260) carries a whole screen's width on the same
curve. The scene's moves are slower and calm at both ends (the circle 640, the roll 720 down and 600 up), again
coming quicker than going away.

**The rules every move keeps:**

- **The frame clock.** A move is stepped by the display's own refreshes, never by a timer. Its k-th frame (k = 1 at the
  first refresh after the event) shows the curve at p = min(1, k · r / D), r the refresh interval, D the duration; a
  refresh that is missed is skipped, never waited for (the move stays on time, it does not slow down). The last frame is
  exactly at rest, at k = ⌈D / r⌉.
- **Whole pixels.** Every edge, rod and window stands on a whole pixel: the start plus the distance × the curve,
  rounded; a step never goes back past the one before it.
- **An edge is an object.** No hard edge travels across the screen without something drawn on it: an unroll's edge is
  its rod or the window's own frame, a sliding window carries its frame (the ground does not move), the lock's edge is
  its rod, the circle's is its rim.
- **A move met by another** goes on from where it stands, in this refresh, to the new place, with the full duration
  of the new move (de starts at its fastest, so there is no stall); a scroll put away while still unrolling rolls up from
  how far it is open, in that share of the 140.
- **Nothing holds input** (§6): keys reach the new focus at the event, not at the move's end. Only what moved is drawn
  again each refresh.
- **Cheap.** An unroll, a roll-up, a slide and the roll only move and clip scene nodes and size the rods' rectangles:
  nothing is composed into a buffer of its own, no shader runs for them. The circle is one quad over the cover.
  A full-screen window (a game) opens, closes and changes workspace at once, and nothing moves on its screen; with
  `animations` off in dwl, every move is at once.
- **Proven frame by frame:** dwl's frame log through `tools/framestat.py --anim --strict` (exit 0: no refresh
  dropped, no step skipped) for each move, 20 times on HDMI-A-1 at 144 Hz, with the build time per frame (p99 under 1 ms)
  in `docs/performance.md`; `tools/motion-exact.py` compares every frame's edge with the formula above.
- The lights in the case do not move (the card's logo cannot stay in step with the others, so
  no animation across devices): one steady red, a value per device so they look the same by eye, matched by the owner
  (`/etc/fedokawaii/rgb.conf`). They change on events only, a second's fade each way: the lock screen to about 30 % of
  how they look, screens off or a sleep to dark (a sleep at once), unlocked or awake back to full (`src/kawa-rgb`).
  (Light in the case, not a picture on the screen: "nothing fades" is the screen's rule.)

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

- **The logo** (`art/logo.txt`: the chick penguin, 7 × 8 cells, our own drawing — his pick, S159.3, 16 Nov 2026; body the dark ink, eye and belly the light, beak and feet the accent; on the dark theme a keyline of the light, one cell wide, round it; `tools/build-logo.py`) is the application icon: `Icon=fedokawaii` in hicolor (16–256 px PNG and SVG), links theme.sh makes to the mood in use and kawa-theme re-points on a switch. The README shows the dark one at 128 px.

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
5. Frame: one hairline (a window's square with its stair, no shadow; what floats of ours its shadow and kanagu, §4); no double frame, no inner rule, no rounded corner.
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
lessons, the books and the chess course are reading material: sentences, their first word capitalised.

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
