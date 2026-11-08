---
id: asobi-first-look
title: The play world
part: 1
minutes: 12
needs: [backups]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: A backup is a copy of your files, kept where?
a: on another disk
```

## example
The play world, asked in one word, in a terminal. It only reads; nothing starts.

```keys
Super+Return         a terminal opens
kawa-asobi state     how the play world stands, in one word
```
```output
off
```

## idea
Games do not live in your account. They live in ASOBI (遊び, play), the play world: a second user on this machine.

```term user
an account on the machine: a name, a home folder, and what it may do; yours is dia
```

Its home is /home/asobi. Steam runs there, and keeps your saves there. Windows games run too, through Steam's own Proton.

```term Steam
Valve's game shop: it installs, updates and starts your games, and keeps most saves on its servers
```

The world has a screen of its own. [[Super+G]] goes in. [[Super+G]] in there comes back, and the desktop never stopped.

The world has walls. It has no password, no shell and no sudo. It cannot see your home, so a game never touches your files.

When you come back, a running game is frozen.

```term frozen
stopped by the kernel exactly where it was; it uses no processor (CPU) and no graphics card
```

With no game running, nothing is frozen: Steam goes on, slowly, so a download finishes. kawa-asobi state names the moment in one word. off: closed. starting: on its way. front: in front of you. away: Steam working behind the desktop. frozen: a game stopped behind it.

## exercise
Warm-up: Predict first. You go in, start a game, and press [[Super+G]] to come back. What does kawa-asobi state say now: away or frozen? Why?

Real: Press [[Super+Return]]: a terminal opens. Type kawa-asobi state and press [[Enter]]: it says off. Press [[Super+G]]. The screen goes dark, then Steam's big screen shows; the first start takes a while. Do not sign in yet: that is the next lesson. Press [[Super+G]]: your desktop is back, as you left it. In the terminal, press [[Up]]: the last command comes back. Press [[Enter]]: it says away, because Steam works on behind the desktop. Type kawa-asobi close and press [[Enter]]: Steam ends properly; the prompt comes back when it has, in about 20 seconds. Press [[Up]] twice and [[Enter]]: off again.

Stretch: Choose and say why. A friend sends you a small game a stranger made. Do you run it on your desktop, or in the world? Then predict: kawa-asobi state says frozen. How much of the graphics card does the game use?

```hint
In the warm-up, ask what is behind the desktop: Steam alone, or a game in Steam. In the stretch, think what each side of the wall can reach.
```
```hint
The warm-up says frozen: a game was running, so the kernel stopped it. The stretch is the world: there it cannot reach your files. A frozen game uses none of the card.
```

## check
```check
ask: Which key chord goes into the play world and comes back out of it?
answer: Super+G
proof: grep -Eq 'MODKEY, +XKB_KEY_g, +spawn, +SHCMD\("kawa-asobi enter"\)' src/dwl/config.h
```

## behind
The world is a real login of its own, on a second console of the kernel's. The keyboard, the monitor and the sound go to whichever console is in front.

The kernel keeps all the world's programs together, as one group. When you come back with a game running, it freezes that whole group, Steam too: no program in it gets a turn. With no game, nothing is frozen, and Steam gets a small share. [[Super+G]] thaws the group, and the game goes on from the same frame.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="your desktop and the play world side by side, a wall between; the world's game frozen while the desktop is in front">
<g data-step="1"><rect class="mark" x="8" y="24" width="152" height="72" rx="2"/><text class="mark" x="84" y="56" text-anchor="middle">desktop</text><text class="soft" x="84" y="80" text-anchor="middle">dia, in front</text></g>
<g data-step="2"><path class="line" d="M200 16 V104"/><text class="soft" x="200" y="116" text-anchor="middle">wall</text></g>
<g data-step="3"><rect class="line" x="240" y="24" width="152" height="72" rx="2"/><text class="ink" x="316" y="56" text-anchor="middle">play world</text><text class="soft" x="316" y="80" text-anchor="middle">asobi, game frozen</text></g>
</svg>
```

Peek: the world's user, and its groups: its own, gamemode, and asobi-drop, the one it shares with you.

```peek
id asobi
```

## mistakes
- Thinking the game behind the desktop is lost: it is frozen, exactly where you left it.
- Putting a game's files in your home: the world cannot read them there.
- Looking for game saves in your backups: they live in the world, and most on Steam's servers too.

## quiz
```quiz
q: Which user does every game run as?
a: asobi
q: What does kawa-asobi state say while Steam alone works behind the desktop?
a: away
q: How much of the processor does a frozen game use?
a: none
```

## next
Next: playing, saving and undoing: the world's own window, its snapshots, and the one folder you share.

## checked
- The fedokawaii Guide §21.1, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- Control Group v2 (cgroup.freeze) in the kernel docs, 7.2: https://docs.kernel.org/admin-guide/cgroup-v2.html
