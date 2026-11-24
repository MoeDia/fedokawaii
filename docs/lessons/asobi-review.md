---
id: asobi-review
title: A month of play
part: 1
minutes: 11
needs: [asobi-daily-use]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which chord puts a page back at its own size?
a: Ctrl+0
```

## example
The three words you will read most, from a terminal. Your answer differs with what runs.

```keys
kawa-asobi state   the world's state as one word
```
```output
off
```

## idea
After a month, look the play world over: what it is doing, what it can reach, what it costs.

kawa-asobi state says off, starting, front, away, or frozen. A frozen game costs no processor and no card; Steam alone, away, works at a small share. close ends Steam as its own menu ends it, so its saves reach its servers.

Disk use: games are large and come again from Steam. Uninstall a finished one in Steam itself.

Last, the walls. The world's user has no password, no shell, no sudo, and sees only the drop folder of your home. If something odd happens in there, it cannot reach your files.

## exercise
Warm-up: Predict first. A game is frozen behind the desktop. What does kawa-asobi state say, and how much of the processor does the game use?

Real: Press [[Super+Return]]: a terminal opens. Type kawa-asobi state and press [[Enter]]: read the word. Type df -h /home and press [[Enter]]: the disk the world and your files share. Type ls -ld ~/Drop and press [[Enter]]: a link to the folder the world also reads. Press [[Super+U]], then p: the asobi window, with no close while the world is off. Press [[Esc]]: it closes.

Stretch: Choose and say why. Your disk is nearly full and a finished game takes 60 GB. Do you delete it in Steam, or by hand in the world's folder? Then find the gap: a friend says the world cannot see your files at all. What can it see? Now explain it in your own words: type nvim ~/notes/explain-asobi.md and press [[Enter]], then i. Write what the play world is, and what it can and cannot reach. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
In the warm-up, read what the idea says about a frozen game. In the stretch, read the last paragraph of the idea.
```
```hint
The warm-up: frozen, and none. The stretch: in Steam itself, which knows its own files and can fetch the game again. The world sees the drop folder, ~/Drop. Your note holds: its own user on its own screen, not a virtual machine; a frozen game uses no processor; no password, no shell, no sudo; only ~/Drop is shared.
```

## check
```check
ask: What is the name of the one folder in your home that the play world can also read?
answer: Drop
proof: grep -qF '`~/Drop` for you' docs/fedokawaii-guide.md
```

## behind
The world is a user on a screen of its own, not a virtual machine. A game gets the card natively, at no cost in frames.

```picture
<svg viewBox="0 0 400 112" role="img" aria-label="your home and the world's home share one disk; only the drop folder is reachable from both">
<g data-step="1"><rect class="line" x="8" y="24" width="112" height="56" rx="2"/><text class="ink" x="64" y="56" text-anchor="middle">your home</text></g>
<g data-step="2"><rect class="line" x="280" y="24" width="112" height="56" rx="2"/><text class="ink" x="336" y="56" text-anchor="middle">world's home</text></g>
<g data-step="3"><path class="mark" d="M120 52 H156 M244 52 H280"/><rect class="mark" x="156" y="32" width="88" height="40" rx="2"/><text class="mark" x="200" y="57" text-anchor="middle">drop</text></g>
</svg>
```

Peek: how full the disk under your home is, the same disk the world shares.

```peek
df -h /home
```

## mistakes
- Keeping something precious only in the world: it is not in your backups.
- Leaving a finished 60 GB game installed.
- Putting something private in ~/Drop: the world can read it.

## quiz
```quiz
q: What does kawa-asobi state say while a game is stopped behind the desktop?
a: frozen
q: Which row ends Steam properly, so its saves reach its cloud?
a: close
q: What is the one folder of your home the play world can read?
a: Drop
```

## next
Next: git, a remote, a copy of the repository kept somewhere else.

## checked
- kawa-asobi (state words, enter, close), 1: https://github.com/MoeDia/fedokawaii/blob/main/bin/kawa-asobi
- The fedokawaii Guide §21.1, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
