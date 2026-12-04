---
id: css-container-has
title: Parts that fit where they are
part: 2
minutes: 25
needs: [css-fluid-type]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Fill the gap: 1.25rem + 1.5___ grows with the window's width.
a: vw
```

## example
A card that lays out by its own box, and a heading coloured because its card holds words.

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>My shelf</title>
  <style>
    main { container-type: inline-size; }
    @container (width > 25rem) {
      article { display: grid; grid-template-columns: 6rem 1fr; }
    }
    article:has(p) h2 { color: #a8322d; }
  </style>
</head>
<body>
  <main>
    <article><h2>Kokoro</h2><p>Natsume Soseki, 1914.</p></article>
  </main>
</body>
</html>
```

The text browser ignores both rules; it shows the words:

```output
Kokoro

Natsume Soseki, 1914.
```

## idea
A media query asks about the window. A container query asks about the box a part sits in. The same card can sit in a wide main or a narrow side column, and fit each.

```term container query
@container (width > 25rem) { rules }: they apply while the nearest container is over 25rem wide
```

A container is an element you name as one. `container-type: inline-size` makes main a container: the rules inside `@container` then read main's width, not the window's.

```term container-type
inline-size makes an element a container whose width the @container rules inside it can read
```

`:has()` picks an element by what it holds. `article:has(img)` is an article with an image inside. Other selectors only go down, to elements inside. `:has()` looks inside and styles the outer element, or one beside it.

```term :has()
picks an element by what is inside it: article:has(img) is an article holding an image
```

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/site and press [[Enter]], then nvim style.css and [[Enter]]. In the main rule, add container-type inline-size. Save with :w. Nothing would move yet: main is a container, but no rule asks about it.

Real: At the end, write `@container (width > 25rem)` with an article rule inside: display grid, grid-template-columns 6rem 1fr, gap 1rem, align-items baseline. Then, inside the header rule, after the nested nav, add two rules. img gets transition rotate 0.2s. `&:has(nav a:hover) img` gets rotate -12deg. Save with :wq. Predict: where does Day 94 sit, and what does the seal do when the pointer is on Log? Press [[Super+B]] and type firefox log.html in the terminal. Then press [[Ctrl+Shift+M]] and set the width to 400. Leave with [[Ctrl+Shift+M]].

Stretch: Click the page beside the text, then press [[Tab]] until Log is picked. The seal stays still: your rule only knows the pointer. Change `a:hover` to `a:is(:hover, :focus-visible)`, save, reload and press [[Tab]] again. Then explain it back: type nvim ~/notes/explain-css-container-has.md and press [[Enter]], then i. In your own words: which lines make your page fit a phone, and what does each ask about? Save with [[Esc]] and :wq, then read the second hint.

```term transition
how a property moves to its new value: transition: rotate 0.2s turns over a fifth of a second
```
```term :is()
takes a list of selectors and picks what any of them picks: a:is(:hover, :focus-visible)
```
```term :focus-visible
picks the element keys are on, when the browser shows it, as it does after [[Tab]]
```
```hint
Wide: Day 94 on the left, its words to the right. The seal turns back 12 degrees over 0.2 s, and returns when the pointer leaves. At 400 px main is under 25rem: the day sits on top again.
```
```hint
:focus-visible picks a link when the browser shows the keys are on it, as after [[Tab]]. With :is(), a link under the pointer or under the keys turns the seal.

Your note says: the viewport line gives the phone's own width. max-width stops the column growing. clamp() asks about the window, and sizes the title. flex-wrap lets the header's row break. A container query asks about main, and places the day.
```

## check
```check
run: grep -c 'container-type: inline-size' style.css; grep -c '@container (width > 25rem)' style.css; grep -c 'has(nav a' style.css; dojo run w3m -dump -cols 66 log.html | sed -n 7p
in: site
expect: 1
expect: 1
expect: 1
expect: Day 94
```

## answer
main is a container; the cards fit its width, and the seal turns.

```file style.css
:root {
  --paper: #f2e8d5;
  --ink: #3b3228;
  --seal: #a8322d;
}

body {
  background: var(--paper);
  color: var(--ink);
  max-width: 66ch;
  margin: 0 auto;
  padding: 1rem;
  line-height: 1.6;
  display: grid;
  grid-template-areas: "head" "main" "foot";
  grid-template-rows: auto 1fr auto;
  min-height: 100dvh;
  box-sizing: border-box;
}

h1 {
  font-size: clamp(1.75rem, 1.25rem + 1.5vw, 2.25rem);
  color: var(--seal);
  margin: 0;
  line-height: 1.2;
}

h2 {
  color: var(--seal);
}

header {
  display: flex;
  align-items: center;
  gap: 1rem;
  grid-area: head;

  nav {
    display: flex;
    gap: 1rem;
    margin-left: auto;
  }

  img {
    transition: rotate 0.2s;
  }

  &:has(nav a:hover) img {
    rotate: -12deg;
  }
}

main {
  grid-area: main;
  container-type: inline-size;
}

footer {
  grid-area: foot;
}

@container (width > 25rem) {
  article {
    display: grid;
    grid-template-columns: 6rem 1fr;
    gap: 1rem;
    align-items: baseline;
  }
}
```
```do
grep -n -e container -e has style.css
```

## behind
Why not a media query? Your main is never wider than 66ch, about 496px, however wide the window. A media query would ask the window and guess. Responsive Design Mode shows the narrow case. The container query asks main itself, so the cards change exactly where they stop fitting.

A container cannot take its width from its children: their rules read that width, which would go round in a circle. So inline-size makes main ignore what it holds; its width comes from the grid around it, and only then do the cards read it.

```picture
<svg viewBox="0 0 480 104" role="img" aria-label="the same card in a wide box, day beside its words, and in a narrow box, day on top">
<g data-step="1"><path class="line" d="M20 14H300V90H20Z"/><path class="line" d="M340 14H460V90H340Z"/></g>
<g data-step="2"><text class="ink" x="32" y="40">Day 94</text><text class="ink" x="120" y="40">My page has its parts</text></g>
<g data-step="3"><text class="ink" x="352" y="40">Day 94</text><text class="ink" x="352" y="64">My page has</text></g>
</svg>
```

Your new rules, where they sit:

```peek
grep -n -e '@container' -e ':has(' style.css
```

## mistakes
- `@container` with no container-type above it: no container is found, and the rules never apply.
- container-type on article itself: an article's rules ask about its parent container, never about itself.
- Motion for everyone: someone who set reduce motion in their system can be spared it with `@media (prefers-reduced-motion: no-preference)` around the transition.
- `nav a:hover img` for the seal: that picks an image inside the link, and there is none. `:has()` reaches the seal beside it.

## quiz
```quiz
q: Which property makes an element a container?
a: container-type
q: Fill the gap: article:___(img) picks an article holding an image.
a: has
q: Which at-rule asks about a container's width?
a: @container
```

## next
Next: JavaScript, your first module and one click.

## checked
- MDN, CSS container queries, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Containment/Container_queries
- Firefox DevTools, Responsive Design Mode, 2026-11: https://firefox-source-docs.mozilla.org/devtools-user/responsive_design_mode/index.html
- MDN, container-type, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/container-type
- MDN, :has(), 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Selectors/:has
- MDN, :focus-visible, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Selectors/:focus-visible
- CSS Conditional Rules Module Level 5 (W3C), 2026-11: https://www.w3.org/TR/css-conditional-5/
- Selectors Level 4 (W3C), 2026-11: https://www.w3.org/TR/selectors-4/
