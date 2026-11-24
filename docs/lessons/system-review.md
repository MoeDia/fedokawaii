---
id: system-review
title: The whole system, once more
part: 1
minutes: 13
needs: [snapshots-in-practice]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Does a snapshot survive a wiped disk?
a: no
```

## example
A day at the desk touches every part you learnt. Here is one in keys.

```keys
Super+Return     a terminal
Super+Shift+W    the other theme
Super+Escape     lock, then back
Super+U          the system menu, then Esc
```
```output
four keys, four parts of the desktop, nothing broken
```

## idea
You now know the pieces: the keys, the menus, the theme, the lock, the power menu, your home and the snapshots. This lesson joins them.

```term review
using old ideas again so they stay, instead of learning a new one
```

Each earlier idea comes back as a question below. If one is slow, open its lesson again.

## exercise
Warm-up: Predict first. Name the key for the power menu and its two rows that keep your windows.

Real: Press [[Super+Return]], type kawa-theme get and press [[Enter]]. Press [[Super+Shift+W]]. Type pwd and press [[Enter]]. Press [[Super+U]], then n, and type your password to look at the snapshots. Press [[Enter]] with nothing typed.

Stretch: Your update broke a config and you have no snapshot of your own. List two things the desktop already did that help you. Now explain it in your own words: type nvim ~/notes/explain-system.md and press [[Enter]], then i. Write in one short paragraph how the keys, menus, lock, power menu and snapshots fit together. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
Think of what runs before an update and around dnf.
```
```hint
Warm-up: Super+Shift+E, lock and sleep. Stretch: a snapshot before the update, and the fixer's two tries. Your note holds: keys open menus, and Esc leaves any menu; the lock hides the desktop; the power menu keeps or closes programs; snapshots undo mistakes but are not a backup.
```

## check
```check
ask: Which key opens the power menu?
answer: Super+Shift+E
proof: grep -q 'Super+Shift+E' bin/kawa-power
```

## behind
Nothing here is separate. The theme link, the menus, the lock and the snapshots are small parts of one design, each doing one job. A snapshot before every update means a mistake costs one restore, not an evening.

```picture
<svg viewBox="0 0 440 90" role="img" aria-label="keys, menus, theme, lock, home, snapshots form one system">
<g data-step="1"><rect class="line" x="8" y="14" width="100" height="30" rx="2"/><text class="ink" x="58" y="34" text-anchor="middle">keys, menus</text></g>
<g data-step="2"><path class="line" d="M108 29 H140"/><rect class="line" x="140" y="14" width="152" height="30" rx="2"/><text class="ink" x="216" y="34" text-anchor="middle">theme, lock, home</text></g>
<g data-step="3"><path class="line" d="M292 29 H324"/><rect class="mark" x="324" y="14" width="110" height="30" rx="2"/><text class="mark" x="379" y="34" text-anchor="middle">snapshots</text></g>
</svg>
```

Peek: how long this session has run.

```peek
uptime -p
```

## mistakes
- Skipping the questions: remembering is how it stays.
- Treating snapshots as backups.
- Forgetting that Esc leaves any menu.

## quiz
```quiz
q: Which command names the theme in use?
a: kawa-theme get
q: Which key locks the screen?
a: Super+Escape
q: What is written ~?
a: your home folder
```

## next
Next: Neovim, never stuck.

## checked
- The fedokawaii Guide §6.6, §9.1, §10.1, §37.2, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
