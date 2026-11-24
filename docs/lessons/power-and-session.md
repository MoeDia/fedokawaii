---
id: power-and-session
title: Five ways to leave
part: 1
minutes: 13
needs: [lock-screen]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: What appears for each character you type on the lock?
a: a square
```

## example
One menu holds four ways to leave the desktop, and a chord the fifth.

```keys
Super+Shift+E    the power menu opens
Up, Down         move between the four choices
Enter            do the choice under the cursor: lock, to begin with
Esc              close the menu, nothing happens
```
```output
lock
sleep

restart
shut down
```

## idea
Lock and sleep keep your programs. Restart and shut down close every program at once, without asking to save. So does log out, which has no row: [[Super+Ctrl+Shift+Q]], and you are at the login screen.

```term session
everything running since you logged in, the desktop and your programs
```
```term log out
end the session and return to the login screen
```

Restart and shut down ask for a second press, in their own row (again to restart), so one slip never turns the machine off. Log out does not ask.

## exercise
Warm-up: Predict first. Which of the five ways keep your open windows?

Real: Press [[Super+Shift+E]]. The cursor is on lock. Press [[Down]] to move it to sleep, then press [[Esc]]. Nothing was done.

Stretch: Your editor has unsaved work. Name the two ways that are safe and the three that lose it. Now explain it in your own words: type nvim ~/notes/explain-leave.md and press [[Enter]], then i. Write the five ways to leave the desktop and which keep your programs. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
Count the ways that do not end the session.
```
```hint
Warm-up and Stretch: lock and sleep keep everything. Log out, restart and shut down close it. Your note holds: lock and sleep keep programs; restart and shut down close them and ask twice; log out closes them and never asks; the power menu is Super+Shift+E, log out Super+Ctrl+Shift+Q.
```

## check
```check
ask: Which key opens the power menu?
answer: Super+Shift+E
proof: grep -q 'Super+Shift+E' bin/kawa-power
```

## behind
The menu asks the system's login manager to do the work.

```term login manager
the system's own program that starts and ends sessions and powers the machine down
```

If something forbids it, such as another user logged in, the answer comes back as a notice that says why. A long press of the power button is different: it cuts the power at once, like pulling the plug.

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
- Pressing the log out chord with work open: nothing asks first.
- Pressing Enter once on restart and expecting it to happen: it asks twice.

## quiz
```quiz
q: Which rows keep your windows?
a: lock and sleep
q: How many presses does shut down need?
a: two
q: What does a refused choice show?
a: a notice
```

## next
Next: the debugger, a tool that stops a program at a line.

## checked
- The fedokawaii Guide §6.7, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
