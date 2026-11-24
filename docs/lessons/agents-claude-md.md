---
id: agents-claude-md
title: CLAUDE.md, the page Claude reads first
part: 3
minutes: 15
needs: [agents-session]
standard: 2
software: claude 2.1
---
## remember
```quiz
q: Which command starts a new conversation with an empty context?
a: /clear
q: Which flag continues the newest conversation of the folder?
a: -c
```

## example
Your own project page for Claude, written and read back.

```bash
mkdir -p /tmp/agents-demo && cd /tmp/agents-demo
printf '# Notes\n\nTests: bash tests/run.sh\nNever edit out/.\n' > CLAUDE.md
cat CLAUDE.md
```
```output
# Notes

Tests: bash tests/run.sh
Never edit out/.
```

## idea
```term CLAUDE
the page CLAUDE.md: plain text that Claude Code reads first in every session of its folder
```

Claude starts each session knowing nothing of yesterday. CLAUDE.md is what it is told first, every time.

Three places count. ~/.claude/CLAUDE.md is yours, for every project. CLAUDE.md in the project folder is for that project. CLAUDE.local.md beside it is yours alone, and stays out of git.

Put in it what is true in every session: how to build, how to test, where things live, what never to touch. Keep it under 200 lines.

A line @path/to/file in CLAUDE.md pulls that file in too. That is an import.

CLAUDE.md is advice, not a lock. Claude treats it as context. To forbid an action for certain, use a permission deny rule or a hook.

## exercise
Warm-up: Predict first. Your project has a rule: never edit the folder out/. Do you write it in CLAUDE.md, in the first message of each session, or both? Write one, and why.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo and press [[Enter]]. Type ls CLAUDE.md ~/.claude/CLAUDE.md and press [[Enter]]. Read which of the two exist. Type claude and press [[Enter]]. Type /memory and press [[Enter]]: a list of the files loaded this session. Read the first line of each. Press [[Esc]]. Type /exit and press [[Enter]].

Stretch: Choose and say why. Four lines are on offer. The test command. Today's bug. The database password. The rule that tests come before the fix. Which belong in CLAUDE.md?

```hint
The warm-up turns on one phrase of the idea: every session. In the stretch, ask of each line: is it true tomorrow, and is it safe in a file?
```
```hint
The warm-up is CLAUDE.md: it is read every time, and a message is read once. The stretch is the test command and the test-first rule. Today's bug passes, and a password never goes in a file that is read aloud to a model.
```

## check
```check
ask: How many lines should one CLAUDE.md stay under?
answer: 200
proof: test -n "$(claude --help)"
```

## behind
At the start, Claude Code reads CLAUDE.md files from the folder you started in and every folder above it, and joins them into the context. Files in subfolders are read later, when Claude opens a file there.

That is why a long CLAUDE.md costs you twice: space in every session, and a rule found less easily among a hundred.

```picture
<svg viewBox="0 0 400 100" role="img" aria-label="the user file and the project file are joined into the context at the start of a session">
<g data-step="1"><rect class="line" x="8" y="8" width="150" height="34" rx="4"/><text class="ink" x="83" y="30" text-anchor="middle">~/.claude/CLAUDE.md</text><rect class="line" x="8" y="58" width="150" height="34" rx="4"/><text class="ink" x="83" y="80" text-anchor="middle">project CLAUDE.md</text></g>
<g data-step="2"><path class="line" d="M158 25H236M230 20L236 25L230 30M158 75H236M230 70L236 75L230 80"/><rect class="mark" x="236" y="8" width="156" height="84" rx="4"/><text class="mark" x="314" y="55" text-anchor="middle">the context</text></g>
</svg>
```

Peek: the file on your own side, as Claude sees it.

```peek
cd /tmp/agents-demo && wc -l CLAUDE.md
```

## mistakes
- Putting today's task in CLAUDE.md: it is stale tomorrow.
- A CLAUDE.md of 600 lines: each rule gets lost among the rest.
- Treating CLAUDE.md as a lock: it is context, and a deny rule is the lock.

## quiz
```quiz
q: Which file holds your own rules for every project?
a: ~/.claude/CLAUDE.md
q: Which command lists the memory files loaded in a session?
a: /memory
q: Which line pulls another file into CLAUDE.md?
a: @path
```

## next
Next: permission modes, and plan mode.

## checked
- Claude Code documentation (memory, CLAUDE.md files), 2.1.311: https://code.claude.com/docs/en/memory.md
