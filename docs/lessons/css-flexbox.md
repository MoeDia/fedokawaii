---
id: css-flexbox
title: A row with flexbox
part: 2
minutes: 25
needs: [css-first-rules]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Fill the gap: background: ___(--paper);
a: var
```

## example
A nav whose links sit in a row, a space between each.

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>My shelf</title>
  <style>
    nav { display: flex; gap: 1rem; }
  </style>
</head>
<body>
  <nav><a href="books.html">Books</a><a href="notes.html">Notes</a><a href="log.html">Log</a></nav>
</body>
</html>
```

No space between the links in the HTML, so the text browser runs them together. A real browser puts 1rem between them:

```output
BooksNotesLog
```

## idea
Block elements, like p and h1, stack one under the other. Links run along like words. `display: flex` makes an element a flex container: every child becomes an item in one row, and you space them.

```term flex container
an element with display: flex; its children, the flex items, line up in a row
```

`gap` puts the same space between every two items, and none at the ends. The space lives in the CSS, so the HTML needs no spaces to look right.

```term gap
the space between items in a flex or grid container, never before the first or after the last
```

Two more properties place the items. `align-items: center` lines them up on their middles, so the seal, the name and the nav share one centre line, whatever their heights. `margin-left: auto` on one item pushes it as far right as it goes: the free space goes to that margin.

```term free space
the room left in a row after every item has taken its own
```

```term align-items
where items sit across the row: start, center, end, or stretched to the tallest
```

A flex item can be a flex container too. The header is a row of seal, name and nav; the nav is a row of links inside it.

One line in head makes narrow screens real. Without it a phone lays the page out about 980 pixels wide, then shrinks it all.

```html
<meta name="viewport" content="width=device-width">
```

```term viewport
the part of the page the window shows; on a phone without the viewport line, a made-up wide one
```

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/site and press [[Enter]], then nvim style.css and [[Enter]]. Under the h1, h2 rule, write a nav rule: display flex, gap 1rem. Save with :wq. Press [[Super+B]] and type firefox index.html in the terminal: Home and Log now stand apart.

Real: In index.html and in log.html, add the idea's viewport line under the charset line. In nvim style.css, under nav, write a header rule: display flex, align-items center, gap 1rem. In the nav rule, add margin-left auto. Save with :wq. Predict: where do the seal, the name and the nav go? Reload Firefox with [[Ctrl+R]], then click to Log: the same row, from the same file.

Stretch: Press [[Ctrl+Shift+M]]: Responsive Design Mode, the page as a small screen shows it. Its width stands at the top: type 400 there and press [[Enter]]. What happens to the name? Add flex-wrap wrap to the header rule, save, and reload. Which part moves, and why that one? Keep it, and leave with [[Ctrl+Shift+M]]. Then explain it back: type nvim ~/notes/explain-css-flexbox.md and press [[Enter]], then i. In your own words: what do gap, align-items and an auto margin each do? Save with [[Esc]] and :wq, then read the second hint.

```hint
Seal, name and nav become one row. The seal and the name sit left, the nav goes to the right edge, all on one centre line.
```
```hint
Without wrap, the row squeezes and the name breaks over two lines. With wrap, the last item, the nav, drops to its own line first.

Your note says: gap puts the same space between every two items, none at the ends. align-items places them across the row: center lines up their middles. An auto margin takes all the free space, so its item goes to the far end.
```

## check
```check
run: grep -c 'name="viewport"' index.html log.html; grep -c 'display: flex' style.css; grep -c 'margin-left: auto' style.css; dojo run w3m -dump -cols 66 index.html | sed -n 5p
in: site
expect: index.html:1
expect: log.html:1
expect: 2
expect: 1
expect: Home Log
```

## answer
Two new rules under h1, h2; one new line in both pages' head.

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
```
```do
sed -i '/<meta charset/a \  <meta name="viewport" content="width=device-width">' index.html log.html
grep -n flex style.css
```

## behind
A flex container has a main axis, a row by default, and a cross axis across it. `justify-content` places items along the row; `align-items` places them across it. `flex-direction: column` turns the row into a column, and the two swap.

The space left over in a row is free space. An auto margin takes all of it. That is why one `margin-left: auto` sends the nav right, with no number to guess.

```term main axis
the line flex items follow: a row by default, a column with flex-direction: column
```

```picture
<svg viewBox="0 0 440 104" role="img" aria-label="a header in flexbox: seal and name on the left, free space taken by the nav's auto margin, the nav on the right">
<g data-step="1"><rect class="line" x="10" y="20" width="420" height="64" rx="2"/><text class="mark" x="20" y="16">header</text></g>
<g data-step="2"><rect class="mark" x="20" y="32" width="40" height="40" rx="2"/><text class="ink" x="70" y="57">Mohamed Eldoush</text></g>
<g data-step="3"><path class="line" d="M200 52H320M200 46v12M320 46v12"/><text class="ink" x="260" y="44" text-anchor="middle">auto</text><rect class="line" x="330" y="36" width="90" height="32" rx="2"/><text class="ink" x="375" y="57" text-anchor="middle">Home Log</text></g>
</svg>
```

The rules that make the rows, and where they sit:

```peek
grep -n -A3 'flex' style.css
```

## mistakes
- display: flex on each link instead of on nav: every link becomes a block of its own, and they stack.
- A gap with no unit, gap: 1; the browser drops it, and the items touch.
- Spaces typed between links to space them: the space comes from the HTML, not the CSS, and changes with the font.

## quiz
```quiz
q: Which property puts the same space between flex items?
a: gap
q: Which value of display makes an element's children line up in a row?
a: flex
q: Fill the gap: margin-left: ___; pushes an item to the right end.
a: auto
```

## next
Next: grid, and the whole page laid out in rows.

## checked
- MDN, Flexbox, 2026-11: https://developer.mozilla.org/en-US/docs/Learn_web_development/Core/CSS_layout/Flexbox
- MDN, meta name=viewport, 2026-11: https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/meta/name/viewport
- Firefox DevTools, Responsive Design Mode, 2026-11: https://firefox-source-docs.mozilla.org/devtools-user/responsive_design_mode/index.html
- MDN, gap, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/gap
- CSS Flexible Box Layout Module Level 1 (W3C), 2026-11: https://www.w3.org/TR/css-flexbox-1/
