---
id: css-fluid-type
title: Type that grows, rules that nest
part: 2
minutes: 25
needs: [css-grid]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Which unit is one share of a grid's free space?
a: fr
```

## example
A title that grows with the window, its rule holding the link rule inside.

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>My shelf</title>
  <style>
    header {
      h1 { font-size: clamp(1.75rem, 1.25rem + 1.5vw, 2.25rem); }
      a { color: #a8322d; &:hover { text-decoration: none; } }
    }
  </style>
</head>
<body>
  <header><h1>My shelf</h1><a href="log.html">Log</a></header>
</body>
</html>
```

The text browser reads neither size nor colour; it shows the words:

```output
My shelf

Log
```

## idea
`clamp(min, preferred, max)` gives a value that moves between two walls. The browser uses the preferred value, unless it falls below min or above max.

```term clamp()
a value held between a minimum and a maximum: clamp(1.75rem, 1.25rem + 1.5vw, 2.25rem)
```

`1.25rem + 1.5vw` grows with the window: vw is a hundredth of its width. On a phone the title stops at 1.75rem, on a wide screen at 2.25rem, and in between it grows smoothly. No media query, no jumps.

```term vw
a hundredth of the window's width; 1.5vw is 28.8px on a 1920px screen
```

Nesting puts a rule inside another. `header { a { color: red; } }` styles the links inside header only, and reads like the HTML it styles. The two header rules, from days 84 and 85, become one.

```term nesting
a rule written inside another rule; it applies to elements inside the outer rule's elements
```

`&` stands for the outer rule's selector. `&:hover` inside `a` means a:hover: a link under the pointer.

```term & (nesting)
in a nested rule, the outer rule's selector; &:hover inside a { } means a:hover
```

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/site and press [[Enter]], then nvim style.css and [[Enter]]. In the h1, h2 rule's place, write an h1 rule with font-size clamp(1.75rem, 1.25rem + 1.5vw, 2.25rem) and the seal colour. Add margin 0 and line-height 1.2: a title's lines sit closer than text's. Below it, keep an h2 rule with the seal colour. Save with :wq. Press [[Super+B]], type firefox index.html in the terminal, then press [[Ctrl+Shift+M]]. Try the widths 400, 800 and 1200: watch the title. Leave with [[Ctrl+Shift+M]].

Real: Your file has two header rules and a nav rule. Make them one header rule: display flex, align-items center, gap 1rem and grid-area head, flex-wrap if you kept it, and the nav rule nested inside. Give the nested rule its own lines, indented two spaces. Delete the old ones. Save with :wq. Predict: does anything on the page move? Reload Firefox with [[Ctrl+R]] and compare.

Stretch: Inside the nested nav rule, nest an a rule: color from --seal, text-underline-offset 0.25em, and an &:hover rule inside it with text-decoration none. Save and reload, then move the pointer over Home. Why did the nav's links keep the browser's blue until now?

```hint
Nothing moves: the same rules pick the same elements. Only the file is shorter, and every header rule sits in one place.
```
```hint
color passes down from body, but every browser has its own rule for links. A rule that names an element beats a colour passed down; only your own a rule beats the browser's.

Inside nav: a { color: var(--seal); text-underline-offset: 0.25em; &:hover { text-decoration: none; } }
```

## check
```check
run: grep -c 'clamp(' style.css; grep -c '^\(header\|nav\) {' style.css; grep -cE '^ +nav \{' style.css; dojo run w3m -dump -cols 66 index.html | sed -n 5p
in: site
expect: 1
expect: 1
expect: 1
expect: Home Log
```

## answer
One header rule holds the nav; h1 gets its own size.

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
}

main {
  grid-area: main;
}

footer {
  grid-area: foot;
}
```
```do
grep -n -e clamp -e '^ *nav' style.css
```

## behind
The rem part matters. When someone sets a bigger font size in the browser, rem grows with it and vw does not. A size in vw alone would ignore that setting; 1.25rem + 1.5vw follows it.

```term rem
the root's font size, 16px unless the reader changes it; type in rem grows with their setting
```

Where does the title stop growing? 1.25rem + 1.5vw reaches 2.25rem when 1.5vw is 16px: a window about 1067px wide. Below about 533px it holds at 1.75rem. At 2.25rem your name still fits on one line beside the seal and the nav.

Two rules, one property: the cascade chooses. Your rule beats the browser's own. Of two rules of yours, the more specific selector wins; of two equal ones, the later.

```term cascade
how CSS picks one value when several rules set it: whose rule, how specific, which comes last
```
```term specificity
a selector's weight: ids count first, then classes and :hover, then element names like nav a
```

```picture
<svg viewBox="0 0 440 104" role="img" aria-label="clamp as a line: flat at 1.75rem on narrow windows, rising with the width, flat at 2.25rem on wide windows">
<g data-step="1"><path class="line" d="M30 90H420M30 90V10"/><text class="ink" x="350" y="102">width</text></g>
<g data-step="2"><path class="mark" d="M30 72H110L280 24H420"/></g>
<g data-step="3"><text class="ink" x="36" y="66">1.75rem</text><text class="ink" x="300" y="18">2.25rem</text><text class="ink" x="200" y="80">1.25rem + 1.5vw</text></g>
</svg>
```

Your rules, nested, by their indent:

```peek
grep -n '{' style.css
```

## mistakes
- clamp with min above max: max loses, and the size never moves from min.
- A size in vw only: the reader's own font setting no longer reaches the title.
- Nesting nav under header, then keeping the old top-level nav rule: two rules for one thing again.
- `a { color: red; }` at the end changes no nav link: `header nav a` names three elements, so it outweighs one.

## quiz
```quiz
q: What does vw count a hundredth of?
a: width
q: Fill the gap: &___ inside a { } means a link under the pointer.
a: :hover
q: Which function holds a value between a minimum and a maximum?
a: clamp
```

## next
Next: container queries and :has(), parts that fit where they are.

## checked
- MDN, clamp(), 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Values/clamp
- MDN, Using CSS nesting, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Nesting/Using
- MDN, Introduction to the CSS cascade, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Cascade/Introduction
- MDN, Specificity, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Cascade/Specificity
- CSS Cascading and Inheritance Level 5 (W3C), 2026-11: https://www.w3.org/TR/css-cascade-5/
- CSS Nesting Module (W3C), 2026-11: https://www.w3.org/TR/css-nesting-1/
- CSS Values and Units Module Level 4 (W3C), 2026-11: https://www.w3.org/TR/css-values-4/
- WCAG 2.2, Understanding Resize Text, 2026-11: https://www.w3.org/WAI/WCAG22/Understanding/resize-text.html
