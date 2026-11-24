---
id: debugging-method
title: A bug is found by method
part: 2
minutes: 15
needs: [small-project]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does counts.get("red", 0) give when red is not a key yet?
a: 0
```

## example
Three books on a reading log. The total should be 220 + 96 + 310 = 626.

```python
pages = [220, 96, 310]
total = 0
for i in range(1, len(pages)):
    total = total + pages[i]
print(total)
```
```output
406
```

## idea
No traceback this time: the program runs, and answers wrong.

```term bug
a gap between what you expected a program to do and what it really did
```

Do not guess and change things. Follow four steps:

1. Say what you expected: 626.
2. See what really happened: 406.
3. Find where the two differ. Here, measure the gap: 626 - 406 is 220, exactly the first book.
4. Change one thing there, and run again.

The first book is missing, so look at where the loop starts. range(1, 3) gives 1, then 2. Lists count from 0, so pages[0], the 220, is never added. range(len(pages)) starts at 0.

If a change does not help, put it back before you try the next. Two guesses stacked on each other hide the cause.

## exercise
Warm-up: Predict first. Which numbers does range(1, 4) give? Check with python3 -c 'print(list(range(1, 4)))'.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim log.py and press [[Enter]], then i. Type the example line by line. After the for line, nvim indents; after total = total + pages[i], press [[Backspace]] until the cursor is at the left edge. Press [[Esc]], type :wq and press [[Enter]]. Type python3 log.py and press [[Enter]]: 406. Say aloud what you expected. Measure the gap: type python3 -c 'print(626 - 406)' and press [[Enter]]. Which book has that many pages? Now type nvim log.py and press [[Enter]]. Type ggjj: the cursor is on the for line. Type f1: f jumps to the next 1 on the line, so the cursor is on the 1 of range(1. Type xxx: the 1, its comma and the space go. Type :wq and press [[Enter]]. Type python3 log.py and press [[Enter]]: 626.

Stretch: Choose and say why. A friend fixed the same bug two ways at once. They changed range(1 to range(0, and also total = 0 to total = 1. Their program prints 627. Which change was the fix? Which one is a new bug? Now explain it in your own words: type nvim ~/notes/explain-bug.md and press [[Enter]], then i. Write the four steps of the method, and why you change one thing at a time. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
In the warm-up, range stops before its second number. In the real one, the gap is the size of one book: which one?
```
```hint
The warm-up gives [1, 2, 3]. The real gap is 220, pages[0]. The stretch: range(0 is the fix; total = 1 adds a new 1. Your note says: say what you expected; see what happened; find where the two differ, by the gap; change one thing and run again; one change at a time, so you know which one fixed it.
```

## check
```check
run: python3 log.py
in: py
expect: 626
```

## answer
The gap was one book, so the fix was where the loop starts.

```file log.py
pages = [220, 96, 310]
total = 0
for i in range(len(pages)):
    total = total + pages[i]
print(total)
```

## behind
Most bugs are found in step 3, not by staring at the code. A gap's size, its sign or the first item it touches points to one place. Once you know where the two part, the change is usually small.

```picture
<svg viewBox="0 0 400 128" role="img" aria-label="the four steps: expected 626, happened 406, the gap of 220 is pages[0], change one thing">
<g data-step="1"><rect class="line" x="8" y="8" width="184" height="28" rx="2"/><text class="ink" x="20" y="27">expected: 626</text></g>
<g data-step="2"><rect class="line" x="208" y="8" width="184" height="28" rx="2"/><text class="ink" x="220" y="27">happened: 406</text></g>
<g data-step="3"><path class="mark" d="M100 36 V60 M300 36 V60 M100 60 H300 M200 60 V72"/><rect class="mark" x="72" y="72" width="256" height="28" rx="2"/><text class="mark" x="84" y="91">gap 220 = pages[0]</text></g>
<g data-step="4"><text class="soft" x="84" y="122">one change: range(len(pages))</text></g>
</svg>
```

Peek: the numbers the broken loop walked, and the one it skipped.

```peek
python3 -c 'print(list(range(1, 3)), "skips 0")'
```

## mistakes
- Changing several lines at once: when it works, you do not know which one fixed it.
- Keeping a change that did not help: put it back first.
- Guessing before you have said what you expected.

## quiz
```quiz
q: What is a bug: a gap, or a crash?
a: a gap
q: Where does range(1, 3) start?
a: 1
q: How many things do you change before you run again?
a: one
```

## next
Next: prints that show what a program sees, step by step.

## checked
- The Python Tutorial (The range() Function), 3.15: https://docs.python.org/3.15/tutorial/controlflow.html#the-range-function
- The Python Tutorial (Lists), 3.15: https://docs.python.org/3.15/tutorial/introduction.html#lists
- Neovim reference manual (f), 0.12.6: https://neovim.io/doc/user/motion/#f
