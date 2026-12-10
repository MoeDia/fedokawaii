---
id: lights-and-cooler
title: The red lights and the cooler's digits
part: 1
minutes: 14
needs: [steam-games]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Where does Steam come from on this desktop?
a: Flathub
q: Which Fedora package lets a gamepad work in Steam?
a: steam-devices
```

## example
Every light in the case answers to one small program. Ask it how things stand.

```keys
Super+Return       a terminal opens
kawa-rgb status    what the lights' service found, and what they do now
kawa-rgb state     the switch alone: on or off
```
```output
lights full
motherboard ok
keyboard ok
card ok
display ok
on
```

## idea
The lights in this PC are one steady red: the fans and the hub on the motherboard, the card's logo and the keyboard. One program drives them all, kawa-rgb. It runs as a service from the start, so it works at the login screen too.

```term RGB
red, green and blue: the three colours a light mixes; here, lights that can show any colour
```

Each brand shows red its own way. So each device has its own value, chosen so they look the same.

The lights follow what you do. You never touch them.

- the lock screen comes up: they fade to 30 % in about a second.
- the screens go dark, or the PC sleeps: they go out at once.
- you unlock, or the PC wakes: they are back at full.

The switch turns them all off or on: quick settings, more, lights. It is kept across restarts, and in each device's own memory, so off stays off from power-on.

The cooler on the processor has a small display. kawa-rgb sends it the CPU's temperature five times a second, as its maker's own program does. Left alone, the display shows a 99 of its own. With the lights, it goes dark.

## exercise
Warm-up: Predict first. The lights are switched off, and you lock the screen. What does kawa-rgb status say on its first line?

Real: Press [[Super+Return]]: a terminal opens. Type kawa-rgb status and press [[Enter]]. Read the first line, then each device's line: ok, or missing. Type kawa-rgb state and press [[Enter]]: on or off.

Now press [[Super+X]]: quick settings drops down from the bar. Press [[Down]] until more is filled, then [[Enter]]. Find lights, with its seal and its key, g. Press g: every light changes at once, the cooler's digits too. Run kawa-rgb state again and see the switch's word change. Press g again to put it back, then [[Esc]].

Last, look at the card without changing it.

```term LACT
a program that shows the graphics card's clocks, heat and power, and can change them
```

Press [[Super+Space]], type lact and press [[Enter]]. Read the card's clocks, temperature and power. Change nothing, and close it with [[Super+Q]].

Stretch: Your lights went out by themselves while you read a book on the screen. Is something broken? Find which line of kawa-rgb status would tell you.

```hint
The switch wins over everything else: a lock cannot dim lights that are off. In the stretch, think of what turns screens off when you leave them.
```
```hint
The warm-up says lights switched off. In the stretch nothing is broken if the screens went dark: the first line says off, screens off.
```

## check
```check
ask: When the lock screen comes up, the lights fade to how many percent of full?
answer: 30
proof: grep -qx 'dim 30' configs/system/etc/fedokawaii/rgb.conf
```

## behind
kawa-rgb looks at the screens and the switch ten times a second. While nothing changes, it sends the devices nothing: their own memory holds the red. Only the cooler's display is told its number, five times a second, by a part of kawa-rgb that nothing else can hold up.

The service runs with no network and almost no rights, in 8 MB of memory at most.

The fans' speeds are not its job. The motherboard's own settings set them by temperature, before Linux even starts.

```picture
<svg viewBox="0 0 456 96" role="img" aria-label="the lights at full; the lock fades them to 30 percent; screens off or a sleep puts them out; unlocking or waking brings them back">
<g data-step="1"><rect class="mark" x="8" y="14" width="104" height="30" rx="2"/><text class="mark" x="60" y="34" text-anchor="middle">full</text></g>
<g data-step="2"><path class="line" d="M112 29 H164"/><rect class="line" x="164" y="14" width="104" height="30" rx="2"/><text class="ink" x="216" y="34" text-anchor="middle">dim 30</text><text class="soft" x="164" y="66">the lock</text></g>
<g data-step="3"><path class="line" d="M268 29 H320"/><rect class="line" x="320" y="14" width="128" height="30" rx="2"/><text class="ink" x="384" y="34" text-anchor="middle">out</text><text class="soft" x="320" y="66">dark or asleep</text></g>
<g data-step="4"><text class="soft" x="8" y="88">unlock or wake: full again</text></g>
</svg>
```

Peek: the cards LACT can read, with nothing changed.

```peek
lact cli list
```

## mistakes
- Looking for fan speeds in kawa-rgb: the motherboard's start-up settings set them.
- Changing a clock in LACT to see what happens: LACT's own docs keep a page on recovering from a bad one.
- Thinking the lights are broken when they go dark with the screens: that is kawa-rgb at work.

## quiz
```quiz
q: Which command shows what the lights' service found?
a: kawa-rgb status
q: What do the lights do when the PC sleeps?
a: they go out
q: What does the cooler's display show?
a: the CPU's temperature
```

## next
Next: Firefox from the keyboard alone, without the mouse.

## checked
- The fedokawaii Guide §21.2, 1: https://github.com/MoeDia/FK1.0/blob/main/docs/fedokawaii-guide.md
- kawa-rgb's source (src/kawa-rgb/kawa-rgb.c, kawa-rgb.service, rgb.conf; read 2026-12-10), 1: https://github.com/MoeDia/FK1.0/blob/main/src/kawa-rgb/kawa-rgb.c
- LACT README, latest release, and lact cli --help (Fedora 45 build from its COPR; read 2026-12-09), 0.10.1: https://github.com/ilya-zlobintsev/LACT
