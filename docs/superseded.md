# What the design replaced (S57, S58)

The design as it stands is `docs/design-system.md`; this file is the other half: every choice it
replaced, what replaced it, and where the old one still lives until it is gone. S57.3: a check
fails while any listed old piece is still referenced (`tests/static/test_superseded.sh`, s57b).
Status: **remove** (still in the tree), **removed** (gone, with the row that did it), **kept**
(on purpose, with why). Swept from the repo on 11 Nov 2026 (s57a: `git grep` per name).

## 1. The design as it stands (S57.1 inventory; the detail is in design-system.md)

| part | now | design-system.md |
|---|---|---|
| palette | Wada's colours, two moods (dark dungeon, light temple), roles in `lib/common.sh` and `themes/` | §1 |
| type | Sumi UI (14/16, bold for the bar), Sumi Term (UDEV Gothic NF), Sumi Icons / Icons Bar / Icons Term | §2 |
| frame | one 1 px border per surface (S91.4), square corners, 99 % solid grounds | §3, §4, §12 |
| bar | Sumi UI 16 on a 40 px bar, weather monoline glyphs, mauve AM/PM, the skull mark (S96) | §8 |
| level bars | tairyoku: an HP bar, rim, brass ends, urushi colours (P4 1) | §3, §4 |
| accents | bikkuri accents, the red seal | §4 |
| lock and greeter | LK-2 "dmg": the Game Boy screen, a tanuki at a torii; the lacquer wallpaper (S85); BW2 date and time | §0, §9 |
| prompt | the skull, the folder, the branch; two colours (S97) | §7 |
| motion | windows mozaiku (a-5), workspaces heya (b-4), menus omori (c-2) | §11 |
| learning | typing: calm block, finger dots (S91, S92); chess: pixel men on flat urushi squares (S91.3) | §0, §10 |
| boot | the ISO menu: the castle (shiro) and the lock's tanuki on its plate; plymouth splash | §0, §9 |

## 2. Replaced choices

| old | replaced by | where it still is | status |
|---|---|---|---|
| the samurai lock (8 maps, the samurai doll) | LK-2 "dmg" (S35) | gone: the files were `lock-samurai`, `greet-samurai` (and `tools/lock-samurai-proof.sh`), now `lock-tanuki`, `greet-tanuki`, `tools/lock-tanuki-proof.sh`, the scene key `tanuki` | removed (s57c, 11 Nov) |
| the samurai on the ISO boot menu | — | gone: `art/samurai.txt`, `tools/build-samurai.py`; `tools/build-iso-art.py` draws the lock's tanuki (tools/lk2-parts.py) on the castle and on the disk page | removed (s57e, 11 Nov) |
| the Fedora head in the bar | the skull (S96) | gone: `themes/*/head-bar*.png`, `head-32*.png`, `bar-options.py`, the stylesheet's "one switch away" | removed (s57c, 11 Nov) |
| the Fedora head in the prompt | the skull (S97) | gone with s97a | removed (s97a) |
| the Fedora head in fetch and Helium's extension | the skull (fetch: `ART_skull` in the half-block pictures; the new tab: `skull-MOOD.png` from build-themes.py) | gone: `head-48*.png`, `head.six`, `browser/head-*.png`; `art/fedora-head.txt`, `tools/build-head.py`, `docs/art/heads.md`, `plymouth/sumi/head.png` and `head-open.png` | removed in fetch and Helium (s57c), the splash and the crest (skull ×20 and ×14, s57c2), the sources (11 Nov) |
| the typing hands and big keyboard | the calm block and the finger dots (S91, S92) | gone: `kawatype/hands.txt`, art.py's `Hands` and `Motes`, `tools/build-typing-art.py` (now `tools/build-typing-inks.py`, inks and glyphs only), design-system §0 "the hands of the typing app" row; `with_hands` is `with_line` | removed (s57d, 11 Nov) |
| the koi pond, the lo-fi room, every scene | no scenes (S85) | gone with s85a; `wallpapers.list` keeps the Kuniyoshi koi wallpaper (a master, not a scene) | removed (s85a) |
| the motions he did not pick (a-1..4, a-6.., b-1..3, b-5.., c-1, c-3..) | mozaiku, heya, omori | `src/dwl/config.h` and `dwl.patch` enums and their code, design-system §11 "the others one switch away" | removed (s57f, 11 Nov: dwl rebuilt from the cleaned patch, ASan run headless, open/close frames looked at; never applied here) |
| the option sheets | his picks | gone: `tools/{bar,lock,menu,pixel,helium}-options.py`, `menu-options.mock`, `helium-options.sh`, `picker-pack.sh`; `lk-options.py` became `tools/lk2-parts.py` (the lock builder's sprites, the concepts cut), `picker-pack.py` keeps `wall` and `motion` | removed (s57c, 11 Nov) |
| the old bar sizes and font | Sumi UI 16 bold, the S82 bar | gone with `bar-options.py` | removed (s57c, 11 Nov) |
| the console font | — | Terminus (`terminus-fonts-console`) on the text console; GRUB's own Unifont on the ISO | kept: no design choice replaced them; the console before dwl is not a drawn surface |

## 3. Still to sweep (S58: the installed system and the ISO)

The PC's installed desktop predates the repo and stays as it is in round 28 (no apply): what an apply would remove there is
listed by s57i from the installed file list, not deleted. The ISO is rebuilt from the cleaned tree and its file list checked
against section 2 (s57i).
