---
id: proj-logscan
title: Week 7 project: the log scanner
part: 2
minutes: 25
needs: [debugging-method]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does re.findall return when nothing matches?
a: an empty list
q: Which word catches a failed int("abc")?
a: ValueError
```

## example
A pattern pulls the digits, a try catches the bad one:

```python
import re

for text in ["took 120 ms", "took ? ms"]:
    found = re.findall(r"\d+", text)
    try:
        print(int(found[0]))
    except IndexError:
        print("no number")
```
```output
120
no number
```

## idea
Today there is nothing new. You build one small program from the week. It uses a pattern, an exception, a small structure and a method for finding what went wrong.

The program reads a log of backup lines. It adds up the sizes, counts the lines it cannot read, and prints a short report.

Build it in three pieces and run after each one.

1. The log: write backup.log with five lines, one of them broken.
2. size(line): takes a line and returns its size in megabytes, or raises ValueError when the line has none.
3. The loop: add the sizes, count the bad lines, print both.

## exercise
Warm-up: Predict first. What does re.findall(r"\d+", "ran 3 times at 12") give? Check with python3 -c 'import re; print(re.findall(r"\d+", "ran 3 times at 12"))'.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim backup.log and press [[Enter]], then i. Type five lines: ok 120 MB and ok 80 MB and failed and ok 50 MB and ok 250 MB. Press [[Esc]], type :wq and press [[Enter]].

Piece 1: Type nvim scan.py and press [[Enter]], then i. Type import re. Press [[Enter]] twice and type def size(line):. Indent and type found = re.findall(r"\d+", line). Then type if not found:, and under it, indented twice, raise ValueError(line). Last type return int(found[0]). Press [[Enter]] twice, then at the left edge type print(size("ok 120 MB")). Save and run python3 scan.py: 120.

Piece 2: Type nvim scan.py and press [[Enter]]. Replace the print line with total = 0 and bad = 0. Next type for line in open("backup.log"): and, indented, try:. Under it, indented again, type total += size(line). Then at the try's indent type except ValueError:, and under it bad += 1.

Piece 3: At the bottom, at the left edge, type print("total", total, "MB") and print("bad", bad). Save and run it.

Stretch: Predict first. What does the total become if you change the broken line to failed 7 times? Edit backup.log and run it again to see.

```hint
The try and the except sit at the same indent, both inside the for. The raise stays in size, the count stays in the loop.
```
```hint
The report is: total 500 MB and bad 1. The stretch gives total 507, since the 7 looks like a size: a pattern only knows digits.
```

## check
```check
run: python3 scan.py
in: py
expect: total 500 MB
expect: bad 1
```

## answer
The log and the finished program.

```file backup.log
ok 120 MB
ok 80 MB
failed
ok 50 MB
ok 250 MB
```

```file scan.py
import re


def size(line):
    found = re.findall(r"\d+", line)
    if not found:
        raise ValueError(line)
    return int(found[0])


total = 0
bad = 0
for line in open("backup.log"):
    try:
        total += size(line)
    except ValueError:
        bad += 1

print("total", total, "MB")
print("bad", bad)
```

## behind
Four ideas from the week work together. A pattern finds the digits and says nothing when there are none, so the function must say it: raise gives the problem a name. try and except keep one bad line from stopping the whole run, and the loop counts what it caught. When a result looks wrong, as in the stretch, you ask the method's question: what did each piece receive and give back? The answer is in the pattern, not in the loop.

```picture
<svg viewBox="0 0 400 112" role="img" aria-label="each line goes to size; a number is added, a ValueError is counted">
<g data-step="1"><text class="ink" x="8" y="24">ok 120 MB</text><text class="soft" x="280" y="24">a line</text></g>
<g data-step="2"><text class="ink" x="8" y="56">size gives 120, or raises</text><text class="soft" x="280" y="56">the function</text></g>
<g data-step="3"><text class="mark" x="8" y="88">total 500, bad 1</text><text class="soft" x="220" y="88">try, except</text></g>
</svg>
```

Peek: the same total, in one command.

```peek
grep -oE '[0-9]+' backup.log | paste -sd+ | bc
```

## mistakes
- Putting the try around the whole for: the first bad line ends the loop, and the later lines are never read.
- Catching every error with a bare except: a typo in your own code is hidden, so name ValueError.
- Forgetting that the lines end in a newline: print shows an empty line unless the line is stripped.

## quiz
```quiz
q: What does raise ValueError(line) do in size?
a: stops the function and reports the problem
q: Where does the count of bad lines grow?
a: in the except
q: Why does the stretch total 507?
a: the pattern takes any digits
```

## next
Next: debugging with prints, a look inside a running program.

## checked
- The Python Tutorial, 8. Errors and Exceptions, 3.15: https://docs.python.org/3.15/tutorial/errors.html
- Regular Expression HOWTO, 3.15: https://docs.python.org/3.15/howto/regex.html
