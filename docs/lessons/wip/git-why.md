---
id: git-why
title: Why history is kept
part: 2
minutes: 15
needs: [debugging-review]
standard: 2
software: git 2.56
---
## remember
```quiz
q: What does int("30") + int("45") give?
a: 75
```

## example
A new folder for your notes, made into a place that keeps history.

```bash
git init -q -b main notes
git -C notes status
```
```output
On branch main

No commits yet

nothing to commit (create/copy files and use "git add" to track)
```

## idea
A file on its own holds only its latest version. Break your notes on Tuesday, and Monday's good copy is gone.

Git is a program that keeps the history of a folder. Each step you save is called a commit.

```term commit
one saved step of a project: its files as they were, a message, who made it and when
```

Git keeps every commit, so you can look back, compare two steps, and return to one.

```term repository
a folder whose history git keeps, in a hidden folder named .git inside it
```

git init makes the .git folder; -b main names the first line of history main. Git calls a line of history a branch.

```term branch
a line of history in a repository; main is the first
```

-q keeps git quiet. git -C notes runs git as if you were inside notes.

The status says No commits yet. A new repository is an empty notebook: git records nothing until you ask, on day 54.

## exercise
Warm-up: Predict first. A name that starts with a dot is hidden. ls -a lists all names, hidden ones too. In a new repository, what does ls show, and what does ls -a show? Press [[Super+Return]]: a terminal opens. Type mkdir -p ~/dojo/git and press [[Enter]], then cd ~/dojo/git and [[Enter]]. Type git init -q -b main try, [[Enter]], then ls try, [[Enter]], and ls -a try, [[Enter]].

Real: Type mkdir proj and press [[Enter]], then cd proj and [[Enter]]. Type git init -b main and press [[Enter]]: git says where it made the empty repository. Type git status and press [[Enter]]: On branch main, No commits yet. Type cd .. and press [[Enter]] to step back out.

Stretch: Think it through. You delete the .git folder of a repository and keep its other files. What is lost, and what stays? Then: which is safer to delete by mistake, notes.txt or .git?

```hint
In the warm-up, plain ls hides names that start with a dot. In the stretch, ask where git keeps the commits: in the files, or in .git?
```
```hint
The warm-up: ls shows nothing, ls -a shows . .. .git. The stretch: the files stay, the whole history is lost. notes.txt can come back from a commit; a lost .git comes back only from a backup.
```

## check
```check
run: git -C proj status | sed -n 3p
in: git
expect: No commits yet
```

## answer
The status says the repository exists and holds no commits yet.

```do
mkdir -p proj
git -C proj init -q -b main
```

## behind
.git holds everything git knows. objects keeps the saved files, refs names the lines of history, HEAD says which line you are on. Never edit them by hand: git does that. A backup of the folder, .git and all, keeps its history too.

```picture
<svg viewBox="0 0 400 108" role="img" aria-label="the folder proj holds your files and the hidden folder .git, which holds HEAD, objects and refs">
<g data-step="1"><text class="soft" x="8" y="16">proj/</text><text class="soft" x="24" y="36">notes.txt</text></g>
<g data-step="2"><text class="mark" x="24" y="56">.git/</text><text class="soft" x="200" y="56">hidden: the history</text></g>
<g data-step="3"><text class="soft" x="40" y="76">HEAD  objects  refs</text><text class="soft" x="40" y="96">git writes these, you never do</text></g>
</svg>
```

Peek: what git init puts in .git, in a throw-away folder.

```peek
cd "$(mktemp -d)" && git init -q && ls .git
```

## mistakes
- Running git init in your home folder: the whole home becomes one repository.
- Deleting .git to start over: the history goes with it.
- Expecting git to save by itself: nothing is kept until you commit.

## quiz
```quiz
q: Which command makes a folder into a repository?
a: git init
q: Name the hidden folder that holds a repository's history.
a: .git
q: Which command lists a folder's names, hidden ones too?
a: ls -a
```

## next
Next: your first commit, one saved step.

## checked
- Git manual (git init), 2.56: https://git-scm.com/docs/git-init
- Git manual (git status), 2.56: https://git-scm.com/docs/git-status
- Git manual (gitrepository-layout), 2.56: https://git-scm.com/docs/gitrepository-layout
