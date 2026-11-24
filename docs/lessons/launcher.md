---
id: launcher
title: One key to anything
part: 1
minutes: 13
needs: [notices-dnd]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which chord closes every notice on screen?
a: Super+Shift+N
```

## example
A sum, worked out before you finish typing:

```keys
Super+Space     the launcher: a line to type on, programs below
15% of 2400     the first row shows the answer, 360
Enter           the answer is copied; a notice shows what was copied
```
```output
360 is on the clipboard, ready to paste anywhere
```

## idea
The launcher is the quickest way to start anything. Press [[Super+Space]].

```term launcher
a box where you type a few letters of a program's name to start it
```

Type part of a name. The list shrinks to what matches. [[Enter]] starts the first row; [[Down]] and [[Up]] move to another. [[Esc]] closes it.

```term match
an entry whose name, kind or keywords hold the letters you typed
```

It looks at more than names. browser finds firefox, wifi finds network, task manager finds system monitor. Best matches come first: a name that starts with your letters, then a word of the name that does. Among equals, the order is A to Z, and it never changes with use. So three letters are usually enough.

It answers sums and conversions in its first row as you type: 15% of 2400, or 3 ft to cm. Text that finds nothing runs as a command, when its first word is a program.

## exercise
Warm-up: Press [[Super+Space]] and look at the list before typing. Press [[Esc]].

Real: Press [[Super+Space]] and type fil. Move to files with [[Down]] if it is not the first row, and press [[Enter]]. Your files open. Press [[Super+Q]] to close it. Press [[Super+Space]] again. Type 3 ft to cm and read the answer in the first row. Press [[Esc]] without copying.

Stretch: Predict first. Which entries does folder find? And calc? Try both, then press [[Esc]]. Last, explain the launcher in your own words: type nvim ~/notes/explain-launcher.md and press [[Enter]], then i. Write it, press [[Ctrl+S]], type :q and press [[Enter]].

```hint
The launcher reads each entry's keywords as well as its name.
```
```hint
folder finds disk usage, then files (A to Z); calc finds calculator. Your note: it matches a name, kind or keywords; the best match comes first; a sum shows its answer; Enter starts or copies; Esc closes.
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
<svg viewBox="0 0 400 120" role="img" aria-label="typing fil: the entries are scored; names that start with fil come first, A to Z, and the first row takes Enter">
<g data-step="1"><rect class="line" x="8" y="8" width="120" height="30" rx="2"/><text class="ink" x="68" y="28" text-anchor="middle">fil</text></g>
<g data-step="2"><text class="ink" x="150" y="28">file tools · starts with</text><text class="ink" x="150" y="52">files · starts with</text><text class="soft" x="150" y="76">disk usage · what it is</text></g>
<g data-step="3"><rect class="mark" x="8" y="88" width="384" height="26" rx="2"/><text class="mark" x="20" y="106">file tools</text><text class="mark" x="380" y="106" text-anchor="end">Enter</text></g>
</svg>
```

Peek at the entry for files:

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
- The fedokawaii Guide §14.1, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- fedokawaii's dwl config, 1: https://github.com/MoeDia/fedokawaii/blob/main/src/dwl/config.h
