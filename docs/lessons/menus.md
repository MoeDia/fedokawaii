---
id: menus
title: Menus: panels, power, help
part: 1
minutes: 13
needs: [the-bar]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which part at the right end of the bar opens quick settings?
a: the arrow
```

## example
Help, asked for one word; among the few lines left:

```keys
Super+/    a menu of every key; the program you are in comes first
lock       the list narrows to the lines that match
Esc        it closes
```
```output
Super+Escape            lock screen (then sleep after 90 s)
```

## idea
Every menu here is drawn by the same program. Learn one and you know them all. Each is a short column of rows, with a little space between its groups.

```term menu
a panel of rows to choose from; arrows or the mouse pick, Enter does it
```

In most, no cursor shows at first. The first arrow, [[Tab]] or [[Enter]] puts it on the first row. After that, [[Enter]] does the row the cursor is on. The power menu opens with its cursor on lock, so there [[Enter]] acts at once. [[Esc]] closes any menu, as does a click outside it, or its own key again.

Three menus are worth knowing by heart. [[Super+X]] is quick settings: sliders and switches. A click on a switch flips it, and the panel stays open. [[Super+Shift+E]] is the power menu, four rows in two groups: lock and sleep, then restart and shut down. [[Super+/]] is help: every key, and what you type narrows the list.

## exercise
Warm-up: Press [[Super+X]]. Press [[Esc]]. Press [[Super+X]] again, then [[Super+X]] once more. Both ways close it.

Real: Press [[Super+Shift+E]]. The cursor is on lock already. Press [[Down]] three times and watch it stop on shut down. Do not press [[Enter]]. Press [[Esc]].

Stretch: Predict first. Open your files with [[Super+E]], then press [[Super+/]]. Which part of the list comes first? Try it, then type scr and read what is left. Press [[Esc]].

```hint
Help starts with the keys of the program you are in.
```
```hint
The files' own keys come first, then the desktop's. scr keeps every line with s, c and r in that order: screenshots, but also screen and scroll lines.
```

## check
```check
ask: Which key chord opens the power menu?
answer: Super+Shift+E
proof: grep -Eq 'MODKEY\|SHIFT, +XKB_KEY_e, +spawn, +SHCMD\("kawa-power"\)' src/dwl/config.h
```

## behind
One program draws every menu: kawa-panel. Help, power and quick settings each write a list of rows and hand it over. That is why they look and behave alike. Only one panel is open at a time, so opening one closes another. Help finds the program you are in through the bar, which knows the focused window's name.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="help, power and quick settings each hand rows to one program, kawa-panel, which draws them all alike">
<g data-step="1"><rect class="line" x="8" y="8" width="100" height="28" rx="2"/><text class="ink" x="58" y="27" text-anchor="middle">help</text><rect class="line" x="8" y="46" width="100" height="28" rx="2"/><text class="ink" x="58" y="65" text-anchor="middle">power</text><rect class="line" x="8" y="84" width="100" height="28" rx="2"/><text class="ink" x="58" y="103" text-anchor="middle">quick</text></g>
<g data-step="2"><line class="line" x1="112" y1="22" x2="220" y2="60"/><line class="line" x1="112" y1="60" x2="220" y2="60"/><line class="line" x1="112" y1="98" x2="220" y2="60"/></g>
<g data-step="3"><rect class="mark" x="224" y="38" width="168" height="44" rx="2"/><text class="mark" x="308" y="65" text-anchor="middle">kawa-panel</text><text class="soft" x="308" y="106" text-anchor="middle">draws them alike</text></g>
</svg>
```

Peek at the chords that open the three menus:

```peek
grep -nE 'kawa-(quick|power|help)"' ~/.local/src/dwl/config.h
```

## mistakes
- Pressing [[Enter]] in the power menu just to look: it opens on lock, so the screen locks.
- Pressing restart twice with work open: the second press does it, and every program ends without asking to save.

## quiz
```quiz
q: Which chord opens the power menu?
a: Super+Shift+E
q: Which key closes any menu?
a: Esc
q: How many choices does the power menu offer?
a: four
```

## next
Next: notices, and how to make them wait while you work.

## checked
- The fedokawaii Guide, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- fedokawaii's dwl config, 1: https://github.com/MoeDia/fedokawaii/blob/main/src/dwl/config.h
