---
id: proj-diary
title: Week 9 project: a diary on a branch
part: 2
minutes: 25
needs: [nvim-moves]
standard: 2
software: git 2.56
---
## remember
```quiz
q: Which command makes a branch and moves you onto it?
a: git switch -c
q: Which key in normal mode deletes a whole line?
a: dd
```

## example
A branch holds a day that main has not seen yet. The merge brings it in, and the log lists both days:

```bash
git init -q -b main d
cd d
git config user.name "Dia"
git config user.email "dia@example.org"
echo "monday: quiet" > diary.txt
git add diary.txt
git commit -q -m "add diary"
git switch -q -c tuesday
echo "tuesday: rain" >> diary.txt
git commit -q -am "add tuesday"
git switch -q main
git merge -q tuesday
git log --format=%s
```
```output
add tuesday
add diary
```

## idea
Today there is nothing new. You build one small thing from the week: a diary kept in git. Each day goes in on a branch of its own, comes into main, and main is sent to a second copy.

Build it in four pieces and look after each one.

1. The first day on main, saved as a commit.
2. A branch for the second day, with a diff read before the commit.
3. The merge: main takes the day in.
4. A remote: a second copy that holds the whole history.

## exercise
Warm-up: Predict first. You add a line to a file and run git diff. Which sign starts the new line, and which line is shown without a sign? Check it at the end of piece 2.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/git and press [[Enter]]. Type mkdir diary and press [[Enter]], then cd diary and [[Enter]], then git init and [[Enter]]. Set git config user.name and user.email as before.

Piece 1: Type nvim diary.txt and press [[Enter]], then i. Type monday: quiet. Press [[Esc]] and [[Ctrl+S]], then :q and [[Enter]]. Type git add diary.txt and [[Enter]], then git commit -m "add diary" and [[Enter]].

Piece 2: Type git switch -c tuesday and press [[Enter]]. Open diary.txt in nvim, press G, then o and type tuesday: rain. Press [[Esc]], [[Ctrl+S]], :q. Type git diff and press [[Enter]]; press q. Type git commit -a -m "add tuesday" and [[Enter]].

Piece 3: Type git switch main and press [[Enter]]. Type cat diary.txt: one line. Type git merge tuesday and press [[Enter]]: Fast-forward. Type cat diary.txt again: two lines.

Piece 4: Type git init --bare ../diary.git and press [[Enter]]. Type git remote add origin ../diary.git and [[Enter]], then git push -u origin main and [[Enter]].

Stretch: Choose. In nvim you want tuesday's line above monday's. Which keys, with the cursor on tuesday's line? Try them, then git diff.

```hint
Always git switch main before the merge: the merge brings the other branch into the one you stand on.
```
```hint
The diff shows +tuesday: rain and the line monday: quiet without a sign. The stretch is dd then P, or ddkP.
```

## check
```check
run: cd diary && cat diary.txt && git -C ../diary.git log --format=%s main
in: git
expect: monday: quiet
expect: tuesday: rain
expect: add tuesday
expect: add diary
```

## answer
The diary, its branch, the merge and the bare remote, in the order of the pieces.

```file diary/diary.txt
monday: quiet
```
```do
cd diary && git init -q -b main && git config user.name Dia && git config user.email dia@example.org && git add diary.txt && git commit -q -m "add diary" && git switch -q -c tuesday
```
```file diary/diary.txt
monday: quiet
tuesday: rain
```
```do
cd diary && git commit -q -a -m "add tuesday" && git switch -q main && git merge -q tuesday && git init -q --bare ../diary.git && git remote add origin ../diary.git && git push -q -u origin main
```

## behind
The week's ideas go in one line. A commit keeps a step. git diff reads what changed before you save it. A branch keeps an experiment away from main, and a merge takes it in. Because main had nothing new, the merge only moved main forward. The remote then holds the same two commits: main, and the work on it. In the editor, o and dd are the same habit: small sentences of keys, never the mouse.

```picture
<svg viewBox="0 0 400 112" role="img" aria-label="main, a branch for tuesday, the merge, the push to a second copy">
<g data-step="1"><text class="ink" x="8" y="24">main: add diary</text><text class="soft" x="280" y="24">a commit</text></g>
<g data-step="2"><text class="ink" x="8" y="56">tuesday: add tuesday</text><text class="soft" x="280" y="56">a branch</text></g>
<g data-step="3"><text class="mark" x="8" y="88">merge, then push</text><text class="soft" x="220" y="88">a second copy</text></g>
</svg>
```

Peek: both copies, side by side.

```peek
git log --oneline --all
```

## mistakes
- Merging while still on the branch: git says Already up to date. Switch to main first.
- Writing the line in nvim and leaving with :q! : the line is thrown away and the diff is empty.
- A plain git push before the first -u push: git does not know where to send main.

## quiz
```quiz
q: What does git merge say when main has nothing new?
a: Fast-forward
q: Which command shows what you changed and have not added?
a: git diff
q: What does git push -u origin main remember?
a: the pair of main and origin
```

## next
Next: tests first, writing down what the program must do before it does it.

## checked
- Git manual (git switch), 2.56: https://git-scm.com/docs/git-switch
- Git manual (git merge), 2.56: https://git-scm.com/docs/git-merge
- Git manual (git push), 2.56: https://git-scm.com/docs/git-push
- Neovim docs, change.txt (o, dd, P), 0.12: https://neovim.io/doc/user/change.html
