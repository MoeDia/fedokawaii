---
id: when-a-notice-asks
title: A notice that needs you
part: 1
minutes: 12
needs: [health-report]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: An update ends with the word checks. What do you run next?
a: repair
```

## example
The reminder asked in words, in a terminal. It shows the same text its notice would, and changes nothing.

```keys
Super+Return              a terminal opens
fedokawaii remind check   what is due now, in one line
```
```output
nothing due — the next update in 53 days (8 Dec 2026)
```

## idea
Most notices tell you something and fade. A few ask for you to act. Two of them are reminders, once a day at most.

```term reminder
a notice the desktop sends when something is due; it only asks, and never acts by itself
```

Each names its answer in its text.

The upkeep notice says the update season is here, with the days since the last update. The answer: [[Super+U]], the update tab, update.

The backup notice says when the last backup was, and names your drive. The answer: plug the drive in, then [[Super+X]] for quick settings, and click backup.

A third kind comes when a key needs a program that is not there. It says the program is missing, and that fedokawaii repair puts it back. The answer: [[Super+U]], repair.

A click closes a notice without doing anything. So does [[Super+Shift+N]], for every notice at once. Closing a reminder is fine: it comes back the next day while the thing is still due. You pick the moment.

## exercise
Warm-up: Predict first. The upkeep notice came this morning, and you clicked it away. Will it come again in an hour? Tomorrow? Write one, and why.

Real: Press [[Super+Return]]: a terminal opens. Type notify-send upkeep "the update season is here" and press [[Enter]]. A notice of your own shows at the top right, like the real one. Click it within five seconds, before it fades: it closes, and nothing else happens. Now find each answer, without running it. Press [[Super+U]]: the upkeep menu opens on its system tab. Press [[Down]] twice: the cursor is on repair. Press [[Tab]] once: the update tab, and update is the row. Press [[Esc]]: the menu closes. Press [[Super+X]]: quick settings opens. Find the backup tile and read its value: the last backup's age, never, or not set up. Press [[Esc]]. In the terminal, type fedokawaii remind check and press [[Enter]]. Read whether anything is due today.

Stretch: Choose and say why. Two notices are on screen: the upkeep one, and one saying zathura is missing — fedokawaii repair puts it back. You have ten minutes before a call. Which do you answer now, and which can wait?

```hint
The warm-up turns on once a day at most. In the stretch, think which one stops a program working today, and which one takes longest.
```
```hint
The warm-up: not in an hour, but tomorrow, while the update is still due. In the stretch, repair first: without zathura your books do not open, and repair only puts back what is missing. The update is the longest job; its notice comes back tomorrow.
```

## check
```check
ask: What is the title of the notice that says the update season is here?
answer: upkeep
proof: grep -q '^\*upkeep\* says it is time' docs/fedokawaii-guide.md
```

## behind
A timer of your own, fedokawaii-remind.timer, wakes the reminder.

```term timer
a schedule that starts a job by itself at set times
```
 It reads two dates on this PC: the last update and the last backup. It never goes on the network. If one is due and no notice was shown today, it sends one and writes down today's date. The next wake on the same day finds that date and stays quiet.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="the timer wakes the reminder; it reads the last update's date; due and not told today, it sends one notice and notes the day">
<g data-step="1"><rect class="line" x="8" y="44" width="88" height="32" rx="2"/><text class="ink" x="52" y="64" text-anchor="middle">timer</text><text class="soft" x="8" y="24">wakes it</text></g>
<g data-step="2"><path class="mark" d="M96 60 H140"/><rect class="line" x="140" y="44" width="112" height="32" rx="2"/><text class="ink" x="196" y="64" text-anchor="middle">due? told?</text><text class="soft" x="140" y="24">reads two dates</text></g>
<g data-step="3"><path class="mark" d="M252 60 H296"/><rect class="mark" x="296" y="44" width="96" height="32" rx="2"/><text class="mark" x="344" y="64" text-anchor="middle">one notice</text><text class="soft" x="296" y="100">today noted</text></g>
</svg>
```

Peek: when the timer wakes next, and when it last did.

```peek
systemctl --user list-timers fedokawaii-remind.timer
```

## mistakes
- Waiting for the desktop to update or back up by itself: it only asks.
- Thinking a closed reminder is gone for good: it comes back the next day while still due.
- Running the update in a hurry: it takes the longest, so give it a calm hour.

## quiz
```quiz
q: Which command mends a program the desktop says is missing?
a: fedokawaii repair
q: Which chord closes every notice on screen at once?
a: Super+Shift+N
q: How often, at most, does a reminder show?
a: once a day
```

## next
Next: doors and security, how the PC's doors open and close, and which ones stay shut.

## checked
- The fedokawaii Guide §8.4, §8.5 and §36.1, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- mako(5) and makoctl(1), 1.11: https://github.com/emersion/mako/blob/master/doc/mako.5.scd
