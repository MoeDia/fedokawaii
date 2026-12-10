---
id: paths-in-code
title: Paths, now inside a program
part: 2
minutes: 12
needs: [files-writing]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does open with "w" do to a file that is already there?
a: empties it
```

## example
A path to a book list, built and asked questions. Nothing on the disk is touched.

```python
from pathlib import Path

p = Path("books") / "read.txt"
print(p)
print(p.name)
print(p.stem)
print(p.suffix)
print(p.parent)
```
```output
books/read.txt
read.txt
read
.txt
books
```

## idea
In the shell a path is text. In Python it can be text too, but pathlib gives you something better.

```term Path
pathlib's value for a path: it joins with /, knows its parts, and reads and writes its file
```

Path("books") / "read.txt" joins the two with the right slash. Here / is not division: after a Path, it means "inside".

A Path knows its parts. name is the last part, read.txt.

```term suffix
the end of a file's name from its last dot: .txt in read.txt
```

stem is the name without its suffix. parent is everything before the last part.

A Path never touches the disk until you ask. These ask: exists(), mkdir(), write_text(TEXT) and read_text().

A relative Path starts from the working folder, like any relative path. Path.home() is your home folder, from anywhere. So Path.home() / "dojo" / "py" names the same folder wherever the program runs.

## exercise
Warm-up: Predict first. What do these print: Path("notes") / "japan" / "kanji.md", then its .suffix, then its .parent?

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim paths.py and press [[Enter]], then i: insert shows at the bottom. Type from pathlib import Path and press [[Enter]] twice. Type p = Path("data") / "list.txt" and press [[Enter]]. Type print(p.name), [[Enter]], print(p.suffix), [[Enter]], print(p.parent), [[Enter]]. Type p.parent.mkdir(exist_ok=True) and press [[Enter]]: it makes the folder data, and is quiet if it is there. Type p.write_text("hi") and press [[Enter]]. Type print(p.exists()), [[Enter]], print(p.read_text()). Press [[Esc]], type :wq and press [[Enter]]. Type python3 paths.py and press [[Enter]]: list.txt, .txt, data, True, hi. Type cat data/list.txt and press [[Enter]]: hi, from the file.

Stretch: Find the bug. A friend writes p = "data" + "list.txt". What does p hold, and what happens at print(p.name)? Then predict: you type cd / and run python3 ~/dojo/py/paths.py. Where does it try to make data, and what happens?

```hint
In the warm-up, the suffix starts at the last dot, and the parent is all but the last part. In the stretch, + joins text exactly, and a relative path starts from the working folder.
```
```hint
The warm-up: notes/japan/kanji.md, .md, notes/japan. The stretch: datalist.txt, with no slash, and plain text: p.name stops with AttributeError, text has no parts. From /, it prints list.txt, .txt and data, then tries /data and stops with PermissionError: only root may write there. p = Path.home() / "dojo" / "py" / "data" / "list.txt" fixes it.
```

## check
```check
run: python3 paths.py
in: py
expect: list.txt
expect: .txt
expect: data
expect: True
expect: hi
```

## answer
exist_ok=True makes the second run harmless.

```file paths.py
from pathlib import Path

p = Path("data") / "list.txt"
print(p.name)
print(p.suffix)
print(p.parent)
p.parent.mkdir(exist_ok=True)
p.write_text("hi")
print(p.exists())
print(p.read_text())
```

## behind
On Linux, Path("data") makes a PosixPath: the kind of Path that joins with /. Joining only makes a new Path value in memory.

exists() is where the disk comes in. Python makes a stat system call: it asks the kernel about that path. The kernel answers with the file's facts, or with "no such file", and exists() turns that into True or False.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="data and list.txt join into data/list.txt in memory; only exists() asks the kernel, which answers True">
<g data-step="1"><text class="ink" x="8" y="40">"data" / "list.txt"</text><path class="mark" d="M8 52 H136"/><text class="ink" x="8" y="76">data/list.txt</text><text class="soft" x="8" y="104">in memory only</text></g>
<g data-step="2"><path class="mark" d="M156 64 H232"/><text class="soft" x="162" y="56">exists()</text><rect class="line" x="232" y="44" width="88" height="40" rx="2"/><text class="ink" x="276" y="69" text-anchor="middle">kernel</text></g>
<g data-step="3"><path class="mark" d="M320 64 H352"/><text class="mark" x="360" y="69">True</text></g>
</svg>
```

Peek: the kind of Path, and your home, from anywhere.

```peek
cd /; python3 -c 'from pathlib import Path; p = Path.home() / "dojo"; print(type(p).__name__, p)'
```

## mistakes
- Joining with +: "data" + "list.txt" gives datalist.txt, with no slash.
- Thinking Path("x") makes x: nothing is on the disk until write_text or mkdir.
- mkdir without exist_ok=True: the second run stops with FileExistsError, Python's error for a folder already there.
- A relative path in a program run from elsewhere: it starts where you are, not where the program is.

## quiz
```quiz
q: What does Path("a") / "b.txt" print?
a: a/b.txt
q: Which part of a Path is .txt in read.txt?
a: suffix
q: Which Path is your home folder, from anywhere?
a: Path.home()
```

## next
Next: command-line arguments, the words you type after a program's name, read inside it.

## checked
- The Python Standard Library (pathlib), 3.15: https://docs.python.org/3.15/library/pathlib.html
