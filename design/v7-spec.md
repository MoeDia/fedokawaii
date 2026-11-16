# fedokawaii design v7: measurements and pixel grids (approved by the owner, Mon 16 Nov 2026 23:05, S166)

Written Mon 16 Nov 2026 from the script that drew `fedokawaii-final-design-v7.mp4` and the `FINAL-*.png` stills in this folder. All sizes are real pixels on a 1920 x 1080 screen. In the grids `#` is ink and `.` is empty. Where this file and the film disagree, the film is what the owner saw.

## Colours (dark / light)
| Use | Dark | Light |
|---|---|---|
| ink | (231, 207, 161) | (18, 38, 37) |
| muted (menu signs at rest) | (202, 181, 150) | (64, 76, 72) |
| faint (off states, hints) | (144, 126, 93) | (124, 118, 100) |
| accent | (235, 83, 36) | (200, 64, 28) |
| selected text and pointer | (244, 123, 88) | (200, 64, 28) |
| menu fill (from the real launcher) | (23, 22, 20) | (233, 227, 193) |
| selected row band | (36, 35, 33) | (217, 211, 177) |
| search inset | (14, 13, 11) | (247, 241, 207) |
| bar ink | (245, 232, 196) | (10, 24, 24) |
| bar keyline | (8, 7, 9) | (254, 250, 236) |
| bar hairline | (150, 136, 110) | (110, 104, 90) |

## Top bar (24 px tall)
- Letters: the bar font below, 11 px tall, 1 px strokes, 1 px between letters, top of the letters at y = 6. One weight, one size. Only the letters the mock-up used are drawn below; draw the rest the same way (5 wide, 11 tall, the 9-row thin shape with rows 3 and 7 doubled).
- Keyline: every letter and sign is drawn first in the keyline colour at every offset within 2 px (|dx| + |dy| < 4), then in ink. This keeps it sharp on any wallpaper. No band, no tiles.
- Left: three 9 x 9 workspace boxes, the first at x = 10, pitch 15; the current one filled in the accent, the others a 1 px outline in ink.
- Centre (centred as one group): date, hairline, time, 5 px, AM/PM in the accent, hairline, weather sign in the accent, 5 px, degrees.
- Right (ends 10 px from the edge): layout, hairline, memory sign, 5 px, value, hairline, speaker sign, 5 px, value, hairline, a 9 x 5 down arrow in the accent (opens quick settings).
- Hairline: 1 px wide, 9 px tall, 11 px of space on each side.

## Launcher, quick settings, Super+U (one family, not the notes design)
- Same frame as today (lacquer rods, thin red border, gold corners). Width 340. No heading, no numbers, no ruled lines.
- Rows: pitch 28; the lower-case menu font drawn 2x (18 px tall). Pointer (6 x 11 triangle) at x = 32, sign or app icon (18 x 18) at x = 46, label at x = 74. Controls end at x = width - 34.
- The selected row: a band 26 px tall from x = 26 to width - 27, the one pointer on the left, label and sign in the selected colour. Nothing else moves.
- Groups are separated by 10 px of space, not by a line. Top and bottom padding 24.
- Quick settings: brightness and sound are 12 pips (6 x 10, pitch 8; an empty pip is a 2 x 2 dot); wi-fi, bluetooth, night light and quiet are switches (22 x 12 outline; on = a filled 8 x 8 knob at the right, off = a hollow knob at the left in faint); the network name sits left of the wi-fi switch in faint. It opens under the arrow, 8 px from the right edge and 10 px under the bar.
- Super+U: update, undo last update / learn, typing, chess, play / power (a small arrow at the right: it opens the power choices).
- Launcher: a search inset 26 px tall on top (a magnifier sign and a block cursor in the accent, no placeholder word, a 1 px line under it); then the apps with their own icons. The globe on the Firefox row is a stand-in for Firefox's own icon.
- Menus open by unrolling from their top edge and close the same way. No fading anywhere.

