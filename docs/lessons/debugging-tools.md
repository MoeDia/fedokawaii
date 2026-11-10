---
id: debugging-tools
title: The debugger is a door into the program
part: 2
minutes: 15
needs: [debugging-bisect]
standard: 2
software: python 3.15
---
## remember
```quiz
q: A value is already wrong in the middle of the program. Is the bug above or below?
a: above
```

## example
The minutes you read this week, added up. You expected 80.

```python
minutes = [25, 40, 15]
for m in minutes:
    total = 0
    total = total + m
print(total)
```
```output
15
```

## idea
A print shows only what you thought to ask for. The debugger lets you stop the program and ask anything.

```term debugger
a program that runs another, stops it where you say, and shows its variables
```

Python's own debugger is called pdb. Write breakpoint() on its own line where you want to stop.

```term breakpoint
a place where the debugger stops the program before that line runs
```

The program stops there and shows (Pdb), the debugger's prompt. Four commands do most of the work. p name prints a value. n runs the next line. c continues to the next stop, or to the end. q quits; pdb asks Quitting pdb will kill the process. Quit anyway? [y/n], and y ends the program.

Put breakpoint() at the end of the loop, then type p m, total at each stop. The pairs read (25, 25), then (40, 40). total never grows: line 3 sets it back to 0 every round. It belongs above the loop.

## exercise
Warm-up: Predict first. You run python3 -c 'x = 5; breakpoint(); print(x)', then type p x * 2 and c at the (Pdb) prompt. What do you see? Press [[Super+Return]]: a terminal opens. Type that line and press [[Enter]]. At (Pdb), type p x * 2 and press [[Enter]], then c and [[Enter]].

Real: Type cd ~/dojo/py and press [[Enter]]. Type nvim week.py and press [[Enter]], then i. Type the example's first four lines; nvim indents after the colon, so type no spaces. Press [[Enter]] and type breakpoint(): the kept indent puts it in the loop. Press [[Enter]], then [[Backspace]] until the cursor is at the start of the line, and type print(total). Press [[Esc]], type :wq and press [[Enter]]. Type python3 week.py and press [[Enter]]. At (Pdb), type p m, total and press [[Enter]]. Type c and [[Enter]], then p m, total and [[Enter]] again. Type q, [[Enter]], then y and [[Enter]]. Open week.py again. Fix it: type gg, j, j, dd: total = 0 is gone. Type gg, A, [[Enter]], total = 0 and [[Esc]]: it is back, above the loop. Type j, j, j, dd: breakpoint() is gone. Type :wq and press [[Enter]], then python3 week.py and [[Enter]]: 80.

Stretch: Think it through. Your fixed week.py, with breakpoint() put back at the end of the loop. You type c at every stop. How many times does the program stop, and what is total at the last stop? Why must breakpoint() be gone for the check?

```hint
In the warm-up, p works on any Python calculation, not only a name. In the real one, after the first c, compare the two pairs: if total equals m, it was set back. In the stretch, count the rounds of the loop.
```
```hint
The warm-up shows 10, then the program's own 5. The stretch: 3 stops, one a round, and total is 80 at the last. The check has no keyboard: pdb reads nothing and stops the program.
```

## check
```check
run: python3 week.py
in: py
expect: 80
```

## answer
total = 0 runs once, before the loop; then every round adds to it.

```file week.py
minutes = [25, 40, 15]
total = 0
for m in minutes:
    total = total + m
print(total)
```

## behind
pdb can also run a whole program from its first line: python3 -m pdb week.py. Then l lists the lines around you, and b 4 sets a breakpoint at line 4 without changing the file. C programs are debugged with gdb, on day 107.

```picture
<svg viewBox="0 0 400 108" role="img" aria-label="the loop runs three rounds; at each stop total equals m, so total is set back to 0 every round">
<g data-step="1"><text class="soft" x="8" y="16">for m in minutes:</text><text class="soft" x="24" y="36">total = 0</text><text class="soft" x="24" y="56">total = total + m</text><text class="soft" x="24" y="76">breakpoint()</text></g>
<g data-step="2"><path class="mark" d="M136 71 H200"/><text class="mark" x="208" y="56">stop 1: (25, 25)</text><text class="mark" x="208" y="76">stop 2: (40, 40)</text><text class="mark" x="208" y="96">stop 3: (15, 15)</text></g>
<g data-step="3"><path class="mark" d="M24 31 H100"/><text class="soft" x="8" y="96">total never grows</text></g>
</svg>
```

Peek: the debugger with its commands on the input, one per line. Each (Pdb) is a prompt, followed by what came back.

```peek
printf 'p 6 * 7\nc\n' | python3 -c 'breakpoint()'
```

## mistakes
- Leaving breakpoint() in the file: the program stops for every user, every run.
- Typing q and waiting: pdb asks Quit anyway? [y/n] first.
- Asking p for a name before its line has run: pdb answers with a NameError.

## quiz
```quiz
q: Which one-letter pdb command runs the program on to the next stop?
a: c
q: Which line do you write where the program should stop?
a: breakpoint()
q: Which pdb command prints the value of total?
a: p total
```

## next
Next: all the habits of debugging on one program.

## checked
- The Python Standard Library (pdb, breakpoint), 3.15: https://docs.python.org/3.15/library/pdb.html
- The Python Standard Library (built-in functions: breakpoint), 3.15: https://docs.python.org/3.15/library/functions.html#breakpoint
