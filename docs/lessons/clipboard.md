---
id: clipboard
title: What you copied does not vanish
part: 1
minutes: 13
needs: [launcher]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: What does the launcher show for 15% of 2400?
a: 360
```

## example
Two words copied in a terminal, and the older one brought back:

```keys
echo moon sun  Enter     two words in the terminal
double-click moon        selecting copies it
double-click sun         sun replaces moon on the clipboard
Super+V                  the history: sun first, moon under it
moo                      the list narrows to moon
Enter                    moon is on the clipboard again; the history closes
Ctrl+Shift+V             moon is pasted at the prompt
```
```output
moon, copied before sun, came back from the history
```

## idea
The clipboard holds one copy at a time: each new copy replaces the last. Here every copy is also kept in a history, newest first.

```term clipboard
the one place a copy waits until you paste it
```

```term clipboard history
the last 100 copies, newest first; Super+V opens it
```

[[Super+V]] opens the history in a small window, under its heading, clipboard. Type to narrow the list. [[Up]] and [[Down]] move, and the whole text, or the picture itself, shows underneath. [[Enter]] puts the entry back on the clipboard and closes; then paste as usual. [[Esc]] closes and changes nothing.

Copy and paste with [[Ctrl+C]] and [[Ctrl+V]] in most programs. In the terminal they are [[Ctrl+Shift+C]] and [[Ctrl+Shift+V]], because [[Ctrl+C]] there stops a program. Selecting text in the terminal copies it too.

A copy outlives its program: closing the window you copied from does not empty the clipboard. Pictures are kept as pictures. Copies a password manager marks as secret are never kept.

## exercise
Warm-up: Press [[Super+Return]]. Type echo moon sun and press [[Enter]]. Double-click moon, then sun. Press [[Super+V]] and read the first two rows. Press [[Esc]].

Real: Press [[Super+V]]. Type moo, and press [[Enter]]. Press [[Ctrl+Shift+V]]: moon is pasted. Press [[Ctrl+U]] to clear the line. Press [[Super+B]] to open Firefox. Double-click a word on the page and press [[Ctrl+C]]. Close Firefox with [[Super+Q]]. In the terminal, press [[Ctrl+Shift+V]]: the word is still there.

Stretch: Predict first. The launcher copied 360 earlier. Is it still in the history? Press [[Super+V]], type 360, and see.

```hint
Enter does not paste by itself: it puts the copy back on the clipboard. Paste is your next key.
```
```hint
Yes: every copy lands in the history, a sum's answer from the launcher too. The newest of the last 100 are kept.
```

## check
```check
ask: Which key chord opens the clipboard history?
answer: Super+V
proof: grep -Eq 'MODKEY, +XKB_KEY_v, +warm, +\{\.v = "clip"\}' src/dwl/config.h
```

## behind
On Wayland a copy is only a promise: the program that copied hands it over when something pastes. Normally, closing that program empties the clipboard. Here a small helper, kawa-clipkeep, reads each copy the moment it is made, and offers it again when its program closes. Beside it, cliphist stores each copy in the history.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="each copy goes onto the top of the history; Enter on an older entry puts it back on the clipboard">
<g data-step="1"><rect class="line" x="8" y="44" width="100" height="32" rx="2"/><text class="ink" x="58" y="65" text-anchor="middle">copy: sun</text><line class="line" x1="108" y1="60" x2="150" y2="24"/></g>
<g data-step="2"><rect class="line" x="150" y="8" width="110" height="32" rx="2"/><text class="ink" x="205" y="29" text-anchor="middle">sun</text><rect class="mark" x="150" y="44" width="110" height="32" rx="2"/><text class="mark" x="205" y="65" text-anchor="middle">moon</text><rect class="line" x="150" y="80" width="110" height="32" rx="2"/><text class="soft" x="205" y="101" text-anchor="middle">older</text></g>
<g data-step="3"><line class="line" x1="260" y1="60" x2="290" y2="60"/><rect class="mark" x="290" y="44" width="102" height="32" rx="2"/><text class="mark" x="341" y="65" text-anchor="middle">clipboard</text></g>
</svg>
```

Peek at what the clipboard holds right now, and in which formats:

```peek
wl-paste --list-types
```

## mistakes
- Pressing [[Ctrl+C]] in the terminal to copy: it stops the program running there; use [[Ctrl+Shift+C]].
- Expecting [[Enter]] in the history to paste: it puts the copy back; then paste.

## quiz
```quiz
q: Which chord pastes in the terminal?
a: Ctrl+Shift+V
q: Which copy is at the top of the history?
a: the newest
q: Which key closes the history and changes nothing?
a: Esc
```

## next
Next: screenshots and recordings, which land on the clipboard too.

## checked
- The fedokawaii Guide §12.1, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- fedokawaii's dwl config, r28: https://github.com/MoeDia/fedokawaii/blob/main/src/dwl/config.h
- cliphist README, 0.7.0: https://github.com/sentriz/cliphist
