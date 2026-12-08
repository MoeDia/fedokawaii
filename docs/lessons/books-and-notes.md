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
Your notes open in a small floating window with [[Super+N]], ready to type. For example:

```keys
Super+N          a small window: your notes down the left, notes.md open
(type)           the words go in at the end of the page
Tab              the next note in the list opens
Super+N          again: the window closes, nothing to save
```
```output
 notes                 notes
 ▸ 01 notes       │    call the bank
   02 trip        │
                  │
   +  new         │                              saved
```

## idea
Your notes live in one folder, ~/notes. Each note is one file there, ending in .md. The window opens on notes.md, at its end, so you can type at once.

```term notes window
the small window Super+N opens and closes: your notes listed on the left, one note open beside them
```
```term plain text
a file of letters only, with no hidden format: any program can open it
```

The list down the left holds every note in ~/notes. notes.md comes first, then the others by name, each with its number. The open one has the pointer. Under the list stands + new.

There is no save key. Each change is written to the file as you type, and saved stands quietly at the foot. [[Tab]] turns to the next note, and [[Shift+Tab]] to the one before. [[Ctrl+N]] asks for a name and starts a new note, NAME.md.

## exercise
Warm-up: Predict first. You type a line, then close the window with [[Super+Q]] instead of [[Super+N]]. Is the line lost?

Real: Press [[Super+N]]: the window opens with the cursor at the end of notes.md. Type one line, a thing you want to remember today. Watch the foot: saved. Press [[Super+N]] again: the window closes. Press [[Super+Return]], type tail -1 ~/notes/notes.md and press [[Enter]]. Is your line there?

Stretch: Press [[Super+N]], then [[Ctrl+N]]. At new note, type trip and press [[Enter]]. Where in ~/notes is the new note kept, and what is its file called? Press [[Shift+Tab]] until notes is open again. Why does notes stay at the top of the list, whatever the other names are?

```hint
Each change is written to the file the moment you make it. Closing the window has nothing left to do.
```
```hint
Warm-up: no, nothing is lost. Real: yes, your line is the file's last. Stretch: ~/notes/trip.md, and notes.md always comes first, the others follow by name.
```

## check
```check
ask: In the notes window, which key turns to your next note?
answer: Tab
proof: grep -qF 'vim.keymap.set({ "n", "i" }, "<Tab>", function() kawa_notes_turn(1) end)' configs/home/.config/fedokawaii/notes.lua
```

## behind
The window is Neovim with a small setup of its own, notes.lua, and nothing else. So it opens at once, with no plugins to load. It runs without a swap file: closing the window never leaves one behind, and never asks about one next time.

Every change writes the whole file. A page of notes is a few kilobytes, so writing it at each change costs almost nothing.

```picture
<svg viewBox="0 0 456 90" role="img" aria-label="Super+N opens a floating window; Neovim in it reads and writes the files of the notes folder">
<g data-step="1"><rect class="line" x="8" y="14" width="112" height="30" rx="2"/><text class="ink" x="64" y="34" text-anchor="middle">Super+N</text></g>
<g data-step="2"><path class="line" d="M120 29 H160"/><rect class="line" x="160" y="14" width="120" height="30" rx="2"/><text class="ink" x="220" y="34" text-anchor="middle">notes.lua</text><text class="soft" x="160" y="66">Neovim</text></g>
<g data-step="3"><path class="line" d="M280 29 H320"/><rect class="mark" x="320" y="14" width="128" height="30" rx="2"/><text class="mark" x="384" y="34" text-anchor="middle">~/notes</text><text class="soft" x="320" y="66">one file a note</text></g>
</svg>
```

Peek: the notes folder, one plain file for each note.

```peek
ls -l ~/notes
```

## mistakes
- Looking for a save key: there is none, each change is already in the file.
- Pressing [[Tab]] to indent a line: in the notes window it turns to the next note.
- Waiting for a date heading each day: there is none. Type one yourself when you want it.

## quiz
```quiz
q: Which key opens and closes the notes?
a: Super+N
q: Which note is always first in the list?
a: notes.md
q: Which key starts a new note?
a: Ctrl+N
```

## next
Next: repair and verify, how the system checks itself and puts itself right.

## checked
- kawa-notes (bin/kawa-notes; read 2026-12-09), 1: https://github.com/MoeDia/fedokawaii/blob/main/bin/kawa-notes
- The notes window's setup (configs/home/.config/fedokawaii/notes.lua; read 2026-12-09), 1: https://github.com/MoeDia/fedokawaii/blob/main/configs/home/.config/fedokawaii/notes.lua
- Neovim, starting (-u, -n; :help starting, installed), 0.12.6: https://neovim.io/doc/user/starting.html
