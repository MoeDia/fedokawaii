---
id: nvim-daily-keys
title: The daily keys, Space and a letter
part: 2
minutes: 20
needs: [nvim-use-cases]
standard: 2
software: nvim 0.12
---
## remember
```quiz
q: Which key opens the panel of what can follow, in normal mode?
a: Space
q: Which key undoes the last change?
a: u
```

## example
Undo that outlives the file. A file says one. Neovim adds a line two and saves. A second Neovim, started fresh, presses u and saves again: the line two is gone, though the first Neovim had closed. This works because your config keeps undo history in a file (undofile).

```bash
cd "$(mktemp -d)"
printf 'one\n' > u.txt
nvim --clean -n --headless --cmd 'set undofile undodir=.' +'normal! otwo' +'wq' u.txt 2>/dev/null
nvim --clean -n --headless --cmd 'set undofile undodir=.' +'normal! u' +'wq' u.txt 2>/dev/null
cat u.txt
```
```output
one
```

## idea
Every daily job has one key after Space. The letter names the topic: f find, g git, c code, r run, t test, d debug, w window, b buffer. Press Space in normal mode and wait: a panel lists what can follow, so you never memorise a list.

```term leader
the key Space, which starts every daily shortcut of your Neovim
```

Code: Space c r renames a name everywhere. Space c a offers a fix. Space c d shows the problem on this line. Space c s lists this file's symbols. Space c u shows what uses the name under the cursor.

Git: Space g s lists changed files. Space g l shows the history. Space g g opens lazygit to commit.

Tests: Space t t runs the tests of the project.

Windows: Space w v splits to the right. Space w s splits below. Space w d closes one. [[Ctrl+H]] [[Ctrl+J]] [[Ctrl+K]] [[Ctrl+L]] move between them: left, down, up, right.

Two things work without a key. Completion appears as you type. Undo survives closing the file, and Space f u lists every moment you can go back to.

## exercise
Warm-up: Predict first. You press Space and wait. What do you see? Press [[Super+Return]]: a terminal opens. Type nvim and press [[Enter]]. Press [[Space]] and wait one second: a panel lists the letters. Press [[Esc]]. Type :q and press [[Enter]].

Real: Type cd ~/dojo/nv and press [[Enter]]. Type nvim undo.txt and press [[Enter]]. Press i, type one, press [[Esc]]. Press [[Ctrl+S]] to save, then type :q and press [[Enter]]. Type nvim undo.txt and press [[Enter]] again. Press o, type two, press [[Esc]], press [[Ctrl+S]], type :q and press [[Enter]]. Open it a third time with nvim undo.txt. Press u: the line two goes, even though you closed the file. Press [[Ctrl+S]], then type :q and press [[Enter]]. Type cat undo.txt and press [[Enter]]: you see one.

Stretch: Predict, then check. With undo.txt open, you press Space w v. How many windows show the file, and which key moves the cursor to the one on the right? Open nvim undo.txt, press Space w v, press [[Ctrl+H]] and [[Ctrl+L]] to move, then Space w d to close one. Leave with :qa and press [[Enter]]. Bonus: which Space keys would show you every moment of the undo history?

```hint
Space opens a panel after a short wait, so wait a second. In the real one, Ctrl+S saves and :q leaves; the line two goes with a single u.
```
```hint
The warm-up: a panel listing f, g, c and the other letters. The stretch: two windows, and Ctrl+L goes right. The bonus: Space f u. The real one: one u, not two; a second u would undo your first line too.
```

## check
```check
run: cat undo.txt
in: nv
expect: one
```

## answer
Undo history is kept in a file, so u works after a restart. Written out, the file ends as this.

```file undo.txt
one
```

## behind
Why Space as the leader? It is the biggest key, under either thumb, and in normal mode it only repeated what l does. The panel that lists what follows is which-key, a plugin your config loads: you learn by looking, so memorising a list is never the cost.

```picture
<svg viewBox="0 0 400 88" role="img" aria-label="one; then one, two; then u brings back one, from a file">
<g data-step="1"><text class="mark" x="8" y="16">one</text><text class="soft" x="120" y="16">saved, file closed</text></g>
<g data-step="2"><text class="mark" x="8" y="46">one, two</text><text class="soft" x="120" y="46">reopened, o adds two</text></g>
<g data-step="3"><text class="mark" x="8" y="76">one</text><text class="soft" x="120" y="76">u, from the undo file</text></g>
</svg>
```

Peek: Neovim counts each change. Two changes make the undo tree reach 2.

```peek
cd "$(mktemp -d)" && printf 'one\n' > u.txt && nvim --clean -n --headless +'normal! otwo' +'normal! othree' +'lua io.stdout:write(vim.fn.undotree().seq_last)' +'q!' u.txt
```

## mistakes
- Pressing Space in insert mode: it types a space. [[Esc]] first.
- Waiting too little: the panel shows after about a second, so pause before the next key.
- Pressing u too often: each u undoes one more change, even changes from last week. Redo with [[Ctrl+R]].

## quiz
```quiz
q: Which keys rename a name everywhere?
a: Space c r
q: Which keys list every moment you can go back to?
a: Space f u
q: Which keys split the window to the right?
a: Space w v
```

## next
Next: the keys you need when you are stuck.

## checked
- Neovim manual (undo, undofile), 0.12: https://neovim.io/doc/user/undo.html
- Neovim manual (windows), 0.12: https://neovim.io/doc/user/windows.html
- which-key.nvim (readme), 3.0: https://github.com/folke/which-key.nvim
- Fedokawaii keymaps.lua, 2026: https://github.com/MoeDia/fedokawaii/blob/main/configs/home/.config/nvim/lua/config/keymaps.lua
