---
id: if-else
title: A program that chooses
part: 2
minutes: 13
needs: [input]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does int("17") + 1 give?
a: 18
```

## example
A door that opens from 18:

```python
age = 15
if age >= 18:
    print("open")
else:
    print("closed")
print("bye")
```
```output
closed
bye
```

## idea
Until now every line ran, every time. if runs some lines only when a condition is true. else gives the lines for when it is not.

```term condition
a question with a yes or no answer, such as age >= 18
```

Python writes yes as True and no as False. >= asks at least, > asks more than, and == asks equal.

```term indented block
the indented lines under a line that ends with a colon; they run together, or not at all
```

The if line ends with a colon. The lines that belong to it are indented by four spaces. The indent is not decoration: it is how Python knows where the block ends. So "bye" runs either way. Exactly one of the two blocks runs, never both.

One = puts a value into a variable. Two, ==, ask whether two values are equal.

## exercise
Warm-up: Predict first: True or False? 3 > 3, 3 >= 3, "a" == "a". Check each in a terminal, such as python3 -c 'print(3 > 3)' and [[Enter]].

Real: In ~/dojo/py, type nvim door.py and press [[Enter]], then i. Read a number with input and int, as tea.py did, and keep it in age. If it is 18 or more, print open. Otherwise print closed. Press [[Esc]], type :wq and press [[Enter]]. Run python3 door.py three times. It waits without a question: type 5 and press [[Enter]], then 18, then 40. Say aloud what you expect before each.

Stretch: Add a third choice. Between if and else, an elif line asks another condition, and is checked only if the first was false. Print soon for 16 and 17. Last, explain if and else in your own words: type nvim ~/notes/explain-if.md and press [[Enter]], then i. Write it, press [[Ctrl+S]], type :q and press [[Enter]].

```hint
The condition for open is age >= 18. Four spaces before each print.
```
```hint
elif age >= 16: goes between the if block and else, with its own indented print("soon"). Your note: if runs its block only when the condition is True; else runs when it is not; the indent shows what belongs to each; == asks, = stores.
```

## check
```check
run: printf '18\n' | python3 door.py
in: py
expect: open
```

## answer
18 or more is open, so 18 itself counts: the sign is >=, not >.

```file door.py
age = int(input())
if age >= 18:
    print("open")
else:
    print("closed")
```

## behind
A condition is worked out to a value, True or False, like 2 + 3 is worked out to 5. You can print it: print(15 >= 18) writes False. Python reads the program top to bottom. At an if it checks the condition, then jumps to the block whose turn it is, and on after it.

```picture
<svg viewBox="0 0 400 130" role="img" aria-label="the condition age >= 18 splits the way: True runs open, False runs closed, and both ways meet again at bye">
<g data-step="1"><rect class="line" x="140" y="6" width="120" height="30" rx="2"/><text class="ink" x="200" y="26" text-anchor="middle">age &gt;= 18 ?</text></g>
<g data-step="2"><line class="line" x1="170" y1="36" x2="90" y2="62"/><line class="line" x1="230" y1="36" x2="310" y2="62"/><text class="soft" x="116" y="46" text-anchor="end">True</text><text class="soft" x="284" y="46">False</text><rect class="line" x="40" y="62" width="100" height="28" rx="2"/><text class="ink" x="90" y="81" text-anchor="middle">open</text><rect class="mark" x="260" y="62" width="100" height="28" rx="2"/><text class="mark" x="310" y="81" text-anchor="middle">closed</text></g>
<g data-step="3"><line class="line" x1="90" y1="90" x2="190" y2="106"/><line class="line" x1="310" y1="90" x2="210" y2="106"/><rect class="line" x="160" y="106" width="80" height="20" rx="2"/><text class="ink" x="200" y="121" text-anchor="middle">bye</text></g>
</svg>
```

Peek at a condition as a value:

```peek
python3 -c 'age = 15; print(age >= 18, type(age >= 18))'
```

## mistakes
- One = in a condition: if age = 18: is an error; compare with ==.
- A missing colon at the end of the if or else line.
- Uneven indents: every line of a block starts with the same four spaces.

## quiz
```quiz
q: What does print(4 >= 4) write?
a: True
q: What does print(5 > 5) write?
a: False
q: How does Python know which lines belong to an if?
a: they are indented under it
```

## next
Next: all six ways to compare, and joining conditions with and, or, not.

## checked
- The Python Tutorial, 3.15: https://docs.python.org/3.15/tutorial/controlflow.html
- Expressions, 3.15: https://docs.python.org/3.15/reference/expressions.html
