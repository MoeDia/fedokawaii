---
id: lock-screen
title: The tanuki at the gate
part: 1
minutes: 13
needs: [theme-and-wallpapers]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: Which key opens the wallpaper picker?
a: Super+W
```

## example
Leaving the desk? Lock the screen first. It shows a small picture, not a form.

```keys
Super+Escape     the screen locks
(type)           a heart for each character
Enter            a right password opens the gate
```
```output
you type three letters: three hearts
a wrong password: the hearts scatter, "...not quite."
the right one: "Welcome home!", the gate opens
```

## idea
The lock is a picture of a tanuki guarding a gate. It shows no clock and no keys, so a passer-by learns nothing.

```term lock screen
the picture that hides your windows until the password is typed
```
```term sleep
the machine nearly off, back in seconds at a key
```

A lock you asked for with the key puts the computer to sleep after 90 seconds, unless you unlock first. When you are away, nothing sleeps by itself: the screensaver comes, then the lock.

## exercise
Warm-up: Predict first. You press [[Super+Escape]] and walk away for two minutes. What happened to the computer?

Real: Save your work. Press [[Super+Escape]]. Type two letters and watch the hearts. Press [[Backspace]] and watch one go. Type your password and press [[Enter]]. Do not type it anywhere else.

Stretch: Say why the lock shows no date and no time.

```hint
A lock you asked for sleeps the machine 90 seconds later.
```
```hint
Warm-up: asleep. Stretch: a clock tells a stranger something; the lock gives out nothing.
```

## check
```check
ask: After how many seconds does a lock you asked for put the computer to sleep?
answer: 90
proof: grep -q '90' bin/kawa-lock
```

## behind
A program called gtklock draws the lock. The desktop's own helper draws the scene on every screen at whole pixels. The password check is the system's own login check. It answers a wrong password in a third of a second, so a guess costs little time but a bot gets few tries a second.

```picture
<svg viewBox="0 0 440 90" role="img" aria-label="key press, scene, system password check, gate opens">
<g data-step="1"><rect class="line" x="8" y="14" width="90" height="30" rx="2"/><text class="ink" x="53" y="34" text-anchor="middle">key</text></g>
<g data-step="2"><rect class="line" x="130" y="14" width="90" height="30" rx="2"/><text class="ink" x="175" y="34" text-anchor="middle">scene</text></g>
<g data-step="3"><rect class="line" x="252" y="14" width="90" height="30" rx="2"/><text class="ink" x="297" y="34" text-anchor="middle">check</text></g>
<g data-step="4"><rect class="mark" x="372" y="14" width="60" height="30" rx="2"/><text class="mark" x="402" y="34" text-anchor="middle">gate</text></g>
</svg>
```

Peek: the sleep wait, in the script's own words.

```peek
grep -n 'KAWA_LOCK_SLEEP' bin/kawa-lock | sed -n 1,3p
```

## mistakes
- Typing the password into a window behind the lock: look for the hearts first.
- Caps Lock on: a password typed in capitals is wrong.
- Thinking the lock is a power-off: your programs keep running.

## quiz
```quiz
q: Which key locks the screen?
a: Super+Escape
q: What appears for each character you type?
a: a heart
q: Does locking close your programs?
a: no
```

## next
Next: the debugger, a tool that stops time.

## checked
- The fedokawaii Guide §6.6, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
