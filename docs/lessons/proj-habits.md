---
id: proj-habits
title: The habit tracker and its .gitignore
part: 2
minutes: 25
needs: [proj-site]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Which two marks does git status --short put before a file it does not track?
a: ??
```

## example
A folder with three things git does not track, before and after a .gitignore:

```bash
git init -q -b main habits
cd habits
mkdir __pycache__
touch __pycache__/habits.pyc habits.py habits.json
git status --short
printf '__pycache__/\nhabits.json\n' > .gitignore
echo "with a .gitignore"
git status --short
```
```output
?? __pycache__/
?? habits.json
?? habits.py
with a .gitignore
?? .gitignore
?? habits.py
```

## idea
A .gitignore lists what git must not record: private files, caches, secrets. Each line is a pattern for names.

```term .gitignore
a file of patterns, one a line; git leaves out the untracked files whose names match
```

A name alone, like habits.json, matches that name anywhere below. A slash at the end, like __pycache__/, matches folders only. A star stands for any letters: *.log is every name that ends in .log. A line that starts with # is a note for people.

What goes in? Three kinds of files.

Files a program makes again by itself. Python keeps bytecode in __pycache__; a compiler makes a program.

Files that are yours alone, such as the habits you ticked.

Files that hold a secret, such as a key. Those belong outside the project too.

The .gitignore itself is committed, so the next person has it. Make it the first commit: it only speaks for files git does not track yet. A file already committed stays tracked, whatever the list says.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type mkdir -p ~/dojo/projects/habits and press [[Enter]], then cd ~/dojo/projects/habits and [[Enter]]. Type git init -b main and press [[Enter]], then the two git config lines of day 130. Type touch habits.json and press [[Enter]]: it stands for the days you ticked. Predict, then type git status --short and press [[Enter]].

Real: Write .gitignore with nvim: two lines, __pycache__/ and habits.json. Type git status --short and press [[Enter]]: habits.json is gone from the list. Add .gitignore and commit it as "add .gitignore". Then write test_habits.py; x is a day done, a dot a day missed:

```python
from habits import streak

assert streak("xx.xxx") == 3
assert streak("xx.") == 0
print("ok")
```

Add it and commit it as "add tests". Then write habits.py:

```python
def streak(days):
    return len(days.split(".")[-1])
```

Type python3 test_habits.py and press [[Enter]]: ok. Python made __pycache__ as it loaded habits.py; ls shows it. Add habits.py and commit it as "add code". Write a README.md as on day 131, with python3 test_habits.py under Tests; Run may say the same. Commit it as "add README". Type git status --short and press [[Enter]]: nothing.

Stretch: Find the bug, change nothing. A friend commits key.txt, then writes key.txt into .gitignore and commits again. Does git still track key.txt? Can a stranger with a copy of the project read the key?

```hint
days.split(".") cuts the text at each dot; [-1] is the last piece. In the stretch: which files does .gitignore speak for?
```
```hint
The warm-up: ?? habits.json. In the stretch, git still tracks key.txt: it was committed first. git rm --cached key.txt stops that and keeps the file. But the first commit still holds the key, so any copy can read it. The key itself must be changed.
```

## check
```check
run: cd habits && git check-ignore habits.json __pycache__/habits.pyc && git ls-files && git log --reverse --format=%s | grep -x -e 'add .gitignore' -e 'add tests' -e 'add code' -e 'add README' && python3 test_habits.py
in: projects
expect: habits.json
expect: __pycache__/habits.pyc
expect: .gitignore
expect: README.md
expect: habits.py
expect: test_habits.py
expect: add .gitignore
expect: add tests
expect: add code
expect: add README
expect: ok
```

## answer
git ls-files lists what git tracks: the private file and the cache are not in it.

```do
mkdir -p habits
git -C habits init -q -b main
git -C habits config user.name "Dia"
git -C habits config user.email "dia@example.org"
touch habits/habits.json
printf '__pycache__/\nhabits.json\n' > habits/.gitignore
git -C habits add .gitignore
git -C habits commit -q -m "add .gitignore"
```
```file habits/test_habits.py
from habits import streak

assert streak("xx.xxx") == 3
assert streak("xx.") == 0
print("ok")
```
```do
git -C habits add test_habits.py
git -C habits commit -q -m "add tests"
```
```file habits/habits.py
def streak(days):
    return len(days.split(".")[-1])
```
```do
git -C habits add habits.py
git -C habits commit -q -m "add code"
```
```file habits/README.md
# habits

Counts how many days in a row you kept a habit.

## Run

    python3 test_habits.py

## Tests

    python3 test_habits.py
```
```do
git -C habits add README.md
git -C habits commit -q -m "add README"
```

## behind
git status walks the folder and asks three questions of each file. Is it tracked? Then it is compared with the last commit. If not: does a pattern match it? Then it is left out. The rest get the two question marks.

git add asks the same: it refuses an ignored file, unless you add -f, for force.

```picture
<svg viewBox="0 0 440 150" role="img" aria-label="git asks of each file: tracked? then compare it; else does a pattern match? then leave it out; else show question marks">
<g data-step="1"><rect class="line" x="8" y="8" width="150" height="32" rx="2"/><text class="ink" x="83" y="29" text-anchor="middle">tracked?</text><path class="line" d="M158 24H246M240 19L246 24L240 29"/><text class="soft" x="190" y="18">yes</text><text class="ink" x="256" y="29">compare it</text></g>
<g data-step="2"><path class="line" d="M83 40V58M78 52L83 58L88 52"/><rect class="line" x="8" y="60" width="150" height="32" rx="2"/><text class="ink" x="83" y="81" text-anchor="middle">a pattern?</text><path class="line" d="M158 76H246M240 71L246 76L240 81"/><text class="soft" x="190" y="70">yes</text><text class="ink" x="256" y="81">leave it out</text></g>
<g data-step="3"><path class="line" d="M83 92V110M78 104L83 110L88 104"/><rect class="mark" x="8" y="112" width="150" height="32" rx="2"/><text class="mark" x="83" y="133" text-anchor="middle">?? shown</text></g>
</svg>
```

The peek says which line of which file leaves a name out.

```peek
git -C ~/dojo/projects/habits check-ignore -v habits.json
```

## mistakes
- Writing .gitignore after the first commit: what is tracked stays tracked.
- A secret kept in the project and hidden by .gitignore: one git add -f, and it is out.
- Leaving .gitignore itself untracked: the next person has no list.

## quiz
```quiz
q: What do you call a file of name patterns that git leaves out?
a: .gitignore
q: Does .gitignore hide a file that is already committed?
a: no
q: What does a slash at the end of a pattern match?
a: folders only
```

## next
Next: the snake game and make test.

## checked
- Git manual (gitignore), 2.56: https://git-scm.com/docs/gitignore
- Git manual (git check-ignore), 2.56: https://git-scm.com/docs/git-check-ignore
- Git manual (git add, -f), 2.56: https://git-scm.com/docs/git-add
- Git manual (git rm, --cached), 2.56: https://git-scm.com/docs/git-rm
- The Python Language Reference (cached bytecode, __pycache__), 3.15: https://docs.python.org/3.15/reference/import.html#cached-bytecode-invalidation
