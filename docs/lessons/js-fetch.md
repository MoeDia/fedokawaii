---
id: js-fetch
title: Fetch reads your books
part: 2
minutes: 25
needs: [js-first-module]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Fill the gap: an arrow function is written () ___ { }.
a: =>
```

## example
A JSON file beside the page, and a module that lists what it holds.

```file books.json
[
  {"title": "Kokoro", "author": "Natsume Soseki"},
  {"title": "Musashi", "author": "Eiji Yoshikawa"}
]
```
```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>My shelf</title>
  <script type="module">
    const response = await fetch("books.json");
    const books = await response.json();
    for (const book of books) {
      const item = document.createElement("li");
      item.textContent = `${book.title}, ${book.author}`;
      document.querySelector("#books").append(item);
    }
  </script>
</head>
<body>
  <h2>Reading</h2>
  <ul id="books"></ul>
</body>
</html>
```

Once the script has run, the list holds both books:

```output
Reading

  • Kokoro, Natsume Soseki
  • Musashi, Eiji Yoshikawa
```

## idea
JSON, from day 42, is data written as JavaScript writes it. `[ ]` holds an array, Python's list. `{ }` holds an object, Python's dictionary, its names in double quotes. The browser reads it as Python does.

`fetch("books.json")` asks the server for a file. The answer takes time, so fetch gives a promise. `await` waits for it. In a module, await works at the top level.

```term promise
a value that comes later, like a server's answer; await waits for it
```

The response is the server's answer. `response.json()` reads its body as JSON, also with await. A 404 is an answer too, so check `response.ok` first. throw stops the module with an error, like Python's raise.

```js
if (!response.ok) {
  throw new Error(`books.json: ${response.status}`);
}
```

```term response.ok
true when the server answered with a status from 200 to 299; a 404 is a response, not ok
```

`for (const book of books) { }` runs its lines once for each item, like Python's for book in books.

```term for of
for (const book of books) { lines } runs the lines once for each item of books
```

`document.createElement("li")` makes a new element, not yet on the page. `append` puts it inside another, as its last child.

## exercise
Warm-up: Press [[Super+Return]] twice. In one terminal, start the server: cd ~/dojo/site and dojo run -t 0 python3 -m http.server 8000. In the other, cd ~/dojo/site, then nvim books.json. Write your three books from day 81 as an array of objects: title, author, pages, and read, the page you reached. Kokoro: read 124 of 248. Musashi: 97 of 970. Snow Country, by Yasunari Kawabata: 175 pages, read null. Save with :wq, type dojo open, add /books.json to the address, and press [[Enter]]: your data.

Real: Type nvim index.html. In main, after the stamp, add `<h2>Reading</h2>` and `<ul id="books"></ul>`. Open :e main.js. At its end, fetch books.json with await, then copy the idea's three if lines. Read the body with await response.json(). For each book, make an li and set its textContent to `${book.title}, ${book.author}: ${percent} %`, where percent is Math.floor(book.read * 100 / book.pages). Append it to the list. Save with :wqa. Predict: what does Snow Country say? Type dojo open, then press [[Ctrl+R]].

Stretch: Attack your own page. In nvim books.json, change Kokoro's title to `<img src=x onerror=alert(1)>`. In nvim main.js, change item.textContent to item.innerHTML. Save both and reload. Whose code ran? Put textContent back and reload: what does the list say now? Put Kokoro back. Then type mv books.json books.txt, reload, and read the console with [[Ctrl+Shift+K]]. Does the stamp still count? Type mv books.txt books.json.

```hint
Snow Country says 0 %. In arithmetic JavaScript reads null as 0, where Python stops: None * 100 is a TypeError.
```
```hint
The attack: a box says 1. Code from a data file ran in your page, and it could have read or sent anything there. With textContent the list shows the title's letters, <img and all: the same data, only text. The missing file: the console says Uncaught Error: books.json: 404, your own words. The stamp still counts: its listener was set up above the fetch, before the module stopped.
```

## check
```check
run: dojo run python3 -m json.tool books.json | grep -c '"title"'; grep -c 'await fetch("books.json")' main.js; grep -c 'response.ok' main.js; grep -c 'createElement("li")' main.js; grep -c 'id="books"' index.html
in: site
expect: 3
expect: 1
expect: 1
expect: 1
expect: 1
```

## answer
Your books in JSON; the module lists them under Reading.

```file books.json
[
  {"title": "Kokoro", "author": "Natsume Soseki", "pages": 248, "read": 124},
  {"title": "Musashi", "author": "Eiji Yoshikawa", "pages": 970, "read": 97},
  {"title": "Snow Country", "author": "Yasunari Kawabata", "pages": 175, "read": null}
]
```
```file index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width">
  <title>Mohamed Eldoush</title>
  <link rel="stylesheet" href="style.css">
  <script type="module" src="main.js"></script>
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
```file main.js
const button = document.querySelector("#stamp");
const note = document.querySelector("#count");
let stamps = 0;

button.addEventListener("click", () => {
  stamps = stamps + 1;
  note.textContent = `Stamps: ${stamps}`;
});

const response = await fetch("books.json");
if (!response.ok) {
  throw new Error(`books.json: ${response.status}`);
}
const books = await response.json();
const list = document.querySelector("#books");
for (const book of books) {
  const percent = Math.floor(book.read * 100 / book.pages);
  const item = document.createElement("li");
  item.textContent = `${book.title}, ${book.author}: ${percent} %`;
  list.append(item);
}
```
```do
cat main.js
```

