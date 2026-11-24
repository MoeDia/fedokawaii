---
id: nvim-moves
title: The editor's moves
part: 2
minutes: 20
needs: [nvim-his-config]
standard: 2
software: nvim 0.12
---
## remember
```quiz
q: Which key is your leader?
a: Space
q: Which command shows an option's value, for scrolloff?
a: :set scrolloff?
```

## example
Two small repairs, typed as normal-mode keys. On the first line, l steps onto the e, x cuts it, p puts it back after the h: teh becomes the. Then j goes down a line, and dd p swaps that line with the one below.

```bash
printf 'teh cat\nline two\nline one\n' > t.txt
nvim --clean -n --headless +'normal! lxp' +'normal! jddp' +'wq' t.txt
cat t.txt
```
```output
the cat
line one
line two
```

## idea
In normal mode you move and change text with small sentences of keys.

```term motion
a key that moves the cursor: h j k l, w and b, 0 and $, gg and G
```

h j k l are left, down, up, right. w jumps a word forward, b one back. 0 goes to the line's start, $ to its end. gg is the top of the file, G the bottom.

A number before a key repeats it. Your line numbers show the distance to each line, so 5j lands on the line marked 5.

The changing keys: x deletes a letter. dd deletes a whole line and keeps it. p puts it back: a line below the cursor, a letter after it. P puts it above, or before. yy copies a line; your y copies to the desktop too. u undoes, [[Ctrl+R]] redoes. 3dd deletes three lines.

```term register
a place Neovim keeps text you deleted or copied, for p to put back
```

dd then p is how you move a line. Go slowly; u is always there.

## exercise
Warm-up: Predict first. A line says abc and the cursor is on a. What does x then p make of it? Press [[Super+Return]]: a terminal opens. Type nvim ~/dojo/nv/warm.txt and press [[Enter]]. Press i, type abc, press [[Esc]]. Press 0, then x, then p. Compare with your guess. Type :q! and press [[Enter]].

Real: Type cd ~/dojo/nv and press [[Enter]]. Type nvim sort.txt and press [[Enter]]. Press i. Type c, [[Enter]], a, [[Enter]], b, then press [[Esc]]. Now put the lines in the order a, b, c, using only moves, dd and p. c is on top and belongs at the bottom. Press [[Ctrl+S]] to save, then type :q and press [[Enter]]. Type cat sort.txt and press [[Enter]].

Stretch: Predict, then check. A file has five lines: one, two, three, four, five. The cursor is on one. You press 3dd, then G, then p. Write the five lines in their new order. Then type nvim ~/dojo/nv/five.txt and press [[Enter]]. Press i, type one, [[Enter]], two, [[Enter]], and so on to five. Press [[Esc]], then gg: the cursor is on one. Now press 3dd, G, p, and compare. Leave with :q!. Bonus: which single key would have put the three lines on top again, instead of p?

```hint
The warm-up: x keeps the letter it cut, and p puts it after the cursor. The real one: after dd the cursor is on the line that came up.
```
```hint
The warm-up: bac. The real one: gg, dd, j, p. The stretch: four, five, one, two, three; after 3dd the cursor sits on four, G goes to five, p puts the three below it. The bonus: u. Pressed instead of p, it undoes the 3dd, and one, two, three are on top again.
```

## check
```check
run: cat sort.txt
in: nv
expect: a
expect: b
expect: c
```

## answer
Put the cursor on c, press dd, go to b with j, press p. Written out, the file ends as this.

```file sort.txt
a
b
c
```

## behind
Why h j k l? Bill Joy's own manual for vi says two things. On the ADM-3A, a terminal of that time, those four keys are labelled with arrows. And they are usually right underneath your fingers, so you move without leaving the letters.

Every line you delete with dd also goes into register 1. The one before moves to 2, and so on up to 9.

```picture
<svg viewBox="0 0 400 88" role="img" aria-label="c a b: dd takes c, j goes to b, p puts c below b">
<g data-step="1"><text class="mark" x="8" y="16">c</text><text class="soft" x="8" y="46">a</text><text class="soft" x="8" y="76">b</text><text class="soft" x="120" y="16">dd takes c</text></g>
<g data-step="2"><text class="soft" x="56" y="16">a</text><text class="mark" x="56" y="46">b</text><text class="soft" x="120" y="46">j: on b</text></g>
<g data-step="3"><text class="soft" x="56" y="76">c</text><text class="soft" x="120" y="76">p puts c below</text></g>
</svg>
```

Peek: the line dd took, read from register 1.

```peek
cd "$(mktemp -d)" && printf 'c\na\nb\n' > s.txt && nvim --clean -n --headless +'normal! dd' +'lua io.stdout:write(vim.fn.getreg("1"))' +'q!' s.txt
```

## mistakes
- Typing the letters in insert mode: dd becomes text. [[Esc]] first.
- p and P mixed up: p puts a line below and a letter after; P puts above and before.
- Many changes, then panic: u undoes one at a time. Your config keeps undo after closing too.

## quiz
```quiz
q: Which keys delete a whole line?
a: dd
q: Which key goes to the bottom of the file?
a: G
q: Which key undoes the last change?
a: u
```

## next
Next: finding files and changing a word everywhere at once.

## checked
- Neovim manual (motions), 0.12: https://neovim.io/doc/user/motion/
- Neovim manual (deleting, putting), 0.12: https://neovim.io/doc/user/change/
- Neovim manual (numbered registers), 0.12: https://neovim.io/doc/user/change/#quote_number
- Neovim manual (undo), 0.12: https://neovim.io/doc/user/undo/
- William Joy and Mark Horton, An Introduction to Display Editing with Vi (1.5, 2.3), 4.4BSD: https://docs.freebsd.org/44doc/usd/12.vi/paper.pdf
