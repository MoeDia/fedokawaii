---
id: recursion
title: A function that calls itself
part: 2
minutes: 15
needs: [scope]
standard: 2
software: python 3.15
---
## remember
```quiz
q: A name made inside a function: local or global?
a: local
```

## example
A countdown that asks itself for the rest.

```python
def countdown(n):
    if n == 0:
        print("go")
        return
    print(n)
    countdown(n - 1)

countdown(3)
```
```output
3
2
1
go
```

## idea
countdown(3) prints 3, then calls countdown(2). That call prints 2 and calls countdown(1), and so on, until countdown(0) prints go.

```term recursion
a function that calls itself, on a smaller piece of the problem each time
```

```term base case
the call that answers at once, without calling itself; every recursion needs one
```

Each call has its own local n, as in the last lesson. The call for 3 keeps its 3 while the call for 2 runs.

The if n == 0 line is the base case. Without it the calls never stop, and Python ends them with an error at a fixed depth.

Before the base case, every call must make the problem smaller: n - 1 moves toward 0. A call that passes n again goes nowhere.

## exercise
Warm-up: Predict first. What does countdown(2) print? Four lines or three?

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim countdown.py and press [[Enter]], then i: INSERT shows at the bottom. Type the example line by line. After each line ending in a colon, press [[Enter]]: nvim indents the next one. After return, press [[Backspace]] once: four spaces go. After the last line inside the function, press [[Backspace]] once more. Leave an empty line before the last line. Press [[Esc]], type :wq and press [[Enter]]. Type python3 countdown.py and press [[Enter]]. Four lines: 3, 2, 1, go?

Stretch: Break it on purpose. Type nvim countdown.py and press [[Enter]]. Type /n - 1 and press [[Enter]]: the cursor is on the n of n - 1. Type c$, then n) and press [[Esc]]: the call is now countdown(n). Type :wq and press [[Enter]]. Type python3 countdown.py 2>&1 | tail -n 1 and press [[Enter]]. Read the last line. Put n - 1 back the same way, then :wq.

```hint
The warm-up: countdown(2) prints 2, then 1, then go: three lines. Each call prints its own n before it calls the next.
```
```hint
The stretch ends in RecursionError: maximum recursion depth exceeded. The call passed n again, so n never reached 0 and the base case never ran.
```

## check
```check
run: python3 countdown.py
in: py
expect: 3
expect: 2
expect: 1
expect: go
```

## answer
Each call prints its n and asks for the smaller countdown. The call for 0 prints go and stops.

```file countdown.py
def countdown(n):
    if n == 0:
        print("go")
        return
    print(n)
    countdown(n - 1)

countdown(3)
```

## behind
Python keeps each unfinished call, with its own n, until the call below it returns. When countdown(0) runs, three calls wait for it; then go prints and they finish one by one, upward.

```picture
<svg viewBox="0 0 400 140" role="img" aria-label="calls of countdown wait one above the other, n is 3, 2 and 1; the call for 0 prints go and they return upward">
<g data-step="1"><rect class="line" x="8" y="8" width="176" height="24" rx="2"/><text class="ink" x="16" y="25">countdown(3): prints 3</text></g>
<g data-step="2"><rect class="line" x="8" y="38" width="176" height="24" rx="2"/><text class="ink" x="16" y="55">countdown(2): prints 2</text><rect class="line" x="8" y="68" width="176" height="24" rx="2"/><text class="ink" x="16" y="85">countdown(1): prints 1</text></g>
<g data-step="3"><rect class="mark" x="8" y="98" width="176" height="24" rx="2"/><text class="mark" x="16" y="115">countdown(0): prints go</text><path class="mark" d="M200 110 L200 20"/><text class="soft" x="212" y="70">then each call returns</text></g>
</svg>
```

Peek: Python stops a runaway recursion at a depth it can tell you.

```peek
python3 -c 'import sys; print(sys.getrecursionlimit())'
```

It prints 1000: a thousand calls waiting at once is the most Python allows by default.

## mistakes
- A recursion with no base case: it runs until Python raises RecursionError.
- A call that does not make the problem smaller, such as countdown(n): the base case is never reached.
- Expecting the calls to share one n: each call has its own.

## quiz
```quiz
q: The call that answers without calling itself is the base ...?
a: case
q: countdown(3) is called. How many calls are waiting when countdown(0) runs?
a: 3
q: What error does Python raise when calls never stop?
a: RecursionError
```

## next
Next: sets and tuples, the other ways to hold data.

## checked
- The Python Library (sys.getrecursionlimit), 3.15: https://docs.python.org/3.15/library/sys.html#sys.getrecursionlimit
- The Python Library (RecursionError), 3.15: https://docs.python.org/3.15/library/exceptions.html#RecursionError
- The Python Tutorial (Defining Functions), 3.15: https://docs.python.org/3.15/tutorial/controlflow.html#defining-functions
