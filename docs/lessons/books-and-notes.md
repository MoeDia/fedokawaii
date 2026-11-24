---
id: books-and-notes
title: Your books and your notes
part: 1
minutes: 13
needs: [syncplay-and-mpv]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: What is a name on a Syncplay server called?
a: room
```

## example
Books open in a small window with [[Super+R]], and your notes with [[Super+N]].

```keys
Super+R          the library: the books you read, first
Esc              it closes
Super+N          the notes, open at the end, ready to type
Super+N          again: the notes are put away
```
```output
books     deep-work         87/120
          chess-openings    done
notes     2026-11-09 · Mon
```

## idea
Your books live in one folder, ~/books. Your notes live in another, ~/notes, and the window opens on notes.md. Notes are plain text, so any other tool can read them too.

```term library
the books window: every book in ~/books, with how far you are in each
```
```term plain text
a file of letters only, with no hidden format: any program can open it
```

Each book shows a mark: 87/120 is page 87 of 120, done is finished, and new is unopened beside one you began. Press Enter to read it where you stopped. In the notes, the first time you open them each day, the date becomes a heading. You can type at once. [[Tab]] turns to your next note, and [[Ctrl+N]] starts a new one.

## exercise
Warm-up: Predict first. You close the notes window with the mouse, without pressing [[Super+N]]. Is what you typed lost?

Real: Press [[Super+R]]: the library opens. Read the mark at the right of the first book. Press [[Esc]]. Press [[Super+N]]: the notes open. Type one line, a thing you want to remember today. Press [[Super+N]] again. Press [[Super+Return]], type rg -n "" ~/notes/notes.md | tail -3 and press [[Enter]]. Is your line there?

Stretch: Press [[Super+R]] and then [[Ctrl+A]]. What does it list? What happens to a book you choose, and where does it go?

```hint
The notes are saved as you type, not when you close them. The file is a normal one.
```
```hint
Warm-up: no, nothing is lost; it saves as you type. Real: yes, your line is in the last rows. Stretch: Ctrl+A lists the books in ~/downloads; Enter moves one into ~/books and the library shows it as new.
```

## check
```check
ask: Which key opens the library of your books?
answer: Super+R
proof: grep -q 'Super+R.* opens your library' docs/fedokawaii-guide.md
```

## behind
The library does not keep a database of its own. The page you are on is read from zathura, the reader, which writes it when you close a book. Covers and page counts are worked out once and cached. The notes are a Markdown file: a header line is a line that starts with ##, and nothing else is special.

```picture
<svg viewBox="0 0 440 90" role="img" aria-label="Super+R reads books from ~/books and pages from zathura; Super+N reads and writes one file">
<g data-step="1"><rect class="line" x="8" y="14" width="200" height="30" rx="2"/><text class="ink" x="108" y="34" text-anchor="middle">~/books + zathura's page</text></g>
<g data-step="2"><rect class="mark" x="232" y="14" width="200" height="30" rx="2"/><text class="mark" x="332" y="34" text-anchor="middle">~/notes/notes.md</text></g>
</svg>
```

Peek: the last lines of your notes, a plain file.

```peek
tail -3 ~/notes/notes.md
```

## mistakes
- Putting books outside ~/books: the library does not see them.
- Looking for a save key in the notes: there is none, it saves for you.
- Deleting a book in the library with [[Ctrl+D]] and thinking it is gone: it goes to the trash, and yazi brings it back.

## quiz
```quiz
q: Which key opens the notes?
a: Super+N
q: Which folder holds your books?
a: ~/books
q: What does the mark done mean?
a: finished
```

## next
Next: repair and verify, how the system checks itself and puts itself right.

## checked
- The fedokawaii Guide §16.2 and §16.3, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- zathura, 2026.07: https://pwmt.org/projects/zathura/documentation/
