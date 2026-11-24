---
id: snapshots
title: An undo for the whole system
part: 1
minutes: 13
needs: [copy-move-remove]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which command sends a file to the trash, so it can come back?
a: gio trash
```

## example
The system's list of saved moments, opened from the system menu and closed again, with nothing changed.

```keys
Super+U          the system menu opens
n                undo last update: a window opens and asks your password
your password    the list: a number, why it was taken, when
Enter            nothing typed: finished, and nothing changed
any key          the window closes
```
```output
1     fedokawaii baseline         2 Nov 14:05
41    dnf install htop            5 Nov 09:12
57    before update 2026-11-07    7 Nov 21:30
```

## idea
Every line in that list is a snapshot.

```term snapshot
a copy of a folder as it was at one moment, kept on the same disk
```

```term sudo
runs one command as root, the system's own user, once you type your password
```

```term control
the system's own screen: fedokawaii typed in a terminal, five tabs of rows
```

A snapshot is made in an instant. At first it takes no room at all: it shares every byte with the live files. Only what changes after it costs space.

So the desktop makes them freely. The system gets one before each update, and a pair around every package change: before and after dnf install htop. The list shows only the before one. Your files get one every hour; those are in the control, on its snapshots tab: a file, back. The first one, the fedokawaii baseline, stays until you delete it, or until the next Fedora's baseline replaces it.

If an update goes wrong, undo last update lets you pick the moment before it. The whole system becomes that moment at the next start. Your home stays as it is.

It asks your password because only root may read the list or change the system.

Two limits. ~/downloads is in no snapshot. And all of them live on the same disk they protect: they undo mistakes, not a dead disk. That is the next lesson.

## exercise
Warm-up: Predict first. You save a film in ~/downloads, then delete it with rm. Can a snapshot bring it back? Write yes or no, and why.

Real: Press [[Super+U]]: the system menu opens. Press n, the letter of undo last update: a window opens. Type your password and press [[Enter]]; nothing shows as you type. The list appears. Find the line that says fedokawaii baseline, and note its number. Find the newest line, at the bottom. Find a line that names a dnf command, and read its date. At "its number, or enter for none", press [[Enter]] with nothing typed. It says finished, and nothing has changed. Press any key: the window closes.

Stretch: Choose and say why. An update at 10:00 broke the sound. At 10:30 you wrote a page in ~/notes. Which line do you pick, and is the page safe? Last, in your own words: what is a snapshot, and why is it not a backup? Write three sentences in the file ~/notes/snapshot.txt: use nvim as before.

```hint
Look at the idea again: one place is in no snapshot, and one place undo never touches.
```
```hint
The warm-up is no: ~/downloads is in no snapshot. In the stretch, pick before update with that day's date. The page is safe: undo last update leaves your home as it is. Your own words should say: a snapshot is a copy at one moment; it shares the bytes, so it costs no room at first; it lives on the same disk; a dead disk takes it along.
```

## check
```check
ask: Which row of the system menu lists the system's snapshots?
answer: undo last update
proof: grep -q 'exec fedokawaii --job snapshots' bin/kawa-system
```

## behind
The disk here is Btrfs. Btrfs never writes over a piece of the disk a file uses: a change goes to a new piece. So a snapshot keeps pointing at the old piece, while the live file points at the new one. Nothing is copied, which is why it is instant.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="before a change the live file and the snapshot share one piece of the disk; after it the live file points at a new piece, the snapshot still at the old one">
<g data-step="1"><text class="soft" x="8" y="14">before the change</text><rect class="line" x="8" y="22" width="96" height="24" rx="2"/><text class="ink" x="56" y="39" text-anchor="middle">live file</text><rect class="line" x="8" y="86" width="96" height="24" rx="2"/><text class="soft" x="56" y="103" text-anchor="middle">snapshot</text><rect class="line" x="124" y="54" width="76" height="24" rx="2"/><text class="ink" x="162" y="71" text-anchor="middle">40 rows</text><line class="line" x1="104" y1="34" x2="124" y2="62"/><line class="line" x1="104" y1="98" x2="124" y2="70"/></g>
<g data-step="2"><text class="soft" x="216" y="14">after it</text><rect class="line" x="216" y="22" width="96" height="24" rx="2"/><text class="ink" x="264" y="39" text-anchor="middle">live file</text><rect class="line" x="216" y="86" width="96" height="24" rx="2"/><text class="soft" x="264" y="103" text-anchor="middle">snapshot</text><rect class="mark" x="320" y="22" width="76" height="24" rx="2"/><text class="mark" x="358" y="39" text-anchor="middle">30 rows</text><rect class="line" x="320" y="86" width="76" height="24" rx="2"/><text class="ink" x="358" y="103" text-anchor="middle">40 rows</text><line class="mark" x1="312" y1="34" x2="320" y2="34"/><line class="line" x1="312" y1="98" x2="320" y2="98"/></g>
</svg>
```

Peek at the kind of disk under your home, and the numbers of its newest snapshots:

```peek
findmnt -no FSTYPE /home; ls /home/.snapshots | sort -n | tail -n 3
```

## mistakes
- Keeping a file only in ~/downloads: no snapshot holds it.
- Taking snapshots for a backup: a dead disk takes them along.
- Fearing the list's question: a number only asks for yes next, and only yes changes the system.

## quiz
```quiz
q: Which folder of your home is in no snapshot?
a: ~/downloads
q: When does the system go back to a snapshot you picked: at once or at the next start?
a: at the next start
q: Which key opens the system menu?
a: Super+U
```

## next
Next: backups, the copy on another disk that survives this one.

## checked
- The fedokawaii Guide §37, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- snapper(8), 0.13: http://snapper.io/manpages/snapper.html
- Btrfs documentation (Subvolumes), 7.1: https://btrfs.readthedocs.io/en/latest/Subvolumes.html
