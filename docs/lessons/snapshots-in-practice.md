---
id: snapshots-in-practice
title: Going back, one step at a time
part: 1
minutes: 13
needs: [menus-all-together]
standard: 2
software: snapper 0.13
---
## remember
```quiz
q: Which key opens the system menu?
a: Super+U
```

## example
Copying a file back out of a snapshot is a plain copy. Here the same step, on a small file; a real snapshot sits under /home/.snapshots.

```bash
mkdir -p ~/snap/notes
echo 40 rows > ~/snap/notes/expenses.txt
cp -a ~/snap/notes/expenses.txt ~/snap/back.txt
cat ~/snap/back.txt
```
```output
40 rows
```

## idea
A snapshot costs space only for what changed since. It lives on the same disk, so it undoes mistakes but is not a backup.

```term snapshot
a copy of a folder as it was at one moment, kept on the same disk
```
```term backup
a copy of your files on another disk, kept apart from this one so it survives its loss
```

Before a risky change, take your own snapshot and note its number. Later, compare with status and undo with undochange.

## exercise
Warm-up: Predict first. Your disk is wiped. Do the snapshots on it save your files?

Real: Press [[Super+U]], then n. A window opens: type your password and press [[Enter]]. Read the list. Press [[Enter]] on an empty line to only look. Nothing changes.

Stretch: Write the three commands for a risky change: take a snapshot with a note, see what changed, undo it all. Now explain it in your own words: type nvim ~/notes/explain-snapshots.md and press [[Enter]], then i. Write what a snapshot is, why it is not a backup, and how you take one and undo it. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
The snapshot is on the same disk as the files.
```
```hint
Warm-up: no, they go with the disk. Stretch: sudo snapper -c root create -p -d "note", then sudo snapper -c root status N..0, then sudo snapper -c root undochange N..0. Your note holds: a snapshot is a copy of the files as they were, kept on the same disk; it costs space only for changes; it dies with the disk; create, status, undochange.
```

## check
```check
ask: Which command lists the snapshots of the system?
answer: fedokawaii snapshots
proof: grep -q 'fedokawaii snapshots' docs/fedokawaii-guide.md
```

## behind
Btrfs never writes over old blocks. A snapshot is a second set of pointers to the same blocks, so it is instant and free until something changes. Every dnf run gets a before and an after pair, and your files get one snapshot every hour.

```picture
<svg viewBox="0 0 440 90" role="img" aria-label="two pointer sets share old blocks; a change gets a new block">
<g data-step="1"><rect class="line" x="8" y="14" width="110" height="30" rx="2"/><text class="ink" x="63" y="34" text-anchor="middle">live files</text></g>
<g data-step="2"><rect class="line" x="170" y="14" width="110" height="30" rx="2"/><text class="ink" x="225" y="34" text-anchor="middle">snapshot</text></g>
<g data-step="3"><rect class="mark" x="330" y="14" width="102" height="30" rx="2"/><text class="mark" x="381" y="34" text-anchor="middle">same blocks</text></g>
</svg>
```

Peek: the snapper version.

```peek
snapper --version
```

## mistakes
- Calling a snapshot a backup: it dies with the disk.
- Undoing N..0 blindly: it also undoes changes you meant to keep.
- Leaving your own snapshots forever: delete them once the change has proved itself.

## quiz
```quiz
q: Does a snapshot survive a wiped disk?
a: no
q: What does 0 mean in 41..0?
a: the system as it is now
q: Which command lists the system's snapshots?
a: fedokawaii snapshots
```

## next
Next: git log and diff, looking back through a commit history.

## checked
- The fedokawaii Guide §37.1 to §37.2, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- snapper, 0.13: https://github.com/openSUSE/snapper
