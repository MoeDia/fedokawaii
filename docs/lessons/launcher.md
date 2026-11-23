---
id: launcher
title: One key to anything
part: 1
minutes: 13
needs: [notices-dnd]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: Which chord closes every notice on screen?
a: Super+Shift+N
```

## example
A sum, worked out before you finish typing:

```keys
Super+Space     the launcher: under its little scroll, a line to type on, programs below
15% of 2400     the first row shows the answer, 360
Enter           the answer is copied; a notice shows what was copied
```
```output
360 is on the clipboard, ready to paste anywhere
```

## idea
The launcher is the quickest way to start anything. Press [[Super+Space]], or click the little scroll at the left end of the bar.

```term launcher
a box where you type a few letters of a program's name to start it
```

Type part of a name. The list shrinks to what matches. [[Enter]] starts the first row; [[Down]] and [[Up]] move to another. [[Esc]] closes it.

```term match
an entry whose name, kind or keywords hold the letters you typed
```

It looks at more than names. browser finds Firefox, wifi finds Network, task manager finds System monitor. Best matches come first: a name that starts with your letters, then a word of the name that does. Among equals, the programs you start most often rise to the top. So three letters are usually enough.

It answers sums and conversions in its first row as you type: 15% of 2400, or 3 ft to cm. Text that finds nothing runs as a command, when its first word is a program.

## exercise
Warm-up: Press [[Super+Space]] and look at the list before typing. Press [[Esc]].

Real: Press [[Super+Space]] and type fil. Move to Files with [[Down]] if it is not the first row, and press [[Enter]]. Files opens. Press [[Super+Q]] to close it. Press [[Super+Space]] again and look before you type: Files has moved up. Type 3 ft to cm and read the answer in the first row. Press [[Esc]] without copying.

Stretch: Predict first. Which entry does folder find? And calc? Try both, then press [[Esc]].

```hint
The launcher reads each entry's keywords as well as its name.
```
```hint
folder finds Files and Disk usage; Files is first because you started it. calc finds Calculator.
```

## check
```check
ask: What do you type in the launcher to see the answer to fifteen percent of 2400?
answer: 15% of 2400
proof: grep -q 'type `15% of 2400`' docs/fedokawaii-guide.md
```

## behind
Each entry is a small text file, one per program, in ~/.local/share/applications. Its lines give the name, the command, what the program is, and keywords to find it by. The launcher reads them all, scores each against what you typed, and adds how often you started it.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="typing fil: the entries are scored, names that start with fil first; Files, started more often, rises to the first row">
<g data-step="1"><rect class="line" x="8" y="8" width="120" height="30" rx="2"/><text class="ink" x="68" y="28" text-anchor="middle">fil</text></g>
<g data-step="2"><text class="ink" x="150" y="28">Files · starts with</text><text class="ink" x="150" y="52">File tools · starts with</text><text class="soft" x="150" y="76">Disk usage · what it is</text></g>
<g data-step="3"><rect class="mark" x="8" y="88" width="384" height="26" rx="2"/><text class="mark" x="20" y="106">Files</text><text class="mark" x="380" y="106" text-anchor="end">Enter</text></g>
</svg>
```

Peek at the entry for Files:

```peek
grep -E '^(Name|Keywords)=' ~/.local/share/applications/kawa-files.desktop
```

## mistakes
- Typing the whole name: three letters are usually enough; look at the first row, then press [[Enter]].
- Pressing [[Enter]] on a sum and expecting it typed somewhere: it is copied; paste it.

## quiz
```quiz
q: Which chord opens the launcher?
a: Super+Space
q: What does Enter do on a sum's answer?
a: copies it
q: Which key closes the launcher?
a: Esc
```

## next
Next: the clipboard history, where that 360 still waits.

## checked
- The fedokawaii Guide §14.1, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- fedokawaii's dwl config, r28: https://github.com/MoeDia/fedokawaii/blob/main/src/dwl/config.h
