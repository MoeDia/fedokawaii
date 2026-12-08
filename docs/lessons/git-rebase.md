---
id: git-rebase
title: Replaying a branch on newer work
part: 2
minutes: 15
needs: [proj-diary]
standard: 2
software: git 2.56
---
## remember
```quiz
q: Which word does git print when a merge only moves the branch forward?
a: Fast-forward
```

## example
main moved on while idea was being written. The branch is replayed on top of main, then main takes it. git rebase reports on the terminal's error stream; below is what the log prints.

```bash
git init -q -b main proj
cd proj
git config user.name "Dia"
git config user.email "dia@example.org"
echo one > a.txt
git add a.txt
git commit -q -m "one"
git switch -q -c idea
echo idea > b.txt
git add b.txt
git commit -q -m "idea"
git switch -q main
echo two >> a.txt
git commit -q -am "two"
git switch -q idea
git rebase main
git log --format=%s
```
```output
idea
two
one
```

## idea
idea began at one. Then main gained two. A merge would join the lines with a commit of its own. A rebase instead lifts idea's commits and sets them down again after two.

```term rebase
replaying a branch's commits on top of another commit, so the history is one straight line
```
```term history rewrite
a rebase makes new commits for old ones, with new names; never do it to commits others already have
```

git rebase main, typed on idea, does it. Afterwards the log reads idea, two, one: a single line, and main can fast-forward to idea with git merge idea.

The old idea commit is not edited. Git makes a copy on top of two, and the branch name moves to the copy. That is why the copy has a new name.

Rebase only your own branch, before others take it. If a friend already has idea, the rebased copies and their commits no longer match.

## exercise
Warm-up: Predict first. idea was begun at one, and main has gained two. After git rebase main on idea, which commit stands on top of the log: idea or two?

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/git/proj and press [[Enter]]. Type git switch -c lamp and press [[Enter]]. Type echo lamp > lamp.txt, [[Enter]], git add lamp.txt, [[Enter]], git commit -q -m "lamp", [[Enter]]. Type git switch main, [[Enter]], echo news > news.txt, [[Enter]], git add news.txt, [[Enter]], git commit -q -m "news", [[Enter]]. Type git switch lamp and press [[Enter]]. Type git rebase main and press [[Enter]]. Type git log --format=%s -n 2 and press [[Enter]]: lamp, then news? Type git switch main and press [[Enter]], then git merge lamp and [[Enter]]: Fast-forward.

Stretch: Say why. A friend pulled your branch yesterday. Today you rebase it and push. What goes wrong for the friend, and which command was the safer one to bring main in?

```hint
In the warm-up, the replayed commit goes after main's newest one.
```
```hint
The warm-up: idea on top, set down after two. The stretch: the friend's commits are the old copies, so their branch and yours no longer line up. git merge main would have added a commit and rewritten nothing.
```

## check
```check
run: git -C proj log --format=%s -n 2
in: git
expect: lamp
expect: news
```

## answer
The log shows lamp on top of news: the branch was replayed.

```do
git -C proj switch -q -c lamp
echo lamp > proj/lamp.txt
git -C proj add lamp.txt
git -C proj commit -q -m "lamp"
git -C proj switch -q main
echo news > proj/news.txt
git -C proj add news.txt
git -C proj commit -q -m "news"
git -C proj switch -q lamp
git -C proj rebase main
```

## behind
A commit's name comes from its content and its parent. Put it on a new parent and the name must change. The replayed commit is a new one. The old one lingers a while in the reflog, then goes.

```picture
<svg viewBox="0 0 400 112" role="img" aria-label="idea starts at one while main goes on to two; the rebase sets a copy of idea after two in one line">
<g data-step="1"><circle class="line" cx="40" cy="30" r="9"/><circle class="line" cx="110" cy="30" r="9"/><path class="line" d="M49 30 H101"/><circle class="line" cx="110" cy="76" r="9"/><path class="line" d="M47 36 L103 71"/><text class="soft" x="8" y="12">one</text><text class="soft" x="100" y="12">two</text><text class="soft" x="124" y="80">idea</text></g>
<g data-step="2"><path class="mark" d="M119 30 H191"/><circle class="mark" cx="200" cy="30" r="9"/><text class="mark" x="214" y="34">idea, a copy</text></g>
</svg>
```

Peek: the reflog keeps where the branch stood before the rebase.

```peek
git -C ~/dojo/git/proj reflog -n 3
```

It lists the last moves of HEAD, the rebase among them.

## mistakes
- Rebasing a branch others already have: their copies no longer match yours.
- Typing git rebase main while standing on main: it has nothing to replay.
- Stopping at a conflict: git says rebase in progress; fix the file, then git rebase --continue.

## quiz
```quiz
q: Which command replays the branch you stand on after main?
a: git rebase main
q: Does a rebase edit the old commits or make new ones?
a: new
q: Which command carries on after you fix a conflict mid-rebase?
a: git rebase --continue
```

## next
Next: tests first, writing down what the program must do before it does it.

## checked
- Git manual (git rebase, including Recovering from upstream rebase), 2.56: https://git-scm.com/docs/git-rebase
- Git manual (git reflog), 2.56: https://git-scm.com/docs/git-reflog
