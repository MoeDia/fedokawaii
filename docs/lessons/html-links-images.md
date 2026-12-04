---
id: html-links-images
title: Links and pictures
part: 2
minutes: 25
needs: [html-structure]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Which element is the page's middle, the one a page has only once?
a: main
```

## example
Two links and two pictures.

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Notes</title>
</head>
<body>
  <p>Back <a href="index.html">home</a>, or read
  <a href="https://html.spec.whatwg.org/">the HTML standard</a>.</p>
  <p><img src="fuji.png" alt="Hokusai's Great Wave, in blue" width="96" height="64"></p>
  <p><img src="wave.png" width="96" height="64"></p>
</body>
</html>
```

The text browser shows the links' words, the first picture's alt, and a guess for the second:

```output
Back home, or read the HTML standard.

Hokusai's Great Wave, in blue

[wave]
```

## idea
`<a>` makes a link. Its words are what you click; its `href` says where it goes. `href="index.html"` is a file beside this page. `href="https://html.spec.whatwg.org/"` is a page out on the web.

```term URL
a page's address, whole like https://html.spec.whatwg.org/ or short like log.html
```
```term attribute
a name and a value inside an opening tag, like href="index.html": a fact about that element
```
```term relative URL
a link like log.html that starts from the folder of this page, so the site still works when moved
```

`<img>` shows a picture. It has no closing tag: it holds no text, only attributes. `src` is the file. `alt` is the picture said in words, for anyone who cannot see it. `width` and `height` are its size in pixels, so the page saves its place before it arrives.

Without alt, a text browser and a screen reader can only guess from the file name. That is the `[wave]` above.

```term SVG
a picture written as text: shapes with sizes and colours, sharp at any size
```

Your seal is one. An 8 by 8 square in red, a thin pale square inside it, shown 64 pixels wide:

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 8 8" width="64" height="64">
  <rect width="8" height="8" fill="#a8322d"/>
  <rect x="1" y="1" width="6" height="6" fill="none" stroke="#f2e8d5" stroke-width="0.5"/>
</svg>
```

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/site and press [[Enter]], then nvim seal.svg and [[Enter]]. Type the seal from above, line by line, by hand. Save with :wq. Press [[Super+B]], then type firefox seal.svg in the terminal and press [[Enter]]: a red seal. Close the tab with [[Ctrl+W]].

Real: In nvim index.html, put `<img src="seal.svg" alt="My red seal" width="64" height="64">` in the header, above the h1. In the nav, after Home's `</a>`, type one space and `<a href="log.html">Log</a>`. Save with :wq. Type cp index.html log.html and press [[Enter]]. In nvim log.html, change the title to Log and delete the two paragraphs, keeping the article. Under it, still inside main, add a second article: `<h2>Day 92</h2>` and `<p>Two pages now, linked both ways, and a seal in SVG.</p>`. Save with :wq. In nvim index.html, delete the article, and save. Predict: what does the text browser show where the seal is? Look with dojo run w3m -dump index.html, then type firefox index.html and click both ways.

Stretch: Find the bug. A friend's link says `href="Log.html"` and their file is log.html. It works on their old laptop, and here it shows "not found". Why?

```hint
The text browser shows the alt words where the seal is: My red seal.
```
```hint
Linux tells capitals apart: Log.html and log.html are two different names. Some systems do not, so the link worked there. Write links in the same case as the files.
```

## check
```check
run: grep -o 'alt="[^"]*"' index.html; grep -o 'href="[^"]*"' log.html | paste -sd ' '; grep -c '<rect' seal.svg; dojo run w3m -dump -cols 66 log.html
in: site
expect: alt="My red seal"
expect: href="index.html" href="log.html"
expect: 2
expect: My red seal
expect:
expect: Mohamed Eldoush
expect:
expect: Home Log
expect:
expect: Day 91
expect:
expect: My page has its parts now: header, nav, main and footer.
expect:
expect: Day 92
expect:
expect: Two pages now, linked both ways, and a seal in SVG.
expect:
expect: Made by hand in Neovim.
```

## answer
The seal, then index.html with its seal and two links, then log.html holding the days.

```file seal.svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 8 8" width="64" height="64">
  <rect width="8" height="8" fill="#a8322d"/>
  <rect x="1" y="1" width="6" height="6" fill="none" stroke="#f2e8d5" stroke-width="0.5"/>
</svg>
```
```file index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Mohamed Eldoush</title>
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
</head>
<body>
  <header>
    <img src="seal.svg" alt="My red seal" width="64" height="64">
    <h1>Mohamed Eldoush</h1>
    <nav><a href="index.html">Home</a> <a href="log.html">Log</a></nav>
  </header>
  <main>
    <article>
      <h2>Day 91</h2>
      <p>My page has its parts now: header, nav, main and footer.</p>
    </article>
    <article>
      <h2>Day 92</h2>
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
dojo run w3m -dump log.html
```

## behind
A relative URL is read from the page's own folder. log.html beside index.html means ~/dojo/site/log.html here, and the same file once the site lives on a server. A link to /home/dia/dojo/site/log.html would work on this PC only.

The browser reads the page before the pictures arrive. With width and height it keeps each picture's box free from the start. Without them the text jumps down when the picture lands, under the reader's eye.

```picture
<svg viewBox="0 0 440 96" role="img" aria-label="index.html links to log.html and log.html links back; both show seal.svg">
<g data-step="1"><rect class="line" x="20" y="10" width="120" height="30" rx="2"/><text class="ink" x="80" y="30" text-anchor="middle">index.html</text><rect class="line" x="300" y="10" width="120" height="30" rx="2"/><text class="ink" x="360" y="30" text-anchor="middle">log.html</text></g>
<g data-step="2"><path class="line" d="M140 20h160M292 15l8 5-8 5"/><path class="line" d="M300 32H140M148 27l-8 5 8 5"/></g>
<g data-step="3"><rect class="mark" x="180" y="60" width="80" height="30" rx="2"/><text class="mark" x="220" y="80" text-anchor="middle">seal.svg</text><path class="line" d="M80 40v35h100M360 40v35H260"/></g>
</svg>
```

Every link index.html holds, as w3m lists them under the page:

```peek
dojo run w3m -dump -o display_link_number=1 index.html
```

## mistakes
- A space in a file name: `my log.html` becomes my%20log.html in every address. Use my-log.html.
- alt that repeats the file name, like `alt="seal.svg"`: say what the picture shows.
- A link to a full path like /home/dia/dojo/site/log.html: it breaks the day the site leaves this PC.

## quiz
```quiz
q: Which attribute says where a link goes?
a: href
q: Which attribute of img says the picture in words?
a: alt
q: Does img have a closing tag, yes or no?
a: no
```

## next
Next: your first stylesheet, and your colours named once in custom properties.

## checked
- HTML Living Standard (WHATWG), the a element, 2026-11: https://html.spec.whatwg.org/multipage/text-level-semantics.html
- HTML Living Standard (WHATWG), the img element, 2026-11: https://html.spec.whatwg.org/multipage/embedded-content.html
- HTML Living Standard (WHATWG), images and alt, 2026-11: https://html.spec.whatwg.org/multipage/images.html
- MDN, Creating links, 2026-11: https://developer.mozilla.org/en-US/docs/Learn_web_development/Core/Structuring_content/Creating_links
- MDN, HTML images, 2026-11: https://developer.mozilla.org/en-US/docs/Learn_web_development/Core/Structuring_content/HTML_images
- w3m manual, display_link_number, 0.5.3: https://w3m.sourceforge.net/MANUAL.html
