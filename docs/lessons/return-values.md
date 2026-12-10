---
id: return-values
title: A function can answer
part: 2
minutes: 12
needs: [reading-tracebacks]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Which line of a traceback do you read first, the first or the last?
a: the last
```

## example
A function that answers. The call is asked, its answer is kept, then used twice:

```python
def double(n):
    return n * 2

x = double(4)
print(x)
print(double(x) + 1)
```
```output
8
17
```

## idea
double prints nothing itself. It hands a value back to the line that called it.

```term return
return VALUE ends the function and hands VALUE back to where it was called
```

So the call double(4) is replaced by its answer, 8. Then x = double(4) keeps that 8 in x.

A call that returns can sit anywhere a value can. Inside print, inside a sum, inside another call: double(x) + 1 is 16 + 1.

return also ends the function at once. Lines below it in the block never run.

print and return are not the same. print shows a value on the screen, and it is gone. return gives the value to the program, which can keep it.

```term None
Python's value for nothing: what a function answers when it never reaches a return
```

A function with no return still answers. It answers None.

## exercise
Warm-up: Predict first. This file runs. What are the two lines it prints?

```text
def half(n):
    print(n / 2)

x = half(10)
print(x)
```

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim area.py and press [[Enter]], then i: insert shows at the bottom. Type def area(width, height): and press [[Enter]]: nvim indents the next line. Type return width * height and press [[Enter]] twice. Press [[Backspace]] until the cursor is at the left edge. Type x = area(3, 4), [[Enter]], print(x), [[Enter]], then print(area(5, 5) + 1). Press [[Esc]], type :wq and press [[Enter]]: on saving, nvim tidies the file, two empty lines after the def. Type python3 area.py and press [[Enter]]. Two lines: 12, then 26?

Stretch: Find the bug. Type nvim area.py and press [[Enter]]: the cursor is where you left it. Type gg, then j, then ^: the cursor is on the r of return. Type dw: return and its space are cut. Type i, then print( and press [[Esc]]. Type A, then ) and press [[Esc]]. The line reads print(width * height). Type :wq, [[Enter]], then python3 area.py, [[Enter]]. Read the last line of the traceback. Why can None not be added to 1? To put return back: nvim area.py, [[Enter]], press u until the line reads return width * height, then :wq.

```hint
In the warm-up, half shows 5.0 itself. Then ask: what does half hand back to x?
```
```hint
The warm-up prints 5.0, then None: half never reaches a return. The stretch prints 12, None and 25, then ends in TypeError: unsupported operand type(s) for +: 'NoneType' and 'int'. area printed each number and answered None.
```

## check
```check
run: python3 area.py
in: py
expect: 12
expect: 26
```

## answer
area(5, 5) is 25, and the call sits inside a sum like any value.

```file area.py
def area(width, height):
    return width * height

x = area(3, 4)
print(x)
print(area(5, 5) + 1)
```

## behind
A call is a question with a blank for its answer. Python runs the block, and return fills the blank with a value. The rest of the line then goes on with that value, as if you had typed it there.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="the call double(4) runs the block, return 8 goes back, and the call is replaced by 8">
<g data-step="1"><text class="soft" x="16" y="20">def double(n):</text><text class="ink" x="32" y="40">return n * 2</text><text class="ink" x="16" y="88">x = </text><rect class="line" x="52" y="74" width="88" height="20" rx="2"/><text class="ink" x="58" y="88">double(4)</text></g>
<g data-step="2"><path class="mark" d="M140 84 H220 V16 H136"/><text class="mark" x="240" y="20">4 goes in as n</text></g>
<g data-step="3"><path class="mark" d="M132 36 H180 V64 H120 V74"/><text class="mark" x="240" y="52">8 comes back</text><text class="mark" x="16" y="114">x = 8</text><text class="mark" x="240" y="114">becomes the answer</text></g>
</svg>
```

Peek: what a call with no return answers.

```peek
python3 -c $'def f():\n    x = 1\nprint(f())'
```

It prints None: f ran its line, then handed back nothing.

## mistakes
- Using print where return is meant: the screen shows it, the program gets None.
- Writing lines under return in the block: they never run.
- Calling without keeping the answer: area(3, 4) alone works out 12 and drops it.

## quiz
```quiz
q: What does a function answer when it never reaches a return?
a: None
q: def double(n) returns n * 2. What does double(3) + 1 work out to?
a: 7
q: Which word hands a value back to the caller?
a: return
```

## next
Next: scope, why a name made inside a function is gone when it ends.

## checked
- The Python Tutorial (Defining Functions), 3.15: https://docs.python.org/3.15/tutorial/controlflow.html#defining-functions
- The Python Language Reference (The return statement), 3.15: https://docs.python.org/3.15/reference/simple_stmts.html#the-return-statement
