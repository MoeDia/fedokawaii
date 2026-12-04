---
id: agents-headless
title: Headless, Claude as a command
part: 3
minutes: 15
needs: [agents-extend]
standard: 2
software: claude 2.1
---
## remember
```quiz
q: Which exit code of a hook blocks the action?
a: 2
q: What file marks a skill?
a: SKILL.md
```

## example
The flag for one-shot use is in the help.

```bash
claude --help | grep -o -- '--print' | head -1
claude --help | grep -o -- '--output-format' | head -1
```
```output
--print
--output-format
```

## idea
```term headless run
Claude run once from a command line, with no screen to talk to: it answers and exits
```

Type claude -p with your question in quotes and press [[Enter]]. It prints the answer and returns to the prompt. Because it is a plain command, it works in pipes and scripts: cat error.log | claude -p "what failed here?".

The format is chosen with --output-format: text for people, json for a script that reads fields, stream-json for a live feed. The exit code is 0 when it worked.

There is nobody to ask. A call that would need your permission is refused unless you allowed it before, in the settings or with --allowedTools. So a headless job does only what you named.

Use it for the small repeated jobs: a summary of the last commits, a check before a commit.

## exercise
Warm-up: Predict first. A headless run needs to edit a file, and you gave it no permission. What happens? Write one word.

Real: Press [[Super+Return]]: a terminal opens. Type cd /tmp/agents-demo and press [[Enter]]. Type claude -p "say hello in five words" and press [[Enter]]. Read the answer and type echo $? and press [[Enter]]: 0. Type ls | claude -p "which of these is a text file?" and press [[Enter]].

Stretch: Choose and say why. Three jobs: a daily summary of your commits, a long design talk, a pre-commit check of your diff. Which are headless?

```hint
The warm-up turns on one fact: nobody is there to say yes. In the stretch, a headless job has a clear question and a clear end.
```
```hint
The warm-up: the call is refused, the file is not edited. The stretch: the summary and the pre-commit check are headless; the design talk needs a back and forth.
```

## check
```check
ask: Which flag makes Claude answer once and exit?
answer: -p
proof: claude --help | grep -q -- '--print'
```

## behind
Headless is the same program as the interactive one, with the screen removed. It still loads CLAUDE.md and your settings, so it behaves as in a session, and costs the same.

Because the answer is on standard output, you can feed it to the next command. Test it first by hand, and only then put it in a script.

```picture
<svg viewBox="0 0 400 80" role="img" aria-label="text goes into claude -p and the answer comes out to the next command">
<g data-step="1"><rect class="line" x="8" y="20" width="100" height="40" rx="4"/><text class="ink" x="58" y="45" text-anchor="middle">input</text><path class="line" d="M108 40H148M142 35L148 40L142 45"/></g>
<g data-step="2"><rect class="mark" x="148" y="20" width="110" height="40" rx="4"/><text class="mark" x="203" y="45" text-anchor="middle">claude -p</text><path class="line" d="M258 40H298M292 35L298 40L292 45"/><rect class="line" x="298" y="20" width="94" height="40" rx="4"/><text class="ink" x="345" y="45" text-anchor="middle">next</text></g>
</svg>
```

Peek: the output formats.

```peek
claude --help | grep -A2 -- '--output-format <format>' | head -3
```

## mistakes
- Putting a headless call in a script before trying it by hand.
- Allowing every tool to make it work: name only what the job needs.
- Expecting a question back: nobody is there to answer.

## quiz
```quiz
q: Which flag prints the answer and exits?
a: -p
q: Which exit code means it worked?
a: 0
q: Which format is for a script that reads fields?
a: json
```

## next
Next: worktrees, a second copy of the folder for a second job.

## checked
- Claude Code documentation (headless), 2.1.311: https://code.claude.com/docs/en/headless.md
- Claude Code documentation (commands), 2.1.311: https://code.claude.com/docs/en/commands.md
