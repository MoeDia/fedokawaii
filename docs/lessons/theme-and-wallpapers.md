---
id: theme-and-wallpapers
title: Night and day, and the picture behind
part: 1
minutes: 13
needs: [inventory-menu]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: Which command prints the programs this desktop changed?
a: fedokawaii inventory modified
```

## example
The desktop has two moods. Press the key and every program changes at once.

```keys
Super+Shift+W    dark becomes light, or light becomes dark
Super+W          the wallpaper picker opens
Enter            the picture under the cursor is set
Esc              the picker closes, nothing changed
```
```output
$ kawa-theme get
dark
$ kawa-theme light
$ kawa-theme get
light
```

## idea
Every program reads its colours through one link. Switching moves the link and tells the running programs to look again.

```term theme
one of the desktop's two moods, dark (ink at night) or light (paper by day)
```
```term wallpaper
the picture behind your windows; each theme has its own
```

The theme you leave on is the one the next login starts in. The picker lists the wallpapers of the theme in use, and shows the one under the cursor.

## exercise
Warm-up: Predict first. You switch to light and open the picker. Do you see the night pictures or the day ones?

Real: Press [[Super+Return]]: a terminal opens. Type kawa-theme get and press [[Enter]]. Press [[Super+Shift+W]] and watch the windows change. Type kawa-theme get again. Press [[Super+W]], move with [[Down]], and press [[Esc]] to leave it as it was.

Stretch: Press [[Super+Shift+W]] twice quickly. What does the second press do while the first is still moving?

```hint
Each theme lists its own pictures. The command kawa-theme get names the one in use.
```
```hint
Warm-up: the day ones, the list follows the theme. Stretch: the change jumps to its end, then switches back.
```

## check
```check
ask: Which command names the theme in use?
answer: kawa-theme get
proof: grep -q 'kawa-theme get' bin/kawa-theme
```

## behind
The theme is a folder of colours for dark and one for light. A single link in your settings points at the one in use. Foot, the bar, the lock and mpv read their colours through that link. Switching moves it, then asks each running program to read again. The new theme grows over the old picture in a circle.

```picture
<svg viewBox="0 0 440 90" role="img" aria-label="one link points at dark or light; programs read through it">
<g data-step="1"><rect class="line" x="8" y="14" width="110" height="30" rx="2"/><text class="ink" x="63" y="34" text-anchor="middle">current link</text></g>
<g data-step="2"><rect class="line" x="170" y="14" width="110" height="30" rx="2"/><text class="ink" x="225" y="34" text-anchor="middle">dark or light</text></g>
<g data-step="3"><rect class="mark" x="330" y="14" width="102" height="30" rx="2"/><text class="mark" x="381" y="34" text-anchor="middle">every program</text></g>
</svg>
```

Peek: the link itself.

```peek
readlink ~/.config/fedokawaii/current
```

## mistakes
- Looking for a colour setting in each program: the link moves them all.
- Pressing [[Enter]] in the picker when you meant to look: Enter sets it, Esc leaves it.
- Expecting night pictures after switching to light: each theme has its own list.

## quiz
```quiz
q: Which command names the theme in use?
a: kawa-theme get
q: Which key leaves the picker unchanged?
a: Esc
q: What do programs read their colours through?
a: one link
```

## next
Next: halving the search to find a bug.

## checked
- The fedokawaii Guide §9.1 and §9.2, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
