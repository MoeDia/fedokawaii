---
id: agents-task
title: One real task, done well and done badly
part: 3
minutes: 20
needs: [agents-parallel]
standard: 2
software: claude 2.1
---
## remember
```quiz
q: Which keys open the rewind list from an empty prompt?
a: Esc Esc
q: How many agents should one worktree hold?
a: one
```

## example
The same task, asked two ways. The job is the same; the first ask is the bad one.

```bash
printf 'make it better\n'
printf 'in hello.txt, add a line "two"; do not touch other files; show me git diff\n'
```
```output
make it better
in hello.txt, add a line "two"; do not touch other files; show me git diff
```

## idea
```term brief
the lines you give an agent first: the goal, the files, what done looks like, what not to touch
```

Badly: "make it better", in the main folder, with changes uncommitted, in the mode that never asks. The agent guesses the goal, edits what it likes, and you read the summary and trust it. If it is wrong you cannot see where.

Well, in six steps:
- Commit what you have. A clean folder is the floor.
- Plan first: [[Shift+Tab]] until plan mode, so it reads and proposes and edits nothing.
- Write the brief: goal, files, done, not to touch.
- Approve the plan, and let it work in a worktree.
- Read git diff, not the summary. Run the test.
- Commit it or throw it away. If the summary and the diff differ, the diff is right.

The well way takes ten minutes more. The bad way can cost the afternoon.

## exercise
Warm-up: Predict first. Which of the six steps would have caught "the agent edited a file I never mentioned"? Write one word.

Real: Press [[Super+Return]]: a terminal opens. Type cd /tmp/agents-demo and press [[Enter]]. Type git status and press [[Enter]]: it must be clean; if not, commit. Type claude and press [[Enter]]. Press [[Shift+Tab]] until the plan mode shows. Type: in hello.txt add a line three; do not touch other files; done is git diff shows only that line. Press [[Enter]]. Read the plan. Approve it. Type /exit and press [[Enter]]. Type git diff and press [[Enter]]: one line added, nothing else. Type git commit -am three and press [[Enter]].

Stretch: Write your own brief for a job you have: four lines, goal, files, done, not to touch. Which of the four would the agent get wrong first if you left it out, and why?

```hint
The warm-up turns on reading what changed, not what the agent says changed. In the stretch, the hardest line is the last: what it must not touch.
```
```hint
The warm-up: diff. The stretch: if your brief has no "done", the agent decides it and so decides when to stop.
```

## check
```check
ask: Which do you read after the job: the summary or the diff?
answer: the diff
proof: git --version | grep -q git
```

## behind
The agent does what the words say, with everything it can reach. A brief narrows the reach. Plan mode checks it before any file changes. The worktree contains the damage. The diff tells you what really happened.

None of it is clever. It is the discipline of handing a job to a person you have just met. Keep it every time: the agent is quick enough to make a large mistake before your tea is cold.

```picture
<svg viewBox="0 0 400 100" role="img" aria-label="six steps in a row: commit, plan, brief, work, diff, keep or drop">
<g data-step="1"><rect class="line" x="8" y="30" width="56" height="40" rx="4"/><rect class="line" x="72" y="30" width="56" height="40" rx="4"/><rect class="line" x="136" y="30" width="56" height="40" rx="4"/></g>
<g data-step="2"><rect class="mark" x="200" y="30" width="56" height="40" rx="4"/><rect class="mark" x="264" y="30" width="56" height="40" rx="4"/><rect class="mark" x="328" y="30" width="56" height="40" rx="4"/></g>
</svg>
```

Peek: what git says on a clean folder is an empty line.

```peek
git status --short | wc -l
```

## mistakes
- "Make it better" as the whole brief.
- Starting with uncommitted work in the folder.
- Trusting the summary and skipping the diff.

## quiz
```quiz
q: Which mode proposes and edits nothing?
a: plan
q: What do you read after the job?
a: the diff
q: What does a brief name that the agent must leave alone?
a: what not to touch
```

## next
Next: the course goes on from here.

## checked
- Claude Code documentation (permission modes, plan mode), 2.1.311: https://code.claude.com/docs/en/permission-modes.md
- Claude Code documentation (best practices, memory), 2.1.311: https://code.claude.com/docs/en/memory.md
