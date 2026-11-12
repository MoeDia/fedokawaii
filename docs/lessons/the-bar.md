---
id: the-bar
title: The bar and what it tells you
part: 1
minutes: 13
needs: [workspaces]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: Which chord sends the focused window to desk 5?
a: Super+Shift+5
```

## example
Three clicks on the bar, each answered by a panel:

```keys
click the date      the calendar drops down under it
Esc                 it closes
click the skull     quick settings drops down; the skull turns vermilion
Esc                 it closes, and the skull is ink again
```
```output
each tile answers a click with a panel right under it
```

## idea
The bar is a row of tiles, like paper laid across the top. Read it from left to right.

On the left, a little hanging scroll opens the launcher. Then come the desks as numerals, the layout's icon, and the focused window's title. In the middle hangs a scroll with the date, the day and the time. On the right sit the music, the memory, the volume and the weather. Last comes the skull: a click on it opens quick settings.

```term tile
one part of the bar: an icon, a few words or a number, on its own piece of paper
```

Point at a tile and it turns teal: it answers a click. Most tiles open a panel under them. The bar shows state too. Memory turns vermilion past 85 %, and the speaker's waves grow with the volume.

## exercise
Warm-up: Name the tiles aloud, left to right, without clicking. Then point at each one with the mouse and watch it turn teal.

Real: Click the time and pick 5 min. An hourglass counts down beside the clock. Click the time again and pick cancel the timer. Then point at the volume and turn the mouse wheel one notch at a time. Watch the number and the speaker's waves.

Stretch: Predict first. How much does one notch of the wheel change the volume? Write the number down, turn one notch, and compare. Turn it back. Then click the skull and close quick settings with a click outside it.

```hint
The number beside the speaker is the volume in percent. Read it before and after one notch.
```
```hint
One notch moves the volume by 2. A click anywhere outside a panel closes it, the same as Esc.
```

## check
```check
ask: Which tile near the right end of the bar opens quick settings?
answer: the skull
proof: grep -A1 '"custom/menu":' configs/home/.config/waybar/config.jsonc | grep -q '"on-click": "kawa-quick"'
```

## behind
The bar is a program of its own, waybar. Every tile is a module: a small piece that reads one thing and draws it. The clock redraws each second. The volume module listens to the sound server and redraws only when the level changes. Its icon picks one of five drawings by the level.

```picture
<svg viewBox="0 0 400 128" role="img" aria-label="the volume picks its icon by the level: no waves at 0, then one to four waves as it rises">
<g data-step="1"><text class="ink" x="8" y="24">level</text><text class="soft" x="64" y="24">0</text><text class="soft" x="128" y="24">1-25</text><text class="soft" x="192" y="24">26-50</text><text class="soft" x="256" y="24">51-75</text><text class="soft" x="320" y="24">76-100</text></g>
<g data-step="2"><text class="ink" x="8" y="64">waves</text><text class="mark" x="64" y="64">none</text><text class="mark" x="128" y="64">)</text><text class="mark" x="192" y="64">) )</text><text class="mark" x="256" y="64">) ) )</text><text class="mark" x="320" y="64">) ) ) )</text></g>
<g data-step="3"><text class="ink" x="8" y="100">a notch: 2 more; a new drawing</text><text class="ink" x="8" y="122">only past 25, 50 or 75</text></g>
</svg>
```

Peek at what one notch of the wheel runs:

```peek
grep -n 'on-scroll-up' ~/.config/waybar/config.jsonc
```

## mistakes
- Looking for a tray of small icons: there is none; each program has a tile or a key.
- Thinking a numeral in ink is the desk you are on: the vermilion seal marks that one.

## quiz
```quiz
q: Which colour does a tile turn when you point at it?
a: teal
q: What does a click on the time open?
a: the timer
q: What is the bar's program called?
a: waybar
```

## next
Next: the menus behind the bar: quick settings, power and help.

## checked
- The fedokawaii Guide, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- Waybar wiki, 0.15: https://github.com/Alexays/Waybar/wiki
