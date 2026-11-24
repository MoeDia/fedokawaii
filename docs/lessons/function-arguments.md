---
id: function-arguments
title: Arguments give a function something to use
part: 2
minutes: 12
needs: [functions]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What do you type to call a function named tea?
a: tea()
```

## example
One function, two people:

```python
def hello(name):
    print("hello", name)

hello("Aiko")
hello("Ren")
```
```output
hello Aiko
hello Ren
```

## idea
Yesterday's tea() did the same work every time. Today the brackets hold something.

```term parameter
a name between a def's brackets; inside the block it holds what the call handed in
```

```term argument
a value between a call's brackets; it goes to the parameter in the same place
```

hello("Aiko") runs the block with name holding "Aiko". The next call runs it again with "Ren". One block, two results.

The commands you know work the same way. In mkdir trips, mkdir is the work and trips is its argument.

A function can take more than one, with commas between them: def shout(text, times). The arguments are matched in order: the first goes to the first parameter, the second to the second. Give too few, and Python stops at once with an error that names the one missing.

## exercise
Warm-up: Predict first. With the example's hello, what does hello("Aiko Ren") print, and is it one line or two? Write your guess down; the second hint tells.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim repeat.py and press [[Enter]], then i. Define a function shout that takes two parameters, text and times. Its block is a for loop over range(times) that prints text. Press [[Enter]] twice, then [[Backspace]] until the cursor is at the left edge. Call shout("go", 3) and on the next line shout("stop", 1). Press [[Esc]], type :wq and press [[Enter]]. Type python3 repeat.py and press [[Enter]]. Four lines?

Stretch: Two bugs, one at a time. Change the last call to shout("stop") and run it: go prints three times, then an error. Read its last line. Then make it shout(1, "stop"): the same kind of error, another message. Which one tells you the name of what is missing? Put the call back to shout("stop", 1). Last, in your own words: parameter or argument, which is which? Write two sentences in the file ~/notes/arguments.txt: use nvim as before.

```hint
Two parameters, two levels of indent: the loop inside the def, the print inside the loop.
```
```hint
The warm-up is one line, hello Aiko Ren: one string, one argument. shout("stop") ends in TypeError: shout() missing 1 required positional argument: 'times'. shout(1, "stop") ends in TypeError: 'str' object cannot be interpreted as an integer. Only the first names what is missing: times. Your own words should say: a parameter is the name in def's brackets; an argument is the value in the call; they match by place; inside the block the parameter holds the argument.
```

## check
```check
run: python3 repeat.py
in: py
expect: go
expect: go
expect: go
expect: stop
```

## answer
The first argument goes to text, the second to times.

```file repeat.py
def shout(text, times):
    for i in range(times):
        print(text)

shout("go", 3)
shout("stop", 1)
```

## behind
A call first does an assignment for each parameter: text = "go", times = 3. Then the block runs. When it ends, those two names are gone again; the next call makes them afresh.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="shout(&quot;go&quot;, 3): the first argument goes to text, the second to times">
<g data-step="1"><text class="ink" x="8" y="28">shout(</text><rect class="line" x="62" y="12" width="56" height="24" rx="2"/><text class="ink" x="90" y="29" text-anchor="middle">"go"</text><text class="ink" x="124" y="28">,</text><rect class="line" x="136" y="12" width="32" height="24" rx="2"/><text class="ink" x="152" y="29" text-anchor="middle">3</text><text class="ink" x="172" y="28">)</text></g>
<g data-step="2"><line class="mark" x1="90" y1="36" x2="90" y2="76"/><line class="mark" x1="152" y1="36" x2="200" y2="76"/></g>
<g data-step="3"><rect class="mark" x="40" y="76" width="100" height="28" rx="2"/><text class="mark" x="90" y="95" text-anchor="middle">text = "go"</text><rect class="mark" x="160" y="76" width="96" height="28" rx="2"/><text class="mark" x="208" y="95" text-anchor="middle">times = 3</text></g>
</svg>
```

Peek inside: __code__ is the work a def made, and co_varnames lists the names its block uses, the parameters first. Here the loop's i comes after them.

```peek
python3 -c $'def shout(text, times):\n    for i in range(times):\n        print(text)\nprint(shout.__code__.co_varnames)'
```

## mistakes
- Arguments in the wrong order: they go by place, not by what they mean.
- One argument too few: TypeError, and it names the missing parameter.
- Quotes around a name you meant to pass: hello("name") prints the word name.

## quiz
```quiz
q: In def hello(name), what is name called?
a: parameter
q: In hello("Ren"), what is "Ren" called?
a: argument
q: def f(a, b) is called as f(1, 2). What does b hold?
a: 2
```

## next
Next: a traceback, the lines Python prints when it stops, read from the bottom up.

## checked
- The Python Tutorial (Defining Functions), 3.15: https://docs.python.org/3.15/tutorial/controlflow.html#defining-functions
- The Python Glossary (argument, parameter), 3.15: https://docs.python.org/3.15/glossary.html#term-parameter
