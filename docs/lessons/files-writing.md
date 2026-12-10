---
id: files-writing
title: Writing something down
part: 2
minutes: 12
needs: [files-reading]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Which method takes the newline off the end of a line?
a: strip()
```

## example
A reading log: one book written, one added, then the file read back.

```python
with open("read.txt", "w") as f:
    f.write("Dune\n")

with open("read.txt", "a") as f:
    f.write("Kokoro\n")

with open("read.txt") as f:
    for line in f:
        print(line.strip())
```
```output
Dune
Kokoro
```

## idea
open takes a second argument, the mode. It says what you will do with the file.

```term mode
open's second argument: "r" to read (the default), "w" to write anew, "a" to add at the end
```

If the file is there, "w" empties it first, at once. So open with "w" only a file you mean to replace.

"a" never empties anything. Both "w" and "a" make the file if it is not there. Each write goes after what the file already holds.

```term write
f.write(TEXT) puts exactly TEXT in the file: nothing added, not even a newline
```

So each line you write ends with your own \n. Without it, Dune and Kokoro run together as DuneKokoro.

The with block matters even more here. Python keeps written text in memory for a while. When the block ends, the file is closed, and everything is on disk.

A file outlives the program. One program writes it today; another, or the same one, reads it tomorrow.

## exercise
Warm-up: Predict first. You run the example a second time. How many lines does read.txt hold now, and why?

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim save.py and press [[Enter]], then i: insert shows at the bottom. Type with open("squares.txt", "w") as f: and press [[Enter]]: nvim indents. Type for n in range(1, 6): and press [[Enter]]. Type f.write(f"{n} {n * n}\n") and press [[Enter]] twice. The f before the quotes makes an f-string; the f before .write is the file. Press [[Backspace]] twice: each press takes away four spaces, and the cursor is at the left edge. Type with open("squares.txt") as f: and press [[Enter]]. Type print(f.read()). Press [[Esc]], type :wq and press [[Enter]]. Type python3 save.py and press [[Enter]]. Five lines, 1 1 up to 5 25, then one empty line: read() keeps the last \n, and print adds one? Type cat squares.txt and press [[Enter]]: the same five, from the file.

Stretch: Choose and say why. The reading log should keep every book you finish, day after day. Which mode does the program use, "w" or "a"? Then find the bug: in save.py, \n is left out. What does cat squares.txt show?

```hint
In the warm-up, follow the first open: what does "w" do to a file that is already there? In the stretch, think about what write adds by itself.
```
```hint
The warm-up is two lines again: "w" empties the file, then "a" adds Kokoro. The stretch is "a", or each run wipes the log. Without \n, the file is one line: 1 12 43 94 165 25.
```

## check
```check
run: python3 save.py
in: py
expect: 1 1
expect: 2 4
expect: 3 9
expect: 4 16
expect: 5 25
```

## answer
Close the writing block before reading, so everything is on disk first.

```file save.py
with open("squares.txt", "w") as f:
    for n in range(1, 6):
        f.write(f"{n} {n * n}\n")

with open("squares.txt") as f:
    print(f.read())
```

## behind
write does not go to the disk each time. Python gathers the text in a buffer, and hands it to the system in big pieces.

```term buffer
a piece of memory where written text waits, to go to the disk in one big piece
```

Few big writes are much faster than many small ones. Closing the file empties the buffer, so the with block's end is the moment it is all saved.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="three writes gather in the buffer; when the block ends the buffer goes to the file on disk in one piece">
<g data-step="1"><text class="ink" x="8" y="28">write("1 1\n")</text><text class="ink" x="8" y="52">write("2 4\n")</text><text class="ink" x="8" y="76">write("3 9\n")</text></g>
<g data-step="2"><path class="mark" d="M128 52 H164"/><rect class="line" x="164" y="16" width="96" height="72" rx="2"/><text class="soft" x="212" y="108" text-anchor="middle">buffer</text><text class="ink" x="176" y="40">1 1</text><text class="ink" x="176" y="60">2 4</text><text class="ink" x="176" y="80">3 9</text></g>
<g data-step="3"><path class="mark" d="M260 52 H296"/><rect class="mark" x="296" y="16" width="96" height="72" rx="2"/><text class="mark" x="344" y="56" text-anchor="middle">on disk</text><text class="soft" x="344" y="108" text-anchor="middle">at the close</text></g>
</svg>
```

Peek: write answers how many characters it took. Here, Dune and its newline.

```peek
cd /tmp; python3 -c 'f = open("w.txt", "w"); print(f.write("Dune\n")); f.close()'; rm w.txt
```

## mistakes
- Opening a file with "w" to add to it: it is emptied first, and the old lines are gone.
- Leaving out \n: the lines run together into one.
- Reading the file inside the writing block: part of the text may still be in the buffer.

## quiz
```quiz
q: Which mode adds at the end and empties nothing?
a: "a"
q: What does "w" do to a file that is already there?
a: empties it
q: What must each written line end with, so the lines stay apart?
a: \n
```

## next
Next: JSON and CSV, two ways to write data down that other programs can read.

## checked
- The Python Tutorial (Reading and Writing Files), 3.15: https://docs.python.org/3.15/tutorial/inputoutput.html#reading-and-writing-files
- The Python Standard Library (open, io.TextIOBase.write), 3.15: https://docs.python.org/3.15/library/io.html#io.TextIOBase.write
