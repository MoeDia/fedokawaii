---
id: html-structure
title: The parts of a page
part: 2
minutes: 25
needs: [html-first-page]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: What is a tag pair and what is inside it called?
a: element
```

## example
Yesterday's frame, cut into named parts.

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>My shelf</title>
</head>
<body>
  <header>
    <h1>My shelf</h1>
    <nav><a href="books.html">Books</a> <a href="notes.html">Notes</a></nav>
  </header>
  <main>
    <article>
      <h2>The C Programming Language</h2>
      <p>Read slowly, one exercise a night.</p>
    </article>
  </main>
  <footer>
    <p>Written by hand.</p>
  </footer>
</body>
</html>
```

The text browser shows the words, and nothing of the five new tags:

```output
My shelf

Books Notes

The C Programming Language

Read slowly, one exercise a night.

Written by hand.
```

## idea
Five elements name the big parts of a page. They draw nothing. They say what each part is for, the way h1 and p do for smaller parts.

- `<header>` is the top: the site's name, often the nav.
- `<nav>` holds the main ways around the site.
- `<main>` is what this page is about. A page has one.
- `<article>` is a piece that stands on its own: a post, one day of a log.
- `<footer>` is the end: who made it, when.

```term landmark
a big named part of a page (header, nav, main, footer) that a screen reader can jump to
```
```term article
an element for a piece that would still make sense alone, copied to another site
```

`<h2>` is the heading one step under h1: the title of a part. A page has one h1 and as many h2 as it has parts.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/site and press [[Enter]], then nvim index.html and [[Enter]]. Put `<header>` on a line above the h1 and `</header>` below it. Predict first: will the text browser show anything new? Save with :wq, then type dojo run w3m -dump index.html and press [[Enter]].

Real: Type nvim index.html again. Under the h1, inside the header, add `<nav><a href="index.html">Home</a></nav>`. Copy the a as it stands: links are tomorrow's lesson. Wrap both paragraphs in `<main>` and `</main>`. Inside main, under them, add an article with `<h2>Day 88</h2>` and `<p>My page has its parts now: header, nav, main and footer.</p>`. After main, add a footer holding `<p>Made by hand in Neovim.</p>`. Save with :wq, then look with dojo run w3m -dump index.html. For the browser, press [[Super+B]] and type firefox index.html in the terminal.

Stretch: Find the bug. A friend's log has three articles, and each one sits inside its own `<main>`. How many mains does their page have, and how many may it have? Then explain it back: type nvim ~/notes/explain-html-structure.md and press [[Enter]], then i. In a few sentences of your own: what do header, nav, main and footer tell a browser that four plain boxes cannot? Who uses it? Save with [[Esc]] and :wq, then read the second hint.

```hint
Nothing new shows: the five parts are names, not looks.
```
```hint
Three, and one is allowed. One main should hold all three articles, since together they are what the page is about.

Your note says: they name what each part is for, not how it looks. The browser gives each a role. A screen reader lists the roles and jumps straight to one. Four plain boxes have no role, so nobody can jump to them.
```

## check
```check
run: grep -o '<header>\|<nav>\|<main>\|<article>\|<footer>' index.html | paste -sd ' '; dojo run w3m -dump -cols 66 index.html
in: site
expect: <header> <nav> <main> <article> <footer>
expect: Mohamed Eldoush
expect:
expect: Home
expect:
expect: I learn to code here, one small step a day.
expect:
expect: This site is my record: what I build, as I build it.
expect:
expect: Day 88
expect:
expect: My page has its parts now: header, nav, main and footer.
expect:
expect: Made by hand in Neovim.
```

## answer
Header with the nav, main with both paragraphs and the day's article, then the footer.

```file index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Mohamed Eldoush</title>
</head>
<body>
  <header>
    <h1>Mohamed Eldoush</h1>
    <nav><a href="index.html">Home</a></nav>
  </header>
  <main>
    <p>I learn to code here, <em>one small step</em> a day.</p>
    <p>This site is my record: what I build, as I build it.</p>
    <article>
      <h2>Day 88</h2>
      <p>My page has its parts now: header, nav, main and footer.</p>
    </article>
  </main>
  <footer>
    <p>Made by hand in Neovim.</p>
  </footer>
</body>
</html>
```
```do
dojo run w3m -dump index.html
```

## behind
A browser turns these parts into landmarks. A screen reader lists them, and its user jumps straight to main or to the nav. A sighted reader does the same with the eye: the top, the middle, the end.

The browser hands each part a role. header becomes the banner, nav the navigation, main the main and footer the contentinfo. That holds when header and footer belong to the whole page. Inside an article they are only that article's top and end.

```picture
<svg viewBox="0 0 440 150" role="img" aria-label="a page: header with nav at the top, main with an article in the middle, footer at the end">
<g data-step="1"><rect class="line" x="100" y="6" width="240" height="38" rx="2"/><text class="ink" x="110" y="30">header</text><rect class="line" x="236" y="13" width="94" height="24" rx="2"/><text class="ink" x="283" y="30" text-anchor="middle">nav</text></g>
<g data-step="2"><rect class="mark" x="100" y="52" width="240" height="60" rx="2"/><text class="mark" x="110" y="76">main</text><rect class="line" x="180" y="62" width="150" height="40" rx="2"/><text class="ink" x="255" y="87" text-anchor="middle">article</text></g>
<g data-step="3"><rect class="line" x="100" y="120" width="240" height="26" rx="2"/><text class="ink" x="110" y="138">footer</text></g>
</svg>
```

Count the elements of your page: how many times each tag opens.

```peek
grep -o '<[a-z][a-z0-9]*' index.html | sort | uniq -c
```

## mistakes
- Two main elements on one page: the standard allows one shown main, so the page is wrong.
- main inside an article or a header: main is the page's middle, never a part of a part.
- A `<div>`, a box with no meaning, where a part has a name: nobody can jump to it.

## quiz
```quiz
q: Which element holds the main ways around the site?
a: nav
q: Which element holds who made the page, at its end?
a: footer
q: Which element holds a piece that stands on its own, like one day of a log?
a: article
```

## next
Next: links between your pages, and a picture that says what it shows.

## checked
- HTML Living Standard (WHATWG), sections, 2026-11: https://html.spec.whatwg.org/multipage/sections.html
- HTML Living Standard (WHATWG), the main element, 2026-11: https://html.spec.whatwg.org/multipage/grouping-content.html
- ARIA in HTML (W3C), the roles of header, nav, main, footer, 2026-11: https://www.w3.org/TR/html-aria/
- MDN, Structuring documents, 2026-11: https://developer.mozilla.org/en-US/docs/Learn_web_development/Core/Structuring_content/Structuring_documents
