---
id: bash-moves
title: Move around the line you type
part: 1
minutes: 13
needs: [tab-history-ctrl-r]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which key starts a search through your past commands?
a: Ctrl+R
```

## example
A long line with a mistake at its start. The keys fix it without the arrow keys or the mouse.

```keys
Ctrl+A           the cursor jumps to the start of the line
Ctrl+K           everything from the cursor to the end is cut away
Ctrl+Y           the cut text comes back at the cursor
Ctrl+E           the cursor jumps to the end of the line
```
```output
before   cp notes.txt backup/notes-2026.txt
Ctrl+A   |cp notes.txt backup/notes-2026.txt
Ctrl+K   |
Ctrl+Y   cp notes.txt backup/notes-2026.txt|
```

## idea
You type a line before you run it. Bash lets you edit that line with a few keys, and they save more time than the arrows.

```term readline
bash's line editor: it handles every key you press while you type a command
```
```term kill
to cut text out of the line and keep it, so that you can paste it back
```

[[Ctrl+A]] and [[Ctrl+E]] go to the start and the end. [[Ctrl+W]] kills the word before the cursor. [[Ctrl+U]] kills everything before the cursor. [[Ctrl+K]] kills everything after it. [[Ctrl+Y]] pastes the last kill. [[Ctrl+L]] clears the screen but keeps the line you are typing.

[[Ctrl+Left]] and [[Ctrl+Right]] move one word at a time on this desktop.

## exercise
Warm-up: Predict first. The cursor is at the end of the line cp a.txt b.txt. You press [[Ctrl+W]]. Which text is left?

Real: Press [[Super+Return]]: a terminal opens. Type echo one two three but do not press Enter. Press [[Ctrl+A]]: the cursor goes to the start. Press [[Ctrl+K]]: the whole line is cut. Press [[Ctrl+Y]]: the line is back. Press [[Ctrl+E]], then [[Ctrl+W]]: the word three is gone. Type four and press [[Enter]]. What does it print?

Stretch: Type echo hello world. Without the arrow keys, change it to echo world hello, using only the keys of this lesson. Then run it. Which keys did you use, in order?

```hint
Ctrl+W cuts the last word and keeps it. Where does Ctrl+Y paste it?
```
```hint
Warm-up: cp a.txt. The real exercise prints one two four. Stretch: press Ctrl+W (cuts world), Ctrl+Left (the cursor goes before hello), Ctrl+Y (world comes back there), then type a space: the line is echo world hello.
```

## check
```check
ask: Which key cuts everything from the cursor to the end of the line?
answer: Ctrl+K
proof: grep -q 'Ctrl+K' docs/fedokawaii-guide.md
```

## behind
When you press a key in a terminal, bash does not see a line. It sees one key at a time, and readline decides what each key does. That is why the same keys work in many other programs: they all use the readline library. [[Ctrl+K]] and [[Ctrl+Y]] come from Emacs, an old editor, where the same pair cuts and pastes.

```picture
<svg viewBox="0 0 440 90" role="img" aria-label="the line with its cursor: Ctrl+A goes to the start, Ctrl+E to the end, Ctrl+K cuts to the end">
<g data-step="1"><rect class="line" x="8" y="20" width="424" height="28" rx="2"/><text class="ink" x="20" y="39">echo one two three</text></g>
<g data-step="2"><text class="mark" x="8" y="72">Ctrl+A</text><text class="soft" x="172" y="72">Ctrl+E</text></g>
<g data-step="3"><rect class="mark" x="88" y="24" width="80" height="20" rx="2"/><text class="mark" x="128" y="72" text-anchor="middle">Ctrl+K</text></g>
</svg>
```

Peek: the keys readline knows by name. bind -P lists every one, and the grep keeps two.

```peek
bind -P | grep -E '^(kill-line|unix-word-rubout) '
```

## mistakes
- Pressing [[Ctrl+U]] when you meant [[Ctrl+W]]: it cuts the whole line before the cursor, not a word. [[Ctrl+Y]] brings it back.
- Cutting a second thing, with typing between, before [[Ctrl+Y]]: the new cut replaces the old. Paste first.
- Expecting [[Ctrl+C]] to copy: in a terminal it stops the running program.

## quiz
```quiz
q: Which key jumps to the start of the line?
a: Ctrl+A
q: Which key cuts the word before the cursor?
a: Ctrl+W
q: Which key pastes the text you cut?
a: Ctrl+Y
```

## next
Next: fzf, fd and ripgrep, three tools that find things for you.

## checked
- GNU Readline Library, command line editing, 8.3: https://tiswww.cwru.edu/php/chet/readline/rluserman.html
- Bash Reference Manual, readline bindings, 5.3: https://www.gnu.org/software/bash/manual/html_node/Bindable-Readline-Commands.html
