---
id: notices-dnd
title: Notices, and do not disturb
part: 1
minutes: 13
needs: [menus]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: Which chord opens the power menu?
a: Super+Shift+E
```

## example
Two notices sent from a terminal, one ordinary and one critical:

```keys
Super+Return                              a terminal
notify-send Hello one       Enter         a card at the top right; after 5 seconds it fades
notify-send -u critical Hello two  Enter  a card with a vermilion border; it stays
Super+Shift+N                             it closes
```
```output
the ordinary notice went by itself; the critical one waited for you
```

## idea
Programs tell you things with notices. A notice is a card at the top right, under the bar: a title, and a line or two of text.

```term notice
a card a program shows at the top right; most fade after a few seconds
```

Each notice carries an urgency. An ordinary one stays 5 seconds, a low one 3. A critical one has a vermilion border and stays until you close it.

A left click closes one notice. A right click closes every notice on screen, and so does [[Super+Shift+N]].

Do not disturb holds notices back. Turn it on in quick settings: [[Super+X]], then click do not disturb, or press d. Its bell gets a stroke through it, and so does a small bell in the bar while it is on. Two kinds still show, because you would want them: critical notices, and the level display of the volume and brightness keys.

```term do not disturb
a mode that keeps notices off the screen; only critical ones get through
```

While a screen is shared in a call, the same rule holds by itself, and a small screen shows in the bar. Nothing private appears on the screen others see.

## exercise
Warm-up: Press [[Super+Return]]. Type notify-send Hello one and press [[Enter]]. Count the seconds until the card fades.

Real: Type notify-send -u critical Hello two and press [[Enter]]. Wait ten seconds: it stays. Left-click it to close it. Press [[Super+X]] and click do not disturb: look for the struck-out bell in the bar. Press [[Esc]]. Send the first notice again: nothing shows. Send the critical one again: it shows. Close it, then turn do not disturb off the same way.

Stretch: Predict first. Do not disturb is on, and you press a volume key. Does the level display show? Try it, then turn do not disturb off.

```hint
The urgency decides. -u critical makes a notice critical; without it, a notice is ordinary.
```
```hint
Yes, it shows. Do not disturb holds back notices only, and the level display is not one.
```

## check
```check
ask: Which key chord dismisses every notice on screen?
answer: Super+Shift+N
proof: grep -Eq 'MODKEY\|SHIFT, +XKB_KEY_n, +spawn, +SHCMD\("makoctl dismiss -a"\)' src/dwl/config.h
```

## behind
The cards are drawn by mako. Do not disturb is one of its modes, a name it can switch on and off. In that mode its rules make every notice invisible, then make critical ones visible again. So nothing is lost: notices still arrive, they are just not drawn.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="two notices arrive; in do not disturb the ordinary one is held back and only the critical one reaches the screen">
<g data-step="1"><rect class="line" x="8" y="14" width="110" height="36" rx="2"/><text class="ink" x="63" y="37" text-anchor="middle">ordinary</text><rect class="mark" x="8" y="70" width="110" height="36" rx="2"/><text class="mark" x="63" y="93" text-anchor="middle">critical</text></g>
<g data-step="2"><rect class="line" x="150" y="8" width="100" height="104" rx="2"/><text class="ink" x="200" y="56" text-anchor="middle">do not</text><text class="ink" x="200" y="74" text-anchor="middle">disturb</text><line class="line" x1="118" y1="32" x2="150" y2="32"/><line class="line" x1="118" y1="88" x2="150" y2="88"/></g>
<g data-step="3"><text class="soft" x="268" y="37">held back</text><line class="line" x1="250" y1="88" x2="282" y2="88"/><rect class="mark" x="282" y="70" width="110" height="36" rx="2"/><text class="mark" x="337" y="93" text-anchor="middle">on screen</text></g>
</svg>
```

Peek at the modes on right now; while do not disturb is on, do-not-disturb is among them:

```peek
makoctl mode
```

## mistakes
- Waiting for a critical notice to fade: it never does; click it.
- Missing a notice while do not disturb is on: look for the struck-out bell in the bar.

## quiz
```quiz
q: How long does an ordinary notice stay?
a: 5 seconds
q: Which notices still show while do not disturb is on?
a: critical ones
q: What does a right click on a notice do?
a: closes every notice
```

## next
Next: the launcher, one key to start anything by its name.

## checked
- The fedokawaii Guide §8.4, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- fedokawaii's mako config, r28: https://github.com/MoeDia/fedokawaii/blob/main/configs/home/.config/mako/config
- mako and makoctl, v1.11: https://github.com/emersion/mako/tree/v1.11.0
