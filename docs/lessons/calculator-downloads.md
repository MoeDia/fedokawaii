---
id: calculator-downloads
title: Small tools of the desk
part: 1
minutes: 13
needs: [screenshots-recordings]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: Which folder keeps your screenshots and recordings?
a: ~/captures
```

## example
Three and a half hours, in minutes:

```keys
Super+Space      the launcher
calc  Enter      the Calculator opens
3.5 h to min     the answer shows as you type: 210 min
Enter            the answer is copied; the sum stays below
Esc              the Calculator closes
```
```output
210 min, on the clipboard
```

## idea
The launcher answers a quick sum in its first row. The Calculator is for more than one: it keeps every sum of the session.

```term unit
a measure a number is counted in, such as h for hours or cm for centimetres
```

Type a sum, and its answer shows as you type. Write to between two units to convert: 5 ft to cm, 90 min to h, 120 usd to aed. Money works too, with rates a week old at most. [[Enter]] copies the answer. The session's sums stay listed below the line. [[Up]] brings back the sum before. [[Down]] steps into the list, and [[Enter]] there copies one. [[Ctrl+U]] clears, [[Esc]] closes.

Downloads arrive in ~/downloads. It is a folder for arrivals only.

```term snapshot
a copy of a folder as it was at one moment, kept on the same disk
```

~/downloads is its own subvolume, so snapshots of /home leave it out, and backups skip it too. Big files pass through it, and they can be fetched again. So move what you keep into ~/notes or ~/books, and delete the rest.

## exercise
Warm-up: Press [[Super+Space]], type calc and press [[Enter]]. Type 5 ft to cm and read the answer. Press [[Ctrl+U]].

Real: Type 90 min to h and press [[Enter]]. Type 2^10 and press [[Enter]]. Both sums are listed under the line. Press [[Down]], then [[Enter]]: the newest is copied again. Press [[Esc]]: the Calculator closes. Open a terminal with [[Super+Return]]. Type ls ~/downloads and press [[Enter]] to see what has arrived.

Stretch: Predict first. Press [[Super+Space]], type calc and press [[Enter]]. Type 1.5 h to min. Will it say 90 min, or 1 h 30 min? Then check: does the clipboard hold the answer you saw? Press [[Super+V]], then [[Esc]].

```hint
The answer is copied only when you press Enter; until then it only shows.
```
```hint
It writes 90 min: to min asks for minutes, and you named that unit. The clipboard has it only if you pressed Enter.
```

## check
```check
ask: Which folder holds what you download, outside every snapshot?
answer: ~/downloads
proof: grep -q '| `~/downloads/` | arrivals only | not in snapshots' docs/fedokawaii-guide.md
```

## behind
The Calculator is a panel, kawa-calc, and the sums are worked out by qalc, from Qalculate. qalc knows hundreds of units and does the arithmetic exactly, so 0.1 + 0.2 is 0.3. ~/downloads is a Btrfs subvolume of its own: a folder the file system keeps apart. A snapshot of /home stops at its edge.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="a snapshot of /home takes notes and books, and stops at the edge of downloads">
<g data-step="1"><rect class="line" x="8" y="8" width="384" height="104" rx="2"/><text class="soft" x="20" y="28">/home</text></g>
<g data-step="2"><rect class="mark" x="20" y="44" width="100" height="32" rx="2"/><text class="mark" x="70" y="65" text-anchor="middle">notes</text><rect class="mark" x="130" y="44" width="100" height="32" rx="2"/><text class="mark" x="180" y="65" text-anchor="middle">books</text><text class="soft" x="20" y="100">in the snapshot</text></g>
<g data-step="3"><rect class="line" x="268" y="36" width="112" height="64" rx="2"/><text class="ink" x="324" y="65" text-anchor="middle">downloads</text><text class="soft" x="324" y="86" text-anchor="middle">left out</text></g>
</svg>
```

Peek at the mark of a subvolume. stat's %i is the number the file system gives each folder, and a subvolume's is always 256.

```peek
stat -c '%i %n' ~/downloads ~/notes
```

## mistakes
- Keeping a file in ~/downloads: snapshots and backups leave it out.
- Expecting the answer on the clipboard before [[Enter]]: it only shows.
- Writing 5 ft cm: with no to, qalc multiplies the two and answers 15240 mm^2.

## quiz
```quiz
q: Which key copies the Calculator's answer?
a: Enter
q: Which word converts one unit to another?
a: to
q: Which key steps into the session's sums?
a: Down
```

## next
Next: the terminal, where you type commands and the computer answers.

## checked
- fedokawaii's kawa-calc, r28: https://github.com/MoeDia/fedokawaii/blob/main/bin/kawa-calc
- The fedokawaii Guide §10.2, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- Qalculate! manual, 5.11: https://qalculate.github.io/manual/
- btrfs-subvolume(8) from btrfs-progs, 7.1: https://btrfs.readthedocs.io/en/latest/btrfs-subvolume.html
