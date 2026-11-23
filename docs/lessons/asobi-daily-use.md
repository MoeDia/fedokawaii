---
id: asobi-daily-use
title: Playing and the shared folder
part: 1
minutes: 13
needs: [asobi-first-look]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: What does kawa-asobi state say while a game is stopped behind the desktop?
a: frozen
```

## example
The world's own window, opened from the upkeep menu while the world is closed. Your sizes differ.

```keys
Super+U          the upkeep menu opens on its system tab
Down five times  the cursor on asobi
Enter            the asobi window opens
```
```output
enter
```

## idea
Everything about the world but the games is in this one small window: two rows at most.

enter goes in, like [[Super+G]]. close ends Steam properly, so its saves reach its servers; it shows only while the world runs. While the world runs, enter says running; with a game frozen, asleep.

The world keeps one thing in common with your desktop: the drop folder, ~/Drop for you. The world sees the same folder. Whatever either side puts there, the other can read. Nothing else of yours is reachable from in there.

```term drop folder
the one folder your account and the play world both read and write
```

## exercise
Warm-up: Predict first. You put a photo in ~/Drop, then close the world. Is the photo still there? Which side can read it?

Real: In a terminal, kawa-asobi state says off (else type kawa-asobi close). Press [[Super+U]]: the upkeep menu opens on its system tab, the cursor on status. Press [[Down]] five times: the cursor is on asobi. Press [[Enter]]: the asobi window opens. Read its rows: enter alone. Press [[Esc]]: the window closes. Press [[Super+Return]]: a terminal opens. Type echo hello > ~/Drop/hello.txt and press [[Enter]]. Type ls ~/Drop and press [[Enter]]: hello.txt is there, for the world to read too.

Stretch: Choose and say why. A game is frozen behind the desktop and you will not play it today. Do you leave it or press close? Then find the gap: a friend says anything in ~/Drop is private to you. Who else can read it?

```hint
In the warm-up, the folder lives on the disk, not in the world. In the stretch, read what the idea says about who shares the folder.
```
```hint
The warm-up: yes, it is still there, and the world can read it as well as you. The stretch: close lets Steam end properly so saves reach its servers; a frozen game costs no processor either way. The world's user can read the folder too.
```

## check
```check
ask: What is the name of the one folder in your home that the play world can also read?
answer: Drop
proof: grep -qF '`~/Drop` for you' docs/fedokawaii-guide.md
```

## behind
~/Drop is a link to one folder, /home/.asobi/drop.

```term link
a small file that points to another path; opening it opens that path
```

The folder belongs to a group, asobi-drop, with two members: you and asobi. It has the s mark, so the other side can read what you put there.

```term s mark
the setgid mark on a folder, the s in ls -l: each new file in it gets the folder's group
```

The world's home is a part of the disk of its own, out of your home's snapshots and your backups.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="your home and the world's home; both reach one shared folder, the drop folder, and nothing else">
<g data-step="1"><rect class="line" x="8" y="24" width="112" height="56" rx="2"/><text class="ink" x="64" y="56" text-anchor="middle">your home</text></g>
<g data-step="2"><rect class="line" x="280" y="24" width="112" height="56" rx="2"/><text class="ink" x="336" y="56" text-anchor="middle">world's home</text></g>
<g data-step="3"><path class="mark" d="M120 52 H156 M244 52 H280"/><rect class="mark" x="156" y="32" width="88" height="40" rx="2"/><text class="mark" x="200" y="57" text-anchor="middle">drop</text><text class="soft" x="200" y="104" text-anchor="middle">the one shared folder</text></g>
</svg>
```

Peek: the link, then the folder, its group and its s.

```peek
ls -ld ~/Drop /home/.asobi/drop
```

## mistakes
- Keeping something precious only in the world: it is not in your backups.
- Putting something private in ~/Drop: the world can read it.
- Copying games into ~/Drop: games come again from Steam.

## quiz
```quiz
q: Which row ends Steam properly, so its saves reach its cloud?
a: close
q: What is the name of the one folder in your home that the play world can also read?
a: Drop
q: What does kawa-asobi state say while a game is stopped behind the desktop?
a: frozen
```

## next
Next: Firefox without the mouse: the few keys that do most of a browser's work.

## checked
- The fedokawaii Guide §21.1, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- kawa-asobi --help, r28: https://github.com/MoeDia/fedokawaii/blob/main/bin/kawa-asobi
