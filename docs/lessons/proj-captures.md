---
id: proj-captures
title: The captures project, told in commits
part: 2
minutes: 25
needs: [rust-small-tool]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Which command shows the newest commits, one line each?
a: git log --oneline
```

## example
A tiny project, saved in three commits. Its log tells how it was made:

```bash
git init -q -b main captures
cd captures
git config user.name "Dia"
git config user.email "dia@example.org"
echo 'from captures import month' > test_names.py
git add test_names.py
git commit -q -m "add tests"
echo 'month = "2026-11"' > captures.py
git add captures.py
git commit -q -m "add code"
echo "# captures" > README.md
git add README.md
git commit -q -m "add README"
git log --format=%s
```
```output
add README
add code
add tests
```

## idea
A project's history is its story. One commit holds one idea, and its message says that idea in one short sentence.

```term commit message
one short sentence that says what a commit does, as an order: add tests
```

A project that others can trust shows three things. Its tests came first, so you can see what it promises. Its code came second. Its README came last, and says what the code really does.

The log puts the newest commit on top, so read the story from the bottom up. git log --reverse turns the list around: the oldest on top.

Over the next six days you make six small projects, one idea each. Each has a bigger, finished twin.

```term reference project
a small finished project to read and copy from, kept in docs/projects of the fedokawaii repository
```

On this PC that folder is /usr/local/lib/fedokawaii/docs/projects. The finished captures names your screenshots by the month they were taken. Yours finds the month in a name.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type mkdir -p ~/dojo/projects/captures and press [[Enter]], then cd ~/dojo/projects/captures and [[Enter]]. Type git init -b main and press [[Enter]]. Predict: what does git log say before any commit? Type git log and press [[Enter]].

Real: Type git config user.name "Dia" and press [[Enter]], then git config user.email "dia@example.org" and [[Enter]]. The test comes first. Type nvim test_names.py and press [[Enter]], then i. Type:

```python
from captures import month

assert month("2026-11-24_0915.png") == "2026-11"
print("ok")
```

Press [[Esc]], type :wq and press [[Enter]]. Type python3 test_names.py and press [[Enter]]: No module named 'captures'. The test fails first, as on day 64. Type git add test_names.py and press [[Enter]], then git commit -m "add tests" and [[Enter]].

Now captures.py, written and saved the same way:

```python
def month(name):
    return name[:7]
```

name[:7] is the first seven characters of name. Run the test again: ok. Add captures.py and commit it as "add code". Last, README.md: its first line is # captures, then an empty line, then one line that says what the project does. Add it and commit it as "add README". Type git log --format=%s and press [[Enter]]: three messages, the newest on top. Press q if a pager holds them.

Stretch: Type git log --reverse --format=%s and press [[Enter]]. Is it the story in order? Then think: a friend's project has one commit, named final. Name two things its history cannot tell you.

```hint
In the warm-up there is nothing to list yet, so git says so and stops: fatal.
```
```hint
The warm-up: your current branch 'main' does not have any commits yet. After each nvim: git add FILE, then git commit -m "MESSAGE". The stretch: yes, add tests is on top. One commit hides whether the test came before the code, and it leaves no earlier step to go back to.
```

## check
```check
run: cd captures && git log --reverse --format=%s | grep -x -e 'add tests' -e 'add code' -e 'add README' && python3 -B test_names.py && head -n 1 README.md
in: projects
expect: add tests
expect: add code
expect: add README
expect: ok
expect: # captures
```

## answer
Three commits, in the order of the story.

```do
mkdir -p captures
git -C captures init -q -b main
git -C captures config user.name "Dia"
git -C captures config user.email "dia@example.org"
```
```file captures/test_names.py
from captures import month

assert month("2026-11-24_0915.png") == "2026-11"
print("ok")
```
```do
git -C captures add test_names.py
git -C captures commit -q -m "add tests"
```
```file captures/captures.py
def month(name):
    return name[:7]
```
```do
git -C captures add captures.py
git -C captures commit -q -m "add code"
```
```file captures/README.md
# captures

Finds the month a screenshot was taken, from its name.
```
```do
git -C captures add README.md
git -C captures commit -q -m "add README"
```

## behind
Git stores each commit as a snapshot of the files and the name of the commit before it, its parent. The log you read is that chain, followed from the newest back to the first. Of all a commit holds, only the message says why, which is why it is worth a sentence.

```picture
<svg viewBox="0 0 320 64" role="img" aria-label="three commits in a chain: tests, then code, then README, each pointing back to the one before">
<g data-step="1"><path class="line" d="M10 16H90V48H10Z"/><text class="ink" x="50" y="37" text-anchor="middle">tests</text></g>
<g data-step="2"><path class="line" d="M120 16H200V48H120Z"/><text class="ink" x="160" y="37" text-anchor="middle">code</text><path class="mark" d="M120 32H92M98 27L92 32L98 37"/></g>
<g data-step="3"><path class="line" d="M230 16H310V48H230Z"/><text class="ink" x="270" y="37" text-anchor="middle">README</text><path class="mark" d="M230 32H202M208 27L202 32L208 37"/></g>
</svg>
```

The peek prints the chain: each commit's short code, its parent's, and its message. The first commit has no parent.

```peek
git -C ~/dojo/projects/captures log --format='%h %p %s'
```

## mistakes
- One huge commit named final: no one can tell what it changed.
- A commit that holds a password or a key: it stays in the history even after you delete the file.
- A README written first and never changed: it describes code that no longer exists.

## quiz
```quiz
q: How many ideas does one commit hold?
a: one
q: Fill the gap: git ___ -m "add tests" saves what was added.
a: commit
q: Which comes first in a project others can trust: the code, the tests or the README?
a: the tests
```

## next
Next: the bookshelf project and its README.

## checked
- Git manual (git commit), 2.56: https://git-scm.com/docs/git-commit
- Git manual (git log, --reverse), 2.56: https://git-scm.com/docs/git-log
- Git manual (git log, pretty formats: %s %h %p), 2.56: https://git-scm.com/docs/pretty-formats
- The Python Tutorial (text, slices), 3.15: https://docs.python.org/3.15/tutorial/introduction.html#text
