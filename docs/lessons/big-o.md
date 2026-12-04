---
id: big-o
title: How work grows with the input
part: 2
minutes: 15
needs: [data-structures]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Which holds a value more than once: a list or a set?
a: list
```

## example
Count the steps of a search that walks a list from the front.

```python
def steps(items, want):
    n = 0
    for x in items:
        n += 1
        if x == want:
            break
    return n

for size in (10, 100, 1000):
    print(size, steps(list(range(size)), size - 1))
```
```output
10 10
100 100
1000 1000
```

## idea
The wanted value sits last, so the loop walks every item. Ten items, ten steps; a hundred items, a hundred steps. The work grows in step with the input.

```term big-O
how the steps grow as the input grows; O(n) grows in step with n
```
```term quadratic
steps that grow with the square of the input: ten times the input, a hundred times the steps
```

Big-O drops the small print. It does not say how many seconds; it says what a bigger input does to the work. A walk over the list is O(n). A loop inside a loop over the same list is O(n * n): every item is paired with every item.

Pick by growth, not by feel. A program fast on ten books can crawl on ten thousand when its work is O(n * n).

## exercise
Warm-up: Predict first. The loop above runs on 2000 items, the wanted value last. How many steps?

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim growth.py and press [[Enter]], then i. Type the example line by line. After each line ending in a colon, press [[Enter]]: nvim indents the next one. After break, press [[Backspace]] twice. After return n, press [[Enter]], then [[Backspace]] once. Leave an empty line before the for. Press [[Esc]], type :wq and press [[Enter]]. Type python3 growth.py and press [[Enter]]. Three lines, each size twice?

Stretch: Add a loop inside a loop. Type nvim pairs.py and press [[Enter]], then i. Type pairs = 0, [[Enter]]. Then for a in range(30):, [[Enter]]. Then for b in range(30):, [[Enter]]. Then pairs += 1, [[Enter]]. Press [[Backspace]] twice and type print(pairs). Press [[Esc]], type :wq and press [[Enter]]. Type python3 pairs.py and press [[Enter]]. Change both 30s to 60 the same way and run it again. How many times more steps for twice the input?

```hint
The wanted value is last, so every item is walked: the steps equal the size.
```
```hint
The warm-up: 2000 steps. pairs.py prints 900, then 3600 for 60: twice the input, four times the steps. That growth is O(n * n).
```

## check
```check
run: python3 growth.py
in: py
expect: 10 10
expect: 100 100
expect: 1000 1000
```

## answer
The search walks every item, so its steps equal the size: O(n).

```file growth.py
def steps(items, want):
    n = 0
    for x in items:
        n += 1
        if x == want:
            break
    return n

for size in (10, 100, 1000):
    print(size, steps(list(range(size)), size - 1))
```

## behind
Big-O names a curve, not a time. Doubling the input doubles an O(n) walk and quadruples an O(n * n) one; the curves part ways quickly.

```picture
<svg viewBox="0 0 400 140" role="img" aria-label="steps against input size: a straight line for O(n), a steeper curve for O(n * n)">
<g data-step="1"><path class="line" d="M30 120 L370 120 M30 120 L30 10"/><text class="soft" x="300" y="136">input size</text></g>
<g data-step="2"><path class="ink" d="M30 120 L330 60"/><text class="ink" x="336" y="58">O(n)</text></g>
<g data-step="3"><path class="mark" d="M30 120 L120 112 L200 92 L260 58 L300 14"/><text class="mark" x="304" y="28">O(n * n)</text></g>
</svg>
```

Peek: the loop in pairs.py runs the body once per pair.

```peek
python3 -c 'print(30 * 30, 60 * 60)'
```

It prints 900 3600: the pairs of the two sizes.

## mistakes
- Reading O(n) as "n seconds": it counts how steps grow, not time.
- Expecting twice the input to cost twice the work in a loop inside a loop: it costs four times.
- Counting only the shorter loop: the work is the product of the loops.

## quiz
```quiz
q: A walk over a list of n items is O(...)?
a: n
q: Twice the input in a loop inside a loop: how many times the steps?
a: 4
q: Does big-O give seconds?
a: no
```

## next
Next: files read, how a program takes data from a file.

## checked
- The Python Tutorial (for statements, break), 3.15: https://docs.python.org/3.15/tutorial/controlflow.html#for-statements
- The Python Library (range), 3.15: https://docs.python.org/3.15/library/stdtypes.html#range
