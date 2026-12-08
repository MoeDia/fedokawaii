---
id: htmx-first
title: HTMX swaps a part
part: 2
minutes: 25
needs: [js-fetch]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Which property keeps data as text, never as HTML?
a: textContent
```

## example
A page asks for a second file and puts it inside its section, with no script of its own.

```file today.html
<p>Day 107: one part of the page, swapped.</p>
```
```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>My log</title>
  <script src="htmx.min.js"></script>
</head>
<body>
  <h1>My log</h1>
  <section hx-get="today.html" hx-trigger="load">Not here yet.</section>
</body>
</html>
```

Once htmx has run, the section holds today.html:

```output
My log

Day 107: one part of the page, swapped.
```

## idea
HTMX is one JavaScript file that reads attributes. You write no script: the attributes say what to ask for and where it goes.

```term HTMX
a script that lets any element ask the server for HTML and put it into the page
```

`hx-get="today.html"` asks the server for today.html. `hx-trigger` says when: the example says load, as the page loads. Left out, a link or a button asks on a click.

```term hx-get
hx-get="URL" asks for URL, by GET, and puts the answer into the page
```

What comes back goes into the element itself, by default. `hx-target` names another, with a CSS selector. `hx-select` keeps only one part of the answer, also by a selector.

```html
<a href="log.html" hx-get="log.html" hx-select="main" hx-target="main" hx-swap="outerHTML">Log</a>
```

```term hx-target
hx-target="SELECTOR": the element the answer goes into, in place of the element itself
```

```term hx-select
hx-select="SELECTOR": keep only that part of the answer, drop the rest
```

This link fetches log.html, keeps its main and puts it where your main is. The header and the seal stay. `hx-swap` says how: innerHTML, the default, fills the element; outerHTML replaces it whole, so one main stays.

```term hx-swap
how the answer goes in: innerHTML fills the target, outerHTML replaces the target itself
```

The href stays. Without htmx the link still opens log.html, as w3m and every reader without JavaScript do.

Today htmx comes into your site as a copy, not from another company's server. A copy works offline and changes only when you change it. You check its bytes against the hash htmx.org publishes. cksum prints that hash:

```term hash
a short fingerprint of a file's bytes; one changed byte gives a different one
```

```term integrity
integrity="sha384-HASH" on a script: the browser runs it only if its bytes have that hash
```

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/site and [[Enter]]. Fetch htmx 2.0.11 from its release: curl -fsSLO https://github.com/bigskysoftware/htmx/releases/download/v2.0.11/htmx.min.js and [[Enter]]. Then cksum -a sha384 --base64 --untagged htmx.min.js. htmx.org's docs give this hash for 2.0.11: 2OatzQy1H+Zd/IIrjr1TcuDGqLXeHhbooAyJY1KdQMKnr4LZ22k31GBLdYKHmVjg. Compare it with yours: the check compares every character.

Real: Type nvim index.html. In head, above main.js, add `<script src="htmx.min.js" integrity="sha384-HASH"></script>`: in place of `HASH`, the hash from the warm-up, with no space. Give the Log link in nav the four attributes from the idea: hx-get, hx-select, hx-target and hx-swap. Save with :wq. In a second terminal, cd ~/dojo/site and dojo run -t 0 python3 -m http.server 8000. In the first, dojo open, then [[Ctrl+R]] in Firefox. Predict: does the address change? Click Log.

Stretch: Add `hx-push-url="true"` to the link. Save, reload, click Log, then press [[Alt+Left]], Back. Then change one character of the hash, save and reload. Click Log: what happens now? Put the hash back. In the console ([[Ctrl+Shift+K]]) type document.cookie = "reader=me" and [[Enter]]. Press [[Ctrl+Shift+E]], reload, and click Log. In the list click log.html: what do Cookie and `HX-Request` say under Request Headers? Then explain it back: type nvim ~/notes/explain-htmx-first.md and press [[Enter]], then i. In your own words: what does the browser do with Log, with htmx and without? Save with [[Esc]] and :wq, then read the second hint.

```hint
It still says localhost:8000: htmx swapped one part and never left the page. The tab says Log, though: htmx takes the title from the answer.
```
```hint
With hx-push-url the address says log.html, and Back brings Home back: htmx kept a copy of the page. The copy's stamp no longer counts: main.js listens on the old button. With a wrong hash the browser runs no htmx, and the console says integrity. The click opens log.html as a plain link does. The headers say reader=me and true.

Your note says: without htmx the browser loads the whole new page, from its address. With htmx the script asks for log.html and keeps only its main. It puts that in place, and the page stays.
```

## check
```check
run: cksum -a sha384 --base64 --untagged htmx.min.js; grep -c 'src="htmx.min.js" integrity="sha384-2OatzQy1H+Zd/IIrjr1TcuDGqLXeHhbooAyJY1KdQMKnr4LZ22k31GBLdYKHmVjg"' index.html; grep -c 'hx-get="log.html"' index.html; grep -c 'hx-select="main"' index.html; grep -c 'hx-swap="outerHTML"' index.html
in: site
expect: 2OatzQy1H+Zd/IIrjr1TcuDGqLXeHhbooAyJY1KdQMKnr4LZ22k31GBLdYKHmVjg  htmx.min.js
expect: 1
expect: 1
expect: 1
expect: 1
```

## answer
htmx sits in the folder, checked; the Log link swaps main.

```do
curl -fsSLO https://github.com/bigskysoftware/htmx/releases/download/v2.0.11/htmx.min.js
cksum -a sha384 --base64 --untagged htmx.min.js
```
```file index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width">
  <title>Mohamed Eldoush</title>
  <link rel="stylesheet" href="style.css">
  <script src="htmx.min.js" integrity="sha384-2OatzQy1H+Zd/IIrjr1TcuDGqLXeHhbooAyJY1KdQMKnr4LZ22k31GBLdYKHmVjg"></script>
  <script type="module" src="main.js"></script>
