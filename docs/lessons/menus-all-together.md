---
id: menus-all-together
title: One kind of menu
part: 1
minutes: 13
needs: [local-model]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: How many tries does the fixer get?
a: two
```

## example
Five menus, five keys, one way to use them.

```keys
Super+U          upkeep: update, snapshots, inventory
Super+W          wallpapers
Super+Shift+E    power
Super+/          every key, searchable
```
```output
type "lock" in the key list: only the lines about lock stay
```

## idea
Every menu is a list. Move with the arrows, type to narrow, Enter does it, Esc leaves with nothing changed.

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

Stretch: Name the key of the menu you would open to see your snapshots, and the key to leave any menu.

```hint
One key leaves them all.
```
```hint
Warm-up and Stretch: Esc leaves. Snapshots are in the upkeep menu, Super+U.
```

## check
```check
ask: Which key lists every key, searchable?
answer: Super+/
proof: grep -q 'Super+/' docs/fedokawaii-guide.md
```

## behind
The menus are small programs of the desktop that draw a list on a layer above your windows. They share one way to read the keyboard, which is why they feel alike. A program that fails to open one never leaves your windows stuck.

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
- Hunting for the right menu: [[Super+/]] finds the key.

## quiz
```quiz
q: Which key leaves a menu with nothing changed?
a: Esc
q: How do you narrow a long list?
a: type
q: Which menu holds snapshots?
a: upkeep
```

## next
Next: git, a commit is one saved step.

## checked
- The fedokawaii Guide §8.1, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
