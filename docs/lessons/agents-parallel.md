---
id: agents-parallel
title: Several agents, no collisions
part: 3
minutes: 15
needs: [agents-models]
standard: 2
software: herdr 0.9
---
## remember
```quiz
q: Which command shows the plan's usage?
a: /usage
q: Which keys list all herdr keys?
a: Ctrl+B ?
```

## example
herdr makes the worktrees itself, and waits for an agent by state.

```bash
herdr worktree --help | grep -c create
herdr agent wait --help | grep -o -- '--until' | head -1
```
```output
1
--until
```

## idea
```term job
one clear task for one agent, with its own folder, a sentence for done, and a branch to read
```

Three agents are not three times faster if they share a folder. They are three times the mess. The rule is one pane, one worktree, one job.

herdr worktree create makes a worktree and opens it as a workspace in one step. Start the agent there. The job is written in a sentence you could hand to a colleague: the goal, the files, what done means.

While they work, look at the bar of states: working, blocked, idle, done. A blocked agent waits for you and no one else will answer it, so go there first. herdr agent wait w1:p1 --until done stops a script until that agent is done.

When one is done, read its branch with git diff, merge it, then remove the worktree: herdr worktree remove.

A job without a sentence for done never ends, and a job that touches the same file as another meets it at the merge.

## exercise
Warm-up: Predict first. Three agents have three worktrees. Two of them edit the same function. When does it hurt? Write one word.

Real: Press [[Super+Return]]: a terminal opens. Type herdr and press [[Enter]]. Press [[Ctrl+B]] then [[?]]: read the keys, then press [[Esc]]. Press [[Ctrl+B]] then [[c]]: a new tab. Press [[Ctrl+B]] then [[v]]: a split. Press [[Ctrl+B]] then [[q]] to detach. Type herdr and press [[Enter]]: it comes back as you left it.

Stretch: Choose and say why. Three jobs: write a lesson, fix a bar colour, rename a function used everywhere. Which two can run together and which waits?

```hint
The warm-up turns on where git shows the clash, not where the agents work. In the stretch, ask which job touches files the others touch.
```
```hint
The warm-up: at the merge. The stretch: the lesson and the colour run together in two worktrees; the rename touches everything, so it runs alone, before or after.
```

## check
```check
ask: How many agents should one worktree hold?
answer: one
proof: herdr worktree --help | grep -q create
```

## behind
herdr keeps the agents running in a server in the background, so detaching does not stop them. It reads the bottom of each pane to guess its state, and its own pages warn that an unusual prompt may look idle. So the colour is a hint; the pane is the truth.

Order saves you here more than speed. Splitting a job into pieces that touch different files is the work; running them side by side is the easy part.

```picture
<svg viewBox="0 0 400 100" role="img" aria-label="three panes, each with its own worktree, merge into one branch">
<g data-step="1"><rect class="line" x="8" y="6" width="120" height="24" rx="4"/><rect class="line" x="8" y="38" width="120" height="24" rx="4"/><rect class="line" x="8" y="70" width="120" height="24" rx="4"/></g>
<g data-step="2"><path class="line" d="M128 18H240M128 50H240M128 82H240"/><rect class="mark" x="240" y="26" width="152" height="48" rx="4"/><text class="mark" x="316" y="55" text-anchor="middle">you merge</text></g>
</svg>
```

Peek: the commands of herdr's worktree.

```peek
herdr worktree --help | sed -n 5,10p | wc -l
```

## mistakes
- Two agents in one worktree.
- Splitting a job along files that depend on each other.
- Merging a branch you did not read.

## quiz
```quiz
q: Which state needs you first?
a: blocked
q: Which herdr command makes a worktree?
a: herdr worktree create
q: Where do the clashes of two worktrees show?
a: at the merge
```

## next
Next: one real task, done well and done badly.

## checked
- herdr documentation (agents, socket API), 0.9.5: https://herdr.dev/docs/agents/
- herdr repository (README; the worktree command seen in the installed help), 0.9.5: https://github.com/herdrdev/herdr
