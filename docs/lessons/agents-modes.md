---
id: agents-modes
title: Permission modes and plan mode
part: 3
minutes: 15
needs: [agents-claude-md]
standard: 2
software: claude 2.1
---
## remember
```quiz
q: Which file holds your own rules for every project?
a: ~/.claude/CLAUDE.md
q: Is CLAUDE.md a lock or advice?
a: advice
```

## example
The program lists its own modes.

```bash
claude --help | grep -o 'acceptEdits' | head -1
claude --help | grep -c -- '--permission-mode'
```
```output
acceptEdits
1
```

## idea
```term permission mode
a setting that decides which actions Claude may do without asking you first
```

Six modes exist. default asks for edits and commands. acceptEdits lets file edits pass. plan lets Claude read and explore but not edit. auto lets everything pass while a checker watches. dontAsk refuses whatever would ask. bypassPermissions lets everything pass with no checks.

[[Shift+Tab]] cycles through the common ones. The bottom line of the screen names the mode you are in.

```term plan mode
Claude reads and explores, then writes a plan; nothing is edited until you approve the plan
```

Use plan mode when the job is big or unclear. You read the plan, fix it in words, and only then let work start.

bypassPermissions is for a container or a virtual machine, never for your own PC. Deny rules in settings hold in every mode, even that one.

## exercise
Warm-up: Predict first. You ask Claude to rename a function used in forty files. Which mode do you start in, and why?

Real: Press [[Super+Return]]: a terminal opens. Type cd /tmp/agents-demo and press [[Enter]]. Type claude and press [[Enter]]. Press [[Shift+Tab]] and read the bottom line. Press it again, and again, until you have seen plan mode. Type: write a plan to add a line saying hello to a new file hello.txt, and press [[Enter]]. Read the plan. At its question, choose No, keep planning. Type /exit and press [[Enter]].

Stretch: Choose and say why. You must delete a folder of old logs. Do you allow rm once, allow it for the whole session, or write a deny rule for the folder you must keep?

```hint
The warm-up turns on one word of the idea: unclear. In the stretch, a deny rule is the only one of the three that no mode overrides.
```
```hint
The warm-up is plan mode: the change is wide, so read the plan before one file moves. The stretch is allow once, and a deny rule for the folder you must keep, so a slip cannot reach it.
```

## check
```check
ask: Which mode lets Claude explore and write a plan but edit nothing?
answer: plan
proof: claude --help | grep -q -- '--permission-mode'
```

## behind
Each time Claude wants to run a tool, a rule is looked up. First the deny rules, then the ask rules, then the allow rules. The first that matches decides; no match means the mode decides.

That order is why a deny rule beats everything. It is checked first and cannot be overridden by an allow.

```picture
<svg viewBox="0 0 400 90" role="img" aria-label="a request meets deny rules, then ask rules, then allow rules, then the mode">
<g data-step="1"><rect class="line" x="8" y="26" width="80" height="38" rx="4"/><text class="ink" x="48" y="50" text-anchor="middle">deny</text><rect class="line" x="108" y="26" width="80" height="38" rx="4"/><text class="ink" x="148" y="50" text-anchor="middle">ask</text></g>
<g data-step="2"><rect class="line" x="208" y="26" width="80" height="38" rx="4"/><text class="ink" x="248" y="50" text-anchor="middle">allow</text><rect class="mark" x="308" y="26" width="84" height="38" rx="4"/><text class="mark" x="350" y="50" text-anchor="middle">the mode</text></g>
</svg>
```

Peek: the flag that starts a session in a chosen mode.

```peek
claude --help | grep -o -- '--permission-mode' | head -1
```

## mistakes
- Using bypassPermissions on your own PC to save a few clicks: one slip then has no brake.
- Approving a plan without reading it: that is the same as no plan.
- Allowing a whole command such as rm: allow one pattern, not the command.

## quiz
```quiz
q: Which keys cycle the permission modes?
a: Shift+Tab
q: Which rules are checked first?
a: deny
q: In which mode is nothing edited until you approve?
a: plan
```

## next
Next: herdr, a room for several agents.

## checked
- Claude Code documentation (permission modes), 2.1.311: https://code.claude.com/docs/en/permission-modes.md
- Claude Code documentation (permissions, rule order), 2.1.311: https://code.claude.com/docs/en/permissions.md