## Notes
Unchanged from S163.4 (the owner approved it): see `FINAL-dark-notes.png`.

## Lock, dark
- Background (16, 14, 13). 54 stars of 2 to 3 px in (66, 59, 50), placed at random, none within 230 px of the centre; about one in ten at a time shows in (104, 94, 78). No haze, no ground, no clock, no text.
- The stone lantern (grid below, drawn 6x, 90 x 108 px) centred on the screen, rising and falling slowly by one 6 px step. Behind it one dithered disc of light, radius 66 px.
- Each key lights one new star: 4 x 4 px in (255, 244, 214), with a short cross flash (0.3 s), at a random place at least 210 px from the centre and 150 px from the other typed stars.
- Right password: the typed stars travel into the lantern (0.5 s), the flame fills the light box (0.2 s), then the night rolls up like a hanging scroll. Its bottom edge is carried by a 12 px lacquer rod with gold ends (the rod of the menu frames, colours below) and rises from the bottom of the screen to the top in 1.0 s, one eased move, uncovering the desktop that is already there underneath. The picture on the scroll does not move, scale or fade. Going to sleep, the rod comes down from the top and unrolls the night over the desktop. This is the same move as the menus, which unroll from their top edge.
- Proposed, not shown in the film: a wrong password drops the typed stars and shakes the lantern once from side to side. No text.
- Asleep (the screensaver): the same scene with the lantern dimmed and its light off but for one ember pixel that pulses slowly; the stars still.

## Lock, light
- Background (240, 234, 214). One sun: a disc of radius 78 px in (206, 72, 30), centred. Nothing else.
- Each key adds one small bird (9 dots of 2 x 2 px, about 18 x 8 px, in (52, 62, 60)), hovering in place with slow wing beats, at the same kind of random places as the stars.
- Right password: the birds fly into the sun, and the day sky rolls up the same way as the night.
- Asleep: the sun as a ring about 10 px thick.

## The scroll rod (12 rows, full width, top to bottom)
(63, 11, 0), (150, 73, 63) x 2, (127, 38, 34) x 4, (116, 41, 36) x 2, (74, 23, 19) x 2, (32, 14, 12); an 8 x 10 gold block (226, 181, 64) at each end.

## Prompt, terminal, logo
- Prompt on one line: folder, branch in faint, the `$` grid below drawn 1:1 in the accent, then the command. JetBrains Mono Nerd Font, 16 px. No corner art.
- The logo is the chick penguin grid below; fetch draws exactly this.

## Grids

### lantern (15 x 18, drawn 6x)
```
......###......
.....#####.....
...#########...
.#############.
###############
..###########..
...#.......#...
...#.......#...
...#.......#...
...#.......#...
..###########..
.....#####.....
......###......
......###......
......###......
......###......
.....#####.....
...#########...
```

### flame, frame 1 (3 x 3, drawn 6x in the light box; top row gold, the rest red)
```
.o.
ooo
ooo
```

### flame, frame 2 (3 x 3, drawn 6x in the light box; top row gold, the rest red)
```
o..
oo.
ooo
```

### flame, frame 3 (3 x 3, drawn 6x in the light box; top row gold, the rest red)
```
..o
.oo
ooo
```

### flame, frame 4 (3 x 3, drawn 6x in the light box; top row gold, the rest red)
```
.o.
.oo
ooo
```

### penguin logo (# body, e eye, o accent, w belly)
```
.#####.
#######
#e###e#
##ooo##
#wwwww#
#wwwww#
#wwwww#
.o...o.
```

### prompt $ (8 x 12, drawn 1:1)
```
...##...
.######.
##.##.##
##.##...
##.##...
.#####..
..#####.
...##.##
...##.##
##.##.##
.######.
...##...
```

### bar sign: weather, clear
```
...#...
.#...#.
..###..
#.###.#
..###..
.#...#.
...#...
```

### bar sign: speaker
```
...#...
..##.#.
####..#
####..#
####..#
..##.#.
...#...
```

