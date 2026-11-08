---
id: git-branches
title: A branch as a safe experiment
part: 2
minutes: 15
needs: [git-log-diff]
standard: 2
software: git 2.56
---
## remember
```quiz
q: Which sign marks a line taken out, in a diff?
a: -
```

## example
An idea tried on its own branch, then brought into main. The last line is the file on main afterwards.

```bash
git init -q -b main proj
cd proj
git config user.name "Dia"
git config user.email "dia@example.org"
echo 'print("hello")' > hello.py
git add hello.py
git commit -q -m "say hello"
git switch -q -c shout
echo 'print("HELLO")' > hello.py
git commit -q -am "shout"
git switch -q main
cat hello.py
git merge -q shout
git branch --show-current
cat hello.py
```
```output
print("hello")
main
print("HELLO")
```

## idea
A branch lets you try an idea without touching main. A good idea comes back in; a bad one is deleted, and main never saw it.

git switch -c shout makes a branch called shout, starting where you stand, and moves you onto it. Commits made there go on shout only. git switch main goes back: git puts main's files in your folder again, so hello.py says hello once more. git branch lists the branches, a star by yours.

```term merge
bringing the commits of one branch into the branch you stand on
```

git merge shout, typed on main, brings shout's commits into main. Here main had nothing new since shout began, so git only moves main forward to shout's last commit. It says Fast-forward.

```term fast-forward
a merge where your branch had no new commits: git only moves it forward, no commit of its own
```

Had main moved on too, git would join the two lines in a merge commit of its own. When both changed the same line, it stops and asks you to choose: a conflict, for a later lesson.

Once merged, a branch has done its work. git branch -d shout deletes it; the commits stay, on main. A branch never merged makes -d refuse: that keeps you from losing work by mistake.

## exercise
Warm-up: Predict first. In try, a.txt holds one on main. On a new branch, you change it to three and commit. You type git switch main. What does a.txt hold now? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/git/try and press [[Enter]]. Type git switch -c idea, [[Enter]], echo three > a.txt, [[Enter]], git commit -q -am "three", [[Enter]]. Type git switch main, [[Enter]], then cat a.txt, [[Enter]]: was your guess right?

Real: Type cd ~/dojo/git/proj and press [[Enter]]. Type git switch -c shout and press [[Enter]]: Switched to a new branch 'shout'. Type nvim hello.py and press [[Enter]]. Press 0, then w twice: the cursor is on hello. Type gUiw: the word turns to HELLO. Type :wq and press [[Enter]]. Type git commit -am "shout" and press [[Enter]]. Type git switch main and press [[Enter]], then cat hello.py and [[Enter]]: hello, small again. Type git merge shout and press [[Enter]]: Updating, then Fast-forward. Type cat hello.py and press [[Enter]]: HELLO. Type git branch -d shout and press [[Enter]]: Deleted branch shout.

Stretch: Choose and say why. You want to rename every variable in a project, and you are not sure it is a good idea. On main, or on a branch? Then think it through: on main you type git branch -d test for a branch with two commits never merged. What does git do, and why is that kind?

```hint
In the warm-up, git switch puts the files of the branch you go to in your folder. In the stretch, ask what is left of main if the idea fails.
```
```hint
The warm-up: one, what main last saved; three waits on idea. The stretch: a branch, so a failed idea is one git branch -d away. -d refuses: the branch is not fully merged, and deleting it would lose two commits.
```

## check
```check
run: git -C proj branch --show-current && cat proj/hello.py
in: git
expect: main
expect: print("HELLO")
```

## answer
On main again, the merged file holds the shouted line.

```do
git -C proj switch -q -c shout
echo 'print("HELLO")' > proj/hello.py
git -C proj commit -q -am "shout"
git -C proj switch -q main
git -C proj merge -q shout
```

## behind
A branch is a name for one commit, its newest, kept in a small file in .git. Each new commit on the branch moves the name forward. HEAD names the branch you stand on. Making a branch costs one tiny file, so make one for every idea.

```picture
<svg viewBox="0 0 400 104" role="img" aria-label="main and shout start at the same commit; shout gets a commit; a fast-forward moves main up to it">
<g data-step="1"><circle class="line" cx="40" cy="40" r="10"/><text class="soft" x="22" y="76">say hello</text><text class="ink" x="8" y="20">main</text></g>
<g data-step="2"><path class="line" d="M50 40 H150"/><circle class="mark" cx="160" cy="40" r="10"/><text class="soft" x="140" y="76">shout</text><text class="mark" x="136" y="20">shout</text></g>
<g data-step="3"><path class="mark" d="M40 92 H160"/><text class="mark" x="200" y="44">main moves here:</text><text class="mark" x="200" y="64">fast-forward</text></g>
</svg>
```

Peek: the file that is the branch main, holding its newest commit's full name.

```peek
cat ~/dojo/git/proj/.git/refs/heads/main
```

## mistakes
- Trying a risky idea on main: when it fails there is nothing clean to go back to.
- Forgetting which branch you are on: git status says it in its first line.
- git branch -D to force a delete: it throws away commits never merged.

## quiz
```quiz
q: Which command makes a branch called idea and moves onto it?
a: git switch -c idea
q: Which word does git print when a merge only moves the branch forward?
a: Fast-forward
q: Which command deletes the merged branch idea?
a: git branch -d idea
```

## next
Next: a remote, a copy of the repository kept somewhere else, and the key that lets you in.

## checked
- Git manual (git switch), 2.56: https://git-scm.com/docs/git-switch
- Git manual (git merge, fast-forward), 2.56: https://git-scm.com/docs/git-merge
- Git manual (git branch, -d), 2.56: https://git-scm.com/docs/git-branch
- Git book (branches in a nutshell), v2: https://git-scm.com/book/en/v2/Git-Branching-Branches-in-a-Nutshell
