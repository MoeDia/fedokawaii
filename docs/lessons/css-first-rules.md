---
id: css-first-rules
title: A first stylesheet
part: 2
minutes: 25
needs: [html-links-images]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Which element never has a closing tag: a, img or p?
a: img
```

## example
A page with its looks written in a style element.

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>My shelf</title>
  <style>
    :root { --ink: #3b3228; --seal: #a8322d; }
    body { color: var(--ink); }
    h1 { color: var(--seal); }
  </style>
</head>
<body>
  <h1>My shelf</h1>
  <p>Read slowly, one exercise a night.</p>
</body>
</html>
```

The text browser shows the same words as with no style at all:

```output
My shelf

Read slowly, one exercise a night.
```

## idea
HTML says what a page is; CSS says how it looks. The words stay the same when the looks change. w3m reads no CSS, so it shows the words only.

```term CSS
the language of a page's looks: colours, sizes, spaces, where each part sits
```
```term rule
a selector and its declarations in braces, like h1 { color: red; }
```

A rule picks elements with its selector, here `h1` or `body`. Inside the braces, each declaration is a property, a colon, a value and a semicolon.

```term selector
the part before the braces that picks which elements a rule styles
```
```term declaration
one property and its value, like color: red;
```

`color: var(--seal);` paints h1's text.

`:root` picks the page's root, the html element. Names that start with two dashes are your own: custom properties. Set them once on :root, and `var(--seal)` reads them anywhere on the page.

```term custom property
a value you name yourself, like --seal: #a8322d, read anywhere with var(--seal)
```

A style element styles its own page only. A site keeps its rules in one file, style.css, and each page joins it with a link element in its head.

```term stylesheet
a file of CSS rules, like style.css, that many pages share
```

Your three colours go in one place. Change one line, and every page that links style.css follows.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/site and press [[Enter]], then nvim style.css and [[Enter]]. Write a :root rule naming three colours: --paper as #f2e8d5, --ink as #3b3228, and --seal as #a8322d, your seal's red. Save with :w.

Real: Under :root, write a body rule: background from --paper, color from --ink, max-width 66ch, margin 0 auto, padding 1rem, line-height 1.6. Then an h1, h2 rule with color from --seal. Save with :wq. In index.html and in log.html, add `<link rel="stylesheet" href="style.css">` inside head, under the title. Predict: what changes in dojo run w3m -dump index.html? Run it, then press [[Super+B]] and type firefox index.html in the terminal. Click to Log: the same looks, from the same file.

Stretch: Give the site a dark mood. A media query is a rule that holds rules for one condition only. Under the body rule, add `@media (prefers-color-scheme: dark) { :root { --paper: #1f1a17; --ink: #e8dcc4; --seal: #e0645a; } }`. Save with :w. In Firefox press [[Ctrl+R]], then [[Ctrl+Shift+C]]: the Inspector. Above its rules sit a sun and a half-dark circle: Toggle light and Toggle dark color scheme emulation for the page. Press each: your site changes its mood. Which rules did you have to touch, and why does the seal get a lighter red? Keep the dark mood.

```hint
Nothing changes in w3m: it reads the words and leaves the looks. Firefox reads both.
```
```hint
Only the custom properties change. Every rule that reads them follows on its own. The dark red would be too dim to read on the dark paper.
```

## check
```check
run: grep -c 'rel="stylesheet" href="style.css"' index.html log.html; grep -o 'var(--[a-z]*)' style.css | sort -u | paste -sd ' '; dojo run w3m -dump -cols 66 index.html
in: site
expect: index.html:1
expect: log.html:1
expect: var(--ink) var(--paper) var(--seal)
expect: My red seal
expect:
expect: Mohamed Eldoush
expect:
expect: Home Log
expect:
expect: I learn to code here, one small step a day.
expect:
expect: This site is my record: what I build, as I build it.
expect:
expect: Made by hand in Neovim.
```

