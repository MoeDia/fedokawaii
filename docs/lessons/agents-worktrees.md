---
id: agents-worktrees
title: Worktrees, a second copy for a second job
part: 3
minutes: 15
needs: [agents-headless]
standard: 2
software: claude 2.1
---
## remember
```quiz
q: Which flag prints the answer and exits?
a: -p
q: Which keys list all herdr keys?
a: Ctrl+B ?
```

## example
The flag and git's own command are both there.

```bash
claude --help | grep -o -- '--worktree' | head -1
git worktree -h 2>&1 | grep -c 'git worktree add'
```
```output
--worktree
1
```

## idea
```term worktree
a second working folder of the same repository, on its own branch, sharing the same history
```

Two agents in one folder collide. Two folders do not. A worktree gives the second agent its own folder and branch, and both still belong to one repository.

claude --worktree NAME (short: -w) makes the folder .claude/worktrees/NAME/ on the branch worktree-NAME. Put .claude/worktrees/ in .gitignore. If you leave a worktree with no changes, Claude removes it; if it holds work, it asks.

In herdr: one pane, one worktree, one job. When the job is done you read the branch and merge it, or throw it away.

A subagent can be given its own worktree too, with isolation: worktree in its file.

## exercise
Warm-up: Predict first. Two agents each get a worktree, and both edit the same line of one file. They did not collide while working. When do they meet? Write one word.

Real: Press [[Super+Return]]: a terminal opens. Type cd /tmp/agents-demo and press [[Enter]]. If git init has not been run there, type git init and press [[Enter]], then make one commit. Type claude -w try-one and press [[Enter]]. Type: add a line hello to hello.txt, and press [[Enter]]. Type /exit and press [[Enter]]. Type git worktree list and press [[Enter]]: read the two folders. Type git branch and press [[Enter]].

Stretch: Choose and say why. Job one: rewrite the bar's colours. Job two: fix a typo in the same file. Job three: write a new lesson. Which need worktrees, and which can share a folder?

```hint
The warm-up turns on where the two changes meet in git, not while the agents work. In the stretch, ask which jobs touch the same file.
```
```hint
The warm-up: at the merge. The stretch: the colours and the typo touch one file, so give them worktrees; the lesson is a new file and can share a folder.
```

## check
```check
ask: On which branch does claude -w NAME work?
answer: worktree-NAME
proof: claude --help | grep -q -- '--worktree'
```

## behind
git keeps one history and many working folders over it. Each worktree has its own checked-out files and its own branch, so edits in one do not show in another until you merge.

That moves the collision from the work, where it is silent and ruins files, to the merge, where git shows it and you decide. It is the cheaper place.

```picture
<svg viewBox="0 0 400 100" role="img" aria-label="two worktree folders on two branches share one repository history">
<g data-step="1"><rect class="line" x="8" y="10" width="150" height="34" rx="4"/><text class="ink" x="83" y="32" text-anchor="middle">folder A, branch a</text><rect class="line" x="8" y="56" width="150" height="34" rx="4"/><text class="ink" x="83" y="78" text-anchor="middle">folder B, branch b</text></g>
<g data-step="2"><path class="line" d="M158 27H238M158 73H238"/><rect class="mark" x="238" y="26" width="154" height="48" rx="4"/><text class="mark" x="315" y="55" text-anchor="middle">one history</text></g>
</svg>
```

Peek: the worktrees of the folder you are in.

```peek
git worktree list | head -1 | wc -l
```

## mistakes
- Two agents in one folder because making a worktree felt like effort.
- Forgetting .claude/worktrees/ in .gitignore: its files show up as new.
- Merging without reading the branch.

## quiz
```quiz
q: Which git command lists the worktrees?
a: git worktree list
q: When do two worktrees' edits meet?
a: at the merge
q: Which flag makes one with Claude?
a: -w
```

## next
Next: undo, and the limits of what you can take back.

## checked
- Claude Code documentation (worktrees), 2.1.311: https://code.claude.com/docs/en/worktrees.md
- Git documentation (git-worktree), 2.56.1: https://git-scm.com/docs/git-worktree
