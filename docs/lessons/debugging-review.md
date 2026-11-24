---
id: debugging-review
title: A month's bugs, together
part: 2
minutes: 15
needs: [debugging-tools]
standard: 2
software: python 3.15
---
## remember
```quiz
q: In pdb, which command runs just the next line?
a: n
```

## example
Your typing speeds from three lessons, in words a minute. You expected the average, 65.0.

```python
line = "60 72 63"
speeds = line.split()
total = 0
for s in speeds:
    total = total + int(s)
print(total / len(line))
```
```output
24.375
```

## idea
Today the habits work together, in order. Each one is a step you already know.

1. Say what you expected: 65.0, since 60 + 72 + 63 is 195, and 195 / 3 is 65.0.
2. Run it and read what comes back. An error? Read its last line first.
3. Cut in the middle: print(f"{total=}") after the loop shows total=195. Right, so the bug is below.
4. Look at what is left: one line. print(f"{len(line)=}") shows len(line)=8.
5. Fix one thing, then run again.

len(line) counts the characters of the text, digits and spaces: eight. The number of speeds is len(speeds), three. One word was wrong, and the program never said so.

## exercise
Warm-up: Predict first. What is len("60 72 63"), and what is len("60 72 63".split())? Press [[Super+Return]]: a terminal opens. Check: python3 -c 'print(len("60 72 63"), len("60 72 63".split()))' and [[Enter]].

Real: Your practice minutes this week, added up. Type cd ~/dojo/py and press [[Enter]]. Type nvim practice.py and press [[Enter]], then i. Type these lines. nvim indents after the colon, so type no spaces. Before the last line, press [[Backspace]] until the cursor is at the start of the line.

```file practice.py
line = "30 45 20"
total = 0
for m in line.split():
    total = total + m
print(f"{total} minutes")
```

Press [[Esc]], type :wq and press [[Enter]]. Say what you expect, then type python3 practice.py and press [[Enter]]. Read the last line of what comes back, then the line above it with the marks. Type nvim practice.py and press [[Enter]]. Fix the one thing: i to type, [[Esc]] when done. Type :wq, [[Enter]], and run it again: 95 minutes.

Stretch: Find the bug in your head. Someone starts with total = "" instead of total = 0, and does not change the loop. Will Python stop with an error? What does the program print?

```hint
In the real one, the error is a TypeError. It names two kinds, int and str: total is a number, m is text. Day 5 taught the function that turns text into a number.
```
```hint
The warm-up gives 8 3. The real one: line 4 becomes total = total + int(m). Type 4G, $, s, then int(m) and [[Esc]]. The stretch: no error, since text plus text is allowed. It glues the pieces: 304520 minutes.
```

## check
```check
run: python3 practice.py
in: py
expect: 95 minutes
```

## answer
int(m) turns each piece of text into a number before it is added.

```file practice.py
line = "30 45 20"
total = 0
for m in line.split():
    total = total + int(m)
print(f"{total} minutes")
```

## behind
The two bugs are two kinds. The TypeError stopped the program and named its line. The wrong length gave no error at all: only your expected value caught it. That is why step 1 comes first.

```picture
<svg viewBox="0 0 400 108" role="img" aria-label="the five habits in order: expect, run and read, cut in the middle, look at what is left, fix one thing">
<g data-step="1"><text class="soft" x="8" y="16">1 expect: 65.0</text><text class="soft" x="8" y="36">2 run: 24.375</text></g>
<g data-step="2"><text class="soft" x="8" y="56">3 total=195</text><text class="mark" x="136" y="56">right: the bug is below</text></g>
<g data-step="3"><text class="soft" x="8" y="76">4 len(line)=8</text><text class="mark" x="136" y="76">the characters, not the speeds</text></g>
<g data-step="4"><text class="soft" x="8" y="96">5 len(speeds)</text><text class="mark" x="136" y="96">65.0</text></g>
</svg>
```

Peek: text plus text is allowed, a number plus text is not. First comes 3045, then a traceback: its last line names the TypeError.

```peek
python3 -c 'print("30" + "45"); print(30 + "45")'
```

## mistakes
- Running before saying what you expect: a wrong answer with no error then looks fine.
- Fixing three things at once: when it works, you do not know which fix did it.
- Reading a traceback from the top: its last line names the error.

## quiz
```quiz
q: What does len("hi you") give?
a: 6
q: What does int("45") + 1 give?
a: 46
q: Which kind of error does 30 + "45" raise?
a: TypeError
```

## next
Next: the local model, the AI that runs on this PC.

## checked
- The Python Standard Library (len, int, str), 3.15: https://docs.python.org/3.15/library/functions.html
- The Python Tutorial (errors and exceptions), 3.15: https://docs.python.org/3.15/tutorial/errors.html