## answer
The stylesheet, then the link to it in both pages' head.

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
```
```file index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Mohamed Eldoush</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <header>
    <img src="seal.svg" alt="My red seal" width="64" height="64">
    <h1>Mohamed Eldoush</h1>
    <nav><a href="index.html">Home</a> <a href="log.html">Log</a></nav>
  </header>
  <main>
    <p>I learn to code here, <em>one small step</em> a day.</p>
    <p>This site is my record: what I build, as I build it.</p>
  </main>
  <footer>
    <p>Made by hand in Neovim.</p>
  </footer>
</body>
</html>
```
```file log.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Log</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <header>
    <img src="seal.svg" alt="My red seal" width="64" height="64">
    <h1>Mohamed Eldoush</h1>
    <nav><a href="index.html">Home</a> <a href="log.html">Log</a></nav>
  </header>
  <main>
    <article>
      <h2>Day 83</h2>
      <p>My page has its parts now: header, nav, main and footer.</p>
    </article>
    <article>
      <h2>Day 84</h2>
      <p>Two pages now, linked both ways, and a seal in SVG.</p>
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
Some properties pass down. color set on body reaches every p and em inside it, unless a closer rule says else. Links keep the browser's own blue until a rule names a. That is why one body rule colours the whole page, and h1 still gets its own red.

From file to screen: the HTML becomes the DOM. The rules give each element its style. Layout works out each element's place and size. Paint fills in the pixels.

`66ch` is as wide as 66 zeros, about 80 letters here: letters are narrower than a zero. `margin: 0 auto` puts that column in the middle. `1rem` is the root's font size, so the padding grows with the text.

```term inherit
to take a property's value from the parent element, the way p takes body's color
```

```picture
<svg viewBox="0 0 440 104" role="img" aria-label="three custom properties on :root, read by var() in the body rule and the h1, h2 rule">
<g data-step="1"><rect class="mark" x="20" y="10" width="130" height="84" rx="2"/><text class="mark" x="85" y="30" text-anchor="middle">:root</text><text class="ink" x="36" y="52">--paper</text><text class="ink" x="36" y="70">--ink</text><text class="ink" x="36" y="88">--seal</text></g>
<g data-step="2"><rect class="line" x="270" y="10" width="150" height="38" rx="2"/><text class="ink" x="345" y="34" text-anchor="middle">body</text><path class="line" d="M150 48H270M150 66h70V30h50"/></g>
<g data-step="3"><rect class="line" x="270" y="60" width="150" height="34" rx="2"/><text class="ink" x="345" y="82" text-anchor="middle">h1, h2</text><path class="line" d="M150 84H270"/></g>
</svg>
```

Every place your colours are read. Change :root, and each of these follows:

```peek
grep -n 'var(' style.css
```

## mistakes
- A missing semicolon between two declarations: the first swallows the second, and both are dropped.
- `var(seal)` without the two dashes: the name must match, --seal, dashes and all.
- `href="Style.css"` when the file is style.css: the page comes out plain, and nothing on it says why.

## quiz
```quiz
q: Custom properties are set on :root. Which element does :root pick?
a: html
q: Fill the gap: color: ___(--seal);
a: var
q: Which element in head joins a page to its stylesheet?
a: link
```

## next
Next: flexbox, and your nav laid out in a row.

## checked
- MDN, CSS getting started, 2026-11: https://developer.mozilla.org/en-US/docs/Learn_web_development/Core/Styling_basics/Getting_started
- MDN, Using CSS custom properties, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Cascading_variables/Using_custom_properties
- CSS Custom Properties for Cascading Variables Level 1 (W3C), 2026-11: https://www.w3.org/TR/css-variables-1/
- MDN, Critical rendering path (DOM, style, layout, paint), 2026-11: https://developer.mozilla.org/en-US/docs/Web/Performance/Guides/Critical_rendering_path
- Firefox DevTools, the Inspector's color scheme emulation (inspector-color-scheme-emulation-dark), 160.0: https://searchfox.org/firefox-release/source/devtools/client/locales/en-US/inspector.ftl
- MDN, prefers-color-scheme, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-color-scheme