### bar sign: memory
```
.#.#.#.
#######
#.....#
#.....#
#.....#
#######
.#.#.#.
```

### menu sign: sun (9 x 9, drawn 2x)
```
....#....
.#..#..#.
..#...#..
...###...
##.###.##
...###...
..#...#..
.#..#..#.
....#....
```

### menu sign: snd (9 x 9, drawn 2x)
```
.........
....#....
...##..#.
.####.#.#
.####...#
.####.#.#
...##..#.
....#....
.........
```

### menu sign: wifi (9 x 9, drawn 2x)
```
.........
.#######.
#.......#
..#####..
.#.....#.
...###...
..#...#..
....#....
.........
```

### menu sign: bt (9 x 9, drawn 2x)
```
....#....
....##...
.#..#.#..
..#.##...
...##....
..#.##...
.#..#.#..
....##...
....#....
```

### menu sign: moon (9 x 9, drawn 2x)
```
...###...
..###....
.###.....
.###.....
.###.....
.####...#
..######.
...####..
.........
```

### menu sign: bell (9 x 9, drawn 2x)
```
....#....
...###...
..#####..
..#####..
..#####..
.#######.
.#######.
....#....
.........
```

### menu sign: up (9 x 9, drawn 2x)
```
....#....
...###...
..#####..
.#######.
...###...
...###...
...###...
.........
.#######.
```

### menu sign: undo (9 x 9, drawn 2x)
```
.........
..#......
.##......
######...
.##...#..
..#....#.
.......#.
......#..
..####...
```

### menu sign: book (9 x 9, drawn 2x)
```
.........
.###.###.
#...#...#
#...#...#
#...#...#
#...#...#
####.####
....#....
.........
```

### menu sign: pawn (9 x 9, drawn 2x)
```
....#....
...###...
...###...
....#....
...###...
....#....
...###...
..#####..
.#######.
```

### menu sign: keys (9 x 9, drawn 2x)
```
.........
#########
#.#.#.#.#
#.......#
#.#.#.#.#
#.......#
#.#####.#
#########
.........
```

### menu sign: pad (9 x 9, drawn 2x)
```
.........
.#######.
#########
##.###.##
#...#####
##.###.##
#########
.##...##.
.........
```

### menu sign: power (9 x 9, drawn 2x)
```
....#....
..#.#.#..
.#..#..#.
#...#...#
#.......#
#.......#
.#.....#.
..#####..
.........
```

### menu sign: globe (9 x 9, drawn 2x)
```
..#####..
.#..#..#.
#..#.#..#
#########
#..#.#..#
#########
#..#.#..#
.#..#..#.
..#####..
```

### menu sign: more (9 x 9, drawn 2x)
```
.........
...#.....
...##....
...###...
...####..
...###...
...##....
...#.....
.........
```

## Bar font (11 rows)

### %
```
##..#
##..#
...#.
...#.
...#.
..#..
.#...
.#...
.#...
#..##
#..##
```

### .
```
.
.
.
.
.
.
.
.
.
.
#
```

### 0
```
.###.
#...#
#...#
#...#
#..##
#.#.#
##..#
#...#
#...#
#...#
.###.
```

### 1
```
..#..
.##..
#.#..
#.#..
..#..
..#..
..#..
..#..
..#..
..#..
#####
```

### 2
```
.###.
#...#
....#
....#
....#
...#.
..#..
.#...
.#...
#....
#####
```

### 3
```
.###.
#...#
....#
....#
....#
..##.
....#
....#
....#
#...#
.###.
```

### 4
```
...#.
..##.
.#.#.
.#.#.
#..#.
#..#.
#####
...#.
...#.
...#.
...#.
```

### 5
```
#####
#....
#....
#....
####.
....#
....#
....#
....#
#...#
.###.
```

### 6
```
.###.
#...#
#....
#....
#....
####.
#...#
#...#
#...#
#...#
.###.
```

### 7
```
#####
....#
....#
....#
...#.
...#.
..#..
..#..
..#..
..#..
..#..
```

