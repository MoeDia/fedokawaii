---
id: books-and-notes
title: Your notes, one key away
part: 1
minutes: 13
needs: [syncplay-and-mpv]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: What is a name on a Syncplay server called?
a: room
```

## example
Your notes open in a small window with [[Super+N]], ready to type.

```keys
Super+N          the notes, open at the end, ready to type
Super+N          again: the notes are put away
```
```output
notes     2026-11-09 · Mon
          - call the bank
```

## idea
Your notes live in one folder, ~/notes, and the window opens on notes.md. Notes are plain text, so any other tool can read them too.

```term notes window
the small window Super+N shows and puts away: your notes, open at the end
```
```term plain text
a file of letters only, with no hidden format: any program can open it
```

In the notes, the first time you write each day, the date becomes a heading. You can type at once. [[Tab]] turns to your next note, and [[Ctrl+N]] starts a new one.

## exercise
Warm-up: Predict first. You close the notes window with the mouse, without pressing [[Super+N]]. Is what you typed lost?

Real: Press [[Super+N]]: the notes open. Type one line, a thing you want to remember today. Press [[Super+N]] again. Press [[Super+Return]], type rg -n "" ~/notes/notes.md | tail -3 and press [[Enter]]. Is your line there?

Stretch: Press [[Super+N]], then [[Ctrl+N]], type trip and press [[Enter]]. Where is the new note kept, and what is its file called?

```hint
The notes are saved as you type, not when you close them. The file is a normal one.
```
```hint
Warm-up: no, nothing is lost; it saves as you type. Real: yes, your line is in the last rows. Stretch: it is a new file in ~/notes, named trip.md.
```

## check
```check
ask: Which key opens your notes?
answer: Super+N
proof: grep -q 'Super+N.* opens your notes' docs/fedokawaii-guide.md
```

## behind
The notes window keeps no database of its own: what you see is the file itself, and each change is written as you type. The notes are a Markdown file: a header line is a line that starts with ##, and nothing else is special.

```picture
<svg viewBox="0 0 440 90" role="img" aria-label="Super+N shows the notes window, which reads and writes one file">
<g data-step="1"><rect class="line" x="8" y="14" width="200" height="30" rx="2"/><text class="ink" x="108" y="34" text-anchor="middle">Super+N: the window</text></g>
<g data-step="2"><rect class="mark" x="232" y="14" width="200" height="30" rx="2"/><text class="mark" x="332" y="34" text-anchor="middle">~/notes/notes.md</text></g>
</svg>
```

Peek: the last lines of your notes, a plain file.

```peek
tail -3 ~/notes/notes.md
```

## mistakes
- Looking for a save key in the notes: there is none, it saves for you.
- Closing the window with the mouse and opening a second one: [[Super+N]] shows the same window again.

## quiz
```quiz
q: Which key opens the notes?
a: Super+N
q: Which folder holds your notes?
a: ~/notes
q: Which key starts a new note?
a: Ctrl+N
```

## next
Next: repair and verify, how the system checks itself and puts itself right.

## checked
- The fedokawaii Guide §16.2, 1: https://github.com/MoeDia/FK1.0/blob/main/docs/fedokawaii-guide.md
