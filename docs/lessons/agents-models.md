---
id: agents-models
title: Model, effort and the usage limit
part: 3
minutes: 15
needs: [agents-rewind]
standard: 2
software: claude 2.1
---
## remember
```quiz
q: Which keys open the rewind list from an empty prompt?
a: Esc Esc
q: Which flag makes a worktree?
a: -w
```

## example
The model and the effort are flags, and both are listed in the help.

```bash
claude --help | grep -o -- '--model' | head -1
claude --help | grep -o -- '--effort' | head -1
```
```output
--model
--effort
```

## idea
```term effort
how long the model thinks before it answers: low is quick and cheap, max is slow and thorough
```

```term usage limit
the work your plan allows in a session and in a week; Claude Code says so when you reach it
```

/model switches the model and saves it as your default; claude --model NAME starts one session on it. The names include sonnet, opus, haiku and fable, and opusplan, which plans with one and does the work with another. /effort sets how hard it thinks, from low to max.

Match the job to the pair. A rename across a folder needs a quick model at low effort. A design that must be right needs the strong one, high.

/usage shows what the session used and where your plan stands. When you reach the limit you read "You've hit your session limit" or "You've hit your weekly limit". The pages give no number of messages per plan, so no one can tell you one; look at /usage instead.

Work that was queued behind the limit is not lost: the conversation is still there, and -c continues it.

## exercise
Warm-up: Predict first. You ask for a one-word rename in 40 files. Which effort fits: low or max? Write one word.

Real: Press [[Super+Return]]: a terminal opens. Type claude and press [[Enter]]. Type /model and press [[Enter]]: read the choices, then press [[Esc]]. Type /effort and press [[Enter]]: read the levels, then press [[Esc]]. Type /usage and press [[Enter]]: read where you stand. Type /exit and press [[Enter]].

Stretch: Choose and say why. A job to plan a big change, then do it: one model for both, or opusplan?

```hint
The warm-up turns on how hard the job is, not how big. In the stretch, ask which half needs judgment.
```
```hint
The warm-up: low, the job is mechanical. The stretch: opusplan, the planning needs judgment and the doing is plain work.
```

## check
```check
ask: Which command shows how much of your plan you have used?
answer: /usage
proof: claude --help | grep -q -- '--effort'
```

## behind
A bigger model and a higher effort cost more of the same limit. The limit does not care whether the answer was good, only how much work it took.

So the habit is to start low and go up when the answer is thin, not to start at max and run dry on Wednesday.

```picture
<svg viewBox="0 0 400 100" role="img" aria-label="a quick model at low effort for plain jobs, the strong one at high effort for judgment">
<g data-step="1"><rect class="line" x="8" y="14" width="170" height="72" rx="4"/><text class="ink" x="93" y="55" text-anchor="middle">plain job: low</text></g>
<g data-step="2"><rect class="mark" x="222" y="14" width="170" height="72" rx="4"/><text class="mark" x="307" y="55" text-anchor="middle">judgment: high</text></g>
</svg>
```

Peek: the line that says what the flag takes.

```peek
claude --help | grep -- '--effort' | wc -l
```

## mistakes
- Max effort for a mechanical job.
- Reaching the limit in the middle of a job nobody committed.
- Quoting a plan's limit from memory; read /usage.

## quiz
```quiz
q: Which command switches the model?
a: /model
q: Which command shows the plan's usage?
a: /usage
q: Which flag sets how hard it thinks?
a: --effort
```

## next
Next: herdr with several agents, no collisions.

## checked
- Claude Code documentation (model configuration), 2.1.311: https://code.claude.com/docs/en/model-config.md
- Claude Code documentation (costs), 2.1.311: https://code.claude.com/docs/en/costs.md
