# What the design replaced

The design as it stands is `docs/design-system.md`; this file is the other half: every choice it
replaced, what replaced it, and where the old one still lives until it is gone. A check
fails while any listed old piece is still referenced (`tests/static/test_superseded.sh`).
Status: **remove** (still in the tree), **removed** (gone, with the row that did it), **kept**
(on purpose, with why).

## 1. The design as it stands (the detail is in design-system.md)

| part | now | design-system.md |
|---|---|---|
| palette | Wada's colours, two moods (dark dungeon, light temple), roles in `lib/common.sh` and `themes/` | §1 |
| type | Sumi Face 12 (menus, notices' rows), Sumi Bar (the bar alone), Sumi UI 14 (what the face lacks), Sumi Term (JetBrains Mono Nerd Font) 16, Sumi Icons / Icons Term | §2 |
| frame | one 1 px border per surface, square corners, 99 % solid grounds | §3, §4, §12 |
| bar | a window (x 8 to 1911, y 8 to 33) in Sumi Bar: workspace boxes, the date, the clock to the second with AM/PM in the accent, the sky and the degrees, the layout, the arrow; no launcher, no mark | §8 |
| level bars | quick settings: twelve pips in `text`; the sound panel and the level display: tairyoku, gold and vermilion on lacquer, in light the gold deepened on washed paper (no blue: S115.7) | §3, §4 |
| accents | one a surface, the vermilion; gold only in the corners and a level's fill; no bikkuri | §4 |
| lock and greeter | LOCK4, one scene for both: the desk's solid colour, a box with one square a key | §9 |
| prompt | one line: the folder, the branch, then the sign `$` or `#` in the accent | §7 |
| motion | S206's family: the unroll and its roll-up, the slide, the roll, the circle; everything else at once | §11 |
| learning | typing: calm block, finger dots; chess: pixel men on flat urushi squares | §0, §10 |
| boot | the ISO menu: the castle (shiro) and the lock's tanuki on its plate; plymouth splash (the chick penguin) | §0, §9 |

## 2. Replaced choices

| old | replaced by | where it still is | status |
|---|---|---|---|
| the samurai lock (8 maps, the samurai doll) | LK-2 "dmg" | gone: the files were `lock-samurai`, `greet-samurai` (and `tools/lock-samurai-proof.sh`), now `lock-tanuki`, `greet-tanuki`, `tools/lock-tanuki-proof.sh`, the scene key `tanuki` | removed |
| LK-2 "dmg" (the Game Boy screen, the gate, the tanuki on the lock and the login) | LOCK4 | gone: `configs/setup/greeter`, `tools/build-lk2.py`, `tools/lk2-parts.py`, `tools/regress/lock-geometry.sh`, kawa-greet's gate, creature and strips | removed (the lock 19 Nov, the login 24 Nov) |
| the samurai on the ISO boot menu | — | gone: `art/samurai.txt`, `tools/build-samurai.py`; `tools/build-iso-art.py` draws its own tanuki on the castle and on the disk page | removed |
| the Fedora head in the bar | the skull | gone: `themes/*/head-bar*.png`, `head-32*.png`, `bar-options.py`, the stylesheet's "one switch away" | removed |
| the Fedora head in the prompt | the skull | gone | removed |
| the Fedora head in fetch and Helium's extension | the skull (fetch: `ART_skull` in the half-block pictures; the new tab: `skull-MOOD.png` from build-themes.py) | gone: `head-48*.png`, `head.six`, `browser/head-*.png`; `art/fedora-head.txt`, `tools/build-head.py`, `docs/art/heads.md`, `plymouth/sumi/head.png` and `head-open.png` | removed in fetch and Helium, the splash and the crest (skull ×20 and ×14, s57c2), the sources |
| the typing hands and big keyboard | the calm block and the finger dots | gone: `kawatype/hands.txt`, art.py's `Hands` and `Motes`, `tools/build-typing-art.py` (now `tools/build-typing-inks.py`, inks and glyphs only), design-system §0 "the hands of the typing app" row; `with_hands` is `with_line` | removed |
| the koi pond, the lo-fi room, every scene | no scenes | gone; `wallpapers.list` keeps the Kuniyoshi koi wallpaper (a master, not a scene) | removed |
| the motions not picked (a-1..4, a-6.., b-1..3, b-5.., c-1, c-3..) | mozaiku, heya, omori | `src/dwl/config.h` and `dwl.patch` enums and their code, design-system §11 "the others one switch away" | removed |
| the option sheets | the chosen designs | gone: `tools/{bar,lock,menu,pixel,helium}-options.py`, `menu-options.mock`, `helium-options.sh`, `picker-pack.sh`; `lk-options.py` became `tools/lk2-parts.py` (gone with LK-2, lg1), `picker-pack.py` keeps `wall` and `motion` | removed |
| the old bar sizes and font | Sumi UI 16 bold, the old bar | gone with `bar-options.py` | removed |
| yubi, the menus' bobbing pointer (P2 1, 6 × 9, in a gutter of its own) | the one pointer in the cursor's band (S163.5, v9-spec 4) | gone: kawa-panel's `YUBI`, the token `yubi_rim`; the installer's console keeps a still pointer of cells | removed |
| the bikkuri "!" accent (P5 5) | one accent, nothing that pops (v9-spec 1.3, S206.4) | gone | removed |
| the key-tile field with ghost words (Super+/, the calculator) | the launcher's inset, no placeholder word (v9-spec 4) | gone | removed |
| the console font | — | Terminus (`terminus-fonts-console`) on the text console; GRUB's own Unifont on the ISO | kept: no design choice replaced them; the console before dwl is not a drawn surface |

## 3. The installed system and the ISO

An installed desktop older than the repo may still carry the pieces of section 2; `fedokawaii apply` removes them. The ISO's
file list is checked against section 2.

## 4. Removed in S189 (owner, 20 Nov: "ditch the todo part of the notes app fully, minimalise asobi, clean up the system further")

Undo path: git history (`360f0795` notes, `6f080695` and `97175dba` asobi) and the snapshot taken before the apply.

| removed | why | status |
|---|---|---|
| notes: checkboxes, to-do key, view, count, bar and reminder hook | notes is the list and the page, nothing else; his `todo.md` stays an ordinary note | removed (360f0795) |
| asobi: bottles | not needed to launch a game | removed (6f080695) |
| asobi: "snapshot now", "reset to a snapshot", "delete snapshot" and their root jobs, the `op@` unit, the polkit line | a launch does not need them | removed (97175dba) |
| asobi: drop folder (on its screen; the lesson on dropping files stays) | one list and launch | removed (6f080695) |
| asobi: size and status counting, the said and work screens | stats and panels | removed (6f080695) |
| asobi: the `d` key, the 40x6 window keeps enter and close only | minimal screen | removed (6f080695) |
| asobi-proof: the reset section | its feature is gone | removed (97175dba) |

Kept because a game needs it: Steam, the games' own launch, the GPU and performance defaults set once.
