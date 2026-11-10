---
id: loops-2
title: Step through what happened
part: 2
minutes: 13
needs: [loops]
standard: 2
software: python 3.15
---
## remember
```quiz
q: How many numbers does range(3) give, and which is the last?
a: 3, the last is 2
```

## example
A total that grows on each turn, then a count that falls:

```python
total = 0
for n in range(1, 4):
    total = total + n
    print(n, total)
print("total", total)
count = 3
while count > 0:
    print(count)
    count = count - 1
```
```output
1 1
2 3
3 6
total 6
3
2
1
```

## idea
A loop can build something as it goes. Make the variable before the loop, change it inside, and read it after.

```term running total
a variable made before a loop, that each turn adds to
```

total = total + n reads the old total, adds n, and puts the sum back under the same name. The variable remembers what happened so far.

range(1, 4) starts at 1 and stops before 4: it gives 1, 2 and 3. With two numbers, the first is where it starts.

Printing the variable on every turn shows each step. That is how you understand a loop, or find what went wrong in one.

```term while
a loop that repeats its block as long as its condition is true
```

while checks its condition before each turn. Something inside must make it false in the end, here count = count - 1. If nothing does, it never stops; [[Ctrl+C]] stops it.

## exercise
Warm-up: Predict first. Which numbers does python3 -c 'for n in range(2, 5): print(n)' print? Write them down, then run it and press [[Enter]].

Real: In ~/dojo/py, type nvim sum.py and press [[Enter]], then i. Make total = 0. Write a for loop over range(1, 6) that adds each number to total and prints the number and the running total. After the loop, not indented, print the word total and the total. Press [[Esc]], type :wq and press [[Enter]]. Run python3 sum.py and read the five steps.

Stretch: Find the bug. Move total = 0 inside the loop, as its first line. Predict the six lines, then run it. Why is the last total 5? Put the line back.

```hint
Inside the loop: total = total + n, then print(n, total). After it, at the left edge: print("total", total).
```
```hint
The warm-up prints 2, 3 and 4. range(1, 6) gives 1 to 5. Inside the loop, total = 0 wipes the sum on every turn, so each total is just n.
```

## check
```check
run: python3 sum.py
in: py
expect: 1 1
expect: 2 3
expect: 3 6
expect: 4 10
expect: 5 15
expect: total 15
```

## answer
range(1, 6) gives 1 to 5, because the end is left out.

```file sum.py
total = 0
for n in range(1, 6):
    total = total + n
    print(n, total)
print("total", total)
```

## behind
The name total points at a number. Each turn, Python works out total + n first, a new number, and only then points total at it. The old number is forgotten. So one name walks through 0, 1, 3, 6, while n walks through 1, 2, 3.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="three turns: n 1 total 1, n 2 total 3, n 3 total 6">
<g data-step="1"><rect class="line" x="8" y="8" width="120" height="30" rx="2"/><text class="ink" x="68" y="28" text-anchor="middle">n = 1</text><text class="soft" x="140" y="28">total: 0 + 1 = 1</text></g>
<g data-step="2"><rect class="line" x="8" y="46" width="120" height="30" rx="2"/><text class="ink" x="68" y="66" text-anchor="middle">n = 2</text><text class="soft" x="140" y="66">total: 1 + 2 = 3</text></g>
<g data-step="3"><rect class="mark" x="8" y="84" width="120" height="30" rx="2"/><text class="mark" x="68" y="104" text-anchor="middle">n = 3</text><text class="ink" x="140" y="104">total: 3 + 3 = 6</text></g>
</svg>
```

Peek at a while loop that counts down. Predict first why it starts at 2 and ends at 0:

```peek
python3 -c 'n = 3
while n > 0: n = n - 1; print(n)'
```

## mistakes
- Making the total inside the loop: it starts again from 0 on every turn.
- Expecting range(1, 6) to reach 6: it stops before it.
- A while whose condition never turns false: it runs until [[Ctrl+C]].

## quiz
```quiz
q: Which numbers does range(2, 5) give?
a: 2, 3, 4
q: Where is a running total made, before the loop or inside it?
a: before
q: Which chord stops a loop that never ends?
a: Ctrl+C
```

## next
Next: the dictionary, which finds a value by its name instead of its place.

## checked
- The Python Tutorial, for statements and range(), 3.15: https://docs.python.org/3.15/tutorial/controlflow.html#for-statements
- The Python Tutorial, first steps towards programming (while), 3.15: https://docs.python.org/3.15/tutorial/introduction.html#first-steps-towards-programming