### :
```
.
.
#
#
.
.
.
#
#
.
.
```

### G
```
.###.
#...#
#....
#....
#....
#.###
#...#
#...#
#...#
#...#
.###.
```

### M
```
#...#
##.##
#.#.#
#.#.#
#.#.#
#...#
#...#
#...#
#...#
#...#
#...#
```

### N
```
#...#
##..#
##..#
##..#
#.#.#
#.#.#
#.#.#
#..##
#..##
#..##
#...#
```

### O
```
.###.
#...#
#...#
#...#
#...#
#...#
#...#
#...#
#...#
#...#
.###.
```

### P
```
####.
#...#
#...#
#...#
#...#
####.
#....
#....
#....
#....
#....
```

### S
```
.###.
#...#
#....
#....
#....
.###.
....#
....#
....#
#...#
.###.
```

### U
```
#...#
#...#
#...#
#...#
#...#
#...#
#...#
#...#
#...#
#...#
.###.
```

### V
```
#...#
#...#
#...#
#...#
#...#
#...#
.#.#.
.#.#.
.#.#.
..#..
..#..
```

### °
```
.#.
#.#
.#.
.#.
...
...
...
...
...
...
...
```

## Menu font, lower case (9 rows, drawn 2x)

### -
```
.....
.....
.....
.....
.###.
.....
.....
.....
.....
```

### a
```
.....
.....
.###.
....#
.####
#...#
.####
.....
.....
```

### b
```
#....
#....
####.
#...#
#...#
#...#
####.
.....
.....
```

### c
```
.....
.....
.###.
#...#
#....
#...#
.###.
.....
.....
```

### d
```
....#
....#
.####
#...#
#...#
#...#
.####
.....
.....
```

### e
```
.....
.....
.###.
#...#
#####
#....
.###.
.....
.....
```

### f
```
..##.
.#...
####.
.#...
.#...
.#...
.#...
.....
.....
```

### g
```
.....
.....
.####
#...#
#...#
#...#
.####
....#
.###.
```

### h
```
#....
#....
####.
#...#
#...#
#...#
#...#
.....
.....
```

### i
```
..#..
.....
.##..
..#..
..#..
..#..
.###.
.....
.....
```

### j
```
...#.
.....
..##.
...#.
...#.
...#.
...#.
#..#.
.##..
```

### k
```
#....
#....
#..#.
#.#..
##...
#.#..
#..#.
.....
.....
```

### l
```
.##..
..#..
..#..
..#..
..#..
..#..
.###.
.....
.....
```

### m
```
.....
.....
##.#.
#.#.#
#.#.#
#.#.#
#.#.#
.....
.....
```

### n
```
.....
.....
####.
#...#
#...#
#...#
#...#
.....
.....
```

### o
```
.....
.....
.###.
#...#
#...#
#...#
.###.
.....
.....
```

### p
```
.....
.....
####.
#...#
#...#
#...#
####.
#....
#....
```

### q
```
.....
.....
.####
#...#
#...#
#...#
.####
....#
....#
```

### r
```
.....
.....
#.##.
##..#
#....
#....
#....
.....
.....
```

### s
```
.....
.....
.####
#....
.###.
....#
####.
.....
.....
```

### t
```
.#...
.#...
####.
.#...
.#...
.#..#
..##.
.....
.....
```

### u
```
.....
.....
#...#
#...#
#...#
#...#
.####
.....
.....
```

### v
```
.....
.....
#...#
#...#
#...#
.#.#.
..#..
.....
.....
```

### w
```
.....
.....
#...#
#.#.#
#.#.#
#.#.#
.#.#.
.....
.....
```

### x
```
.....
.....
#...#
.#.#.
..#..
.#.#.
#...#
.....
.....
```

### y
```
.....
.....
#...#
#...#
#...#
#...#
.####
....#
.###.
```

### z
```
.....
.....
#####
...#.
..#..
.#...
#####
.....
.....
```
