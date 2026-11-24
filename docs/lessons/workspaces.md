---
id: workspaces
title: Nine desks, each one thing
part: 1
minutes: 13
needs: [tiling-windows]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: Which chord gives the focused window the largest place?
a: Super+Shift+Return
```

## example
A terminal on desk 2, your files on desk 3, then back and forth:

```keys
Super+2        desk 2: empty; in the bar, the second box fills with vermilion
Super+Return   a terminal fills desk 2
Super+3        desk 3: empty again; the terminal waits on 2, untouched
Super+E        your files fill desk 3
Super+Tab      back to desk 2
Super+Tab      and to desk 3 again
```
```output
two desks, one window each; in the bar the second box holds a dot, the third is filled
```

## idea
One screen fills up fast. So you have three desks, and the screen shows one at a time. The other two wait exactly as you left them.

[[Super+1]] to [[Super+3]] go to a desk. [[Super+Shift+1]] to [[Super+Shift+3]] send the focused window to a desk, and you stay where you are. [[Super+Tab]] goes back to the desk you were on before. Press it again to return.

The bar keeps count: three boxes, always there. A box with nothing in it is an empty desk. A box with a dot holds windows. The box filled with vermilion is the desk you are on.

```term send
move the focused window to another desk without going there yourself
```

Give each kind of work the same desk every day: 1 the browser, 2 terminals, 3 files. Your hands soon know the way.

## exercise
Warm-up: Press [[Super+2]], then [[Super+Return]]. Press [[Super+3]], then [[Super+E]]. Look at the bar after each press: which box is filled now?

Real: Press [[Super+Tab]] twice, slowly, and watch the filled box hop between the second and the third. Stay on desk 3. Press [[Super+Shift+2]]: the files window leaves, and desk 3 is empty. Press [[Super+2]] to find it beside the terminal, in the spiral.

Stretch: Predict first. You are on desk 2 with two windows. You press [[Super+Shift+1]], then [[Super+Tab]]. Write down where you are and what you see. Then try it. Close the windows with [[Super+Q]] when you are done.

```hint
Sending moves a window, not you. Super+Tab remembers the desk you came from.
```
```hint
After Super+Shift+1 you are still on 2, with one window. You had come to 2 from 3, so Super+Tab takes you to 3, which is empty now. The sent window waits on 1, beside the browser.
```

## check
```check
ask: Which key chord sends the focused window to desk 3?
answer: Super+Shift+3
proof: grep -Eq 'MODKEY\|SHIFT, +KEY, +tag,' src/dwl/config.h
```

## behind
dwl calls a desk a tag. Each window carries a small mark, one of three. The screen shows the windows whose mark matches the desk you are on. [[Super+3]] changes which mark is shown. [[Super+Shift+3]] changes the window's own mark. Nothing is closed or moved in memory; hidden windows just are not drawn.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="three windows carry marks 1, 2 and 2; the screen shows the windows whose mark matches the desk you are on">
<g data-step="1"><rect class="line" x="8" y="8" width="110" height="48" rx="2"/><text class="ink" x="63" y="37" text-anchor="middle">browser · 1</text><rect class="line" x="8" y="64" width="110" height="48" rx="2"/><text class="ink" x="63" y="93" text-anchor="middle">term · 2</text></g>
<g data-step="2"><rect class="line" x="140" y="36" width="110" height="48" rx="2"/><text class="ink" x="195" y="65" text-anchor="middle">files · 2</text></g>
<g data-step="3"><text class="ink" x="268" y="30">on desk 2:</text><rect class="mark" x="268" y="44" width="56" height="68" rx="2"/><text class="mark" x="296" y="82" text-anchor="middle">term</text><rect class="mark" x="330" y="44" width="56" height="68" rx="2"/><text class="mark" x="358" y="82" text-anchor="middle">files</text></g>
</svg>
```

Peek at the line that sets how many desks there are:

```peek
grep -n 'TAGCOUNT (' ~/.local/src/dwl/config.h
```

## mistakes
- Pressing [[Super+Shift+2]] and expecting to follow the window: you stay; press [[Super+2]] to go after it.
- A window seems gone: look at the bar for a box with a dot, and visit that desk.

## quiz
```quiz
q: Which chord goes to desk 1?
a: Super+1
q: What does a box with nothing in it mean?
a: the desk is empty
q: Which chord returns to the desk you were on before?
a: Super+Tab
```

## next
Next: the bar itself, part by part, and what each one tells you.

## checked
- The fedokawaii Guide, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- fedokawaii's dwl config, r28: https://github.com/MoeDia/fedokawaii/blob/main/src/dwl/config.h
- dwl config.def.h, v0.9: https://codeberg.org/dwl/dwl/src/tag/v0.9/config.def.h