</head>
<body>
  <header>
    <img src="seal.svg" alt="My red seal" width="64" height="64">
    <h1>Mohamed Eldoush</h1>
    <nav><a href="index.html">Home</a> <a href="log.html" hx-get="log.html" hx-select="main" hx-target="main" hx-swap="outerHTML">Log</a></nav>
  </header>
  <main>
    <p>I learn to code here, <em>one small step</em> a day.</p>
    <p>This site is my record: what I build, as I build it.</p>
    <p><button type="button" id="stamp">Stamp the day</button> <output id="count">Not stamped yet.</output></p>
    <h2>Reading</h2>
    <ul id="books"></ul>
  </main>
  <footer>
    <p>Made by hand in Neovim.</p>
  </footer>
</body>
</html>
```

## behind
Day 106 needed a dozen lines of JavaScript to put data into the page. Here the server's answer is HTML already, and htmx only puts it in place. The server sends what to show. The browser shows it. (htmx 4 came out in August 2026; htmx.org still teaches 2, and so do we.)

Each htmx request carries a header, `HX-Request: true`. A server can read it and send only a part. Tomorrow's server does exactly that.

```term HX-Request
the header htmx adds to its requests, so the server knows a part of a page is asked for
```

HTTP forgets: each request stands alone. A server that must know you again answers with a Set-Cookie header. The browser keeps that cookie and sends it with every later request to that site. What the server remembers under it is your web session.

```term cookie
a small name=value a site puts in your browser, which sends it back with each request to that site
```
```term web session
what a server remembers about one browser, found by the number in its cookie
```

```picture
<svg viewBox="0 0 440 104" role="img" aria-label="a click on Log asks the server for log.html; htmx keeps its main and swaps it into the page; the header stays">
<g data-step="1"><path class="line" d="M20 20H160V84H20Z"/><text class="ink" x="34" y="40">header</text><path class="line" d="M30 50H150V76H30Z"/><text class="ink" x="40" y="68">main</text></g>
<g data-step="2"><path class="line" d="M300 30H420V70H300Z"/><text class="ink" x="318" y="55">log.html</text><path class="mark" d="M160 42H300"/><text class="ink" x="190" y="34">hx-get</text></g>
<g data-step="3"><path class="mark" d="M300 62H150"/><text class="ink" x="176" y="92">only its main</text></g>
</svg>
```

The attributes in your page:

```peek
grep -o 'hx-[a-z-]*="[^"]*"' index.html
```

## mistakes
- hx-target="main" without hx-select: the whole log.html goes inside main, a second header and footer with it.
- Opening index.html as a file, without the server: Firefox does not run htmx there, and nothing swaps.
- A space or a line break inside the hash: it never matches, and htmx never runs.
- A session cookie without HttpOnly, the mark that hides it from scripts: day 106's attack could read it.

## quiz
```quiz
q: Which attribute keeps only one part of the answer?
a: hx-select
q: Fill the gap: hx-swap="___" replaces the target itself.
a: outerHTML
q: Which attribute makes the browser check a script's bytes?
a: integrity
```

## next
Next: your own server answers htmx, from the bookshelf database.

## checked
- htmx docs, Installing and AJAX, 2.0.11: https://htmx.org/docs/
- htmx, hx-get, 2026-11: https://htmx.org/attributes/hx-get/
- htmx, hx-trigger, 2026-11: https://htmx.org/attributes/hx-trigger/
- htmx, hx-target, 2026-11: https://htmx.org/attributes/hx-target/
- htmx, hx-select, 2026-11: https://htmx.org/attributes/hx-select/
- htmx, hx-swap, 2026-11: https://htmx.org/attributes/hx-swap/
- htmx, hx-push-url, 2026-11: https://htmx.org/attributes/hx-push-url/
- htmx, request headers (HX-Request), 2026-11: https://htmx.org/reference/#request_headers
- htmx release v2.0.11, 2.0.11: https://github.com/bigskysoftware/htmx/releases/tag/v2.0.11
- htmx releases (4.0.0 on 28 Aug 2026), 4.0.2: https://github.com/bigskysoftware/htmx/releases
- MDN, Using HTTP cookies (sessions, HttpOnly), 2026-11: https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/Cookies
- MDN, Subresource Integrity, 2026-11: https://developer.mozilla.org/en-US/docs/Web/Security/Defenses/Subresource_Integrity
- Subresource Integrity (W3C), 2026-11: https://www.w3.org/TR/sri/
- GNU coreutils, cksum invocation, 9.12: https://www.gnu.org/software/coreutils/manual/html_node/cksum-invocation.html
