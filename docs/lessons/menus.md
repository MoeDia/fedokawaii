---
id: menus
title: Menus: panels, power, help
part: 1
minutes: 13
needs: [the-bar]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: Which tile near the right end of the bar opens quick settings?
a: the skull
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
Every menu here is drawn by the same program. Learn one and you know them all. Most are a panel of rows, each part under a kanji seal and a name.

```term menu
a panel of rows to choose from; arrows or the mouse pick, Enter does it
```

No cursor shows at first. The first arrow, [[Tab]] or [[Enter]] puts it on the first row. After that, [[Enter]] does the row the cursor is on. [[Esc]] closes the menu, as does a click outside it, or its own key again.

Three menus are worth knowing by heart. [[Super+X]] is quick settings: sliders and switches. A click on a switch flips it, and the panel stays open. [[Super+Shift+E]] is the power menu, five seals in a row: lock, sleep, log out, restart, shut down. [[Super+/]] is help: every key, and what you type narrows the list.

## exercise
Warm-up: Press [[Super+X]]. Press [[Esc]]. Press [[Super+X]] again, then [[Super+X]] once more. Both ways close it.

Real: Press [[Super+Shift+E]]. Read its bottom line: how long the computer has been up, such as up 03h 07m. Press [[Right]] once: the cursor lands on lock. Do not press [[Enter]]. Press [[Esc]].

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
- Pressing [[Enter]] twice in the power menu: the first puts the cursor on lock, the second locks.
- Choosing log out with work open: every program ends at once, without asking to save.

## quiz
```quiz
q: Which chord opens the power menu?
a: Super+Shift+E
q: Which key closes any menu?
a: Esc
q: How many choices does the power menu offer?
a: five
```

## next
Next: notices, and how to make them wait while you work.

## checked
- The fedokawaii Guide, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- fedokawaii's dwl config, r28: https://github.com/MoeDia/fedokawaii/blob/main/src/dwl/config.h
