---
id: inventory-menu
title: Every program, in one table
part: 1
minutes: 13
needs: [repair-and-verify]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which mark in verify is never a failure?
a: !
```

## example
The inventory opens from a terminal. It lists every program with its version, where it comes from and what updates it. The table is long: here are its heading and two rows.

```keys
Super+Return           a terminal opens
fedokawaii inventory   the table opens
q                      it closes
```
```output
APP       VERSION  FROM    UPDATED BY
mpv       0.41.0   Fedora  fedokawaii update (dnf)
neovim    0.12.6   Fedora  fedokawaii update (dnf)
```

## idea
The table is not a list somebody wrote by hand. It is made from the same list that sets the system up, and from the version each program reports.

```term inventory
a table of every program the desktop installs, its version and who updates it
```
```term upstream
a program's own maker, such as its project page, where a newer version may come first
```

Most programs come from Fedora and are updated by the update. A few come straight from their makers, and their column says so. Under the table, the same window shows what this desktop changed or wrote, and its own menus. kawa-inventory modified prints just the changed programs.

## exercise
Warm-up: Predict first. A program comes from its maker and not from Fedora. Where in the table will you see that?

Real: Press [[Super+Return]], type fedokawaii inventory and press [[Enter]]. Read the FROM column. Type /mpv and press [[Enter]]: the table jumps to mpv and its version. Press q. Type kawa-inventory modified and press [[Enter]]. Find dwl. Is it Fedora's own, or patched?

Stretch: Find three programs whose FROM is not Fedora. Say why a desktop would take them straight from their makers.

```hint
The columns are APP, VERSION, FROM and UPDATED BY. FROM names the place.
```
```hint
Warm-up: in FROM. Real: dwl is patched, and the table says how many hunks. Stretch: a maker may ship a fix or a feature before Fedora packages it, so the column tells you who to trust for updates.
```

## check
```check
ask: Which command prints the programs this desktop changed?
answer: kawa-inventory modified
proof: grep -q 'kawa-inventory modified' bin/kawa-inventory
```

## behind
The table is made when you ask for it. It reads Fedora's package database for versions, the desktop's lists for the rest, and pins for the programs taken from their makers. Nothing is stored, so it cannot go out of date. The modified view counts the hunks in each patch: a hunk is one changed place in a file.

```picture
<svg viewBox="0 0 440 90" role="img" aria-label="three sources feed one table: Fedora's packages, the desktop's lists, the makers' pins">
<g data-step="1"><rect class="line" x="8" y="14" width="120" height="30" rx="2"/><text class="ink" x="68" y="34" text-anchor="middle">Fedora's dnf</text></g>
<g data-step="2"><rect class="line" x="160" y="14" width="120" height="30" rx="2"/><text class="ink" x="220" y="34" text-anchor="middle">our lists</text></g>
<g data-step="3"><rect class="mark" x="312" y="14" width="120" height="30" rx="2"/><text class="mark" x="372" y="34" text-anchor="middle">makers' pins</text></g>
</svg>
```

Peek: how many programs the table holds.

```peek
kawa-inventory --tsv | wc -l
```

## mistakes
- Treating the table as a to-do list: it only shows, update does the work.
- Reading a version as the newest: it is the one installed.
- Expecting to find a program you installed by hand: it lists what the desktop installs.

## quiz
```quiz
q: Which column says where a program comes from?
a: FROM
q: Which command lists the programs this desktop patched?
a: kawa-inventory modified
q: What is a hunk?
a: one changed place in a file
```

## next
Next: a method for finding a bug, in Python.

## checked
- The fedokawaii Guide §35.1, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
