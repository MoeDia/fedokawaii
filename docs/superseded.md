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
| boot | the ISO menu: the castle (shiro) and the samurai's idle pose; plymouth splash | §0, §9 |

## 2. Replaced choices

| old | replaced by | where it still is | status |
|---|---|---|---|
| the samurai lock (8 maps, the samurai doll) | LK-2 "dmg" (S35) | names only: `lock-samurai.{png,txt}`, `greet-samurai.{png,txt}` hold the tanuki (kawa-lockmod.c, kawa-greet, build-lk2.py, verify.sh, tests); `tools/lock-samurai-proof.sh` | remove: rename to `lock-tanuki`, `greet-tanuki` (s57c) |
| the samurai on the ISO boot menu | — | `art/samurai.txt`, `tools/build-samurai.py`, `tools/build-iso-art.py` | remove: the boot menu carries the lock's world, the tanuki on the castle (s57e) |
| the Fedora head in the bar | the skull (S96) | `themes/*/head-bar*.png`, `head-32*.png`, `tools/bar-options.py` (`face`), `waybar/style.css` comment "one switch away" | remove (s57c) |
| the Fedora head in the prompt | the skull (S97) | gone with s97a | removed (s97a) |
| the Fedora head in fetch and Helium's extension | — (S97 dropped the head from the prompt; S96 kept it there only) | `head-48*.png`, `head.six`, `browser/head-*.png`, `art/fedora-head.txt`, `tools/build-head.py`, `docs/art/heads.md` | remove: fetch and Helium take the skull, so the head is gone everywhere (s57c) |
| the typing hands and big keyboard | the calm block and the finger dots (S91, S92) | `kawatype/hands.txt`, art.py's hands and keyboard, app.py's `with_hands` sizing, `tools/build-typing-art.py`, design-system §0 "the hands of the typing app" row | remove (s57d) |
| the koi pond, the lo-fi room, every scene | no scenes (S85) | gone with s85a; `wallpapers.list` keeps the Kuniyoshi koi wallpaper (a master, not a scene) | removed (s85a) |
| the motions he did not pick (a-1..4, a-6.., b-1..3, b-5.., c-1, c-3..) | mozaiku, heya, omori | `src/dwl/config.h` and `dwl.patch` enums and their code, design-system §11 "the others one switch away" | remove (s57f: dwl rebuilt and run headless, never applied here) |
| the option sheets | his picks | `tools/{bar,lock,lk,menu,pixel,helium}-options.py` | remove (s57c): the picks are made (S95) |
| the old bar sizes and font | Sumi UI 16 bold, the S82 bar | to sweep: `bar-options.py` sizes | remove with the option sheets |
| the console font | — | Terminus (`terminus-fonts-console`) on the text console; GRUB's own Unifont on the ISO | kept: no design choice replaced them; the console before dwl is not a drawn surface |

## 3. Still to sweep (S58: the installed system and the ISO)

The PC's installed desktop predates the repo and stays as it is in round 28 (no apply): what an apply would remove there is
listed by s57i from the installed file list, not deleted. The ISO is rebuilt from the cleaned tree and its file list checked
against section 2 (s57i).
