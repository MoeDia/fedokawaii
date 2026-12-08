---
id: proj-shelfpage
title: Week 13 project: a shelf page by hand
part: 2
minutes: 25
needs: [css-grid]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Which attribute of img says the picture in words?
a: alt
q: Which unit is one share of a grid's free space?
a: fr
```

## example
Two books as cards. A wide window shows them side by side, a narrow one stacks them.

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Shelf</title>
  <style>
    .shelf {
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(14rem, 1fr));
      gap: 1rem;
    }
    article { border: 2px solid #a8322d; }
  </style>
</head>
<body>
  <main class="shelf">
    <article><h2>Kokoro</h2><p>Natsume Soseki</p></article>
    <article><h2>Musashi</h2><p>Eiji Yoshikawa</p></article>
  </main>
</body>
</html>
```

The text browser shows the words in their order, as a screen reader reads them.

```output
Kokoro

Natsume Soseki

Musashi

Eiji Yoshikawa
```

## idea
Today there is nothing new. You build a third page for your site from the week: a shelf of the books you read. Each book is a card.

Build it in four pieces and look after each one.

1. The frame: a new file, shelf.html, with the same head as index.html.
2. The parts: the header with your seal and its alt text, a nav of three links, main, and the footer.
3. The cards: three articles in main, each a title and its author.
4. The looks: a second stylesheet, shelf.css. It lays the cards out in a grid and draws each card's border in your seal's colour.

style.css stays as it is. The shelf page loads it, then shelf.css. Both work as one set of rules: shelf.css uses the colour names of style.css.

## exercise
Warm-up: Predict first. shelf.css uses var(--seal), but defines no --seal itself. Will the borders be red? You see it in piece 4.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/site and press [[Enter]].

Piece 1 and 2: Type nvim shelf.html and press [[Enter]], then i. Copy index.html's head, with the title Shelf. Under the style.css link, add a second link to shelf.css. Copy the header and the footer too. In the nav, add a third link: Shelf, to shelf.html.

Piece 3: In main, write three articles, each an h2 title and a p with the author. Kokoro by Natsume Soseki, Musashi by Eiji Yoshikawa, Snow Country by Yasunari Kawabata. Give main the class shelf. Save with [[Esc]] and :wq.

Piece 4: Type nvim shelf.css and press [[Enter]], then i. Write a .shelf rule from the example. Write an article rule: border 2px solid var(--seal), and padding 0 1rem. Save with :wq. Type firefox shelf.html and press [[Enter]]. Press [[Ctrl+Shift+M]], and try the widths 700 and 400. Leave with [[Ctrl+Shift+M]].

Stretch: Your other two pages do not link to the shelf yet. Find where in index.html and log.html the link goes, and add it.

```hint
A page's stylesheets work as one. A custom property set on :root is inherited by every element of the page.
```
```hint
The borders are red: style.css made --seal on :root, and shelf.css reads it. In the stretch, the link goes in each nav, after Log.
```

## check
```check
run: grep -c 'href="shelf.css"' shelf.html; grep -c 'repeat(auto-fill, minmax(14rem, 1fr))' shelf.css; grep -c 'var(--seal)' shelf.css; dojo run w3m -dump -cols 66 shelf.html
in: site
expect: 1
expect: 1
expect: 1
expect: My red seal
expect:
expect: Mohamed Eldoush
expect:
expect: Home Log Shelf
expect:
expect: Kokoro
expect:
expect: Natsume Soseki
expect:
expect: Musashi
expect:
expect: Eiji Yoshikawa
expect:
expect: Snow Country
expect:
expect: Yasunari Kawabata
expect:
expect: Made by hand in Neovim.
```

## answer
The page links both stylesheets; shelf.css lays out the cards and borrows the seal's colour.

```file shelf.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width">
  <title>Shelf</title>
  <link rel="stylesheet" href="style.css">
  <link rel="stylesheet" href="shelf.css">
</head>
<body>
  <header>
    <img src="seal.svg" alt="My red seal" width="64" height="64">
    <h1>Mohamed Eldoush</h1>
    <nav><a href="index.html">Home</a> <a href="log.html">Log</a> <a href="shelf.html">Shelf</a></nav>
  </header>
  <main class="shelf">
    <article>
      <h2>Kokoro</h2>
      <p>Natsume Soseki</p>
    </article>
    <article>
      <h2>Musashi</h2>
      <p>Eiji Yoshikawa</p>
    </article>
    <article>
      <h2>Snow Country</h2>
      <p>Yasunari Kawabata</p>
    </article>
  </main>
  <footer>
    <p>Made by hand in Neovim.</p>
  </footer>
</body>
</html>
```
```file shelf.css
.shelf {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(14rem, 1fr));
  gap: 1rem;
}

article {
  border: 2px solid var(--seal);
  padding: 0 1rem;
}
```

## behind
The browser reads style.css and shelf.css into one set of rules. :root in style.css names the colours, and every element inherits them. shelf.css only uses them. Change --seal in style.css, and every page's borders follow.

The page itself, the body's grid, places the header, main and footer. Inside main, the shelf's own grid places the cards. A grid can sit inside a grid.

```picture
<svg viewBox="0 0 456 96" role="img" aria-label="style.css names the seal's colour; shelf.css reads it; the page uses both">
<g data-step="1"><rect class="line" x="8" y="14" width="120" height="30" rx="2"/><text class="ink" x="68" y="34" text-anchor="middle">style.css</text><text class="soft" x="8" y="66">names --seal</text></g>
<g data-step="2"><path class="line" d="M128 29 H168"/><rect class="line" x="168" y="14" width="120" height="30" rx="2"/><text class="ink" x="228" y="34" text-anchor="middle">shelf.css</text><text class="soft" x="168" y="66">reads it</text></g>
<g data-step="3"><path class="line" d="M288 29 H328"/><rect class="mark" x="328" y="14" width="120" height="30" rx="2"/><text class="mark" x="388" y="34" text-anchor="middle">shelf.html</text><text class="soft" x="328" y="66">uses both</text></g>
</svg>
```

Peek: each page and the stylesheets it loads.

```peek
grep -o 'href="[a-z]*\.css"' *.html
```

## mistakes
- Writing --seal: #a8322d again in shelf.css: two places to change the day you pick another red.
- A dot missing in shelf.css: shelf picks an element named shelf, and none exists.
- Copying index.html's nav without the third link: the shelf page cannot be reached from itself.

## quiz
```quiz
q: Which file names the colour --seal?
a: style.css
q: Which character picks a class in CSS?
a: a dot
q: Which part of each card holds the book's title?
a: h2
```

## next
Next: type that grows with the window, and rules nested inside rules.

## checked
- MDN, Grids (repeat, auto-fill, minmax), 2026-11: https://developer.mozilla.org/en-US/docs/Learn_web_development/Core/CSS_layout/Grids
- MDN, Using CSS custom properties (inheritance from :root), 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Cascading_variables/Using_custom_properties
- MDN, Structuring documents, 2026-11: https://developer.mozilla.org/en-US/docs/Learn_web_development/Core/Structuring_content/Structuring_documents
- MDN, border, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/border
