---
id: fzf-fd-ripgrep
title: Find a file, a word, a name
part: 1
minutes: 13
needs: [bash-moves]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which key cuts the word before the cursor?
a: Ctrl+W
```

## example
Three small files, then three tools: fd finds names, rg finds words inside files, fzf picks from a list by a few letters.

```bash
mkdir notes books
printf 'buy rice\ncall mom\n' > notes/todo.txt
printf 'read chapter 3\nbuy tea\n' > notes/study.txt
printf 'chess book\n' > books/chess.txt
fd txt | sort
rg --no-heading --sort path -n buy notes
printf 'notes/todo.txt\nnotes/study.txt\nbooks/chess.txt\n' | fzf -f stud
```
```output
books/chess.txt
notes/study.txt
notes/todo.txt
notes/study.txt:2:buy tea
notes/todo.txt:1:buy rice
notes/study.txt
```

## idea
Each tool does one job.

```term fd
finds files and folders by a part of their name, and skips hidden ones
```
```term ripgrep
rg: finds a word inside files, and prints the file, the line number and the line
```
```term fzf
a list you narrow by typing: the letters only have to appear in order
```

fd takes a part of a name and looks in the folder you are in, and below. rg takes a word and looks inside every file below. With -n it prints the line number. With -l it prints only the file names. fzf with -f filters a list, and without it you pick by hand.

## exercise
Warm-up: Predict first. In the example, rg looked for buy. Which file has it on its second line?

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo and press [[Enter]]. Type fd sh and press [[Enter]]: the files and folders with sh in their name. Type rg -l for and press [[Enter]]: the files that hold for. Type bat and a space, then press [[Ctrl+T]]. A list opens. Type a few letters of one file and press [[Enter]], then [[Enter]] again: bat shows it.

Stretch: Find which of your files holds the word print on a line starting with a space. Use one rg command with the pattern '^ +print'. Which file names does it give? Run it twice, once with -l and once with -n, and compare.

```hint
rg looks inside files, fd looks at names. Which one do you want for a word?
```
```hint
Warm-up: notes/study.txt. In the stretch, rg -l '^ +print' ~/dojo lists the files; with -n you see each line and its number. The pattern ^ means the start of a line.
```

## check
```check
ask: Which tool finds files by a part of their name?
answer: fd
proof: grep -q 'fd.*finding files' docs/fedokawaii-guide.md
```

## behind
rg and fd both read the folder's .gitignore, so they skip the files a project does not care about, such as build folders. That is why they are fast. fzf has no idea what a file is: it reads lines from anything and draws a list. The shell gives it files on [[Ctrl+T]], folders on [[Alt+C]] and history on [[Ctrl+R]].

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="fd finds names, rg finds words inside, fzf narrows any list">
<g data-step="1"><rect class="line" x="8" y="20" width="130" height="36" rx="2"/><text class="ink" x="73" y="43" text-anchor="middle">fd: a name</text></g>
<g data-step="2"><rect class="line" x="154" y="20" width="130" height="36" rx="2"/><text class="ink" x="219" y="43" text-anchor="middle">rg: a word</text></g>
<g data-step="3"><rect class="mark" x="300" y="20" width="132" height="36" rx="2"/><text class="mark" x="366" y="43" text-anchor="middle">fzf: any list</text></g>
</svg>
```

Peek: the version of each tool, from the tools themselves.

```peek
fd --version; rg --version | sed -n 1p; fzf --version
```

## mistakes
- Using rg with no folder in a pipe: it then reads what was piped in, not your files.
- Searching for a name with rg: use fd. rg looks inside files.
- Expecting fd to show hidden files: add -H.

## quiz
```quiz
q: Which tool searches inside files for a word?
a: rg
q: Which option makes rg print only the file names?
a: -l
q: Which key opens the fzf list of files?
a: Ctrl+T
```

## next
Next: zoxide, eza and bat, small tools that replace old ones.

## checked
- fd, 10.4: https://github.com/sharkdp/fd
- ripgrep, 15.2: https://github.com/BurntSushi/ripgrep/blob/master/GUIDE.md
- fzf, 0.74: https://junegunn.github.io/fzf/
