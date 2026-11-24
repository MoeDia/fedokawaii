---
id: power-and-session
title: Five ways to leave
part: 1
minutes: 13
needs: [lock-screen]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: What appears for each character you type on the lock?
a: a heart
```

## example
One menu holds every way to leave the desktop.

```keys
Super+Shift+E    the power menu opens
Up, Down         move between the five choices
Enter            do the choice under the cursor
Esc              close the menu, nothing happens
```
```output
power                    up 03h 07m
lock  sleep  log out  restart  shut down
```

## idea
Lock and sleep keep your programs. The other three close every program at once, without asking to save.

```term session
everything running since you logged in, the desktop and your programs
```
```term log out
end the session and return to the login screen
```

Restart and shut down ask for a second press, so one slip never turns the machine off.

## exercise
Warm-up: Predict first. Which of the five choices keep your open windows?

Real: Press [[Super+Shift+E]]. Read the time after the word power. Press [[Down]] to move the cursor, then press [[Esc]]. Nothing was done.

Stretch: Your editor has unsaved work. Name the two choices that are safe and the three that lose it.

```hint
Count the choices that do not end the session.
```
```hint
Warm-up and Stretch: lock and sleep keep everything. Log out, restart and shut down close it.
```

## check
```check
ask: Which key opens the power menu?
answer: Super+Shift+E
proof: grep -q 'Super+Shift+E' bin/kawa-power
```

## behind
The menu asks the system's login manager to do the work. If something forbids it, such as another user logged in, the answer comes back as a notice that says why. A long press of the power button is different: it cuts the power at once, like pulling the plug.

```picture
<svg viewBox="0 0 448 90" role="img" aria-label="menu asks the login manager, which answers or refuses with a notice">
<g data-step="1"><rect class="line" x="8" y="14" width="110" height="30" rx="2"/><text class="ink" x="63" y="34" text-anchor="middle">power menu</text></g>
<g data-step="2"><path class="line" d="M118 29 H151"/><rect class="line" x="151" y="14" width="128" height="30" rx="2"/><text class="ink" x="215" y="34" text-anchor="middle">login manager</text></g>
<g data-step="3"><path class="line" d="M279 29 H312"/><rect class="mark" x="312" y="14" width="128" height="30" rx="2"/><text class="mark" x="376" y="34" text-anchor="middle">done or notice</text></g>
</svg>
```

Peek: how long the machine has been up.

```peek
uptime -p
```

## mistakes
- Choosing restart with unsaved work: it closes everything.
- Holding the power button to shut down: it cuts power like a plug.
- Pressing Enter once on restart and expecting it to happen: it asks twice.

## quiz
```quiz
q: Which choices keep your windows?
a: lock and sleep
q: How many presses does shut down need?
a: two
q: What does a refused choice show?
a: a notice
```

## next
Next: how to run a program and see its output.

## checked
- The fedokawaii Guide §6.7, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
