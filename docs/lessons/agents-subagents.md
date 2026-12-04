---
id: agents-subagents
title: Subagents, a helper with its own room
part: 3
minutes: 15
needs: [agents-herdr]
standard: 2
software: claude 2.1
---
## remember
```quiz
q: Which state means the agent waits for your answer?
a: blocked
q: Which keys list all herdr keys?
a: Ctrl+B ?
```

## example
The program takes helpers as a flag, and lists the ones running in the background.

```bash
claude --help | grep -o -- '--agents' | head -1
claude agents --help | sed -n 1p
```
```output
--agents
Usage: claude agents [options]
```

## idea
```term subagent
a helper Claude starts for one job, with its own context window, tools and rules
```

```term context window
all Claude holds in mind at once: your words, the files it read, its answers
```

A subagent does not see your conversation. You give it a job in words, it works in its own room, and only its short answer comes back. The big reading it did stays out of your main window.

That is the use: a search through forty files, a review, a test run with long output. Your main conversation stays small and sharp.

Three come built in: Explore reads and searches, Plan plans, general-purpose does the rest. Your own live in a Markdown file in [[.claude/agents/]] of the project or in [[~/.claude/agents/]] for every project. Two lines of its top matter are required: name and description. The description tells Claude when to use it.

A subagent costs from the same usage as your main conversation. It saves room, not money.

## exercise
Warm-up: Predict first. A subagent must review a file. It is told only: review it. What does it not know? Write one thing.

Real: Press [[Super+Return]]: a terminal opens. Type cd /tmp/agents-demo and press [[Enter]]. Type claude and press [[Enter]]. Type: use the Explore subagent to count the files in this folder, and press [[Enter]]. Watch the line that names the subagent. Read the answer. Type /context and press [[Enter]]: read how small the context is. Type /exit and press [[Enter]].

Stretch: Choose and say why. Three jobs: find every use of one function in a big project, fix one typo you see on screen, review a long diff. Which go to a subagent?

```hint
The warm-up turns on one fact: a subagent does not see your conversation. In the stretch, ask which jobs read a lot and answer in a few lines.
```
```hint
The warm-up: it does not know what you decided earlier, nor what the file is for, so say it in the job. The stretch: the search and the diff review read much and answer short, so subagents; the typo is faster done by yourself.
```

## check
```check
ask: Does a subagent see your conversation with Claude?
answer: no
proof: claude agents --help | grep -q 'background agents'
```

## behind
A subagent is one more conversation that Claude starts and reads the end of. Because it has a window of its own, the files it opened are not in yours. When it ends, only its last message comes back as a tool result.

So write the job as if to a colleague who just walked in: the goal, the files, what done looks like. A vague job gives a vague answer, at the cost of a whole window.

```picture
<svg viewBox="0 0 400 100" role="img" aria-label="the main conversation sends a job to a subagent with its own window; only a short answer returns">
<g data-step="1"><rect class="line" x="8" y="20" width="120" height="60" rx="4"/><text class="ink" x="68" y="55" text-anchor="middle">main</text></g>
<g data-step="2"><path class="line" d="M128 40H198M192 35L198 40L192 45"/><rect class="mark" x="198" y="10" width="194" height="80" rx="4"/><text class="mark" x="295" y="34" text-anchor="middle">subagent</text><text class="ink" x="295" y="62" text-anchor="middle">reads many files</text><path class="line" d="M198 66H128M134 61L128 66L134 71"/></g>
</svg>
```

Peek: the line that says what this command is for.

```peek
claude agents --help | sed -n 3p
```

## mistakes
- A one-word job: the subagent knows nothing of your talk, so it guesses.
- Sending a tiny job to a subagent: the start-up costs more than the job.
- Thinking it is free: it counts toward the same limits.

## quiz
```quiz
q: What comes back from a subagent?
a: a short answer
q: Where do your own subagents live?
a: .claude/agents
q: Which built-in subagent reads and searches?
a: Explore
```

## next
Next: skills, hooks and MCP, three ways to teach Claude more.

## checked
- Claude Code documentation (subagents), 2.1.311: https://code.claude.com/docs/en/sub-agents.md
- Claude Code documentation (context window), 2.1.311: https://code.claude.com/docs/en/context-window.md
