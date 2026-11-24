---
id: screenshots-recordings
title: Capture what happened
part: 1
minutes: 13
needs: [clipboard]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which key chord opens the clipboard history?
a: Super+V
```

## example
A picture of the clock, taken with one key and a drag:

```keys
Print                 the screen dims; a cross waits for you
drag round the clock  the box you drag stays bright, edged in vermilion
let go                a notice: screenshot copied, and the file's name
Super+V               the picture is at the top of the history
Esc                   the history closes
```
```output
the clock, kept as a file in ~/captures and copied to the clipboard
```

## idea
A screenshot is taken by a key, never by a program you open first.

```term screenshot
a picture of what the screen shows, saved as a file
```

[[Print]] takes a region: drag a box, and only what is inside is kept. [[Esc]] gives up. [[Shift+Print]] takes the whole screen at once. Both save a .png file in ~/captures, named after the moment, as 2026-11-08_14-05-31.png. Both also copy it, so a paste puts the picture in a chat.

[[Super+Print]] takes a region and opens it to draw on: arrows, boxes, words. [[Enter]] copies the marked picture and closes; [[Ctrl+S]] saves it. [[Super+Shift+Print]] reads the words in a region and copies them as text, nothing saved.

```term recording
a video of the screen, saved as an .mp4 file
```

[[Super+Shift+R]] opens the recorder's menu: the whole screen or a region, with sound or without. A red dot and the time show on the bar while it records. The same chord stops it, and a notice says where the file is. A keyboard with no [[Print]] key uses [[Super+Shift+S]], [[Super+Shift+F]], [[Super+Shift+A]] and [[Super+Shift+X]] for the four pictures.

## exercise
Warm-up: Press [[Print]]. Drag a box round the clock in the middle of the bar, and let go. Read the notice. Press [[Super+V]]: the clock is the first row. Press [[Esc]].

Real: Press [[Super+Return]] for a terminal. Type ls ~/captures and press [[Enter]]. Find the file named after the minute you took it. Press [[Super+Shift+R]], choose whole screen, no sound, and press [[Enter]]. Count to five, then press [[Super+Shift+R]] again. Run ls ~/captures once more: an .mp4 has joined the .png.

Stretch: Predict first. You press [[Super+Shift+Print]] and drag round the word captures in your terminal. What can you paste afterwards, a picture or text? Try it, then paste with [[Ctrl+Shift+V]].

```hint
The notice is the proof: its name is the file's name in ~/captures.
```
```hint
[[Super+Shift+Print]] reads the words, so the paste is the text captures. Nothing new appears in ~/captures.
```

## check
```check
ask: Which key chord starts and stops a screen recording?
answer: Super+Shift+R
proof: grep -Eq 'MODKEY\|SHIFT, +XKB_KEY_r, +spawn, +SHCMD\("kawa-record"\)' src/dwl/config.h
```

## behind
[[Print]] runs a small script, kawa-screenshot. It starts slurp, which draws the dimmed screen and reports the box you dragged. Then grim asks dwl for the pixels inside that box and writes the file. Last, the picture goes onto the clipboard and a notice shows a small copy of it. A recording works the same way, but wf-recorder asks for every frame, and the graphics card turns them into video.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="Print: slurp reports the box, grim writes the .png into ~/captures, and the clipboard gets it">
<g data-step="1"><rect class="line" x="8" y="44" width="100" height="32" rx="2"/><text class="ink" x="58" y="65" text-anchor="middle">slurp: box</text></g>
<g data-step="2"><line class="line" x1="108" y1="60" x2="146" y2="60"/><rect class="line" x="146" y="44" width="110" height="32" rx="2"/><text class="ink" x="201" y="65" text-anchor="middle">grim: .png</text></g>
<g data-step="3"><line class="line" x1="256" y1="60" x2="290" y2="26"/><line class="line" x1="256" y1="60" x2="290" y2="94"/><rect class="mark" x="290" y="10" width="102" height="32" rx="2"/><text class="mark" x="341" y="31" text-anchor="middle">~/captures</text><rect class="mark" x="290" y="78" width="102" height="32" rx="2"/><text class="mark" x="341" y="99" text-anchor="middle">clipboard</text></g>
</svg>
```

Peek at your captures. Each name is its moment, so the newest comes last:

```peek
ls ~/captures
```

## mistakes
- Pressing [[Print]] and expecting the whole screen: it waits for a box; [[Shift+Print]] takes it all.
- Looking for a text capture in ~/captures: it is only on the clipboard.
- Forgetting a recording runs: the red dot on the bar says it still does.

## quiz
```quiz
q: Which key takes the whole screen at once?
a: Shift+Print
q: Which folder keeps screenshots and recordings?
a: ~/captures
q: Which key gives up while you drag a box?
a: Esc
```

## next
Next: small tools of the desk, a calculator that knows units, and the folder where downloads arrive.

## checked
- fedokawaii's dwl config, 1: https://github.com/MoeDia/fedokawaii/blob/main/src/dwl/config.h
- fedokawaii's kawa-screenshot and kawa-record, 1: https://github.com/MoeDia/fedokawaii/tree/main/bin
- Satty config, 0.22: https://github.com/gabm/Satty
- grim, 1.5: https://gitlab.freedesktop.org/emersion/grim