## behind
Why textContent, and never innerHTML with data? innerHTML reads its text as HTML. The attack's title became an element, its picture x failed to load, and its onerror ran. That is XSS: day 80's SQL injection again, in the browser. textContent keeps every character as text.

```term XSS
cross-site scripting: text from someone else that your page runs as code
```

```term innerHTML
an element's inside, read as HTML; data put there can become elements and run scripts: XSS
```

The fetch comes after the click code on purpose. await stops the module there until the file arrives, and the event loop goes on: the stamp counts while you wait. If the fetch throws, nothing below it runs.

```picture
<svg viewBox="0 0 440 104" role="img" aria-label="the page asks the server for books.json, waits, gets JSON back, and makes one list item a book">
<g data-step="1"><path class="line" d="M20 30H120V70H20Z"/><text class="ink" x="40" y="55">page</text><path class="line" d="M320 30H420V70H320Z"/><text class="ink" x="338" y="55">server</text></g>
<g data-step="2"><path class="mark" d="M120 42H320"/><text class="ink" x="170" y="34">fetch books.json</text></g>
<g data-step="3"><path class="mark" d="M320 58H120"/><text class="ink" x="190" y="84">JSON, then li</text></g>
</svg>
```

What the module waits for:

```peek
grep -n await main.js
```

## mistakes
- await in a plain script, without type="module": a SyntaxError, and nothing in the file runs.
- `response.json` without the brackets: that names the method and never calls it.
- Single quotes in JSON, or a comma after the last book: response.json() fails with a SyntaxError.

## quiz
```quiz
q: Which word waits for a promise's value?
a: await
q: Fill the gap: response.___ is true for a status from 200 to 299.
a: ok
q: Which property keeps data as text, never as HTML?
a: textContent
```

## next
Next: HTMX, a link that swaps part of the page.

## checked
- MDN, Using the Fetch API, 2026-11: https://developer.mozilla.org/en-US/docs/Web/API/Fetch_API/Using_Fetch
- MDN, Response.ok, 2026-11: https://developer.mozilla.org/en-US/docs/Web/API/Response/ok
- MDN, await, 2026-11: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Operators/await
- MDN, Document.createElement(), 2026-11: https://developer.mozilla.org/en-US/docs/Web/API/Document/createElement
- MDN, Promise, 2026-11: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Promise
- MDN, for...of, 2026-11: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Statements/for...of
- MDN, throw, 2026-11: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Statements/throw
- MDN, Cross-site scripting (XSS), 2026-11: https://developer.mozilla.org/en-US/docs/Web/Security/Attacks/XSS
- OWASP, Cross Site Scripting Prevention Cheat Sheet, 2026-11: https://cheatsheetseries.owasp.org/cheatsheets/Cross_Site_Scripting_Prevention_Cheat_Sheet.html
- MDN, Element.innerHTML, 2026-11: https://developer.mozilla.org/en-US/docs/Web/API/Element/innerHTML
- Fetch Standard (WHATWG), 2026-11: https://fetch.spec.whatwg.org/
- RFC 8259, The JSON Data Interchange Format (IETF, 2017): https://www.rfc-editor.org/rfc/rfc8259.html
