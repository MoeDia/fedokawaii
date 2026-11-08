---
id: git-commit
title: A commit, one idea
part: 2
minutes: 15
needs: [git-why]
standard: 2
software: git 2.56
---
## remember
```quiz
q: Which hidden folder holds a repository's history?
a: .git
```

## example
Your book list gets its first saved step. git status --short shows each file's state in two marks: the first for what git add has chosen, the second for changes not chosen yet.

```bash
git init -q -b main shelf
cd shelf
git config user.name "Dia"
git config user.email "dia@example.org"
echo "The Hobbit" > books.txt
git status --short
git add books.txt
git status --short
git commit -q -m "add the first book"
git log --format=%s
```
```output
?? books.txt
A  books.txt
add the first book
```

## idea
A commit takes two commands. git add chooses what goes in; git commit saves it, with a message.

```term commit message
one short sentence that says what a commit does, as an order: add tests
```

?? means git sees books.txt but does not track it. After git add, A means it is added: it will go into the next commit. After the commit, status shows nothing: every file is saved as it is.

Choosing first matters. A commit should hold one idea, so its message can say it in one sentence. Two changes, two commits.

Git writes who made each commit. Tell it once per repository with git config user.name and git config user.email. git log --format=%s lists the messages, newest first.

## exercise
Warm-up: Predict first. You make a file and run git status --short twice: once before git add, once after. Which two letters do you see each time? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/git/try and press [[Enter]]. Type touch a.txt, [[Enter]], then git status --short, [[Enter]]. Type git add a.txt, [[Enter]], and git status --short and [[Enter]] again.

Real: Type cd ~/dojo/git/proj and press [[Enter]]. Type git config user.name "Dia" and press [[Enter]], then git config user.email "dia@example.org" and [[Enter]]; any name and address work. Type nvim hello.py and press [[Enter]], then i. Type print("hi"), press [[Esc]], type :wq and press [[Enter]]. Type git add hello.py and press [[Enter]]. Type git commit -m "add hello" and press [[Enter]]. In square brackets: the branch, (root-commit) for the first commit, and a short code; then the message, and two lines on the file it saved. Type git log --oneline and press [[Enter]]: git shows it in a pager, the code, (HEAD -> main), and add hello. HEAD -> main says you are on main. Press q to leave.

Stretch: Choose. You fixed a typo in hello.py and wrote a new file notes.txt about something else. One commit or two? Write the git add and git commit lines you would type, in order.

```hint
In the warm-up, ?? comes before git add. In the stretch, ask whether one sentence can say both changes.
```
```hint
The warm-up: ?? a.txt, then A  a.txt. The stretch: two commits, one idea each. git add hello.py, git commit -m "fix a typo in hello", then git add notes.txt, git commit -m "add notes".
```

## check
```check
run: git -C proj log --format=%s
in: git
expect: add hello
```

## answer
One file, one message, one commit.

```do
git -C proj config user.name "Dia"
git -C proj config user.email "dia@example.org"
echo 'print("hi")' > proj/hello.py
git -C proj add hello.py
git -C proj commit -q -m "add hello"
```

## behind
The short code git log --oneline shows is the start of the commit's full name: forty characters, a to f and 0 to 9. Git computes it from the commit's files, message, author and time. Change one letter, and the name changes. That is how git knows a commit was never altered.

```picture
<svg viewBox="0 0 400 88" role="img" aria-label="a file moves from untracked, to added by git add, to saved by git commit">
<g data-step="1"><text class="soft" x="8" y="16">?? books.txt</text><text class="soft" x="200" y="16">seen, not tracked</text></g>
<g data-step="2"><text class="mark" x="8" y="46">git add</text><text class="soft" x="200" y="46">A: in the next commit</text></g>
<g data-step="3"><text class="mark" x="8" y="76">git commit</text><text class="soft" x="200" y="76">saved, status is quiet</text></g>
</svg>
```

Peek: the full name of a commit, in a throw-away repository.

```peek
cd "$(mktemp -d)" && git init -q && git -c user.name=Dia -c user.email=dia@example.org commit -q --allow-empty -m "empty" && git log --format=%H
```

## mistakes
- git commit before git add: git says nothing added to commit, and saves nothing.
- One commit for two changes: its message cannot say both in one sentence.
- A message like "stuff": in a month it tells you nothing.

## quiz
```quiz
q: Which two letters does git status --short show for a file git does not track?
a: ??
q: Which command chooses what goes into the next commit?
a: git add
q: Which command lists each commit as its short code and message, one line each?
a: git log --oneline
```

## next
Next: reading the history, and the change each commit made.

## checked
- Git manual (git add), 2.56: https://git-scm.com/docs/git-add
- Git manual (git commit), 2.56: https://git-scm.com/docs/git-commit
- Git manual (git status, short format), 2.56: https://git-scm.com/docs/git-status#_short_format
- Git manual (git log, pretty formats), 2.56: https://git-scm.com/docs/pretty-formats
