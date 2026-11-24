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
Undo that outlives Neovim. A file says one. Neovim adds a line two, saves and ends. A second Neovim presses u and saves: the line two is gone. undofile keeps the undo history in a file; your config sets it. --clean leaves your config out, and --headless the screen.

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
Your daily jobs are [[Space]] and a letter or two. The first letter names the topic: f find, g git, c code, d debug, w window, b buffer, q quit. Python and Rust files add r run and t test. Press [[Space]] in normal mode and wait: a panel lists what can follow, so you never memorise a list.

```term leader
the key that begins your own commands; yours is Space, so Space e is leader, then e
```
```term Neovim buffer
a file Neovim has open, in a window or not
```

Code: [[Space]] c r renames a name everywhere. [[Space]] c a offers a fix. [[Space]] c d shows the problem on this line. [[Space]] c s lists this file's symbols: its functions and names. [[Space]] c u shows what uses the name under the cursor.

Git: [[Space]] g s lists changed files. [[Space]] g l shows the history. [[Space]] g g opens lazygit to commit.

Tests: [[Space]] t t runs the tests of the project.

Windows: [[Space]] w v splits to the right. [[Space]] w s splits below. [[Space]] w d closes one. [[Ctrl+H]] [[Ctrl+J]] [[Ctrl+K]] [[Ctrl+L]] move between them: left, down, up, right.

Two things need no key. Completion appears as you type. Undo survives closing the file; [[Space]] f u lists every moment you can go back to.

## exercise
Warm-up: Predict first. You press [[Space]] and wait. Which letters will you see? Press [[Super+Return]]: a terminal opens. Type nvim and press [[Enter]]. Press [[Space]] and wait one second: a panel lists the keys, and + marks a topic. Press [[Esc]]. Type :q and press [[Enter]].

Real: Type cd ~/dojo/nv and press [[Enter]]. Type nvim undo.txt and press [[Enter]]. Press i, type one, press [[Esc]]. Press [[Ctrl+S]] to save, then type :q and press [[Enter]]. Type nvim undo.txt and press [[Enter]] again. Press o, type two, press [[Esc]], press [[Ctrl+S]], type :q and press [[Enter]]. Open it a third time with nvim undo.txt. Press u: the line two goes, even though you closed the file. Press [[Ctrl+S]], then type :q and press [[Enter]]. Type cat undo.txt and press [[Enter]]: you see one.

Stretch: Predict, then check. With undo.txt open, you press [[Space]] w v. How many windows show the file, and which key moves the cursor to the one on the right? Type nvim undo.txt and press [[Enter]]. Press [[Space]] w v, then [[Ctrl+H]] and [[Ctrl+L]] to move, then [[Space]] w d to close one. Type :qa and press [[Enter]]. Bonus: the panel of the warm-up had no r and no t. Why?

```hint
The panel opens after a short wait, so wait a second. In the real one, Ctrl+S saves and :q leaves; the line two goes with a single u. The bonus: which file was open?
```
```hint
The warm-up: e, l, b, c, d, f, g, q, w, and a few signs. The stretch: two windows, and Ctrl+L goes right. The bonus: no file was open, and r and t belong to Python and Rust files. The real one: one u, not two; a second u would undo your first line too.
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
Why [[Space]] as the leader? It is the biggest key, under either thumb, and without your config it only does what l does. The panel that lists what follows is which-key, a plugin your config loads. It waits 200 milliseconds, a fifth of a second. Keys you type faster than that need no panel: your fingers learn them by themselves.

```picture
<svg viewBox="0 0 400 88" role="img" aria-label="one; then one, two; then u brings back one, from a file">
<g data-step="1"><text class="mark" x="8" y="16">one</text><text class="soft" x="120" y="16">saved, file closed</text></g>
<g data-step="2"><text class="mark" x="8" y="46">one, two</text><text class="soft" x="120" y="46">reopened, o adds two</text></g>
<g data-step="3"><text class="mark" x="8" y="76">one</text><text class="soft" x="120" y="76">u, from the undo file</text></g>
</svg>
```

Peek at the file your undo came from. Its name is the path of undo.txt, with % for each /.

```peek
ls ~/.local/state/nvim/undo | grep undo.txt
```

## mistakes
- Pressing Space in insert mode: it types a space. [[Esc]] first.
- Looking for [[Space]] t t in a text file: r and t are there in Python and Rust files alone.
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
Next: Harmony, and the map of the whole software stack.

## checked
- Neovim manual (undo persistence), 0.12: https://neovim.io/doc/user/undo/#undo-persistence
- Neovim manual (opening and moving between windows), 0.12: https://neovim.io/doc/user/windows/
- Neovim manual (Space in normal mode), 0.12: https://neovim.io/doc/user/motion/#%3CSpace%3E
- which-key.nvim (readme, delay), 3aab214: https://github.com/folke/which-key.nvim/tree/3aab2147e74890957785941f0c1ad87d0a44c15a
- Fedokawaii keymaps.lua, 2026: https://github.com/MoeDia/fedokawaii/blob/main/configs/home/.config/nvim/lua/config/keymaps.lua
