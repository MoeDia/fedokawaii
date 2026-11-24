---
id: tests-first
title: A test before the code
part: 2
minutes: 15
needs: [git-remote]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Which word ends a function and hands a value back to where it was called?
a: return
```

## example
The minutes you read this week, added up, and two lines that say what the sum must be.

```python
def total(numbers):
    result = 0
    for n in numbers:
        result = result + n
    return result


assert total([25, 40, 15]) == 80
assert total([]) == 0
print("ok")
```
```output
ok
```

## idea
Each assert line is a claim about total. Both claims are true, so Python goes on and prints ok.

```term assert
assert CONDITION does nothing when it is true; when false, it stops the program with AssertionError
```

Claims like these, kept in a file, make a test file.

```term test file
a program that runs your code on answers you know, and stops loudly when one comes out wrong
```

Write the test before the function.

```term test first
writing the test before the code, so you watch it fail before you make it pass
```

Run it then, and it fails: total does not exist yet. That failure is proof. A test that can never fail checks nothing. Then write the code and run the test again: ok.

The test lives in test.py, the function in total.py, side by side in one folder. The first line of test.py joins them.

```term import
from MOD import NAME loads MOD.py from the running file's folder, or a package, and gives you NAME
```

So from total import total takes the function total out of total.py. Without total.py, Python stops at that line: ModuleNotFoundError: No module named 'total'.

The test stays after that. Change total next month, run test.py, and you know at once if you broke it.

## exercise
Warm-up: Predict first. What does python3 -c 'assert 2 + 2 == 5; print("yes")' show? Press [[Super+Return]]: a terminal opens. Type that line and press [[Enter]]: a Traceback, ending in AssertionError, and no yes. Type it again with 4 instead of 5 and press [[Enter]]: yes.

Real: Type mkdir -p ~/dojo/test and press [[Enter]], then cd ~/dojo/test and [[Enter]]. Type nvim test.py and press [[Enter]], then i. Type from total import total and press [[Enter]] twice. Type assert total([1, 2, 3]) == 6 and press [[Enter]]. Type assert total([]) == 0 and press [[Enter]]. Type print("ok"). Press [[Esc]], type :wq and press [[Enter]]. Type python3 test.py and press [[Enter]]: No module named 'total'. Good: the test fails first. Type nvim total.py and press [[Enter]], then i. Type the example's first five lines, with [[Enter]] after each; nvim indents after a colon, so type no spaces. Before return, press [[Backspace]] until the cursor sits under the f of for. Press [[Esc]], type :wq and press [[Enter]]. Type python3 test.py and press [[Enter]]: ok.

Stretch: Find the gap. A friend writes total as def total(numbers): return len(numbers) * 2. Work it out in your head: does your test.py still print ok? Then write one more assert line that catches the friend's total.

```hint
In the warm-up, assert stops the program before print runs. In the stretch, work out len([1, 2, 3]) * 2 and len([]) * 2 by hand.
```
```hint
The warm-up: AssertionError with 5, yes with 4. The stretch: 6 and 0, so ok: the test passes a wrong total. assert total([10]) == 10 catches it, since the friend's gives 2.
```

## check
```check
run: python3 test.py
in: test
expect: ok
```

## answer
Both asserts hold, so the last line runs and prints ok.

```file total.py
def total(numbers):
    result = 0
    for n in numbers:
        result = result + n
    return result
```

```file test.py
from total import total

assert total([1, 2, 3]) == 6
assert total([]) == 0
print("ok")
```

## behind
assert belongs to Python's own grammar, like return; it is not a function. A comma adds a message: assert total([]) == 0, "empty is 0" shows that text after AssertionError. Python started with -O skips every assert. So asserts check your own code, in tests; they never guard what a user types.

```picture
<svg viewBox="0 0 400 96" role="img" aria-label="test first: write the test, watch it fail, write the code, watch it pass">
<g data-step="1"><rect class="line" x="8" y="20" width="84" height="40" rx="2"/><text class="ink" x="50" y="44" text-anchor="middle">test.py</text></g>
<g data-step="2"><path class="line" d="M92 40 H108"/><rect class="line" x="108" y="20" width="84" height="40" rx="2"/><text class="mark" x="150" y="44" text-anchor="middle">fails</text></g>
<g data-step="3"><path class="line" d="M192 40 H208"/><rect class="line" x="208" y="20" width="84" height="40" rx="2"/><text class="ink" x="250" y="44" text-anchor="middle">total.py</text></g>
<g data-step="4"><path class="line" d="M292 40 H308"/><rect class="line" x="308" y="20" width="84" height="40" rx="2"/><text class="ink" x="350" y="44" text-anchor="middle">ok</text><text class="soft" x="200" y="84" text-anchor="middle">the failure first proves the test can fail</text></g>
</svg>
```

Peek: a false assert, run by Python with -O. It is skipped, and the print runs.

```peek
python3 -O -c 'assert 1 + 1 == 3; print("skipped")'
```

## mistakes
- Writing the code first and the test after: you never see the test fail, so you never know it can.
- Writing total([]) == 0 without assert: Python works it out and throws the answer away.
- Checking what a user typed with assert: python3 -O removes the check.

## quiz
```quiz
q: What does Python raise when an assert's condition is false?
a: AssertionError
q: Which line takes the function total out of total.py?
a: from total import total
q: What should a new test do before you write the code?
a: fail
```

## next
Next: pytest, a tool that finds every test and runs it for you.

## checked
- The Python Language Reference (the assert statement), 3.15: https://docs.python.org/3.15/reference/simple_stmts.html#the-assert-statement
- The Python Language Reference (the import statement), 3.15: https://docs.python.org/3.15/reference/simple_stmts.html#the-import-statement
- Python Setup and Usage (command line, -O), 3.15: https://docs.python.org/3.15/using/cmdline.html#cmdoption-O
