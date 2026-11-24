---
id: loops
title: Do it again, and again
part: 2
minutes: 13
needs: [lists]
standard: 2
software: python 3.15
---
## remember
```quiz
q: For ["a", "b", "c"], what is [-1]?
a: c
```

## example
One loop over a list, one loop that counts:

```python
for desk in ["code", "web"]:
    print(desk)
for i in range(3):
    print(i)
print("done")
```
```output
code
web
0
1
2
done
```

## idea
for runs the lines under it once for each value of a list. On each turn, the name after for holds the next value.

```term loop
lines that run again and again: once for each value (for), or while a condition holds (while)
```

As with if, the for line ends with a colon, and the lines it repeats are indented. A line after the loop, not indented, runs once, when the loop is over.

range(3) gives the numbers 0, 1 and 2: three numbers, counted from zero as list places are. So for i in range(3) repeats something three times.

```term range
range(n) gives the whole numbers from 0 up to, not including, n
```

The name after for is a variable like any other. Choose one that says what it holds: for title in books reads almost as English.

## exercise
Warm-up: Predict first. How many lines does for i in range(4): print(i) write, and what is the last? Check: python3 -c 'for i in range(4): print(i)' and [[Enter]].

Real: In ~/dojo/py, type nvim each.py and press [[Enter]], then i. Make a list books with two titles: "Kokoro" and "Emma". Write a for loop that prints each title with its length, as Kokoro 6. After the loop, not indented, print done. Press [[Esc]], type :wq and press [[Enter]]. Run python3 each.py.

Stretch: Predict, then try. Indent the print("done") line by four spaces, so it sits inside the loop. How many times does done print now? Put it back. Last, explain for in your own words: type nvim ~/notes/explain-for.md and press [[Enter]], then i. Write it, press [[Ctrl+S]], type :q and press [[Enter]].

```hint
for title in books: then, indented, an f-string with {title} and {len(title)}.
```
```hint
print(f"{title} {len(title)}") inside; print("done") at the left edge. Indented, done prints once a turn: twice. Your note: for takes each value in turn; the name holds it; the indented lines repeat; the line after, not indented, runs once; range(n) counts from 0 to n - 1.
```

## check
```check
run: python3 each.py
in: py
expect: Kokoro 6
expect: Emma 4
expect: done
```

## answer
The last print has no indent, so it belongs to the file and not to the loop: it runs once.

```file each.py
books = ["Kokoro", "Emma"]
for title in books:
    print(f"{title} {len(title)}")
print("done")
```

## behind
A for loop asks the list for its next value, gives it the name, and runs the block. Then it asks again. When there is none left, Python goes on to the first line after the block.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="for title in books: turn one gives title Kokoro, turn two Emma, then the list is empty and done runs once">
<g data-step="1"><rect class="line" x="8" y="8" width="150" height="30" rx="2"/><text class="ink" x="83" y="28" text-anchor="middle">title = "Kokoro"</text><text class="soft" x="170" y="28">turn 1: Kokoro 6</text></g>
<g data-step="2"><rect class="line" x="8" y="46" width="150" height="30" rx="2"/><text class="ink" x="83" y="66" text-anchor="middle">title = "Emma"</text><text class="soft" x="170" y="66">turn 2: Emma 4</text></g>
<g data-step="3"><rect class="mark" x="8" y="84" width="150" height="30" rx="2"/><text class="mark" x="83" y="104" text-anchor="middle">none left</text><text class="ink" x="170" y="104">after the loop: done</text></g>
</svg>
```

Peek at what range holds, turned into a list:

```peek
python3 -c 'print(list(range(5)))'
```

## mistakes
- A missing colon at the end of the for line.
- Indenting a line that should run once: it runs every turn.
- Expecting range(3) to reach 3: it stops before it, at 2.

## quiz
```quiz
q: How many numbers does range(5) give?
a: 5
q: What is the last number of range(5)?
a: 4
q: A line after a loop has no indent. How many times does it run?
a: once
```

## next
Next: loops that build something as they go, a total that grows, and while.

## checked
- The Python Tutorial, for statements, 3.15: https://docs.python.org/3.15/tutorial/controlflow.html#for-statements
- The Python Tutorial, the range() function, 3.15: https://docs.python.org/3.15/tutorial/controlflow.html#the-range-function
