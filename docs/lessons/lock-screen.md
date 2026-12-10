---
id: lock-screen
title: The card and the box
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
Leaving the desk? Lock the screen first. It shows a playing card face down and one small box under it, nothing else.

```keys
Super+Escape     the screen locks
(type)           a dot for each character
Enter            a right password turns the card over
```
```output
you type three letters: three dots in the box
a wrong password: the card shakes, the dots are gone
the right one: the card turns over, then the desktop is there
```

## idea
The lock is one solid colour with a card in the middle and a small box under it. It shows no clock, no name and no keys, so a passer-by learns nothing. An empty box holds a still bar, where the dots will go. Left alone for five seconds, the screen goes dark; any key lights it.

```term lock screen
the screen that hides your desktop until your password is typed
```
```term sleep
the machine nearly off, back in seconds at a key
```

A lock you asked for with the key puts the computer to sleep after 90 seconds, unless you unlock first. When you are away, nothing sleeps by itself: the screensaver comes, then the lock.

## exercise
Warm-up: Predict first. You press [[Super+Escape]] and walk away for two minutes. What happened to the computer?

Real: Save your work. Press [[Super+Escape]]. Type two letters and watch the dots. Press [[Backspace]] and watch one go. Type your password and press [[Enter]]. Do not type it anywhere else.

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
A program called gtklock draws the lock. The desktop's own helper draws the card and the box on every screen at whole pixels. The password check is the system's own login check. It answers a wrong password in a third of a second, so a guess costs little time but a bot gets few tries a second.

```picture
<svg viewBox="0 0 456 90" role="img" aria-label="a key press puts a dot in the box; Enter sends the password to the system's check; the desktop comes back">
<g data-step="1"><rect class="line" x="8" y="14" width="90" height="30" rx="2"/><text class="ink" x="53" y="34" text-anchor="middle">key</text></g>
<g data-step="2"><path class="line" d="M98 29 H130"/><rect class="line" x="130" y="14" width="90" height="30" rx="2"/><text class="ink" x="175" y="34" text-anchor="middle">dot</text></g>
<g data-step="3"><path class="line" d="M220 29 H252"/><rect class="line" x="252" y="14" width="90" height="30" rx="2"/><text class="ink" x="297" y="34" text-anchor="middle">check</text></g>
<g data-step="4"><path class="line" d="M342 29 H372"/><rect class="mark" x="372" y="14" width="76" height="30" rx="2"/><text class="mark" x="410" y="34" text-anchor="middle">desktop</text></g>
</svg>
```

Peek: the sleep wait, in the script's own words.

```peek
grep -n 'KAWA_LOCK_SLEEP' ~/.local/bin/kawa-lock | sed -n 1,3p
```

## mistakes
- Typing the password before the box is there: look for the card first.
- Caps Lock on: a password typed in capitals is wrong.
- Thinking the lock is a power-off: your programs keep running.

## quiz
```quiz
q: Which key locks the screen?
a: Super+Escape
q: What appears for each character you type?
a: a dot
q: Does locking close your programs?
a: no
```

## next
Next: halving the search, to find a bug in few steps.

## checked
- The fedokawaii Guide §6.6, 1: https://github.com/MoeDia/FK1.0/blob/main/docs/fedokawaii-guide.md
- The fedokawaii design system §9, the lock, 1: https://github.com/MoeDia/FK1.0/blob/main/docs/design-system.md
