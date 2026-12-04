---
id: debugging-prints
title: Make the program say what it does
part: 2
minutes: 15
needs: [debugging-method]
standard: 2
software: python 3.15
---
## remember
```quiz
q: A program answers wrong. What do you say first: what you expected, or your guess?
a: what you expected
```

## example
The same three books, added up another way, with one print inside the loop.

```python
total = 0
for n in [220, 96, 310]:
    total = n
    print(f"{n=} {total=}")
print(total)
```
```output
n=220 total=220
n=96 total=96
n=310 total=310
310
```

## idea
Step 3 of the method asks where expected and real differ. When you cannot see it, make the program tell you.

```term f"{total=}"
an f-string with = after the name prints the name, an =, then the value; text in quotes: name='moon'
```

Put the print inside the loop: it speaks once a turn. Here it shows total always equal to n. The old total is thrown away on each turn, never added to. So the 626 you expected became 310, the last book.

The fix is total = total + n. Then the print has done its job: take it out, or the real output drowns in your notes.

Name every value you print. A bare 220 on a line could be anything; total=220 can only be one thing.

## exercise
Warm-up: Predict first. What does python3 -c 'pages = 96; print(f"{pages=}")' print? Run it with [[Enter]] and see.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim sumup.py and press [[Enter]], then i. Type the example line by line. After the print inside the loop, press [[Backspace]] until the cursor is at the left edge. Press [[Esc]], type :wq and press [[Enter]]. Type python3 sumup.py and press [[Enter]]: four lines. On which line does total first come out wrong? Type nvim sumup.py and press [[Enter]]. Type ggjj: the cursor is on the line total = n. Type $: the cursor is on its n. Type i, then total + and a space, and press [[Esc]]. Type j and then dd: the print inside the loop is gone. Type :wq and press [[Enter]]. Type python3 sumup.py and press [[Enter]]: 626.

Stretch: Find the bug. In count.py from day 52, the 0 in counts.get(word, 0) becomes 1. Save with :wq and run python3 count.py: red 4, blue 3, green 2. Below the counting line, add print(f"{word=} {counts=}") at the same indent. Save, run it, then open it again. At which word does the first count go wrong? Press u until both changes are gone, then type :wq.

```hint
In the real one, read the total= on each line: does it ever hold two books at once? In the stretch, read the very first line the print writes.
```
```hint
The warm-up prints pages=96. The real total only ever holds the newest n. The stretch goes wrong at once: the first red already shows {'red': 2}, because a new word starts at 1, then gets 1 more.
```

## check
```check
run: python3 sumup.py
in: py
expect: 626
```

## answer
total = n throws the old total away on each turn; total = total + n keeps it.

```file sumup.py
total = 0
for n in [220, 96, 310]:
    total = total + n
print(total)
```

## behind
print writes to the terminal while the program runs, so it shows the order things happen in. A print in the loop speaks each turn; one after the loop speaks once, with only the end. Placing the print is half the work: put it right where you suspect the values go wrong.

```picture
<svg viewBox="0 0 400 128" role="img" aria-label="each turn of the loop overwrites total with n, so only the last book is left">
<text class="soft" x="8" y="20">n</text><text class="soft" x="208" y="20">total</text>
<g data-step="1"><text class="ink" x="8" y="48">220</text><text class="ink" x="208" y="48">220</text></g>
<g data-step="2"><text class="ink" x="8" y="80">96</text><text class="ink" x="208" y="80">96</text><text class="soft" x="256" y="80">220 is lost</text></g>
<g data-step="3"><text class="ink" x="8" y="112">310</text><text class="mark" x="208" y="112">310</text><text class="mark" x="256" y="112">not 626</text></g>
</svg>
```

Peek: the = also works on a whole calculation, spaces kept.

```peek
python3 -c 'n = 5; print(f"{n * 2 = }")'
```

## mistakes
- A print after the loop: it shows only the end, not the turn where things went wrong.
- A print with no name, just the value: you cannot tell your notes from the real output.
- Leaving the prints in once the bug is fixed.

## quiz
```quiz
q: What does print(f"{x=}") show when x is 3?
a: x=3
q: Where does a print go to speak on every turn of a loop?
a: inside the loop
q: What do you do with your prints once the bug is fixed?
a: take them out
```

## next
Next: cutting a long program in halves, to find the bad line in few steps.

## checked
- The Python Tutorial (Formatted String Literals), 3.15: https://docs.python.org/3.15/tutorial/inputoutput.html#formatted-string-literals
- The Python Language Reference (f-strings), 3.15: https://docs.python.org/3.15/reference/lexical_analysis.html#f-strings
