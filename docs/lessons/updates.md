---
id: updates
title: How an update runs, A to Z
part: 1
minutes: 13
needs: [backups]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: Which program writes the backups to the USB drive?
a: restic
```

## example
The update tab of the upkeep menu, read and closed again, with nothing run.

```keys
Super+U          the upkeep menu opens on its system tab
Tab              the update tab: update, and held back
Esc              the menu closes
```
```output
update            in 53 days
held back         none
```

## idea
Nothing changes under you between updates. An update runs only when you start it, about four times a year.

Why every 90 days: one planned sitting beats small surprises, and each has a way back.

```term package
one program's files with its name and version, as Fedora ships them; dnf installs and updates them
```

```term kernel
the core of the system: it runs programs and keeps the files; programs ask it for things
```

```term update season
the days between two updates, 90 unless you change them; then update in the menu says due, in red
```

You start it from [[Super+U]], update. Too early, it asks update now anyway, y or n. No, and nothing runs.

The order:

1. Checks: 10 GB free, no restart waiting. One fails, it stops.
2. A snapshot, named before update and the date. No snapshot, no update.
3. Every package upgraded in one dnf run, as a service apart from your windows: closing the window cannot cut it in half.
4. What the desktop gained since, its own tools, and neovim's plugins.
5. verify, every check of the system.

It ends with one word. complete: all done. partial: a part waits. checks: verify found something, so run fedokawaii repair. stopped: the menu says why.

Firmware, the small programs inside your drives, flashes only on a yes after the update.

If a new kernel came, restart. The one before stays installed as the way back. For the system itself, go back in the snapshots tab returns to the before update moment.

```term boot menu
the list shown for 5 seconds at every start: the kernels, and the snapshots one entry down
```

## exercise
Warm-up: Predict first. You start an update and close its window halfway through dnf. Is the system left half updated? Write yes or no, and why.

Real: Press [[Super+U]]: the upkeep menu opens. Press [[Tab]] once: the update tab. Read the value at the right of update: in so many days, or due in red. Read the pane beside it: when the last update ran, and its outcome if one needs you. Press [[Esc]]: the menu closes. Press [[Super+Return]]: a terminal opens. Type fedokawaii remind check and press [[Enter]]. It says nothing due, with the date of the next update, or that the season is here. Is it the same day the menu showed? Do not run update now, unless the notice has come.

Stretch: Choose and say why. An update ends with the word checks, and says a new kernel waits. What do you run first? And if the new kernel will not start, how do you get back?

```hint
Read the list again: which step makes a way back before anything changes, and what does the last paragraph keep?
```
```hint
The warm-up is no: dnf runs as a service of its own, so it finishes without the window. In the stretch: repair first, since checks asks for it; then restart for the kernel. If the new kernel fails, pick the one before in the boot menu.
```

## check
```check
ask: Which outcome of an update tells you to run repair?
answer: checks
proof: grep -q '\*checks\* (verify found something' docs/fedokawaii-guide.md
```

## behind
dnf asks Fedora's servers what is newer and downloads those packages. It checks each one really comes from Fedora, then swaps the files all in one go. A program already running keeps its old files until it is started again. A new kernel never replaces the running one: it is installed beside it, and the boot menu offers both.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="before the update one kernel; after it the new one is added beside the old; after a restart the new one runs and the old stays as the way back">
<g data-step="1"><text class="soft" x="8" y="16">before</text><rect class="line" x="8" y="24" width="112" height="24" rx="2"/><text class="ink" x="64" y="41" text-anchor="middle">7.2 running</text></g>
<g data-step="2"><text class="soft" x="144" y="16">the update</text><rect class="line" x="144" y="24" width="112" height="24" rx="2"/><text class="ink" x="200" y="41" text-anchor="middle">7.2 running</text><rect class="mark" x="144" y="60" width="112" height="24" rx="2"/><text class="mark" x="200" y="77" text-anchor="middle">7.3 added</text></g>
<g data-step="3"><text class="soft" x="280" y="16">a restart</text><rect class="line" x="280" y="24" width="112" height="24" rx="2"/><text class="soft" x="336" y="41" text-anchor="middle">7.2 way back</text><rect class="mark" x="280" y="60" width="112" height="24" rx="2"/><text class="mark" x="336" y="77" text-anchor="middle">7.3 running</text></g>
</svg>
```

Peek: the kernels installed, then the one running now.

```peek
rpm -q kernel; uname -r
```

## mistakes
- Fearing a closed window: the packages go on as a service until they are done.
- Leaving checks unread: it means run repair, not all is well.
- Not restarting after a new kernel: the old one runs until you do.

## quiz
```quiz
q: What does an update take first, before any package changes?
a: a snapshot
q: How many days is the update season unless you change it?
a: 90
q: Which outcome means a part waits for the next update?
a: partial
```

## next
Next: the health report, one file that says how the whole machine is.

## checked
- The fedokawaii Guide §36, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- DNF5 documentation (Upgrade Command), 5.4: https://dnf5.readthedocs.io/en/latest/commands/upgrade.8.html
