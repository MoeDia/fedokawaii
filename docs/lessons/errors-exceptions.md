---
id: errors-exceptions
title: A failure has a name
part: 2
minutes: 12
needs: [paths-in-code]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does print(Path("a") / "b.txt") show?
a: a/b.txt
```

## example
A page count written in words, not digits. The run keeps only the last line Python prints. Base 10 means ordinary digits, 0 to 9.

```file count.py
pages = int("two hundred")
```
```bash
python3 count.py 2>&1 | tail -n 1
```
```output
ValueError: invalid literal for int() with base 10: 'two hundred'
```

## idea
When Python cannot go on, it raises an exception.

```term exception
what Python raises when a step cannot go on: a name for the kind of failure, and a message
```

The name comes first on the traceback's last line. Each name means one kind of failure:

- NameError: a name Python does not know.
- TypeError: the wrong kind of value, such as "pages: " + 220.
- ValueError: the right kind, a wrong value, such as int("two hundred").
- FileNotFoundError: no file at that path.
- ZeroDivisionError: a division by zero.

Your own code can raise one too.

```term raise
stops the function at once with an exception you name: raise ValueError("why")
```

Raise when a value makes no sense, such as a book of zero pages. Carrying on would only spread the bad value further. Pick the name that fits, and write a message that says what was wrong.

## exercise
Warm-up: Predict first. Which name ends each? 10 / 0, then int("12a"), then open("nothing.txt"), then "pages: " + 220.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim pages.py and press [[Enter]], then i. Type def set_pages(n): and press [[Enter]]. Type if n < 1: and press [[Enter]]. Type raise ValueError(f"pages must be 1 or more, not {n}") and press [[Enter]]. nvim often moves back by itself after a raise or return. If the cursor is not under the i of if, press [[Backspace]] until it is. Type return n and press [[Enter]] twice. If the cursor is not at the left edge, press [[Backspace]] until it is. Type print(set_pages(220)) and press [[Enter]]. Type print(set_pages(0)). Press [[Esc]], type :wq and press [[Enter]]. Type python3 pages.py and press [[Enter]]: 220, then a traceback. Type python3 pages.py 2>&1 | tail -n 1 and press [[Enter]]: only the ValueError line.

Stretch: Find the bug. The last line becomes print(set_pages("300")), quotes included. Which name ends the run, and why not ValueError? Then fill in: refuse more than 5000 pages too. Which two lines go after the first raise?

```hint
In the warm-up, ask for each: a wrong kind of value, or a wrong value of the right kind? In the stretch, look at what < compares.
```
```hint
The warm-up: ZeroDivisionError, ValueError, FileNotFoundError, TypeError. The stretch: TypeError, text compared with a number. The lines: if n > 5000: and, under it, raise ValueError(f"pages must be 5000 or fewer, not {n}").
```

## check
```check
run: python3 pages.py 2>&1 | tail -n 1
in: py
expect: ValueError: pages must be 1 or more, not 0
```

## answer
The program printed 220, then stopped at the raise. Only the last line is kept here.

```file pages.py
def set_pages(n):
    if n < 1:
        raise ValueError(f"pages must be 1 or more, not {n}")
    return n


print(set_pages(220))
print(set_pages(0))
```

## behind
An exception is a value, like a number or a text. raise throws it up out of the function. Python looks at the caller first.

```term caller
the line that called a function, and waits for its answer
```

Then at the caller's caller. Nobody here catches it, so it reaches the top, and Python prints the traceback and stops. The next lesson catches it on the way.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="the exception rises from set_pages to the line that called it, then to the top, where Python prints it and stops">
<g data-step="1"><rect class="line" x="8" y="80" width="176" height="28" rx="2"/><text class="ink" x="20" y="99">set_pages(0): raise</text></g>
<g data-step="2"><path class="mark" d="M96 80 V60"/><rect class="line" x="8" y="32" width="176" height="28" rx="2"/><text class="ink" x="20" y="51">print(set_pages(0))</text></g>
<g data-step="3"><path class="mark" d="M184 46 H216"/><rect class="mark" x="216" y="32" width="176" height="28" rx="2"/><text class="mark" x="228" y="51">traceback, stop</text><text class="soft" x="216" y="80">nobody caught it</text></g>
</svg>
```

Peek: an exception is a value with a name and a message.

```peek
python3 -c 'e = ValueError("pages must be 1 or more"); print(type(e).__name__, "|", e)'
```

## mistakes
- Reading only the message: the name before it says which kind of failure.
- Raising without a message: whoever reads it learns nothing.
- Carrying on with a value that makes no sense, instead of raising.

## quiz
```quiz
q: Which exception does int("abc") raise?
a: ValueError
q: Which exception does "pages: " + 220 raise?
a: TypeError
q: Which word stops a function with an exception you name?
a: raise
```

## next
Next: try and except, catching a failure you expected and carrying on.

## checked
- The Python Tutorial (Errors and Exceptions), 3.15: https://docs.python.org/3.15/tutorial/errors.html
- The Python Standard Library (Built-in Exceptions), 3.15: https://docs.python.org/3.15/library/exceptions.html
