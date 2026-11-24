---
id: functions
title: A function names a piece of work
part: 2
minutes: 12
needs: [review-1]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Where must a running total start, inside or before the loop?
a: before
```

## example
Two lines of work, given one name, then done twice:

```python
def tea():
    print("boil the water")
    print("pour")

tea()
tea()
```
```output
boil the water
pour
boil the water
pour
```

## idea
The first three lines print nothing. They teach Python a new word, tea. The two lines at the bottom use it.

```term function
a block of work with a name, written once with def and run each time it is called
```

def starts it. Then the name, then empty brackets, then a colon, like if and for. The lines under it are indented: they are its block.

```term call
the function's name with brackets after it, tea(): it runs the function's block, then goes on
```

Each call runs the whole block, top to bottom. Then Python goes back to the line after the call.

Why bother? Change "pour" in one place, and every call changes. A name also says what the lines are for.

Name a function after what it does: small letters, an underscore between words, such as make_tea.

## exercise
Warm-up: Predict the order first. A file has these four lines. What are the two lines it prints, top one first?

```text
def a():
    print("one")
print("two")
a()
```

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim welcome.py and press [[Enter]], then i: INSERT shows at the bottom. Define a function greet. Its block prints Welcome, then Have a good day. Press [[Enter]] twice, then [[Backspace]] until the cursor is at the left edge. Type greet() on three lines. Press [[Esc]], type :wq and press [[Enter]]: you are back at the prompt. Type python3 welcome.py and press [[Enter]]. Count the lines: six?

Stretch: Find the bug. Type nvim welcome.py and press [[Enter]]. Type gg: the cursor goes to the top. Press j until the cursor is on the first greet(). Type dd: the line is cut. Type gg, then P: it is now the top line. Type :wq, [[Enter]], then python3 welcome.py, [[Enter]]. What does the last line of the error say? Why does Python not know greet yet? To put it back: nvim welcome.py, [[Enter]], gg, dd, then G, p, and :wq: the line lands at the bottom.

```hint
Python reads from the top. A def line only teaches a name; the block runs at the call.
```
```hint
The warm-up prints two, then one. The stretch ends in NameError: name 'greet' is not defined: on that line, the def has not been read yet.
```

## check
```check
run: python3 welcome.py
in: py
expect: Welcome
expect: Have a good day
expect: Welcome
expect: Have a good day
expect: Welcome
expect: Have a good day
```

## answer
One definition, three calls. Change the text in one place and all three change.

```file welcome.py
def greet():
    print("Welcome")
    print("Have a good day")

greet()
greet()
greet()
```

## behind
def makes a function, then puts it in a variable with the function's name. So tea is a name like any other; it just holds work, not a number. A call jumps into the block, runs it, and comes back to where it left.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="the call tea() jumps into the block, runs both lines, and comes back to the next line">
<g data-step="1"><rect class="line" x="32" y="8" width="224" height="60" rx="2"/><text class="soft" x="40" y="26">def tea():</text><text class="ink" x="56" y="44">print("boil the water")</text><text class="ink" x="56" y="60">print("pour")</text><text class="ink" x="40" y="94">tea()</text><text class="soft" x="40" y="112">tea()</text></g>
<g data-step="2"><path class="mark" d="M36 90 H16 V22 H32"/><text class="mark" x="88" y="94">1 jump in</text></g>
<g data-step="3"><path class="mark" d="M256 56 H272 V108 H84"/><text class="mark" x="284" y="86">2 come back</text></g>
</svg>
```

Peek: what does the name hold, before any call?

```peek
python3 -c $'def tea():\n    print("pour")\nprint(tea)'
```

It prints function tea at an address: the work itself, not yet run.

## mistakes
- Forgetting the brackets: tea alone names the work but runs nothing.
- Calling a function above its def line: NameError.
- Forgetting the colon after def tea(), or the indent under it.

## quiz
```quiz
q: Which word starts a function?
a: def
q: How many lines does a file with one def of two prints and three calls print?
a: 6
q: What do you type to call a function named tea?
a: tea()
```

## next
Next: arguments, so one function can greet Aiko, then Ren.

## checked
- The Python Tutorial (Defining Functions), 3.15: https://docs.python.org/3.15/tutorial/controlflow.html#defining-functions
- The Python Language Reference (Function definitions), 3.15: https://docs.python.org/3.15/reference/compound_stmts.html#function-definitions
