---
id: the-bar
title: The bar and what it tells you
part: 1
minutes: 13
needs: [workspaces]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which chord sends the focused window to desk 3?
a: Super+Shift+3
```

## example
Two clicks on the bar, each answered by a panel:

```keys
click the date      the calendar drops down under it
Esc                 it closes
click the arrow     quick settings drops down at the right end
Esc                 it closes
```
```output
each part answers a click with a panel right under it
```

## idea
The bar is a strip across the top, not a window. Read it from left to right.

On the left stand three boxes, one for each desk. In the middle are the date, the clock to the second, and the weather. At the right end is an arrow: a click on it opens quick settings.

```term tile
one part of the bar: a sign, a few words or a number that answers a click
```

Before the arrow, a tile shows only while it has something to say: music, a timer, a recording, the quiet bell, a drive, a download. The volume shows for two seconds when it changes. Memory shows only above 85 %. Point at a tile and it turns vermilion: it answers a click.

## exercise
Warm-up: Name the parts aloud, left to right, without clicking. Then point at the date, the time and the weather, and watch each turn vermilion.

Real: Click the time and pick 5 min. A timer counts down near the arrow. Click the time again and cancel it. Then press the volume up key once: the speaker and its number show on the bar, then go. No such key? Hold [[Super]] and turn the mouse wheel: it moves 2 at a time.

Stretch: Predict first. How much does one press of the volume key change the volume? Press it twice, read both numbers, and compare. Press volume down twice. Then click the arrow and close quick settings with a click outside it.

```hint
The number beside the speaker is the volume in percent. Read it after each press.
```
```hint
One press moves the volume by 5. A click anywhere outside a panel closes it, the same as Esc.
```

## check
```check
ask: Which part at the right end of the bar opens quick settings?
answer: the arrow
proof: grep -A1 '"custom/menu":' configs/home/.config/waybar/config.jsonc | grep -q '"on-click": "kawa-quick"'
```

## behind
The bar is a program of its own, waybar. Every tile is a module: a small piece that reads one thing and draws it. The clock redraws each second. The volume module listens to the sound server and redraws only when the level changes. Its icon picks one of five drawings by the level.

```picture
<svg viewBox="0 0 400 128" role="img" aria-label="the volume picks its icon by the level: no waves at 0, then one to four waves as it rises">
<g data-step="1"><text class="ink" x="8" y="24">level</text><text class="soft" x="64" y="24">0</text><text class="soft" x="128" y="24">1-25</text><text class="soft" x="192" y="24">26-50</text><text class="soft" x="256" y="24">51-75</text><text class="soft" x="320" y="24">76-100</text></g>
<g data-step="2"><text class="ink" x="8" y="64">waves</text><text class="mark" x="64" y="64">none</text><text class="mark" x="128" y="64">)</text><text class="mark" x="192" y="64">) )</text><text class="mark" x="256" y="64">) ) )</text><text class="mark" x="320" y="64">) ) ) )</text></g>
<g data-step="3"><text class="ink" x="8" y="100">a press: 5 more; a new drawing</text><text class="ink" x="8" y="122">only past 25, 50 or 75</text></g>
</svg>
```

Peek at what the volume's tile runs:

```peek
grep -A2 '"custom/volume":' ~/.config/waybar/config.jsonc
```

## mistakes
- Looking for a tray of small icons: there is none; each program has a tile or a key.
- Thinking a box with a dot is the desk you are on: the filled box is that one.

## quiz
```quiz
q: Which colour does a tile turn when you point at it?
a: vermilion
q: What does a click on the time open?
a: the timer
q: What is the bar's program called?
a: waybar
```

## next
Next: the menus behind the bar: quick settings, power and help.

## checked
- The fedokawaii Guide, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- Waybar wiki, 0.15: https://github.com/Alexays/Waybar/wiki
