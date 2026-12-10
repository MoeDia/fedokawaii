---
id: menus-all-together
title: One kind of menu
part: 1
minutes: 13
needs: [local-model]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: How many tries does the fixer get?
a: two
```

## example
Five menus, five keys, one way to use them.

```keys
Super+U          the system: update, undo, learn, typing, chess
Super+X          quick settings
Super+Space      the launcher: every program
Super+Shift+E    power
Super+/          every key, searchable
```
```output
type "lock" in the key list: only the lines about lock stay
```

## idea
Every menu is a list. Move with the arrows, [[Enter]] does it, [[Esc]] leaves with nothing changed. A long list narrows as you type. In a short menu, each row has a letter of its own instead: u is update, l is lock.

```term menu
a panel of rows to choose from; arrows or the mouse pick, Enter does it
```
```term narrow
type letters so only the lines that match stay in the list
```

Learn it once and the next menu is already known.

## exercise
Warm-up: Predict first. You open a menu by mistake. Which key undoes it?

Real: Press [[Super+/]]. Type lock and watch the list narrow. Press [[Esc]]. Press [[Super+U]], move with [[Down]], and press [[Esc]]. Press [[Super+Shift+E]] and press [[Esc]].

Stretch: Name the two keys that undo the last update: the menu's, then the row's letter. And the key to leave any menu. Which of the three do you press first, and why?

```hint
One key leaves them all.
```
```hint
Warm-up and Stretch: Esc leaves. The system menu is Super+U, and n is undo last update: it shows the snapshots first.
```

## check
```check
ask: Which key lists every key, searchable?
answer: Super+/
proof: grep -q 'Super+/' docs/fedokawaii-guide.md
```

## behind
One program, kawa-panel, draws most of these menus on a layer above your windows. A key asks it, and it answers with your choice. The keyboard is read in one place, which is why they feel alike.

```picture
<svg viewBox="0 0 440 90" role="img" aria-label="five keys open five lists; one set of keys works in all">
<g data-step="1"><rect class="line" x="8" y="14" width="150" height="30" rx="2"/><text class="ink" x="83" y="34" text-anchor="middle">five keys</text></g>
<g data-step="2"><rect class="line" x="190" y="14" width="110" height="30" rx="2"/><text class="ink" x="245" y="34" text-anchor="middle">a list</text></g>
<g data-step="3"><rect class="mark" x="332" y="14" width="100" height="30" rx="2"/><text class="mark" x="382" y="34" text-anchor="middle">same keys</text></g>
</svg>
```

Peek: the key list's source, line count.

```peek
wc -l ~/.config/fedokawaii/keybinds.txt
```

## mistakes
- Pressing Enter to look: Enter does the choice.
- Scrolling a long list: type to narrow it.
- Typing a name in a short menu: there a letter is a row's own key, and does it.
- Hunting for the right menu: [[Super+/]] finds the key.

## quiz
```quiz
q: Which key leaves a menu with nothing changed?
a: Esc
q: How do you narrow a long list?
a: type
q: Which letter is undo last update in the system menu?
a: n
```

## next
Next: git, a commit is one saved step.

## checked
- The fedokawaii Guide §8.1, 1: https://github.com/MoeDia/FK1.0/blob/main/docs/fedokawaii-guide.md
