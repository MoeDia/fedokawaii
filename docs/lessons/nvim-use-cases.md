---
id: nvim-use-cases
title: Editing real files
part: 2
minutes: 20
needs: [nvim-moves, first-print]
standard: 2
software: nvim 0.12
---
## remember
```quiz
q: Which keys delete a whole line?
a: dd
q: Which key undoes the last change?
a: u
```

## example
One word changed on every line, twice: once without g, once with it. The first copy, one.py, keeps the second Konnichiwa on its last line. Without g, only the first match on each line changes.

```file hi.py
print("Konnichiwa")
print("Konnichiwa, Konnichiwa")
```
```bash
cp hi.py one.py
nvim --clean -n --headless +'%s/Konnichiwa/Hello/' +'wq' one.py
nvim --clean -n --headless +'%s/Konnichiwa/Hello/g' +'wq' hi.py
python3 one.py
python3 hi.py
```
```output
Hello
Hello, Konnichiwa
Hello
Hello, Hello
```

## idea
Real work is finding things, and changing many at once.

[[Space]] [[Space]] opens a finder for the files of the project. The project is the folder with .git above the file, else where you started Neovim. Type a few letters; [[Enter]] opens the file. [[Space]] / searches the text of every file. [[Space]] , switches between files you have open. [[Space]] e shows the project as a tree.

To change a word everywhere in a file, use a command.

```term substitute
:%s/old/new/g, Neovim's find and replace: % every line, g every match on a line
```

In a Python file, [[Space]] r f runs the file in a window below; q closes it. A file under ~/dojo runs inside the dojo box.

```term dojo box
a place of its own on your PC where programs run: of your files it sees only ~/dojo
```

Before a big change, let git hold your old version. That is what the git lessons were for.

## exercise
Warm-up: Predict first. A line says print("la la"). What does :s/la/lo/ make of it, and what does :s/la/lo/g? Press [[Super+Return]]: a terminal opens. Type nvim ~/dojo/nv/la.txt and press [[Enter]]. Press i, type print("la la"), press [[Esc]]. Type :s/la/lo/ and press [[Enter]]. Press u, type :s/la/lo/g and press [[Enter]]. Type :q! and press [[Enter]].

Real: Type cd ~/dojo/py and press [[Enter]]. Type cp hello.py hi.py and press [[Enter]]. Type nvim hi.py and press [[Enter]]. Type :%s/Konnichiwa/Hello/g and press [[Enter]]: the word changes, on its one line. Press [[Ctrl+S]]. Press [[Space]], r, f: a window below shows Hello. The first run prepares the dojo box and says so, with dojo: in front; that can take minutes. Press q to close the window. Type :q and press [[Enter]].

Stretch: Find it. Still in ~/dojo/py, type nvim and press [[Enter]]. Press [[Space]] [[Space]], type hi and press [[Enter]]: hi.py opens. Now press [[Space]] /, type Konnichiwa. Which files still hold it, and why is hi.py not one of them? Press [[Esc]] twice: the list closes. Then type :q and press [[Enter]]. Now explain it in your own words. Type nvim ~/notes/explain-nvim.md and press [[Enter]], then i. For a friend who never saw Neovim, write what the modes are for and how to change a word everywhere. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
The warm-up: s works on the cursor's line; g decides how many matches on it. The stretch: the copy changed, the first file did not.
```
```hint
The warm-up: print("lo la"), then print("lo lo"). The stretch: hello.py, and two.py if you made it on day 1. You replaced the word in the copy alone, so hi.py says Hello. Your explanation says: in normal mode keys are commands; i starts typing, Esc comes back; :%s/old/new/g, with what % and g do; u undoes.
```

## check
```check
run: python3 hi.py
in: py
expect: Hello
```

## answer
The copy changes; hello.py stays as it was.

```do
cp hello.py hi.py
sed -i 's/Konnichiwa/Hello/g' hi.py
```

## behind
The finder and the search run two tools of the desktop: fd lists the files, ripgrep reads their text. In a git repository both skip what .gitignore names, so a big folder of downloads stays out. Both are fast: they work on several cores at once.

```picture
<svg viewBox="0 0 400 88" role="img" aria-label="the substitute command: % every line, old, new, g every match on the line">
<g data-step="1"><text class="mark" x="8" y="16">:%s</text><text class="soft" x="120" y="16">% every line</text></g>
<g data-step="2"><text class="mark" x="8" y="46">/old/new/</text><text class="soft" x="120" y="46">old becomes new</text></g>
<g data-step="3"><text class="mark" x="8" y="76">g</text><text class="soft" x="120" y="76">every match on a line</text></g>
</svg>
```

Peek: ripgrep, the search behind [[Space]] /, on a folder of two files.

```peek
cd "$(mktemp -d)" && echo 'print("Konnichiwa")' > hello.py && echo 'print("Hello")' > hi.py && rg -n Konnichiwa
```

## mistakes
- Forgetting the %: :s changes the cursor's line alone.
- Forgetting the g: a line with two matches keeps the second.
- Replacing a short word: :%s/in/on/g changes print too. Look before, u is there after.

## quiz
```quiz
q: Which keys open the finder for the project's files?
a: Space Space
q: Which command changes old to new on every line, every match?
a: :%s/old/new/g
q: Which keys search the text of every file of the project?
a: Space /
```

## next
Next: a test, written before the code it tests.

## checked
- Neovim manual (:substitute), 0.12: https://neovim.io/doc/user/change/#%3Asubstitute
- snacks.nvim picker docs, 882c996: https://github.com/folke/snacks.nvim/blob/882c996/docs/picker.md
- ripgrep guide (automatic filtering), 15.2: https://github.com/BurntSushi/ripgrep/blob/15.2.0/GUIDE.md
- fd README (gitignore, threads), 10.4: https://github.com/sharkdp/fd/blob/v10.4.2/README.md
