---
id: git-log-diff
title: Reading what changed
part: 2
minutes: 15
needs: [git-commit]
standard: 2
software: git 2.56
---
## remember
```quiz
q: Which command chooses what goes into the next commit?
a: git add
```

## example
One line of hello.py changes. git diff shows the change before it is saved; after the commit, git log lists both steps, newest first.

```bash
git init -q -b main proj
cd proj
git config user.name "Dia"
git config user.email "dia@example.org"
echo 'print("hi")' > hello.py
git add hello.py
git commit -q -m "add hello"
echo 'print("hello")' > hello.py
git diff
git commit -q -am "say hello in full"
git log --format=%s
```
```output
diff --git a/hello.py b/hello.py
index b80e322..11b15b1 100644
--- a/hello.py
+++ b/hello.py
@@ -1 +1 @@
-print("hi")
+print("hello")
say hello in full
add hello
```

## idea
git diff shows what you changed and have not chosen with git add yet. git log shows the commits already made.

```term diff
the lines that differ between two versions of a file: - for a line taken out, + for one put in
```

Read a diff from the top. --- a/hello.py is the file as last committed; +++ b/hello.py is the file now. Skip the index line.

```term hunk
one block of a diff or a patch: an @@ line with where it starts, then its lines
```

@@ -1 +1 @@ says: line 1 before, line 1 after. A changed line shows twice: once with a minus, the old one, once with a plus, the new one. In the terminal the minus lines are red and the plus lines green. An unmarked line did not change: it shows where you are.

git commit -a adds every changed file git already tracks, then commits. It skips new files: those still need git add.

git log --oneline lists the commits, newest first, one line each. Both open in a pager, page by page: [[Space]] for the next page, q to leave, and the screen is clear again.

Read the diff before every git add. After it, git diff --staged shows what the commit will hold. It is the cheapest review you will get, and it catches the stray print you forgot.

## exercise
Warm-up: Predict first. a.txt will hold one line, one, committed. You write two over it. How many lines does git diff mark, and with which signs? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/git/try and press [[Enter]]. try needs a name too: type git config user.name "Dia", [[Enter]], and git config user.email "dia@example.org", [[Enter]]. Type echo one > a.txt, [[Enter]], git add a.txt, [[Enter]], git commit -q -m "add a", [[Enter]]. Type echo two > a.txt, [[Enter]], then git diff, [[Enter]]: was your guess right? Press q to leave.

Real: Type cd ~/dojo/git/proj and press [[Enter]]. Type nvim hello.py and press [[Enter]]. Press 0: the cursor goes to the p of print. Press w twice: it jumps to (", then to hi. Type cw, then hello, press [[Esc]], type :wq and press [[Enter]]. Type git diff and press [[Enter]]: a minus line with hi, a plus line with hello. Press q. Type git commit -am "say hello in full" and press [[Enter]]. Type git diff and press [[Enter]] again: an empty page, all saved. Press q. Type git log --oneline and press [[Enter]]: two commits, say hello in full on top. Press q.

Stretch: Find the bug. A friend's diff reads -total = 0 and +total = 1, then -print(total) and +print(totl). They commit it as "start the total at one". What else did they change, and what does it break?

```hint
In the warm-up, a changed line shows as one line out and one line in. In the stretch, read each minus line against the plus line under it, letter by letter.
```
```hint
The warm-up: two lines, -one and +two. The stretch: print(total) became print(totl), a typo; Python stops with NameError: name 'totl' is not defined. Did you mean: 'total'? The diff showed it before the commit.
```

## check
```check
run: git -C proj log --format=%s
in: git
expect: say hello in full
expect: add hello
```

## answer
The log shows the newest commit first.

```do
echo 'print("hello")' > proj/hello.py
git -C proj diff --stat
git -C proj commit -q -am "say hello in full"
```

## behind
Git keeps whole files, not changes. Each commit points to a full copy of every file, packed and shared when nothing changed. git diff works out the change only when you ask. It lays the two copies side by side and finds the fewest lines to take out and put in.

```picture
<svg viewBox="0 0 400 96" role="img" aria-label="two versions of hello.py; git diff compares them and marks the old line with a minus and the new line with a plus">
<g data-step="1"><rect class="line" x="8" y="16" width="136" height="28" rx="2"/><text class="ink" x="16" y="35">print("hi")</text><text class="soft" x="8" y="62">last commit</text></g>
<g data-step="2"><path class="mark" d="M144 30 H200"/><text class="mark" x="152" y="22">diff</text></g>
<g data-step="3"><text class="mark" x="208" y="28">- print("hi")</text><text class="mark" x="208" y="52">+ print("hello")</text><text class="soft" x="208" y="80">only what differs</text></g>
</svg>
```

Peek: the newest commit's author, date and message, then which files it changed and by how many lines.

```peek
git -C ~/dojo/git/proj show --stat
```

## mistakes
- Committing without reading the diff: the stray print goes into the history.
- git commit -a on a new file: it is not tracked yet, so git add it first.
- Taking the red lines for errors: red only means taken out.
- Waiting for git log to end by itself: it waits in its pager; q leaves.

## quiz
```quiz
q: Which command shows what changed since the last commit?
a: git diff
q: Which sign marks a line put in, in a diff?
a: +
q: Which key leaves git's page by page view?
a: q
```

## next
Next: Firefox's Reader View, a page without the clutter.

## checked
- Git manual (git diff), 2.56: https://git-scm.com/docs/git-diff
- Git manual (git log), 2.56: https://git-scm.com/docs/git-log
- Git manual (git commit, -a), 2.56: https://git-scm.com/docs/git-commit
- Git cat-file (object contents), 2.56: https://git-scm.com/docs/git-cat-file
- Git core tutorial (the object database), 2.56: https://git-scm.com/docs/gitcore-tutorial
