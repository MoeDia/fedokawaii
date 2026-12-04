---
id: agents-extend
title: Skills, hooks and MCP
part: 3
minutes: 15
needs: [agents-subagents]
standard: 2
software: claude 2.1
---
## remember
```quiz
q: Where do your own subagents live?
a: .claude/agents
q: Does a subagent see your conversation?
a: no
```

## example
The program manages MCP servers with its own commands.

```bash
claude mcp --help | grep -c '^  add '
claude mcp --help | grep -o '^  list' 
```
```output
1
  list
```

## idea
```term skill
a folder with a file SKILL.md: a recipe Claude reads when the job fits it
```

```term hook
a shell command that runs by itself when an event happens, such as before a tool runs
```

```term MCP
a standard plug: a program that gives Claude new tools, such as a database or a tracker
```

The three differ in who decides. A skill is read when Claude judges it fits, or when you call it by name. A hook runs every time its event happens, and Claude cannot skip it. An MCP server adds tools that Claude may call.

Skills live in [[~/.claude/skills/NAME/]] or [[.claude/skills/NAME/]]. Hooks are set in the settings file, one event each: PreToolUse, PostToolUse, Notification, SessionStart, Stop. A hook that exits with code 2 blocks the action.

An MCP server is added with claude mcp add. Inside a session, /mcp shows which are connected.

When you need a thing done every time, use a hook, not a sentence in CLAUDE.md. CLAUDE.md is advice; a hook is a rule.

## exercise
Warm-up: Predict first. You want a formatter to run after every file Claude edits. Skill, hook or MCP? Write one word.

Real: Press [[Super+Return]]: a terminal opens. Type claude mcp list and press [[Enter]]: read what is configured, perhaps nothing. Type claude and press [[Enter]]. Type /mcp and press [[Enter]], read it, press [[Esc]]. Type /hooks and press [[Enter]]: read the events, press [[Esc]]. Type /exit and press [[Enter]].

Stretch: Choose and say why. Three wishes: always say the date in answers, never let Claude touch the .env file, let Claude read your tracker. Which is a skill or advice, which a hook or deny rule, which MCP?

```hint
The warm-up asks for something that must happen every time, without Claude choosing. In the stretch, "never" is a rule, not advice.
```
```hint
The warm-up is a hook, run after each edit. The stretch: the date is advice in CLAUDE.md or a skill, the .env is a hook or deny rule, the tracker is an MCP server.
```

## check
```check
ask: Which of the three runs every time its event happens, and cannot be skipped?
answer: hook
proof: claude mcp --help | grep -q '^  add '
```

## behind
A hook is run by the program, not by Claude. Claude does not decide to call it, so its model cannot forget it. That is also why a hook is serious: a wrong one blocks or breaks every action of its event.

A skill costs little while unused: only its name and description sit in the context, and the body is read when it is needed. An MCP server's tool list is in the context all the time, so add only the ones you use.

```picture
<svg viewBox="0 0 400 90" role="img" aria-label="a skill is read when it fits, a hook runs on its event, an MCP server adds tools">
<g data-step="1"><rect class="line" x="8" y="22" width="120" height="46" rx="4"/><text class="ink" x="68" y="50" text-anchor="middle">skill: read</text></g>
<g data-step="2"><rect class="mark" x="140" y="22" width="120" height="46" rx="4"/><text class="mark" x="200" y="50" text-anchor="middle">hook: runs</text><rect class="line" x="272" y="22" width="120" height="46" rx="4"/><text class="ink" x="332" y="50" text-anchor="middle">MCP: tools</text></g>
</svg>
```

Peek: the commands of claude mcp.

```peek
claude mcp --help | grep -E '^  (add|get|list|remove) '
```

## mistakes
- A rule in CLAUDE.md that must never break: use a hook or a deny rule.
- Adding many MCP servers: their tool lists fill the context.
- A hook that prints a lot: it clogs the session.

## quiz
```quiz
q: Which exit code of a hook blocks the action?
a: 2
q: Which command adds an MCP server?
a: claude mcp add
q: What file marks a skill?
a: SKILL.md
```

## next
Next: headless, Claude as a command in a script.

## checked
- Claude Code documentation (skills), 2.1.311: https://code.claude.com/docs/en/skills.md
- Claude Code documentation (hooks guide), 2.1.311: https://code.claude.com/docs/en/hooks-guide.md
- Claude Code documentation (MCP), 2.1.311: https://code.claude.com/docs/en/mcp.md
