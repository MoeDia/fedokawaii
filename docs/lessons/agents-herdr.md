---
id: agents-herdr
title: herdr, a room for several agents
part: 3
minutes: 15
needs: [agents-modes]
standard: 2
software: herdr 0.9
---
## remember
```quiz
q: Which keys cycle the permission modes?
a: Shift+Tab
q: In which mode is nothing edited until you approve?
a: plan
```

## example
The program names itself, without opening a window.

```bash
herdr --help | head -1
herdr --version
```
```output
herdr — terminal workspace manager for AI coding agents
herdr 0.9.5
```

## idea
```term herdr
a terminal program of panes, one agent in each, that shows which of them needs you
```

```term pane
one rectangle of a terminal with its own program in it
```

In the launcher it is called Agents. Each Claude Code session runs in a pane of its own. The sidebar shows the state of each one.

Four states matter. working: it is busy. blocked: it asks you something and waits. idle: it is done and waiting for words. done: idle, and you have not looked yet.

A blocked agent turns its pane, tab and workspace blocked too. So you see from afar where you are needed.

The prefix key is [[Ctrl+B]]. Press it, then a key. [[Ctrl+B]] then [[?]] lists them all. [[Ctrl+B]] then [[Q]] detaches: the agents go on working, and herdr brings them back when you type herdr.

One job for each pane. Two agents that edit the same files in one folder will collide.

## exercise
Warm-up: Predict first. Two agents work in one folder. One renames a function, the other edits a file that calls it. What goes wrong? Write one, and why.

Real: Press [[Super+Return]]: a terminal opens. Type herdr and press [[Enter]]. Press [[Ctrl+B]], then [[?]]: the keys. Press [[Esc]]. Press [[Ctrl+B]], then [[V]]: a second pane opens to the right. In each pane type claude and press [[Enter]]. Ask one of them: list the files here. Watch the sidebar change. Press [[Ctrl+B]], then [[Q]]: herdr detaches. Type herdr and press [[Enter]]: the panes are back.

Stretch: Choose and say why. Three jobs: a fix in the bar, a lesson to write, a test run that takes ten minutes. Which run in panes at the same time, and which wait?

```hint
The warm-up turns on one idea: two writers, one file set. In the stretch, ask which jobs touch the same files.
```
```hint
The warm-up: the second agent edits against a name that is gone; its work breaks. The stretch: the bar, the lesson and the test run touch different files, so all three can run, each in its own pane.
```

## check
```check
ask: Which keys detach herdr and leave the agents running?
answer: Ctrl+B then Q
proof: herdr --version | grep -q '^herdr '
```

## behind
herdr runs a server in the background. The window you see is only a client of it. That is why detaching does not stop the agents: the server keeps the panes and their programs.

To tell the states, herdr reads the bottom of each pane's screen and matches it against known prompts. So an unexpected prompt can show as idle, and the sidebar is a hint, not a promise.

```picture
<svg viewBox="0 0 400 100" role="img" aria-label="the herdr window is a client of a server that holds the panes; detaching closes only the window">
<g data-step="1"><rect class="line" x="8" y="20" width="110" height="60" rx="4"/><text class="ink" x="63" y="55" text-anchor="middle">window</text></g>
<g data-step="2"><path class="line" d="M118 50H168M162 45L168 50L162 55"/><rect class="mark" x="168" y="10" width="224" height="80" rx="4"/><text class="mark" x="280" y="34" text-anchor="middle">server</text><text class="ink" x="280" y="62" text-anchor="middle">pane  pane  pane</text></g>
</svg>
```

Peek: the version that runs on this PC.

```peek
herdr --version
```

## mistakes
- Two agents on one folder at once: they overwrite each other.
- Trusting idle blindly: an odd prompt may look idle, so glance at the pane.
- Closing the terminal and thinking all is lost: detach and reattach brings it back.

## quiz
```quiz
q: Which state means the agent waits for your answer?
a: blocked
q: Which keys list all herdr keys?
a: Ctrl+B ?
q: What holds the panes when the window is closed?
a: the server
```

## next
Next: one real task, done well in herdr, and once badly on purpose.

## checked
- herdr, README and release v0.9.5, 0.9.5: https://github.com/herdrdev/herdr
- herdr documentation (keyboard), 0.9.5: https://herdr.dev/docs/keyboard/
- herdr documentation (agents, states), 0.9.5: https://herdr.dev/docs/agents/
- herdr documentation (session state, detach), 0.9.5: https://herdr.dev/docs/session-state/
