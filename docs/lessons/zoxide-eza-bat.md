---
id: zoxide-eza-bat
title: Three small tools that replace old ones
part: 1
minutes: 13
needs: [fzf-fd-ripgrep]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which tool searches inside files for a word?
a: rg
```

## example
zoxide remembers folders and jumps by a word. eza lists files, and draws a tree of a folder.

```bash
export _ZO_DATA_DIR=$(mktemp -d)
mkdir -p notes/2026 books
zoxide add "$PWD/notes"
zoxide add "$PWD/books"
zoxide query note | sed "s|$PWD/||"
eza --tree notes
eza -1 --sort name .
```
```output
notes
notes
└── 2026
books
notes
```

## idea
Three old commands got better replacements. They keep the habits and fix the daily annoyance.

```term zoxide
remembers the folders you visit and jumps to the best match for a word you type
```
```term eza
a file lister: ls with folders first, readable sizes and trees
```
```term bat
a file reader: cat with colours, and line numbers when you ask
```

Here cd is zoxide: cd notes jumps to the notes folder you use most, from anywhere. A real path still works as always. ls is eza, ll shows sizes and dates, and lt draws a tree two levels deep. cat prints a file in colour, and bat adds line numbers.

## exercise
Warm-up: Predict first. You visited ~/notes often and ~/dojo/notes once. You type cd notes from /tmp. Which folder do you land in?

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo and press [[Enter]]. Type cd /tmp and press [[Enter]]. Type cd dojo and press [[Enter]]: you are back. Type pwd and press [[Enter]] to see where. Type lt and press [[Enter]]: a tree of the folder. Type bat ~/.bashrc and press [[Enter]]: the file, with numbers. Press q to leave it.

Stretch: Type cdi and press [[Enter]]. A list of every folder zoxide knows opens. Type two letters of one folder, press [[Enter]], and say where you landed. How is this different from [[Alt+C]]? Last, in your own words: how does cd notes choose a folder? Write two or three sentences in the file ~/notes/zoxide.txt: use nvim as before.

```hint
zoxide uses a score: the folder you visit most often and most recently wins.
```
```hint
Warm-up: ~/notes, because its score is higher. In the stretch, cdi lists folders you have used before, anywhere. Alt+C lists only folders below the one you are in. Your own words should say: zoxide counts your visits; the score falls with time; the word must be in the folder's name; the best score wins; a folder never visited is unknown.
```

## check
```check
ask: Which command lists the folders zoxide knows, in fzf?
answer: cdi
proof: grep -q '`cdi` | the folders zoxide knows, in fzf' docs/fedokawaii-guide.md
```

## behind
zoxide keeps a small file with every folder you entered, a count of visits and the time of the last one. When you type a word it picks the folder whose name contains it and whose score is highest. The score falls with time, so a folder you stopped using slowly loses to the one you use today. bat and eza only draw: they read the file or folder and add colour.

```picture
<svg viewBox="0 0 440 90" role="img" aria-label="zoxide: three folders with scores; the word notes picks the highest">
<g data-step="1"><rect class="line" x="8" y="12" width="200" height="22" rx="2"/><text class="ink" x="16" y="28">~/notes  score 8</text></g>
<g data-step="2"><rect class="line" x="8" y="40" width="200" height="22" rx="2"/><text class="soft" x="16" y="56">~/dojo/notes  score 1</text></g>
<g data-step="3"><rect class="mark" x="236" y="12" width="196" height="22" rx="2"/><text class="mark" x="246" y="28">cd notes goes here</text></g>
</svg>
```

Peek: the folders zoxide knows, best score first.

```peek
zoxide query -ls | sed -n 1,3p
```

## mistakes
- Typing cd with a name that exists only far away, in a hurry: look at the prompt after it.
- A misspelt name finds nothing: zoxide says no match found.
- Expecting a folder zoxide has never seen: visit it once with its full path.

## quiz
```quiz
q: Which tool replaces cd and learns your folders?
a: zoxide
q: Which alias draws a tree two levels deep?
a: lt
q: Which command adds line numbers when it prints a file?
a: bat
```

## next
Next: yazi, a file manager that moves between files for you.

## checked
- zoxide, 0.9: https://github.com/ajeetdsouza/zoxide
- eza, 0.23: https://github.com/eza-community/eza
- bat, 0.26: https://github.com/sharkdp/bat
