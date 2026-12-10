---
id: files-reading
title: Reading a file
part: 2
minutes: 12
needs: [scope]
standard: 2
software: python 3.15
---
## remember
```quiz
q: A name made inside a function: local or global?
a: local
```

## example
A file of three books, and a program that prints them, one a line.

```file books.txt
Dune
Kokoro
The Hobbit
```
```python
with open("books.txt") as f:
    for line in f:
        print(line.strip())
```
```output
Dune
Kokoro
The Hobbit
```

## idea
Programs mostly deal with files. Before a program can read one, it opens it.

```term open
open("books.txt") gives you the file, ready to read; the name is found from the working folder
```

```term with
with open(NAME) as f: keeps the file open for its block, and closes it when the block ends
```

Inside the block, f stands for the file. A for over f gives one line at a time. Each line still has its newline at its end.

```term newline
the invisible character that ends a line, written \n in Python
```

So print(line) alone would print each title, then an empty line. strip() takes the newline off, and any spaces at the ends too.

f.read() is the other way in. It returns the whole file as one string, newlines and all.

```term enumerate
enumerate(f, 1) gives pairs: a count from 1, and each line; for number, line in it takes both
```

The name books.txt is a relative path. Python looks for it in the folder you ran the program from.

## exercise
Warm-up: Predict first. In the example, print(line.strip()) becomes print(line). What do you see now, line by line?

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type printf 'one\ntwo\nthree\n' > notes.txt and press [[Enter]]: a file of three lines. Type cat notes.txt and press [[Enter]] to see them. Type nvim read.py and press [[Enter]], then i: insert shows at the bottom. Type with open("notes.txt") as f: and press [[Enter]]: nvim indents. Type for number, line in enumerate(f, 1): and press [[Enter]]: one step deeper. Type print(number, line.strip()). Press [[Esc]], type :wq and press [[Enter]]. Type python3 read.py and press [[Enter]]. Three lines: 1 one, 2 two, 3 three?

Stretch: Find the bug. Type cd ~ and press [[Enter]]: you are in your home. Type python3 dojo/py/read.py and press [[Enter]]. Read the last line of the traceback. The program is the same, so why does it fail now? Type cd ~/dojo/py and press [[Enter]] to go back.

```hint
In the warm-up, remember what each line still holds at its end. In the stretch, ask where Python looks for notes.txt.
```
```hint
The warm-up prints each title with an empty line after it: print adds a newline to the one already there. The stretch ends in FileNotFoundError: Python looks for notes.txt in your home, the folder you ran it from.
```

## check
```check
run: python3 read.py
in: py
expect: 1 one
expect: 2 two
expect: 3 three
```

## answer
enumerate pairs each line with a count that starts where you tell it.

```do
printf 'one\ntwo\nthree\n' > notes.txt
```

```file read.py
with open("notes.txt") as f:
    for number, line in enumerate(f, 1):
        print(number, line.strip())
```

## behind
A file on disk is a row of small numbers. The newline is one of them: number 10, written \n in Python. Reading a line means taking the numbers up to and including the next \n. Python turns them into a string as it goes, Japanese titles too.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="the numbers of the file, Dune newline Kokoro newline; the first line is Dune with its newline; strip leaves Dune">
<g data-step="1"><text class="soft" x="8" y="20">on disk</text><text class="ink" x="8" y="44">D u n e</text><text class="mark" x="88" y="44">\n</text><text class="ink" x="120" y="44">K o k o r o</text><text class="mark" x="232" y="44">\n</text></g>
<g data-step="2"><rect class="line" x="4" y="28" width="104" height="24" rx="2"/><text class="soft" x="8" y="80">line is</text><text class="ink" x="88" y="80">"Dune\n"</text></g>
<g data-step="3"><text class="soft" x="8" y="108">strip()</text><text class="mark" x="88" y="108">"Dune"</text></g>
</svg>
```

Peek: what one line really holds. repr shows a string with its hidden characters.

```peek
cd /tmp; printf 'Dune\nKokoro\n' > b.txt; python3 -c 'print(repr(open("b.txt").readline()))'; rm b.txt
```

It prints 'Dune\n': the title, and the newline at its end.

## mistakes
- Printing a line without strip(): an empty line follows each one.
- Running the program from another folder: Python looks for the file there, and stops with FileNotFoundError.
- Using f after its with block: the file is closed by then.

## quiz
```quiz
q: Which method takes the newline off the end of a line?
a: strip()
q: Which method returns the whole file as one string?
a: read()
q: enumerate(f, 1): from which number does the count start?
a: 1
```

## next
Next: writing a file, so what a program works out is still there tomorrow.

## checked
- The Python Tutorial (Reading and Writing Files), 3.15: https://docs.python.org/3.15/tutorial/inputoutput.html#reading-and-writing-files
- The Python Standard Library (open, enumerate), 3.15: https://docs.python.org/3.15/library/functions.html#open
