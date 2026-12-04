---
id: try-except
title: Try one step, and catch its failure
part: 2
minutes: 12
needs: [errors-exceptions]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Which exception does int("abc") raise?
a: ValueError
```

## example
Three page counts from a reading log, one written in words. The bad one becomes 0, and the run goes on.

```python
for text in ["220", "two hundred", "96"]:
    try:
        pages = int(text)
    except ValueError:
        pages = 0
    print(text, "->", pages)
```
```output
220 -> 220
two hundred -> 0
96 -> 96
```

## idea
Some failures are normal. A file may not be there yet; a line of text may not be a number. For those, you catch the exception instead of stopping.

```term try
runs its block; if an exception rises in it, the rest of the block is skipped
```

```term except
except NAME: the block that runs instead, when an exception of that name rises in the try
```

In the example, int("two hundred") raises ValueError. Python jumps to the except block, so pages is 0. The loop goes on with the next text.

Always name the exception you expect. A bare except, with no name, catches every exception, typos included. Then a NameError looks like a missing file, and you hunt the wrong bug.

Use try where failure is part of normal life, not to hide mistakes. A wrong value from your own code still deserves its traceback.

## exercise
Warm-up: Predict first. Which lines does this print, in which order?

```text
try:
    print("a")
    n = int("x")
    print("b")
except ValueError:
    print("c")
print("d")
```

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type cat notes.txt and press [[Enter]]: one, two, three (else see the answer). Type nvim safe.py and press [[Enter]], then i. Type def load(path): and press [[Enter]]. Type try: and press [[Enter]]. Type with open(path) as f: and press [[Enter]]. Type return f.readline().strip() and press [[Enter]]. Press [[Backspace]] until the cursor is under the t of try. Type except FileNotFoundError: and press [[Enter]]. Type return "missing" and press [[Enter]] twice. Press [[Backspace]] until the cursor is at the left edge. Type print(load("notes.txt")) and press [[Enter]]. Type print(load("nothing.txt")). Press [[Esc]], type :wq and press [[Enter]]. Type python3 safe.py and press [[Enter]]: one, then missing.

Stretch: Find the bug. In safe.py, open(path) becomes open(pth), and except FileNotFoundError: a bare except:. Both lines print missing. Why? Put safe.py back. Then explain it in your own words: type nvim ~/notes/explain-try.md and press [[Enter]], then i. Write what try and except do, and why you name the exception. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
In the warm-up, follow the run line by line and stop where int fails. In the stretch, ask which exception open(pth) raises first.
```
```hint
The warm-up: a, c, d; b is skipped. The stretch: pth is unknown, so NameError rises, and the bare except catches it as if the file were missing. except FileNotFoundError lets the NameError through, with its traceback. Your note says: try runs a step; except catches the named exception and the run goes on; a bare except hides typos, so name it.
```

## check
```check
run: python3 safe.py
in: py
expect: one
expect: missing
```

## answer
notes.txt comes from day 43. If it is not there, make it again with printf.

```do
printf 'one\ntwo\nthree\n' > notes.txt
```

```file safe.py
def load(path):
    try:
        with open(path) as f:
            return f.readline().strip()
    except FileNotFoundError:
        return "missing"


print(load("notes.txt"))
print(load("nothing.txt"))
```

## behind
When an exception rises inside a try, Python reads the except lines below it, top to bottom. The first whose name fits runs, and the exception is done. If none fits, it rises on to the caller, as before, and may end in a traceback. except ValueError as e also gives the exception a name, e, to read its message.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="an exception rises in the try block; the except whose name fits catches it; one that does not fit lets it rise on">
<g data-step="1"><rect class="line" x="8" y="12" width="176" height="28" rx="2"/><text class="ink" x="20" y="31">try: int("x")</text><text class="mark" x="200" y="31">ValueError</text></g>
<g data-step="2"><path class="mark" d="M96 40 V72"/><rect class="mark" x="8" y="72" width="176" height="28" rx="2"/><text class="mark" x="20" y="91">except ValueError</text><text class="soft" x="8" y="116">fits: caught, run goes on</text></g>
<g data-step="3"><rect class="line" x="216" y="72" width="176" height="28" rx="2"/><text class="soft" x="228" y="91">except KeyError</text><text class="soft" x="232" y="116">does not fit: rises on</text></g>
</svg>
```

Peek: an exception caught, its message read through e.

```peek
python3 -c $'try:\n    int("abc")\nexcept ValueError as e:\n    print("caught:", e)'
```

## mistakes
- A bare except: it hides every mistake, typos included.
- Wrapping a whole program in one try: catch only the one step that can fail.
- Expecting the lines after the failing one in the try block to run: they are skipped.

## quiz
```quiz
q: Which block runs when an exception of its name rises in the try?
a: except
q: Do the lines after the failing one in a try block run?
a: no
q: In the stretch, which exception did the bare except hide?
a: NameError
```

## next
Next: a small project of your own, using everything so far.

## checked
- The Python Tutorial (Errors and Exceptions, Handling Exceptions), 3.15: https://docs.python.org/3.15/tutorial/errors.html#handling-exceptions
- The Python Language Reference (The try statement), 3.15: https://docs.python.org/3.15/reference/compound_stmts.html#the-try-statement
