---
id: backups
title: Snapshots are not backups
part: 1
minutes: 13
needs: [snapshots]
standard: 2
software: restic 0.19
---
## remember
```quiz
q: Which folder of your home is in no snapshot?
a: ~/downloads
q: Snapshots live on which disk?
a: the same disk
```

## example
The backups tab of the control, read and closed again, with nothing changed.

```keys
Super+Return     a terminal opens
fedokawaii       the control opens on its system tab
Tab  Tab  Tab    the backups tab: back up now, restore, the drive
Esc              the control closes
```
```output
back up now       5 days ago
restore
the drive         KINGSTON
before you wipe
the installer
bring back
```

## idea
```term control
the system's own screen: fedokawaii typed in a terminal, five tabs of rows
```

A snapshot lives on the disk it protects. If that disk dies, the snapshots die with it.

```term backup
a copy of your files on another disk, kept apart from this one so it survives its loss
```

Here the other disk is a USB drive or an external disk. The program that writes to it is restic, Fedora's own package.

```term restic
the backup program: it keeps every version, stores each piece once, and locks it all with a password
```

The drive's name goes in one setting, BACKUP_TARGET, in the control, settings. With none set, back up now lists the drives plugged in and saves the one you pick.

The password is a sentence of your own. It lives in ~/.config/fedokawaii/secrets.sh, and on paper somewhere away from this disk. Without it, nobody can read the backup, you included.

Nothing runs by itself. You back up when the drive is plugged in. A notice reminds you when the last backup is older than BACKUP_REMIND_DAYS, 7 unless you change it.

kawa-backup restore, then the file's path, brings a file back from the newest backup. It never writes over the original. The file lands in a new folder under ~/Restored, and you copy it back yourself.

## exercise
Warm-up: Predict first. The disk inside the PC dies. Which survives: last night's snapshot, or Monday's backup on the USB drive? Write one, and why.

Real: Press [[Super+Return]]: a terminal opens. Type fedokawaii and press [[Enter]]: the control opens on its system tab. Press [[Tab]] three times: the backups tab. Read the value at the right of back up now: today, yesterday, so many days ago, never, or none. Press [[Esc]]: the control closes. Type kawa-backup status and press [[Enter]]: it says the same age; none shows as not set up. Type kawa-backup where and press [[Enter]]. It prints the backup's folder on the drive, or why it cannot reach it. Read which one you got. Only if the drive is plugged in, make a real backup: press [[Super+X]] for quick settings, click more, then backup. A small window shows restic at work, and a notice says what was done.

Stretch: Choose and say why. You emptied ~/notes/expenses.ods by mistake on Tuesday and saved it. The last backup was Monday. Which command brings it back, and where does it land? Will Tuesday's empty file be overwritten?

```hint
The warm-up turns on one word of the idea: which disk each one lives on. In the stretch, look at the last paragraph of the idea.
```
```hint
The warm-up is the backup: the snapshot died with the disk. The stretch is kawa-backup restore ~/notes/expenses.ods. It lands in a new folder under ~/Restored; the empty file stays as it is, and you copy the good one back.
```

## check
```check
ask: Which setting names the drive that backups go to?
answer: BACKUP_TARGET
proof: grep -q '^BACKUP_TARGET=' fedokawaii.conf
```

## behind
restic cuts each file into pieces and names every piece by its SHA-256 hash, a fingerprint of its bytes. Two pieces with the same bytes get the same name. So a piece already on the drive is never written twice. That is why the second backup is short: only what changed goes over. Every piece is then locked with AES-256 before it leaves the PC.

```term SHA-256
a recipe that turns any bytes into a fingerprint: the same bytes always give the same one
```
```term AES-256
a lock for data: without the key, the locked bytes read as noise
```

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="Monday's backup writes pieces A, B and C; Tuesday only C changed, so only the new piece D is written">
<g data-step="1"><text class="soft" x="8" y="16">Monday</text><rect class="line" x="8" y="24" width="40" height="24" rx="2"/><text class="ink" x="28" y="41" text-anchor="middle">A</text><rect class="line" x="56" y="24" width="40" height="24" rx="2"/><text class="ink" x="76" y="41" text-anchor="middle">B</text><rect class="line" x="104" y="24" width="40" height="24" rx="2"/><text class="ink" x="124" y="41" text-anchor="middle">C</text><text class="soft" x="232" y="16">on the drive</text><text class="ink" x="232" y="41">A  B  C</text></g>
<g data-step="2"><text class="soft" x="8" y="76">Tuesday</text><rect class="line" x="8" y="84" width="40" height="24" rx="2"/><text class="soft" x="28" y="101" text-anchor="middle">A</text><rect class="line" x="56" y="84" width="40" height="24" rx="2"/><text class="soft" x="76" y="101" text-anchor="middle">B</text><rect class="mark" x="104" y="84" width="40" height="24" rx="2"/><text class="mark" x="124" y="101" text-anchor="middle">D</text></g>
<g data-step="3"><path class="mark" d="M144 96 H216"/><text class="ink" x="232" y="101">A  B  C</text><text class="mark" x="304" y="101">D</text><text class="mark" x="232" y="76">only D goes over</text></g>
</svg>
```

Peek: two files with the same bytes get the same fingerprint.

```peek
cd /tmp; echo Kokoro > a; cp a b; sha256sum a b; rm a b
```

## mistakes
- Treating snapshots as a backup: one dead disk takes them along.
- Keeping the password only on this disk: lose the disk, and the backup is locked for good.
- Waiting for the backup to run by itself: it runs only when you start it.

## quiz
```quiz
q: Which program writes the backups?
a: restic
q: Into which folder does a restore put a file?
a: ~/Restored
q: Which setting sets how many days pass before the backup reminder?
a: BACKUP_REMIND_DAYS
```

## next
Next: updates, how the system gets new versions, and what it does first to keep a way back.

## checked
- The fedokawaii Guide §37.6, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- restic documentation (References: Design), 0.19.1: https://restic.readthedocs.io/en/stable/100_references.html
