---
id: asobi-review
title: A month of play
part: 1
minutes: 11
needs: [asobi-daily-use]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: Which chord puts a page back at its own size?
a: Ctrl+0
```

## example
A snapshot taken by hand, then the list it joins. Your dates and sizes differ.

```keys
Super+U, Down five times, Enter   the asobi window
Down twice, Enter                 snapshot now: an hourglass, then the rows
Down three times, Enter           reset to a snapshot: the list, newest first
```
```output
20261108-2210                8 Nov 22:10 · 16 kB
clean                         1 Oct 09:12 · 1 GB
```

## idea
After a month, look the play world over: how full it is, its snapshots, its walls.

Disk use first. Games are large and come again from Steam: uninstall a finished one, in Steam itself.

snapshot now names the snapshot by the minute it was taken: year, month, day, then hour and minute, 20261108-2210. A second one in the same minute is refused. Take one before anything big, a new Windows program in bottles for one.

In the reset list, each snapshot shows when it was taken and a size. The size is what only that snapshot holds: what you get back by deleting it. A snapshot taken a minute ago holds almost nothing of its own. One a month old, with the world changed a lot since, can hold gigabytes.

[[d]] deletes the snapshot under the cursor at once, with no question. clean refuses: it is the world as installed, and always stays. Keep before-reset until you are sure of the reset.

Last, the walls. The world's user has no password, no shell, no sudo, and sees only the drop folder of your home. If something odd happens in there, a reset to clean ends it.

## exercise
Warm-up: Predict first. You take a snapshot now, then install a 40 GB game. A week later, which snapshot has grown in the reset list: the new one or clean? Why?

Real: The world must be closed. Press [[Super+Return]]: a terminal opens. Type kawa-asobi state and press [[Enter]]: it says off (else type kawa-asobi close and press [[Enter]]). Press [[Super+U]]: the upkeep menu opens on its system tab. Press [[Down]] five times, to asobi, and [[Enter]]: the asobi window. Press [[Down]] four times, to disk use, and [[Enter]]: read the world's size and what is free; the cursor is back on enter. Press [[Down]] twice, to snapshot now, and [[Enter]]: an hourglass, then the rows again, with snapshot taken under the heading. Press [[Down]] three times, to reset to a snapshot, and [[Enter]]: the list, your new snapshot on top, named by today's date and the minute. clean, the oldest, is the bottom row: press [[Down]] until the light stops moving, on clean, and press [[d]]: it refuses, clean always stays. Press [[Esc]] twice: the window closes, nothing reset.

Stretch: Choose and say why. Your disk is nearly full. The list holds clean, a before-reset from today, and three snapshots from last month at 9 GB each. What do you delete first? Then find the gap: a friend says a snapshot of the world is a backup. What can lose both the world and its snapshots at once?

```hint
In the warm-up, a snapshot's size counts what only it still holds. Does any snapshot hold a file that did not exist when it was taken? In the stretch, read the idea's sizes paragraph and the snapshot box of the last lesson.
```
```hint
The warm-up: neither grows by the game. The game is new, so no snapshot holds it; the snapshots grow only as the files they keep are changed or deleted in the world. The stretch: the old 9 GB ones you no longer need; keep clean and today's before-reset. A dead disk: the snapshots sit on the same disk.
```

## check
```check
ask: Which snapshot of the play world is the world as it was installed?
answer: clean
proof: grep -qF '`clean` is the world as installed' docs/fedokawaii-guide.md
```

## behind
A Btrfs snapshot is a second name for the same blocks on the disk.

```term disk block
a small fixed piece of the disk, a few kilobytes; every file is stored as a row of them
```
 Nothing is copied when it is taken. Only when the world changes a file does Btrfs write the new blocks elsewhere, and the old ones then belong to the snapshot alone. That is why a fresh snapshot is nearly free, and why an old one grows.

```picture
<svg viewBox="0 0 400 112" role="img" aria-label="world and snapshot share the same blocks; when the world changes one, the old block stays with the snapshot alone">
<g data-step="1"><text class="ink" x="8" y="28">world</text><text class="ink" x="8" y="92">snapshot</text><rect class="line" x="104" y="44" width="40" height="24" rx="2"/><rect class="line" x="152" y="44" width="40" height="24" rx="2"/><rect class="line" x="200" y="44" width="40" height="24" rx="2"/></g>
<g data-step="2"><text class="soft" x="256" y="61">shared, free</text></g>
<g data-step="3"><rect class="mark" x="200" y="12" width="40" height="24" rx="2"/><text class="mark" x="256" y="29">changed: new block</text><text class="soft" x="256" y="93">old: snapshot only</text></g>
</svg>
```

Peek: how full the disk under your home is, the same disk the world and its snapshots share.

```peek
df -h /home
```

## mistakes
- Keeping snapshots for ever: an old one holds every block changed since.
- Deleting before-reset right after a reset: it is the only way back.
- Taking a snapshot for a backup: it dies with the disk.

## quiz
```quiz
q: What does the name of the snapshot a reset keeps start with?
a: before-reset
q: Which key deletes the snapshot under the cursor in the reset list?
a: d
q: Which snapshot can never be deleted?
a: clean
```

## next
Next: the whole system once more, from the top.

## checked
- kawa-asobi and kawa-asobi-root (snapshot names, the list, d, clean stays), r28: https://github.com/MoeDia/fedokawaii/blob/main/bin/kawa-asobi
- The fedokawaii Guide §21.1, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- Btrfs documentation (subvolumes and snapshots), 7.1: https://btrfs.readthedocs.io/en/latest/Subvolumes.html
