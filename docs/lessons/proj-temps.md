---
id: proj-temps
title: Week 5 project: the weather table
part: 2
minutes: 20
needs: [scope]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does a function answer when it never reaches a return?
a: None
q: Does a name made inside a function exist after the function ends?
a: no
```

## example
One function converts, one line uses its answer:

```python
def to_f(c):
    return c * 9 / 5 + 32

print(to_f(100))
```
```output
212.0
```

## idea
Today there is nothing new. You build one small program from the week: a function with a parameter, a return, and names that stay inside.

The program prints a table of temperatures: each in Celsius and in Fahrenheit, with a word for how it feels.

Build it in three pieces and run after each one.

1. to_f(c): takes Celsius and returns Fahrenheit.
2. feel(c): takes Celsius and returns "cold", "mild" or "hot".
3. The loop at the bottom: for each Celsius in a list, call both functions and print one line.

## exercise
Warm-up: Predict first. What does print(to_f(0)) print, with to_f as in the example? Check with python3 -c 'print(0 * 9 / 5 + 32)'.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim temps.py and press [[Enter]], then i.

Piece 1: Type def to_f(c): and press [[Enter]]. On the next line, indented, type return c * 9 / 5 + 32. Press [[Enter]] twice, then at the left edge type print(to_f(100)). Press [[Esc]], type :wq and press [[Enter]]. Run python3 temps.py: it prints 212.0.

Piece 2: Type nvim temps.py and press [[Enter]]. Move above the print line and write def feel(c):. Indent and type if c < 10:, then return "cold" under it. Next type if c > 24:, then return "hot" under it. Last, type return "mild" at the function's indent. Change the last line to print(feel(100)). Save and run it: hot.

Piece 3: Type nvim temps.py and press [[Enter]]. Replace the print line with for c in [0, 18, 30]: and, indented, print(c, to_f(c), feel(c)). Save and run it.

Stretch: Predict first. What does print(feel(10)) print, since 10 is neither under 10 nor over 24? Add the line at the bottom to see, then run it.

```hint
Each return sits on its own line, indented under its if. The final return "mild" is indented once, not twice, so it runs when neither if did.
```
```hint
The table is: 0 32.0 cold, 18 64.4 mild, 30 86.0 hot. feel(10) is mild: both conditions are false.
```

## check
```check
run: python3 temps.py
in: py
expect: 0 32.0 cold
expect: 18 64.4 mild
expect: 30 86.0 hot
```

## answer
After piece 3, the two functions come first and the loop at the bottom.

```file temps.py
def to_f(c):
    return c * 9 / 5 + 32


def feel(c):
    if c < 10:
        return "cold"
    if c > 24:
        return "hot"
    return "mild"


for c in [0, 18, 30]:
    print(c, to_f(c), feel(c))
```

## behind
Three ideas from the week work together. A parameter, c, is a name that exists only inside the function, so the c of the loop and the c of to_f never meet. A return hands a value back, so the call to_f(c) stands for its answer in the print. A function that returns early, like feel, ends at the first return it reaches, so the if lines do not need an else.

```picture
<svg viewBox="0 0 400 112" role="img" aria-label="each c goes into to_f and feel, and print puts the answers on one line">
<g data-step="1"><text class="ink" x="8" y="24">c = 18</text><text class="soft" x="280" y="24">the loop</text></g>
<g data-step="2"><text class="ink" x="8" y="56">to_f(18) 64.4, feel(18) mild</text><text class="soft" x="280" y="56">two answers</text></g>
<g data-step="3"><text class="mark" x="8" y="88">18 64.4 mild</text><text class="soft" x="160" y="88">print</text></g>
</svg>
```

Peek: the same table, from a one-line command.

```peek
python3 -c 'print([c * 9 / 5 + 32 for c in [0, 18, 30]])'
```

## mistakes
- Writing print instead of return inside to_f: the loop then prints the answer once, in the function, and None on its own line.
- Forgetting the indent under def: IndentationError.
- Using c in the function that was meant from the loop: the function only sees its own c, the argument handed in.

## quiz
```quiz
q: What does return do in feel?
a: hands a value back and ends the function
q: Which name holds what the call hands in, the parameter or the argument?
a: the parameter
q: What does feel(18) give?
a: mild
```

## next
Next: data structures, a list of lists and a dictionary of lists.

## checked
- The Python Tutorial, 4.8 Defining Functions, 3.15: https://docs.python.org/3.15/tutorial/controlflow.html#defining-functions
- The Python Tutorial, 4.2 if Statements, 3.15: https://docs.python.org/3.15/tutorial/controlflow.html#if-statements
