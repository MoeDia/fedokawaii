---
id: proj-dues
title: Week 10 project: a tool that guards its key
part: 2
minutes: 25
needs: [security-basics-2]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does os.environ.get("NAME") give when NAME is not set?
a: None
q: Which command makes a file runnable?
a: chmod +x
```

## example
A function is tested before it is written, and the key comes from outside:

```python
import os

parts = [25, 40, 15]
key = os.environ.get("DUES_KEY")
assert sum(parts) == 80
print("key set" if key else "no key")
```
```output
no key
```

## idea
Today there is nothing new. You build one small tool from the week. It adds up what members paid. It is tested first and runs from any folder. It refuses to work without a key, and the key is never written in the code.

Build it in four pieces and run after each one.

1. The test: write test_total.py first, and watch it fail.
2. The function: total.py, until pytest says 2 passed.
3. The tool: dues.py with a shebang and permissions only you hold.
4. The key: it comes from the environment, and a missing key stops the tool.

## exercise
Warm-up: Predict first. You run pytest on a test whose function does not exist yet. Pass or fail, and why? You see it in piece 1.

Real: Press [[Super+Return]]: a terminal opens. Type mkdir -p ~/dojo/dues and press [[Enter]], then cd ~/dojo/dues and [[Enter]].

Piece 1: Type nvim test_total.py and press [[Enter]], then i. Type from total import total and press [[Enter]] three times. Type def test_adds(): and [[Enter]], then assert total([25, 40, 15]) == 80. Save with [[Ctrl+S]] and type :q. Type uvx pytest -q and press [[Enter]]: an error, no module named total.

Piece 2: Type nvim total.py and press [[Enter]], then i. Type def total(parts): and [[Enter]], then return sum(parts). Save and quit. Run uvx pytest -q: 1 passed.

Piece 3: Type nvim dues.py and press [[Enter]], then i. Type the file from the answer. Save and quit. Type chmod 700 dues.py and press [[Enter]], then stat -c %a dues.py: 700.

Piece 4: Type DUES_KEY=abc ./dues.py 25 40 15 and press [[Enter]]: paid 80. Type ./dues.py 25 and press [[Enter]]: no key.

Stretch: A friend writes the key into dues.py and pushes it. Write the two steps she must take, in order. Which step comes first, and why must it?

```hint
The shebang is the first line and nothing comes before it. The key is read with os.environ.get, never typed into the file.
```
```hint
The stretch: make a new key first, since the old one counts as stolen, then read the new one from the environment.
```

## check
```check
run: DUES_KEY=abc ./dues.py 25 40 15 && stat -c %a dues.py
in: dues
expect: paid 80
expect: 700
```

## answer
The test, the function and the tool.

```file test_total.py
from total import total


def test_adds():
    assert total([25, 40, 15]) == 80
```

```file total.py
def total(parts):
    return sum(parts)
```

```file dues.py
#!/usr/bin/env python3
import os
import sys

from total import total

key = os.environ.get("DUES_KEY")
if key is None:
    sys.exit("no key")
print("paid", total([int(a) for a in sys.argv[1:]]))
```

```do
chmod 700 dues.py
```

## behind
Four small habits make a tool you can trust. The test came first, so you saw it fail, then saw it pass: it can tell. The shebang and the execute bit let the system start the file from any folder. The permission 700 keeps everyone else out of it. The key lives in the environment, so the code can be shared and the secret stays with you. No single habit is hard; the work is doing all four every time.

```picture
<svg viewBox="0 0 400 112" role="img" aria-label="a test, a function, a tool with permissions, a key from the environment">
<g data-step="1"><text class="ink" x="8" y="24">test_total.py fails</text><text class="soft" x="280" y="24">test first</text></g>
<g data-step="2"><text class="ink" x="8" y="56">total.py: 1 passed</text><text class="soft" x="280" y="56">the function</text></g>
<g data-step="3"><text class="mark" x="8" y="88">dues.py 700, DUES_KEY</text><text class="soft" x="220" y="88">the tool</text></g>
</svg>
```

Peek: the permission as letters.

```peek
stat -c %A ~/dojo/dues/dues.py
```

## mistakes
- Writing total.py before the test: you never see the test fail, so you cannot tell it works.
- Typing a real key in front of a command: the shell keeps it in its history. Use a throw-away value while learning.
- Putting a line before the shebang: the system no longer finds the program.

## quiz
```quiz
q: Which line makes dues.py start without typing python3?
a: the shebang
q: What does 700 let others do?
a: nothing
q: Where does the key live?
a: in the environment
```

## next
Next: reading documentation, how to find the answer yourself.

## checked
- pytest documentation (get started), 9.2.0: https://docs.pytest.org/en/stable/getting-started.html
- Linux man-pages (execve(2), interpreter scripts), 6.19: https://man7.org/linux/man-pages/man2/execve.2.html
- The Python Standard Library (os.environ), 3.15: https://docs.python.org/3.15/library/os.html#os.environ
- GNU coreutils manual (chmod invocation), 9.12: https://www.gnu.org/software/coreutils/manual/html_node/chmod-invocation.html
