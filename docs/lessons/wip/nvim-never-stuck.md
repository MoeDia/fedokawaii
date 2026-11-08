---
id: nvim-never-stuck
title: Never stuck in the editor
part: 2
minutes: 15
needs: [git-remote]
standard: 2
software: nvim 0.12
---
## remember
```quiz
q: Which command sends your commits to the remote?
a: git push
```

## example
A script drives Neovim here, with no window. Each +'...' is a command, as if typed after a colon. normal! o is the key o in normal mode: it opens a line below and types the rest. wq saves and leaves. The second run deletes a line with dd, then leaves with q!, which throws that away.

```bash
printf 'one\n' > notes.txt
nvim --clean -n --headless +'normal! otwo' +'normal! othree' +'wq' notes.txt
cat notes.txt
nvim --clean -n --headless +'normal! dd' +'q!' notes.txt
cat notes.txt
```
```output
one
two
three
one
two
three
```

## idea
Neovim has modes. In normal mode every key is a command, not a letter.

```term normal mode
Neovim's resting mode: each key is a command (move, delete, save), nothing is typed into the file
```
```term insert mode
the mode where keys type text into the file; i enters it, Esc leaves it
```

The status line's tile says the mode: NORMAL or INSERT. When lost, press [[Esc]] twice. You are back in normal mode, and every way out starts there.

A colon opens the command line at the bottom. :w saves. :q leaves. :wq does both. :q! leaves and throws your changes away.

Your config adds two kindnesses. [[Ctrl+S]] saves in normal, insert or selection mode, and puts you back in normal mode. And :q on unsaved work does not fail: Neovim asks Save changes, then [Y]es, (N)o, (C)ancel.

[[Space]] is your menu. Press it and wait a moment: a list shows what each next key does.

## exercise
Warm-up: Predict first. You are in insert mode and type :q. Does Neovim close? Press [[Super+Return]]: a terminal opens. Type nvim scratch.txt and press [[Enter]]. Press i, then type :q and press [[Enter]]. Look at the file. Now press [[Esc]], type :q! and press [[Enter]].

Real: Type mkdir -p ~/dojo/nv and press [[Enter]], then cd ~/dojo/nv and [[Enter]]. Type nvim notes.txt and press [[Enter]]. Press i: the tile says INSERT. Type one, press [[Enter]], type two, [[Enter]], type three. Press [[Ctrl+S]]: the tile says NORMAL, and the file is saved. Type :q and press [[Enter]]. Type cat notes.txt and press [[Enter]]: three lines.

Stretch: Find it, then choose. Type nvim notes.txt, [[Enter]], and press [[Space]]. Wait, and read the menu. Which key opens the quit group, and which key in it quits everything? Press [[Esc]] to close the menu. Then think: you edited for ten minutes and made a mess. You want the file as it was last saved. Which ways out give you that, and why not the others?

```hint
In the warm-up, insert mode types every key, the colon too. In the stretch, the menu names its groups; quit is one of them.
```
```hint
The warm-up: :q lands in the file as text, and Enter starts a new line. The stretch: q opens quit, and q again quits everything. For the mess, :q! leaves at once without saving; :q then N does the same, with a question first. :w, :wq and Ctrl+S would save the mess.
```

## check
```check
run: cat notes.txt
in: nv
expect: one
expect: two
expect: three
```

## answer
The file has exactly three lines, nothing more.

```file notes.txt
one
two
three
```

## behind
Why modes? Vi was written in 1976 for terminals with no arrow keys you could count on. Every letter had to move and change text too. Neovim keeps that idea: most of your time in an editor is moving and changing, not typing. So the plain letters do that work, with no [[Ctrl]] to hold.

```picture
<svg viewBox="0 0 400 88" role="img" aria-label="i goes from normal mode to insert mode, Esc comes back, the colon opens the command line">
<g data-step="1"><text class="mark" x="8" y="16">NORMAL</text><text class="soft" x="120" y="16">keys are commands</text></g>
<g data-step="2"><text class="soft" x="8" y="46">i</text><text class="mark" x="56" y="46">INSERT</text><text class="soft" x="168" y="46">Esc goes back</text></g>
<g data-step="3"><text class="soft" x="8" y="76">:</text><text class="mark" x="56" y="76">command line</text><text class="soft" x="168" y="76">w save, q leave</text></g>
</svg>
```

Peek: the mode Neovim starts in, asked of Neovim itself.

```peek
nvim --clean --headless +'lua io.stdout:write(vim.api.nvim_get_mode().mode, "\n")' +q
```

## mistakes
- Typing :q in insert mode: it goes into the file. [[Esc]] first.
- :q! when you meant :wq: your changes are gone, with no question asked.
- [[Ctrl+Z]] in normal mode, to undo: it stops Neovim and hides it in the terminal. Type fg and [[Enter]] to get it back.

## quiz
```quiz
q: Which key brings you back to normal mode?
a: Esc
q: Which command leaves and throws your changes away?
a: :q!
q: Which key does your config give for saving in any mode?
a: Ctrl+S
```

## next
Next: reading your editor's config, file by file.

## checked
- Neovim manual (modes), 0.12: https://neovim.io/doc/user/intro.html#vim-modes
- Neovim manual (editing, :q and :w), 0.12: https://neovim.io/doc/user/editing.html#write-quit
- Neovim manual (option confirm), 0.12: https://neovim.io/doc/user/options.html#'confirm'
- Neovim manual (starting, --headless and --clean), 0.12: https://neovim.io/doc/user/starting.html
