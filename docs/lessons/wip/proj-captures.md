---
id: proj-captures
title: The captures project, told in commits
part: 2
minutes: 25
needs: [rust-small-tool]
standard: 2
software: python 3.14
---
## remember
```quiz
q: Which command shows the newest commits, one line each?
a: git log --oneline
```

## example
A new project folder, and the story its commits tell:

```bash
cd "$(mktemp -d)" && git init -q . && git config user.name Dia && git config user.email d@example.org
echo "# captures" > README.md && git add README.md && git commit -q -m "add README"
git log --format=%s
```
```output
add README
```

## idea
A project's history is its story. One commit holds one idea, and its message says that idea in one short sentence.

```term commit message
one short sentence that says what a commit does, as an order: add tests
```

A project that others can trust shows three things. Its tests came first, so you can see what it promises. Its code came second. Its README came last, and says what the code really does.

```term reference project
a small finished project to read and copy from, kept in docs/projects of the fedokawaii repository
```

## exercise
Warm-up: Type mkdir -p ~/dojo/projects/captures and [[Enter]], then cd ~/dojo/projects/captures and [[Enter]]. Type git init and [[Enter]]. Predict: what does git log say before any commit?

Real: Make three commits, one idea each. First write test_names.py with nvim, save with :wq, then git add it and commit it with the message add tests. Do the same for captures.py with the message add code. Last write README.md whose first line is "# captures" and whose second paragraph says what the project does; commit it as add README. Set git config user.name and user.email first.

Stretch: Write LICENSE. Its first line is MIT License and its next lines hold the copyright line, Copyright (c) 2026 and your name. Read the full text at opensource.org/license/mit and type it in. Commit it as add licence. The dojo never holds a password or a key: your history must not either.

```hint
git log prints an error before the first commit: your current branch does not have any commits yet.
```
```hint
git add test_names.py then git commit -m "add tests"; the same for captures.py and README.md. Check with git log --format=%s: the newest is on top; q leaves its pager.
```

## check
```check
run: cd captures && git log --format=%s && head -n 1 README.md | cut -c3- && head -n 1 LICENSE
in: projects
expect: add licence
expect: add README
expect: add code
expect: add tests
expect: captures
expect: MIT License
```

## answer
Four commits, in the order of the story, with the licence last.

```do
mkdir -p captures && cd captures && git init -q . && git config user.name Dia && git config user.email d@example.org
echo 'x' > test_names.py && git add test_names.py && git commit -q -m "add tests"
echo 'x' > captures.py && git add captures.py && git commit -q -m "add code"
printf '# captures\n\nTidy a folder of screenshots.\n' > README.md && git add README.md && git commit -q -m "add README"
printf 'MIT License\n\nCopyright (c) 2026 Dia\n' > LICENSE && git add LICENSE && git commit -q -m "add licence"
```

## behind
Git stores each commit as a snapshot and a pointer to its parent. The log you read is that chain, followed from the newest back to the first. A message is the only label a snapshot has, which is why it is worth a sentence.

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="four commits in a chain: add tests, add code, add README, add licence, each pointing back to the one before">
<g data-step="1"><path class="line" d="M10 20H90V50H10Z"/><text class="ink" x="20" y="40">tests</text></g>
<g data-step="2"><path class="line" d="M120 20H200V50H120Z"/><text class="ink" x="134" y="40">code</text><path class="mark" d="M120 35H90"/></g>
<g data-step="3"><path class="line" d="M230 20H310V50H230Z"/><text class="ink" x="238" y="40">README</text><path class="mark" d="M230 35H200"/></g>
<g data-step="4"><path class="line" d="M340 20H430V50H340Z"/><text class="ink" x="352" y="40">licence</text><path class="mark" d="M340 35H310"/></g>
</svg>
```

The chain, as git prints it:

```peek
git log --format=%h' '%s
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
q: What does the law allow others to do with work that has no licence?
a: nothing
```

## next
Next: The bookshelf project and its README.

## checked
- Git, git-commit, 2.56: https://git-scm.com/docs/git-commit
- Git, git-log (--format), 2.56: https://git-scm.com/docs/git-log
- Open Source Initiative, The MIT License, 2026-11: https://opensource.org/license/mit
- GitHub Docs, Licensing a repository, 2026-11: https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository
