---
id: html-first-page
title: A first page, by hand
part: 2
minutes: 25
needs: [sql-bookshelf, nvim-moves]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Which SQL word keeps only the rows that match?
a: WHERE
```

## example
A whole web page, written by hand. This is the start of your own site:

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Mohamed Eldoush</title>
</head>
<body>
  <h1>Mohamed Eldoush</h1>
  <p>I learn to code here, <em>one small step</em> a day.</p>
</body>
</html>
```

A text browser shows what the page says, without any looks:

```output
Mohamed Eldoush

I learn to code here, one small step a day.
```

## idea
HTML is plain text with tags. A tag is a word in angle brackets. Most come in pairs: `<p>` opens a paragraph and `</p>` closes it. Whatever is between them is the paragraph.

```term HTML
the language web pages are written in: plain text, with tags that say what each part is
```
```term tag
a word in angle brackets, like <p>; most come in pairs, like <p> and </p>
```
```term element
a tag pair and what is inside it: one part of the page
```
```term semantic HTML
picking each element for what the part is (a heading, a paragraph), not for how it looks
```

Each tag says what a part is, not how it looks. `<h1>` is the page's main heading, `<p>` a paragraph, and `<em>` is a stress in your voice. The browser picks the looks, and in a few days you choose them yourself. Screen readers and search engines read the same tags, so the right element helps them too.

The frame is the same on every page. `<!doctype html>` says the file is modern HTML. `<html lang="en">` wraps everything and names the language. `<head>` holds facts about the page: `<meta charset="utf-8">` lets any letter show right, and `<title>` names the tab. `<body>` holds what you see.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type mkdir -p ~/dojo/site and press [[Enter]], then cd ~/dojo/site and [[Enter]]. Type nvim index.html and press [[Enter]], then i. Type the example line by line, by hand, not pasted: your fingers learn the frame. Neovim indents the lines itself. Press [[Esc]], type :wq and press [[Enter]].

Real: Predict first: which words show on the page, and which show only on the tab? Press [[Super+B]]: Firefox opens. Back in the terminal, type firefox index.html and press [[Enter]]: your page, in a new tab. Look, then close the tab with [[Ctrl+W]]. In the terminal, type nvim index.html again. Add a second paragraph under the first: `<p>This site is my record: what I build, as I build it.</p>`. Save with :wq, then type dojo run w3m -dump index.html and press [[Enter]] to see the page as text.

Stretch: Find the bug. A friend's page shows everything after one line in italics. Their line is `<p>One <em>small step a day.</p>`. What is missing? Fix it in your head, then try the broken line in your page, look in Firefox, and put it right again.

```hint
The tab shows the title. The page shows only what is inside body.
```
```hint
Every <em> needs its </em>. Without it the browser keeps the stress going, into every paragraph after it.
```

## check
```check
run: grep -o '<html lang="en">' index.html; grep -o '<title>[^<]*</title>' index.html; dojo run w3m -dump -cols 66 index.html
in: site
expect: <html lang="en">
expect: <title>Mohamed Eldoush</title>
expect: Mohamed Eldoush
expect:
expect: I learn to code here, one small step a day.
expect:
expect: This site is my record: what I build, as I build it.
```

## answer
The example's frame, with the second paragraph under the first.

```file index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Mohamed Eldoush</title>
</head>
<body>
  <h1>Mohamed Eldoush</h1>
  <p>I learn to code here, <em>one small step</em> a day.</p>
  <p>This site is my record: what I build, as I build it.</p>
</body>
</html>
```
```do
dojo run w3m -dump index.html
```

## behind
The browser does not show your text as it stands. It reads the tags first and builds a tree of elements, the DOM. Then it draws that tree. html holds head and body, body holds h1 and two p. On the page, a run of spaces and new lines counts as one space, so the indents are only for you.

```term DOM
the tree of elements a browser builds from the HTML, before it draws anything
```

```picture
<svg viewBox="0 0 440 112" role="img" aria-label="the html element holds head and body; head holds title, body holds h1 and two p">
<g data-step="1"><rect class="line" x="170" y="6" width="100" height="26" rx="2"/><text class="ink" x="220" y="24" text-anchor="middle">html</text></g>
<g data-step="2"><rect class="line" x="40" y="44" width="100" height="26" rx="2"/><text class="ink" x="90" y="62" text-anchor="middle">head</text><rect class="mark" x="300" y="44" width="100" height="26" rx="2"/><text class="mark" x="350" y="62" text-anchor="middle">body</text></g>
<g data-step="3"><rect class="line" x="40" y="82" width="100" height="26" rx="2"/><text class="ink" x="90" y="100" text-anchor="middle">title</text><rect class="line" x="200" y="82" width="60" height="26" rx="2"/><text class="ink" x="230" y="100" text-anchor="middle">h1</text><rect class="line" x="280" y="82" width="60" height="26" rx="2"/><text class="ink" x="310" y="100" text-anchor="middle">p</text><rect class="line" x="360" y="82" width="60" height="26" rx="2"/><text class="ink" x="390" y="100" text-anchor="middle">p</text></g>
</svg>
```

Peek at the tree yourself: in Firefox press [[Ctrl+Shift+C]], and the Inspector shows it. Click a word on the page: its element lights up in the tree. The indents are the tree's, not yours: every element sits inside its parent. The peek below is the other side: your file as plain text, tags and all, before any browser reads it.

```peek
dojo run w3m -dump -T text/plain index.html
```

## mistakes
- A closing tag without its slash: `<p>` where `</p>` belongs opens a second paragraph.
- Text outside body: browsers move it into body anyway, so the tree is not what you wrote.
- `<b>` or `<i>` for meaning: say it with `<strong>` (important) or `<em>` (stressed) instead.

## quiz
```quiz
q: Which element holds everything a visitor sees on the page?
a: body
q: Which element names the browser tab?
a: title
q: Which element is the page's main heading?
a: h1
```

## next
Next: header, nav, main, article and footer, the parts every page of your site shares.

## checked
- HTML Living Standard (WHATWG), 2026-11: https://html.spec.whatwg.org/multipage/semantics.html
- HTML Living Standard (WHATWG), parsing, 2026-11: https://html.spec.whatwg.org/multipage/parsing.html
- MDN, Creating the content, 2026-11: https://developer.mozilla.org/en-US/docs/Learn_web_development/Getting_started/Your_first_website/Creating_the_content
- Firefox DevTools, All keyboard shortcuts, 2026-11: https://firefox-source-docs.mozilla.org/devtools-user/keyboard_shortcuts/index.html
- w3m, 0.5.3: https://w3m.sourceforge.net/MANUAL.html
