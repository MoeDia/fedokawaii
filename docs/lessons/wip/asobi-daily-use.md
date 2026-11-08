---
id: asobi-daily-use
title: Playing, saving, undoing
part: 1
minutes: 13
needs: [asobi-first-look]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: What does kawa-asobi state say while a game is stopped behind the desktop?
a: frozen
```

## example
The world's own window, opened from the upkeep menu while the world is closed. Your sizes differ.

```keys
Super+U          the upkeep menu opens on its system tab
Down five times  the cursor on asobi
Enter            the asobi window opens
```
```output
enter
bottles
snapshot now
reset to a snapshot                 1
disk use        world 2 GB · free 812 GB
drop folder                     empty
```

## idea
Everything about the world but the games is in this one small window.

enter goes in, like [[Super+G]]. bottles opens the world's other face, for Windows programs that are not games. close ends Steam properly, so its saves reach its servers; it shows only while the world runs. snapshot now keeps the world as it is. reset to a snapshot puts it back. disk use counts what it holds. drop folder opens the folder you share. While the world runs, enter says running; with a game frozen, asleep.

```term snapshot
a copy of a folder as it was at one moment, kept on the same disk
```

These snapshots are the world's own: not the system's, and not in your backups. One is called clean: the world as installed. It can never be deleted.

```term reset
putting the play world back to how a snapshot holds it; what it was just before is kept as one more
```

So whatever a program did in there, a reset to clean ends it. The snapshot kept just before is the way back. Its name starts with before-reset, then the date and time. Only the newest is kept: a second reset replaces it.

The drop folder is ~/Drop for you. The world sees the same folder. Whatever either side puts there, the other can read.

## exercise
Warm-up: Predict first. Last night you saved a game, then reset the world to clean. Is that save gone? Name two places it could still be.

Real: The world must be closed: in a terminal, kawa-asobi state says off (else type kawa-asobi close). Press [[Super+U]]: the upkeep menu opens on its system tab, the cursor on status. Press [[Down]] five times: the cursor is on asobi. Press [[Enter]]: the asobi window opens. Read its rows. Press [[Down]] four times, to disk use, and press [[Enter]]. An hourglass and counting, then the rows again, the cursor back on enter: read the world's size and the free space. Press [[Down]] three times, to reset to a snapshot, and press [[Enter]]: the list of snapshots, clean among them. Press [[Esc]]: back to the rows, nothing reset. Press [[Esc]] again: the window closes. Press [[Super+Return]]: a terminal opens. Type echo hello > ~/Drop/hello.txt and press [[Enter]]. Type ls ~/Drop and press [[Enter]]: hello.txt is there, for the world to read too.

Stretch: Choose and say why. You want to try a strange Windows tool in bottles. Do you take a snapshot now before it, after it, or never? Then find the gap: a friend says the world's snapshots keep their saves safe. Name two things that can still lose them.

```hint
In the warm-up, read what a reset keeps before it changes anything. In the stretch, read the snapshot box again: where is the copy kept?
```
```hint
The warm-up: the save is in the before-reset snapshot, and on Steam's servers if the game keeps it there. The stretch is before: then a reset undoes the tool. A dead disk loses the world and its snapshots together, and a second reset replaces before-reset.
```

## check
```check
ask: What is the name of the one folder in your home that the play world can also read?
answer: Drop
proof: grep -qF '`~/Drop` for you' docs/fedokawaii-guide.md
```

## behind
~/Drop is a link to one folder, /home/.asobi/drop.

```term link
a small file that points to another path; opening it opens that path
```

The folder belongs to a group, asobi-drop, with two members: you and asobi. It has the s mark, so the other side can read what you put there.

```term s mark
the setgid mark on a folder, the s in ls -l: each new file in it gets the folder's group
```

The world's home is a part of the disk that the file system, Btrfs, snapshots whole, in an instant. A snapshot takes room only for what changes after it.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="your home and the world's home; both reach one shared folder, the drop folder, and nothing else">
<g data-step="1"><rect class="line" x="8" y="24" width="112" height="56" rx="2"/><text class="ink" x="64" y="56" text-anchor="middle">your home</text></g>
<g data-step="2"><rect class="line" x="280" y="24" width="112" height="56" rx="2"/><text class="ink" x="336" y="56" text-anchor="middle">world's home</text></g>
<g data-step="3"><path class="mark" d="M120 52 H156 M244 52 H280"/><rect class="mark" x="156" y="32" width="88" height="40" rx="2"/><text class="mark" x="200" y="57" text-anchor="middle">drop</text><text class="soft" x="200" y="104" text-anchor="middle">the one shared folder</text></g>
</svg>
```

Peek: the link, then the folder, its group and its s.

```peek
ls -ld ~/Drop /home/.asobi/drop
```

## mistakes
- Keeping something precious only in the world: a reset to clean, then a second reset, and it is gone.
- Deleting before-reset at once: it is the way back from a reset.
- Copying games into ~/Drop: games come again from Steam.

## quiz
```quiz
q: Which snapshot of the world can never be deleted?
a: clean
q: Which row ends Steam properly, so its saves reach its cloud?
a: close
q: What does the name of the snapshot a reset keeps just before it start with?
a: before-reset
```

## next
Next: Helium without the mouse: the few keys that do most of a browser's work.

## checked
- The fedokawaii Guide §21.1, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- kawa-asobi --help, r28: https://github.com/MoeDia/fedokawaii/blob/main/bin/kawa-asobi
