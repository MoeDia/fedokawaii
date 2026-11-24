---
id: css-grid
title: The whole page on a grid
part: 2
minutes: 25
needs: [css-flexbox]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Which property pushes a flex item to the far end when set to auto?
a: margin-left
```

## example
A page cut into three named rows: top, middle, bottom.

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>My shelf</title>
  <style>
    body {
      margin: 0;
      display: grid;
      grid-template-areas: "top" "middle" "bottom";
      grid-template-rows: auto 1fr auto;
      min-height: 100dvh;
    }
  </style>
</head>
<body>
  <header><h1>My shelf</h1></header>
  <main><p>Read slowly, one exercise a night.</p></main>
  <footer><p>Written by hand.</p></footer>
</body>
</html>
```

The text browser shows the words in their order; a real browser holds the footer at the window's bottom:

```output
My shelf

Read slowly, one exercise a night.

Written by hand.
```

## idea
Flexbox lays out one direction: a row, or rows that wrap. Grid lines up rows and columns at once, so it suits a whole page.

```term grid container
an element with display: grid; its children are placed in its rows and columns
```

`grid-template-areas` draws the page in words. Each quoted string is one row, each word in it one cell. A child joins a cell by name with `grid-area`, so `footer { grid-area: bottom; }` puts the footer in the bottom row.

```term grid area
a named cell or block of cells, like "bottom"; a child joins it with grid-area
```

`grid-template-rows` gives each row its height. `auto` fits the content. `1fr` is one share of the space left over: the main row takes it all, and pushes the footer down.

```term fr
one share of a grid's free space; 1fr 2fr splits it into a third and two thirds
```

`min-height: 100dvh` makes the page at least as tall as the window. dvh is a hundredth of the window's height, and it follows a phone's bar as it hides.

```term dvh
a hundredth of the window's height, as it is now: 100dvh is the whole window
```

Grid places the boxes; the words keep their HTML order. The text browser and a screen reader read that order, so write it in the order it makes sense.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/site and press [[Enter]], then nvim style.css and [[Enter]]. In the body rule, add display grid, and grid-template-areas with three rows: "head", "main" and "foot". Save with :w.

Real: Still in body, add grid-template-rows auto 1fr auto, min-height 100dvh and box-sizing border-box. At the end of the file, write three rules: header with grid-area head, main with grid-area main, footer with grid-area foot. Save with :wq. Predict: where does the footer sit on index.html, which is short? Press [[Super+B]], type firefox index.html in the terminal and look. Then press [[Ctrl+Shift+M]] and set the second number, the height, to 200: the text no longer fits. What does the page do?

Stretch: A class names elements yourself, and a dot picks them: .log picks class="log". In log.html, change `<main>` to `<main class="log">`. In style.css, write a `.log` rule: display grid, gap 1rem, and grid-template-columns repeat(auto-fill, minmax(14rem, 1fr)). minmax(14rem, 1fr) is a column 14rem at least, growing to a share; repeat with auto-fill makes as many as fit. Save with :wq and click to Log. In Responsive Design Mode try the widths 700 and 400. When do your two days sit side by side? Then take the .log rule and the class out again, and leave with [[Ctrl+Shift+M]].

```hint
On a short page the footer sits on the window's last line: the main row takes all the space between. At 200 the page grows past the window and scrolls: min-height is a least, not a limit.
```
```hint
Each column is at least 14rem wide; two fit when main is at least 29rem, 464 pixels. At 700 they do; at 400 each day has its own row.
```

## check
```check
run: grep -c 'display: grid' style.css; grep -o 'grid-area: [a-z]*' style.css | paste -sd ' '; grep -c 'min-height: 100dvh' style.css; dojo run w3m -dump -cols 66 index.html | sed -n 3p
in: site
expect: 1
expect: grid-area: head grid-area: main grid-area: foot
expect: 1
expect: Mohamed Eldoush
```

## answer
The body rule grows, and three short rules join it at the end.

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

h1, h2 {
  color: var(--seal);
}

nav {
  display: flex;
  gap: 1rem;
  margin-left: auto;
}

header {
  display: flex;
  align-items: center;
  gap: 1rem;
}

header {
  grid-area: head;
}

main {
  grid-area: main;
}

footer {
  grid-area: foot;
}
```
```do
grep -n grid style.css
```

## behind
Every element is a box of four layers: content, padding, border, margin. Padding is air inside the border, margin air outside it.

```term box model
the four layers of every element, from inside out: content, padding, border, margin
```

By default a height counts the content only. Body's 1rem of padding above and below would make the page taller than the window, and it would scroll. `box-sizing: border-box` counts padding and border in. Width works the same way: your 66ch column now holds the padding too, 62ch of text.

See them in Firefox: [[Ctrl+Shift+C]], the Layout tab, Box Model at its end.

```term class
a name you give elements with class="log"; the selector .log picks them
```

```term box-sizing
whether width and height count the padding and border (border-box) or the content only
```

`repeat(auto-fill, minmax(14rem, 1fr))` makes as many columns as fit, each 14rem at least, all growing to share the rest. No media query is needed: the grid counts its columns itself.

```picture
<svg viewBox="0 0 440 104" role="img" aria-label="body as a grid of three rows: head auto, main 1fr taking the free space, foot auto at the bottom">
<g data-step="1"><rect class="line" x="20" y="6" width="300" height="92" rx="2"/><text class="mark" x="376" y="58">body</text></g>
<g data-step="2"><rect class="mark" x="30" y="14" width="280" height="18" rx="2"/><text class="ink" x="40" y="28">head</text><text class="ink" x="330" y="28">auto</text></g>
<g data-step="3"><rect class="line" x="30" y="38" width="280" height="30" rx="2"/><text class="ink" x="40" y="58">main</text><text class="ink" x="330" y="58">1fr</text></g>
<g data-step="4"><rect class="mark" x="30" y="74" width="280" height="18" rx="2"/><text class="ink" x="40" y="88">foot</text><text class="ink" x="330" y="88">auto</text></g>
</svg>
```

Your page's map, as the grid reads it:

```peek
grep -n -e 'grid-template' -e 'grid-area' style.css
```

## mistakes
- A name in grid-area that grid-template-areas never draws: the browser adds a row and a column outside your map. The page squeezes into two columns.
- grid-template-areas: "head main foot" as one string: one row of three columns, side by side.
- min-height: 100dvh without box-sizing: border-box: the padding makes the page scroll by 2rem.

## quiz
```quiz
q: Which unit is one share of a grid's free space?
a: fr
q: Which property puts a child into a named cell?
a: grid-area
q: grid-template-rows: auto ___ auto; makes the middle row take the space left over.
a: 1fr
```

## next
Next: type that grows with the window, and nested rules.

## checked
- MDN, Grids, 2026-11: https://developer.mozilla.org/en-US/docs/Learn_web_development/Core/CSS_layout/Grids
- MDN, grid-template-areas, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/grid-template-areas
- MDN, The box model, 2026-11: https://developer.mozilla.org/en-US/docs/Learn_web_development/Core/Styling_basics/Box_model
- Firefox DevTools, Examine and edit the box model, 2026-11: https://firefox-source-docs.mozilla.org/devtools-user/page_inspector/how_to/examine_and_edit_the_box_model/index.html
- MDN, box-sizing, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/box-sizing
- MDN, CSS length units, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Values/length
- CSS Grid Layout Module Level 2 (W3C), 2026-11: https://www.w3.org/TR/css-grid-2/
