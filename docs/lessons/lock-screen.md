---
id: lock-screen
title: The box in the middle
part: 1
minutes: 13
needs: [theme-and-wallpapers]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which key opens the wallpaper picker?
a: Super+W
```

## example
Leaving the desk? Lock the screen first. It shows one small box, nothing else.

```keys
Super+Escape     the screen locks
(type)           a square for each character
Enter            a right password rolls the lock up
```
```output
you type three letters: three squares, the newest vermilion
a wrong password: the box shakes, the squares are gone
the right one: the lock rolls up, the desktop is under it
```

## idea
The lock is one solid colour with a small box in the middle. It shows no clock, no name and no keys, so a passer-by learns nothing. An empty box has a blinking bar. Left alone for five seconds, the screen goes dark; any key lights it.

```term lock screen
the screen that hides your desktop until your password is typed
```
```term sleep
the machine nearly off, back in seconds at a key
```

A lock you asked for with the key puts the computer to sleep after 90 seconds, unless you unlock first. When you are away, nothing sleeps by itself: the screensaver comes, then the lock.

## exercise
Warm-up: Predict first. You press [[Super+Escape]] and walk away for two minutes. What happened to the computer?

Real: Save your work. Press [[Super+Escape]]. Type two letters and watch the squares. Press [[Backspace]] and watch one go. Type your password and press [[Enter]]. Do not type it anywhere else.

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
A program called gtklock draws the lock. The desktop's own helper draws the box on every screen at whole pixels. The password check is the system's own login check. It answers a wrong password in a third of a second, so a guess costs little time but a bot gets few tries a second.

```picture
<svg viewBox="0 0 456 90" role="img" aria-label="a key press puts a square in the box; Enter sends the password to the system's check; the desktop comes back">
<g data-step="1"><rect class="line" x="8" y="14" width="90" height="30" rx="2"/><text class="ink" x="53" y="34" text-anchor="middle">key</text></g>
<g data-step="2"><path class="line" d="M98 29 H130"/><rect class="line" x="130" y="14" width="90" height="30" rx="2"/><text class="ink" x="175" y="34" text-anchor="middle">square</text></g>
<g data-step="3"><path class="line" d="M220 29 H252"/><rect class="line" x="252" y="14" width="90" height="30" rx="2"/><text class="ink" x="297" y="34" text-anchor="middle">check</text></g>
<g data-step="4"><path class="line" d="M342 29 H372"/><rect class="mark" x="372" y="14" width="76" height="30" rx="2"/><text class="mark" x="410" y="34" text-anchor="middle">desktop</text></g>
</svg>
```

Peek: the sleep wait, in the script's own words.

```peek
grep -n 'KAWA_LOCK_SLEEP' ~/.local/bin/kawa-lock | sed -n 1,3p
```

## mistakes
- Typing the password before the box is there: look for the squares first.
- Caps Lock on: a password typed in capitals is wrong.
- Thinking the lock is a power-off: your programs keep running.

## quiz
```quiz
q: Which key locks the screen?
a: Super+Escape
q: What appears for each character you type?
a: a square
q: Does locking close your programs?
a: no
```

## next
Next: halving the search, to find a bug in few steps.

## checked
- The fedokawaii Guide §6.6, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
