---
id: review-1
title: Review of days 1 to 12, nothing new
part: 2
minutes: 13
needs: [dictionaries]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does list(range(3)) print?
a: [0, 1, 2]
q: Which method of a dictionary gives each name with its value, for a loop?
a: items()
```

## example
His shelf, read in one go: a dictionary, a loop, a choice and a running total.

```python
books = {"Kokoro": 248, "Snow Country": 175}
pages = 0
for title, n in books.items():
    pages = pages + n
    if n > 200:
        print(title, "long")
    else:
        print(title, "short")
print("pages", pages)
```
```output
Kokoro long
Snow Country short
pages 423
```

## idea
Nothing new today. Every line above is a tool you already have.

The dictionary holds pairs. The loop takes one pair a turn. The if picks one of two prints. The running total grows by one book each turn.

A real program is these tools side by side. The hard part is not knowing them. It is the order you put them in.

So build in tiny steps. Write one line, run it, read what it says. Only then write the next. When the output surprises you, print the variable that you are unsure of. The program prints what it thinks, and that is often not what you thought.

Read the indents too. pages = pages + n sits inside the loop, so it runs once a book. print("pages", pages) is back at the left edge, so it runs once, after the loop.

## exercise
Warm-up: Predict first, without running it. If pages = 0 moved inside the loop, as its first line, what would the last line print? Write your guess down.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim review.py and press [[Enter]], then i: INSERT shows at the bottom. Make a dictionary desks: code 3, web 1, games 2. Press [[Esc]], type :w and press [[Enter]]. Press [[Super+Return]] again for a second terminal. Type cd ~/dojo/py, [[Enter]], then python3 review.py, [[Enter]]: no output, no error. Back in Neovim, press i. Add a loop over desks.items(). Each turn prints, on one line, the name, its windows, and busy if more than 2, else quiet. Save, then run it in the second terminal: three lines? Last, add a running total. At the left edge, print the word total and the sum: total 6.

Stretch: Find the bug. This prints total 2, not 6. Why?

```text
for name, windows in desks.items():
    total = 0
    total = total + windows
print("total", total)
```

```hint
Watch the line that puts 0 in the total: how many times does it run?
```
```hint
Inside the loop, total starts again at 0 every turn: only the last desk, games 2, is left. Make total = 0 once, before the loop. The warm-up has the same bug: pages 175. For the Real's lines, an f-string: print(f"{name} {windows} busy").
```

## check
```check
run: python3 review.py
in: py
expect: code 3 busy
expect: web 1 quiet
expect: games 2 quiet
expect: total 6
```

## answer
A dictionary, a loop, a choice inside the loop, and a running total: four earlier lessons in one file.

```file review.py
desks = {"code": 3, "web": 1, "games": 2}
total = 0
for name, windows in desks.items():
    total = total + windows
    if windows > 2:
        print(f"{name} {windows} busy")
    else:
        print(f"{name} {windows} quiet")
print("total", total)
```

## behind
Python runs a file from the top, one line at a time. A loop sends it back up to the loop's first line, once for each pair. The running total is one box that each turn writes a new number into.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="pages starts at 0, then holds 248 after Kokoro and 423 after Snow Country">
<g data-step="1"><rect class="line" x="16" y="40" width="96" height="32" rx="2"/><text class="ink" x="64" y="61" text-anchor="middle">0</text><text class="soft" x="64" y="30" text-anchor="middle">before the loop</text></g>
<g data-step="2"><line class="line" x1="112" y1="56" x2="152" y2="56"/><rect class="line" x="152" y="40" width="96" height="32" rx="2"/><text class="ink" x="200" y="61" text-anchor="middle">248</text><text class="soft" x="200" y="30" text-anchor="middle">+ Kokoro</text></g>
<g data-step="3"><line class="line" x1="248" y1="56" x2="288" y2="56"/><rect class="mark" x="288" y="40" width="96" height="32" rx="2"/><text class="mark" x="336" y="61" text-anchor="middle">423</text><text class="soft" x="336" y="30" text-anchor="middle">+ Snow Country</text></g>
</svg>
```

Peek at the order of a dictionary: it gives its pairs back in the order you put them in.

```peek
python3 -c 'print(list({"b": 2, "a": 1}.items()))'
```

## mistakes
- The running total made inside the loop: it starts again at 0 every turn.
- The last print indented: it runs once a turn, not once at the end.
- Writing the whole file, then running it: one surprise hides among ten lines.

## quiz
```quiz
q: Where must a running total start, inside or before the loop?
a: before
q: What does print(5 > 2 and 1 > 2) write?
a: False
q: Which word starts a loop over every pair of a dictionary?
a: for
```

## next
Next: a function, one name for a piece of work you can run again and again.

## checked
- The Python Tutorial (More Control Flow Tools), 3.15: https://docs.python.org/3.15/tutorial/controlflow.html
- The Python Tutorial (Dictionaries), 3.15: https://docs.python.org/3.15/tutorial/datastructures.html#dictionaries
