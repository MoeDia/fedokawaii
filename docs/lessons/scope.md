---
id: scope
title: A name lives in a place
part: 2
minutes: 12
needs: [return-values]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does a function answer when it never reaches a return?
a: None
```

## example
Two names called total: one at the top of the file, one inside a function.

```python
total = 100

def count_books():
    total = 0
    for book in ["Dune", "Kokoro", "Emma"]:
        total = total + 1
    return total

print(count_books())
print(total)
```
```output
3
100
```

## idea
The function counted to 3, and the total at the top still holds 100. They are two names that happen to share a spelling.

```term scope
the part of a program where a name can be used
```

```term local name
a name made inside a function; it lives only while that call runs, then it is gone
```

```term global name
a name made at the top level of a file, outside every function; the whole file can read it
```

total = 0 inside count_books makes a new local name. It does not touch the global one.

So two functions can both use total, or book, and never disturb each other. Each call starts with fresh local names.

A function can read a global name. But a function that changes names outside itself is hard to follow. The clean way out of a function is return.

## exercise
Warm-up: Predict first. This file runs. What are its two lines?

```text
name = "Aiko"

def greet():
    name = "Ren"
    print(name)

greet()
print(name)
```

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim scope.py and press [[Enter]], then i: insert shows at the bottom. Type the example line by line. After each line ending in a colon, press [[Enter]]: nvim indents the next one. After the line inside for, press [[Backspace]] once: four spaces go. After return total, nvim steps out by itself. Leave an empty line before def and before the first print. Press [[Esc]], type :wq and press [[Enter]]: on saving, nvim tidies the empty lines. Type python3 scope.py and press [[Enter]]. Two lines: 3, then 100?

Stretch: Find the bug. Type nvim scope.py and press [[Enter]]. Type G, then $, then b: the cursor is on the t of the last line's total. Type cw, then secret and press [[Esc]]. The line is now print(secret). Type :wq, [[Enter]], then python3 scope.py, [[Enter]]. Read the last line of the traceback. Do it again with book in place of secret: G, $, b, cw. The loop made book; why does Python still not know it? Put total back the same way, then :wq.

```hint
Inside greet, name = "Ren" makes a new local name. Which name does the last line read?
```
```hint
The warm-up prints Ren, then Aiko. The stretch ends in NameError: name 'secret' is not defined, and book gives the same NameError (ignore its guess, bool): book was a local name of count_books, gone when the call ended.
```

## check
```check
run: python3 scope.py
in: py
expect: 3
expect: 100
```

## answer
The total inside count_books is a local name, apart from the global total.

```file scope.py
total = 100

def count_books():
    total = 0
    for book in ["Dune", "Kokoro", "Emma"]:
        total = total + 1
    return total

print(count_books())
print(total)
```

## behind
Each call gets its own fresh table of names. A name is looked up in the call's table first. If it is not there, Python looks in the file's global table. When the call returns, its table is thrown away, with every local name in it.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="the global table holds total 100; a call of count_books gets its own table with total and book, thrown away when the call returns">
<g data-step="1"><rect class="line" x="8" y="24" width="160" height="72" rx="2"/><text class="soft" x="16" y="18">the file: global</text><text class="ink" x="20" y="48">total  100</text></g>
<g data-step="2"><rect class="mark" x="216" y="24" width="176" height="72" rx="2"/><text class="mark" x="224" y="18">count_books(): local</text><text class="ink" x="228" y="48">total  3</text><text class="ink" x="228" y="70">book   "Emma"</text></g>
<g data-step="3"><path class="mark" d="M216 96 L392 24"/><text class="mark" x="216" y="114">after return 3: gone</text><text class="ink" x="20" y="72">total  still 100</text></g>
</svg>
```

Peek: Python lists a call's own table with locals().

```peek
python3 -c $'def f(n):\n    twice = n * 2\n    print(locals())\nf(4)'
```

It prints {'n': 4, 'twice': 8}: the parameter is a local name too.

## mistakes
- Expecting a name made in a function to exist after it: return it instead.
- Thinking total = 0 inside a function resets the global total: it makes a new local one.
- Reading a local name from another function: each call has its own.

## quiz
```quiz
q: A name made inside a function: local or global?
a: local
q: A global total holds 100. A function sets total = 0. What does the global total hold after the call?
a: 100
q: What is the clean way to get a value out of a function?
a: return
```

## next
Next: sets and tuples, the other ways to hold data.

## checked
- The Python Tutorial (Python Scopes and Namespaces), 3.15: https://docs.python.org/3.15/tutorial/classes.html#python-scopes-and-namespaces
- The Python Language Reference (Naming and binding), 3.15: https://docs.python.org/3.15/reference/executionmodel.html#naming-and-binding
- The Python Standard Library (locals), 3.15: https://docs.python.org/3.15/library/functions.html#locals
