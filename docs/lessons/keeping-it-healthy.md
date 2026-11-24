---
id: keeping-it-healthy
title: A season's routine
part: 1
minutes: 13
needs: [backups]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: Which program writes the backups?
a: restic
q: Snapshots live on which disk?
a: the same disk
```

## example
How full the disk is, asked of Btrfs itself. A few of its lines, for example:

```keys
Super+Return                    a terminal opens
sudo btrfs filesystem usage /   your password, then the disk's picture
```
```output
Overall:
    Device size:                 931.51GiB
    Device allocated:            212.02GiB
    Device unallocated:          719.49GiB
    Free (estimated):            741.22GiB      (min: 381.47GiB)
```

## idea
Free (estimated) is the line to read: roughly what you can still write.

Keeping the desktop healthy is a short list, done once a season with the update. Most steps take a minute; the update takes longest, and runs on its own once started.

```term seasonal routine
the short list done with each update: update, check, space, downloads, trash, snapshots, backup
```

1. Update: [[Super+U]], update.
2. Check: fedokawaii verify in a terminal. Every check passed?
3. Space: the command above, then gdu ~ for what grew.
4. Downloads: move the keepers out of ~/downloads and delete the rest. The same for ~/captures.
5. Trash: in yazi press g, t, then O on a file, and choose Empty trash bin.
6. Snapshots you made yourself: delete the ones you no longer need.
7. Backup: plug the drive in, then quick settings, more, backup.

```term gdu
a program that walks a folder and lists what fills it, largest first, with a bar for each
```

Two jobs need nothing from you. The journal trims itself. A scrub runs every month.

```term journal
the system's own log of what happened, kept on disk
```

```term scrub
a read of every piece of the disk, checking each is still what was written
```

## exercise
Warm-up: Predict first. A 4 GB film has sat in ~/notes for a month. You delete it with rm, then run the space command. Has Free (estimated) grown by 4 GB? Write yes or no, and why.

Real: Press [[Super+Return]]: a terminal opens. Type sudo btrfs filesystem usage / and press [[Enter]]. Type your password and press [[Enter]]; nothing shows as you type. Find Free (estimated) and note it. Type gdu ~ and press [[Enter]]: after a few seconds, your home's folders, largest first. Press [[Enter]] on the top one: you are inside it. Press [[Left]]: you are back. Press q: gdu closes, nothing deleted. Never press d in gdu: it asks once, then deletes for good, with no trash. Type sudo btrfs scrub status / and press [[Enter]]. Read when the last scrub ran, and its error summary. Last, say the routine out loud in order, from update to backup.

Stretch: Choose and say why. The update ran this morning. Only ten minutes are left today: which two steps do you do now, and which wait?

```hint
The warm-up turns on snapshots: what does a home snapshot hold? In the stretch, ask which steps protect you, and which only tidy.
```
```hint
The warm-up is no: a snapshot of your home still holds the film, so the space comes back only when that snapshot is cleaned up. In the stretch: check the update's result, then back up; the tidying can wait.
```

## check
```check
ask: Which command walks your home and shows what fills it, largest first?
answer: gdu ~
proof: grep -q 'gdu ~' docs/fedokawaii-guide.md
```

## behind
Btrfs keeps a checksum beside every piece it writes.

```term checksum
a short number worked out from a piece's contents; any change gives a different one
```

The monthly scrub reads every piece back and works the number out again. If the two differ, the disk has returned wrong data, and the scrub says so in its error summary. A timer, fedokawaii-scrub.timer, starts it.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="a piece is written with its checksum; the scrub reads it back and works the checksum out again; the same means good, different means an error">
<g data-step="1"><rect class="line" x="8" y="24" width="80" height="32" rx="2"/><text class="ink" x="48" y="44" text-anchor="middle">piece</text><text class="soft" x="96" y="44">sum 7f3a</text><text class="soft" x="8" y="16">written</text></g>
<g data-step="2"><path class="mark" d="M168 40 H208"/><text class="soft" x="216" y="16">the scrub reads it</text><text class="ink" x="216" y="44">works out 7f3a</text></g>
<g data-step="3"><text class="mark" x="216" y="80">the same: good</text><text class="soft" x="216" y="104">different: an error</text></g>
</svg>
```

Peek: when the scrub timer runs next, and when it last ran.

```peek
systemctl list-timers fedokawaii-scrub.timer
```

## mistakes
- Pressing d in gdu to tidy up: after one question it deletes for good, with no trash.
- Expecting a deleted file's space back at once: a snapshot may still hold it.
- Leaving the backup to the end, when time runs out: it is the step that saves you from a dead disk.

## quiz
```quiz
q: Which line of sudo btrfs filesystem usage / says roughly what you can still write?
a: Free (estimated)
q: How often does the scrub run by itself?
a: every month
q: Which step of the routine protects you against a dead disk?
a: the backup
```

## next
Next: the play world, asobi, where Steam and its games run apart from the desktop.

## checked
- The fedokawaii Guide §38.2 and §38.4, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- btrfs-scrub(8) and btrfs-filesystem(8), 7.1: https://btrfs.readthedocs.io/en/latest/btrfs-scrub.html
