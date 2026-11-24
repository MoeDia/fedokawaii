---
id: tests-pytest
title: pytest runs your tests for you
part: 2
minutes: 15
needs: [tests-first]
standard: 2
software: pytest 9.2
---
## remember
```quiz
q: What does Python raise when an assert's condition is false?
a: AssertionError
```

## example
Two tests for yesterday's total, in a file named test_total.py; the second is wrong on purpose. pytest runs both. The sed only cuts the time off its last line.

```file total.py
def total(numbers):
    result = 0
    for n in numbers:
        result = result + n
    return result
```
```file test_total.py
from total import total


def test_adds():
    assert total([25, 40, 15]) == 80


def test_empty():
    assert total([]) == 1
```
```bash
uvx pytest -q --tb=no | tail -n 2 | sed 's/ in .*//'
```
```output
FAILED test_total.py::test_empty - assert 0 == 1
1 failed, 1 passed
```

## idea
A test file of plain asserts stops at its first false one. The rest never run.

```term pytest
a Python tool that finds the test functions in a folder, runs each one, and reports every result
```

pytest reads the files whose names start with test_, like test_total.py, or end in _test.py. In them it calls every function whose name starts with test.

```term test function
a function whose name starts with test; pytest calls it, and it passes unless something raises
```

Inside, you write plain asserts. When one is false, pytest shows both sides: assert 0 == 1, what total gave and what you wanted. Then it goes on with the next test.

The report: a dot for each pass, an F for each fail. A FAILED line names each failed test. The last line counts them.

uvx pytest -q starts it; -q keeps the report quiet. In the example, --tb=no drops the details, and tail keeps the last two lines.

```term uvx
runs a Python tool without installing it: the first run downloads it, later runs reuse that copy
```

## exercise
Warm-up: Predict first. ~/dojo/test holds test.py from yesterday. Does pytest run it? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/test and press [[Enter]]. Type uvx pytest -q and press [[Enter]]. The first time, uvx downloads pytest and says Installed, then a count of packages. Then: no tests ran.

Real: Type nvim test_total.py and press [[Enter]], then i. Type from total import total and press [[Enter]] three times. Type def test_adds(): and press [[Enter]]: nvim indents. Type assert total([1, 2, 3]) == 6 and press [[Enter]] three times, then [[Backspace]] until the cursor is at the start of the line. Type def test_empty(): and press [[Enter]]. Type assert total([]) == 0. Press [[Esc]], type :wq and press [[Enter]]. Type uvx pytest -q and press [[Enter]]: two dots, then 2 passed.

Now break it on purpose. Type nvim test_total.py and press [[Enter]]. Type G, then $: the cursor is on the last 0. Type r1: it becomes 1. Type :wq and press [[Enter]]. Type uvx pytest -q and press [[Enter]]: .F, then assert 0 == 1, then 1 failed, 1 passed. Open the file again the same way, type G, then $, then r0, then :wq and press [[Enter]]. Type uvx pytest -q and press [[Enter]]: 2 passed.

Stretch: Find the gap. A friend adds to test_total.py def week_adds(): and then, indented, assert total([25, 40, 15]) == 81. pytest still says 2 passed, though 81 is wrong. Why? What one change makes pytest catch it? Only think: change no file.

```hint
In the warm-up, read pytest's naming rule again, letter by letter. In the stretch, ask which functions pytest calls.
```
```hint
The warm-up: no; test.py has no _ after test, so pytest skips it. The stretch: week_adds does not start with test, so pytest never calls it. Named test_week, pytest calls it and says 1 failed, 2 passed.
```

## check
```check
run: uvx pytest -q 2>&1 | tail -1 | cut -d' ' -f1-2
in: test
expect: 2 passed
```

## answer
Two test functions ran and both passed.

```file test_total.py
from total import total


def test_adds():
    assert total([1, 2, 3]) == 6


def test_empty():
    assert total([]) == 0
```

## behind
pytest starts in the folder you give it, or the one you are in. It walks the folders below, all but hidden ones and a few such as venv. It imports each test file and collects its test functions. uvx pytest --collect-only lists them without running one. Before it imports a test file, pytest rewrites its assert lines. That is how a failure shows both sides, 0 and 1, where plain Python shows only AssertionError.

```picture
<svg viewBox="0 0 400 108" role="img" aria-label="pytest skips test.py and total.py, reads test_total.py, and runs its two test functions: a dot and an F">
<g data-step="1"><text class="soft" x="8" y="20">test.py</text><text class="ink" x="8" y="48">test_total.py</text><text class="soft" x="8" y="76">total.py</text></g>
<g data-step="2"><path class="mark" d="M116 43 H156"/><text class="ink" x="164" y="36">test_adds</text><text class="ink" x="164" y="60">test_empty</text></g>
<g data-step="3"><text class="ink" x="272" y="36">.</text><text class="mark" x="272" y="60">F</text><text class="soft" x="8" y="100">only test_ files, only test functions</text></g>
</svg>
```

Peek: one test function in a fresh folder, collected and listed, not run.

```peek
cd "$(mktemp -d)" && printf 'def test_one():\n    assert 1 + 1 == 2\n' > test_peek.py && uvx pytest --collect-only -q -p no:cacheprovider
```

## mistakes
- Naming the file tests.py or check.py: pytest skips it and says no tests ran.
- Running pytest in another folder: it finds that folder's tests, not yours.
- A comparison without assert: the test passes whatever total returns.

## quiz
```quiz
q: Which start of a file's name makes pytest read it, as in test_total.py?
a: test_
q: Which letter does pytest print for a test that failed?
a: F
q: Which command runs pytest once, with a quiet report?
a: uvx pytest -q
```

## next
Next: a program that runs by its own name, from any folder.

## checked
- pytest documentation (get started), 9.2.0: https://docs.pytest.org/en/stable/getting-started.html
- pytest documentation (conventions for Python test discovery), 9.2.0: https://docs.pytest.org/en/stable/explanation/goodpractices.html#conventions-for-python-test-discovery
- pytest documentation (how to write and report assertions), 9.2.0: https://docs.pytest.org/en/stable/how-to/assert.html
- uv documentation (using tools, uvx), 0.13: https://docs.astral.sh/uv/guides/tools/
