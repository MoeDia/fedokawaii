---
id: syncplay-and-mpv
title: Watch a film at the same time as a friend
part: 1
minutes: 13
needs: [firefox-extensions-privacy]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: Which key opens the trash in yazi after g?
a: t
```

## example
In yazi, stand on a film and press W. A small form opens, and Enter on join starts the film.

```keys
Super+E          yazi opens
W                the form of Syncplay opens in a terminal
Enter            join: mpv opens beside it, paused
Space            you are ready; the film waits for your friend
```
```output
join      films.club on syncplay.pl:8999 as you
room      films.club
Enter     Successfully connected to server
Space     You are now set as ready
```

## idea
Each of you plays your own copy of the film. Syncplay keeps the two players in step.

```term room
a name on a Syncplay server: whoever types the same name there watches together
```
```term mpv
the video player: it shows the film and takes the usual keys
```

Only play, pause, the position and chat travel. Same server, same room, same file name: then your pause is your friend's pause. Space pauses and plays. The arrow keys jump. Enter opens the chat line in mpv.

## exercise
Warm-up: Predict first. You pause the film. Your friend's player is playing. What does the friend's player do?

Real: Press [[Super+E]]: yazi opens. Move to a film in ~/downloads and press W. The form opens. Read the join row: it says first choose a room, or the room you used last. Read the room row under it. Press [[Esc]]: the form closes and nothing starts, because no friend waits.

Stretch: Your friend sends you a room name, sunday.film. Which row of the form do you change, and which key opens its list? When the terminal says Connection with server failed, what do you do first?

```hint
The form has five rows. The room is the third. ↓ moves between them.
```
```hint
Warm-up: it pauses too. Stretch: move to the room row with the down arrow, press Enter, type sunday.film and take the new row. For a failed connection check the network, then start again and choose another public server.
```

## check
```check
ask: What is a name on a Syncplay server called, that everyone in it watches together?
answer: room
proof: grep -q 'Word — room' docs/fedokawaii-guide.md
```

## behind
Syncplay never sends the film. It sends small messages: play, pause, a position in seconds. If one player is ahead, Syncplay slows it down a little, or jumps it back. The server holds the room and nothing else. That is why both of you need the same file: it checks the name, the size and the length.

```picture
<svg viewBox="0 0 440 90" role="img" aria-label="two players, each with its own film, talk through a server that holds the room">
<g data-step="1"><rect class="line" x="8" y="20" width="110" height="40" rx="2"/><text class="ink" x="63" y="45" text-anchor="middle">you: mpv</text></g>
<g data-step="2"><rect class="mark" x="165" y="20" width="110" height="40" rx="2"/><text class="mark" x="220" y="45" text-anchor="middle">server: room</text></g>
<g data-step="3"><rect class="line" x="322" y="20" width="110" height="40" rx="2"/><text class="ink" x="377" y="45" text-anchor="middle">friend: mpv</text></g>
</svg>
```

Peek: Syncplay's settings file, the first lines of it.

```peek
sed -n 1,6p ~/.config/syncplay.ini
```

## mistakes
- Two different releases of the film: size or length differ, and Syncplay says so.
- A room name other people can guess: anyone who types it can join. Add a few odd characters.
- Expecting the film to travel: only the control does.

## quiz
```quiz
q: Which key pauses the film in mpv?
a: Space
q: What do you and a friend share to watch together?
a: a room
q: Which key in yazi starts the form?
a: W
```

## next
Next: your books and notes, read and kept in order.

## checked
- Syncplay, 1.7: https://syncplay.pl/guide/
- mpv manual, 0.41: https://mpv.io/manual/stable/
