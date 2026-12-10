---
id: reading-tracebacks
title: An error is read from its last line
part: 2
minutes: 12
needs: [function-arguments]
standard: 2
software: python 3.15
---
## remember
```quiz
q: In hello("Ren"), what is "Ren" called?
a: argument
```

## example
A file with a typo on its last line. The run keeps only the last three lines Python prints.

```file broken.py
total = 5
print(totl)
```
```bash
python3 broken.py 2>&1 | tail -n 3
```
```output
    print(totl)
          ^^^^
NameError: name 'totl' is not defined. Did you mean: 'total'?
```

## idea
When Python stops on an error, it prints a report of where it was.

```term traceback
what Python prints when it stops on an error: the lines it was running, then the error itself
```

```term 2>&1
sends a command's error lines where its normal lines go, here into the pipe
```

Read it from the bottom. The last line names the kind of error, then says what went wrong. Here: NameError, a name Python does not know. Python even guesses the name you meant.

Above it, Python copies the line it was running. The ^ marks sit under the exact word. Under a call, ~ marks underline the rest of it.

Above that, a File line gives the file and the line number. That is where to go and fix it.

A NameError almost always means a typo, or a name used before its line has run.

When a function was called, the traceback has one File line for each call. The top one is where the run started. The bottom one is where it stopped.

## exercise
Warm-up: Predict first. A file has these two lines. Which kind of error does the last line of its traceback name?

```text
shelf = ["Dune", "Kokoro"]
print(shelf(0))
```

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim broken.py and press [[Enter]], then i: insert shows at the bottom. Type total = 5 and press [[Enter]]. Type print(totl), typo included. Ignore the note nvim writes beside the line. Press [[Esc]], type :wq and press [[Enter]]. Type python3 broken.py and press [[Enter]]. Five lines appear. Read the last one first. Then find the File line: which line number does it give? Now run python3 broken.py 2>&1 | tail -n 1 and press [[Enter]]: only the last line is left.

Stretch: Find the bug from the traceback alone; ignore nvim's note beside the line. Type nvim deep.py and press [[Enter]], then i. Type def label(book): and press [[Enter]]: nvim indents the next line. Type print(book, "on page", pages) and press [[Enter]] three times: two empty lines. Press [[Backspace]] until the cursor is at the left edge, then type label("Kokoro"). Press [[Esc]], :wq, [[Enter]], then python3 deep.py and [[Enter]]. How many File lines are there? Which line number does each one give? Which line holds the bug?

```hint
Read the last line, then the File line just above it: that is the line to open in nvim.
```
```hint
The warm-up ends in TypeError: 'list' object is not callable: round brackets call, square ones pick. The stretch has two File lines: line 5 where the run started, line 2 where it stopped. The bug is on line 2: pages was never made.
```

## check
```check
run: python3 broken.py 2>&1 | tail -n 1
in: py
expect: NameError: name 'totl' is not defined. Did you mean: 'total'?
```

## answer
The ^ marks under totl point at the word to fix.

```file broken.py
total = 5
print(totl)
```

## behind
Each call adds an entry to Python's list of running work: the function, and the line it is on. When an error stops the run, Python walks that list from the oldest call to the newest. It prints one File line for each. So the top of a traceback is the start of the story, and the bottom is the end.

```picture
<svg viewBox="0 0 480 154" role="img" aria-label="a traceback read from the bottom up: first the error, then the line it was running, then the File line with its number">
<g data-step="1"><text class="soft" x="8" y="16">Traceback (most recent call last):</text><text class="soft" x="16" y="34">File "/home/you/dojo/py/deep.py", line 5, in &lt;module&gt;</text><text class="soft" x="32" y="52">label("Kokoro")</text><text class="soft" x="32" y="68">~~~~~^^^^^^^^^^</text><text class="ink" x="16" y="88">File "/home/you/dojo/py/deep.py", line 2, in label</text><text class="ink" x="32" y="106">print(book, "on page", pages)</text><text class="soft" x="216" y="124">^^^^^</text><text class="ink" x="8" y="146">NameError: name 'pages' is not defined</text></g>
<g data-step="2"><text class="mark" x="8" y="146">NameError: name 'pages' is not defined</text><text class="mark" x="456" y="146">1</text></g>
<g data-step="3"><rect class="line" x="28" y="94" width="412" height="17" rx="2"/><text class="mark" x="456" y="106">2</text></g>
<g data-step="4"><rect class="line" x="12" y="76" width="428" height="17" rx="2"/><text class="mark" x="456" y="88">3</text></g>
</svg>
```

Peek: the same kind of error, with only its last line kept.

```peek
python3 -c 'print(totl)' 2>&1 | tail -n 1
```

## mistakes
- Reading from the top: the first line only says a traceback follows.
- Looking at the wrong line: the File line gives the number, and the bug is on that line.
- Running with a pipe and no 2>&1: the error skips the pipe and tail sees nothing.

## quiz
```quiz
q: Which line of a traceback do you read first, the first or the last?
a: the last
q: Which kind of error does Python name for a typo in a variable's name?
a: NameError
q: What do you add before | so that a pipe also gets the error lines?
a: 2>&1
```

## next
Next: return, so a function can answer with a value instead of printing it.

## checked
- The Python Tutorial (Errors and Exceptions), 3.15: https://docs.python.org/3.15/tutorial/errors.html
- The Python Standard Library (Built-in Exceptions), 3.15: https://docs.python.org/3.15/library/exceptions.html
- Bash Reference Manual (Redirections), 5.3: https://tiswww.case.edu/php/chet/bash/bashref.html#Redirections
