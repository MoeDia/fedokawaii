---
id: agents-session
title: Claude Code, one session from start to finish
part: 3
minutes: 15
needs: [harmony-services]
standard: 2
software: claude 2.1
---
## remember
```quiz
q: What is a program that keeps running and waits for requests called?
a: a service
q: What do you call a program that asks a service something?
a: a client
```

## example
The program names itself and its newest-conversation flag, without opening a session.

```bash
claude --help | head -1
claude --help | grep -c -- '-c, --continue'
```
```output
Usage: claude [options] [command] [prompt]
1
```

## idea
```term Claude session
one conversation with Claude Code, kept with the folder it was started in
```

```term context
everything Claude holds in mind during a session: your words, its answers, the files it read
```

The context is not endless. When it fills up, the oldest parts are summarised. That is called compacting.

[[Enter]] sends your words. Claude may then read files, run commands and edit files, and asks you before doing so.

/clear starts a new conversation with empty context. /compact summarises the old one to make room. [[Ctrl+C]] stops what Claude is doing.

claude -c continues the newest conversation of the folder you are in. claude -r lists the older ones and you pick.

The rule for a good day: one job, one session. When the job changes, /clear.

## exercise
Warm-up: Predict first. You worked an hour on the bar, and now want help with a recipe note. /clear or /compact? Write one, and why.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo and press [[Enter]]. Type claude and press [[Enter]]: the session opens. Type /context and press [[Enter]]: a grid shows what fills the memory. Read which part is biggest. Type /exit and press [[Enter]]: the session ends. Type claude -c and press [[Enter]]: the same conversation is back. Type /exit and press [[Enter]] again. Type claude -r and press [[Enter]]: a list of your sessions in this folder. Press [[Esc]] to leave it.

Stretch: Choose and say why. A session has run for three hours on one big job and answers slowly and forgets early choices. Do you keep going, /compact, or /clear and start again from a short note?

```hint
The warm-up turns on one word of the idea: job. In the stretch, a summary keeps what matters and drops the rest.
```
```hint
The warm-up is /clear: a new job needs an empty context. The stretch is /compact, with a line on what to keep, for the same job. /clear fits when you can restate the job in two lines.
```

## check
```check
ask: Which command starts a new conversation with an empty context?
answer: /clear
proof: claude --help | grep -q -- '--continue'
```

## behind
Claude Code runs on your PC. The model itself runs on Anthropic's servers: each turn sends the whole context there, and the answer comes back. A longer context means more to send, so more cost and more chance that an early detail gets lost.

That is why /context matters. It is the gauge on the dashboard.

```picture
<svg viewBox="0 0 400 100" role="img" aria-label="your PC sends the whole context to the servers each turn; the answer comes back and is added to the context">
<g data-step="1"><rect class="line" x="8" y="20" width="120" height="60" rx="4"/><text class="ink" x="68" y="55" text-anchor="middle">your PC</text></g>
<g data-step="2"><path class="line" d="M128 36H264M258 31L264 36L258 41"/><text class="ink" x="196" y="28" text-anchor="middle">all the context</text><rect class="mark" x="264" y="20" width="128" height="60" rx="4"/><text class="mark" x="328" y="55" text-anchor="middle">the model</text></g>
<g data-step="3"><path class="line" d="M264 66H134M140 61L134 66L140 71"/><text class="ink" x="196" y="86" text-anchor="middle">one answer</text></g>
</svg>
```

Peek: the flags are listed by the program itself.

```peek
claude --help | grep -c -- '-c, --continue'
```

## mistakes
- Running every job in one long session: the context fills with old matter.
- Typing /clear in the middle of a job: the work is not lost, but what it knew is.
- Starting claude in your home folder: it may read far more than the job needs.

## quiz
```quiz
q: Which command summarises the old conversation to make room?
a: /compact
q: Which flag continues the newest conversation of the folder?
a: -c
q: Which command shows how full the context is?
a: /context
```

## next
Next: CLAUDE.md, the page Claude reads first in every session.

## checked
- Claude Code documentation (quickstart, commands, context window), 2.1.311: https://code.claude.com/docs/en/commands.md
- Claude Code documentation (context window), 2.1.311: https://code.claude.com/docs/en/context-window.md
- Claude Code documentation (quickstart), 2.1.311: https://code.claude.com/docs/en/quickstart.md
