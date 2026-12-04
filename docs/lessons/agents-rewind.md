---
id: agents-rewind
title: Undo, and what it cannot take back
part: 3
minutes: 15
needs: [agents-worktrees]
standard: 2
software: claude 2.1
---
## remember
```quiz
q: Which flag prints the answer and exits?
a: -p
q: Which flag makes a worktree?
a: -w
```

## example
Two ways back are on your machine: the program's own and git's.

```bash
claude --help | grep -o -- '--continue' | head -1
git restore -h 2>&1 | sed -n 1p
```
```output
--continue
usage: git restore [<options>] [--source=<branch>] <file>...
```

## idea
```term checkpoint
a saved state of the files taken before each of your prompts, so you can go back to it
```

```term remote control
your session stays on this PC while you watch and steer it from claude.ai/code or the phone
```

Every prompt that starts a turn makes a checkpoint. Type /rewind, or press [[Esc]] twice on an empty prompt, and pick the point. Claude Code puts the files back, the conversation too if you choose.

It has a hole. Edits made by a Bash command, and edits made by anything else, are not tracked. If the agent ran rm or sed, the checkpoint does not know. The 100 most recent checkpoints are kept, no more.

So the real undo is git: commit before you hand over a job, and read git diff when it ends. The checkpoint is a quick step back, git is the floor.

Remote Control is the other half of trust: claude remote-control (or /remote-control in a session) lets you watch from a browser or the phone. The work stays on your PC the whole time. It needs a login with a plan; an API key does not work.

## exercise
Warm-up: Predict first. An agent edits a file with its edit tool, then runs sed on another. You rewind. Which file comes back? Write one word: first or second.

Real: Press [[Super+Return]]: a terminal opens. Type cd /tmp/agents-demo and press [[Enter]]. Type git status and press [[Enter]]: read it. Type claude and press [[Enter]]. Type: add a line two to hello.txt, and press [[Enter]]. Press [[Esc]] twice. Read the list of points. Press [[Esc]] to leave it. Type /exit and press [[Enter]]. Type git diff and press [[Enter]]: that is the change you can always read.

Stretch: Choose and say why. Before a long job on a project that matters: a checkpoint, a commit, or both?

```hint
The warm-up turns on what the checkpoint tracks: the program's own edits only. In the stretch, ask what survives when the program is closed.
```
```hint
The warm-up: the first, the tracked edit; sed is not tracked. The stretch: both, but the commit is the one that cannot be lost.
```

## check
```check
ask: Does a checkpoint undo what a Bash command changed?
answer: no
proof: claude --help | grep -q -- '--continue'
```

## behind
A checkpoint is a copy of the files the program itself wrote, kept beside the conversation. It cannot see what another program did to your folder, because it never watched.

Git watches everything in the folder, whoever changed it. So the two together make a floor you can trust. The checkpoint is for the fast mistake, git for the one you find an hour later.

```picture
<svg viewBox="0 0 400 100" role="img" aria-label="a checkpoint covers the agent's own edits; git covers every change in the folder">
<g data-step="1"><rect class="line" x="8" y="14" width="150" height="72" rx="4"/><text class="ink" x="83" y="55" text-anchor="middle">checkpoint</text></g>
<g data-step="2"><rect class="mark" x="178" y="4" width="214" height="92" rx="4"/><text class="mark" x="285" y="55" text-anchor="middle">git: every change</text></g>
</svg>
```

Peek: the line that says what the command restores.

```peek
git restore -h 2>&1 | sed -n 1p
```

## mistakes
- Trusting /rewind after the agent ran shell commands that changed files.
- Handing over a long job with uncommitted work in the folder.
- Reading the summary and not the diff.

## quiz
```quiz
q: Which keys open the rewind list from an empty prompt?
a: Esc Esc
q: Which tool is the floor under every undo?
a: git
q: Where does the work run in Remote Control?
a: on your PC
```

## next
Next: which model, how hard it thinks, and the usage limit.

## checked
- Claude Code documentation (checkpointing), 2.1.311: https://code.claude.com/docs/en/checkpointing.md
- Claude Code documentation (remote control), 2.1.311: https://code.claude.com/docs/en/remote-control.md
