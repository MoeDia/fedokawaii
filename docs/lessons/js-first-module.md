---
id: js-first-module
title: Your first module, one click
part: 2
minutes: 25
needs: [css-container-has]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Fill the gap: @container asks about a container's ___, not the window's.
a: width
```

## example
A module that finds a paragraph and writes into it.

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>My shelf</title>
  <script type="module">
    const shelf = ["Kokoro", "Snow Country", "Kusamakura"];
    const line = document.querySelector("#count");
    line.textContent = `${shelf.length} books on the shelf.`;
  </script>
</head>
<body>
  <p id="count">No script ran.</p>
</body>
</html>
```

In a browser the script runs first; the text browser then shows what it left:

```output
3 books on the shelf.
```

## idea
JavaScript is the language the browser runs. A module is JavaScript loaded with `<script type="module">`, in the page or in a file of its own. It waits until the page is read, then runs once, top to bottom.

```term module
JavaScript loaded with type="module": it runs once the page is read, and can import other modules
```

`const` names a value you never assign again. `let` names one you will, like a counter. Start with const; use let only when you must.

```term const, let
const: a name you never assign again; let: a name you will assign again; both start on their line
```

`document.querySelector("#count")` finds the first element a CSS selector picks: `#count` picks `id="count"`. Its `textContent` is its text. Set it, and the page shows the new words.

```term querySelector
finds the first element a CSS selector picks: document.querySelector("#count")
```

Backticks make a template: `${shelf.length}` puts a value into the text.

```term template
text in backticks; ${ } puts a value into it: `${shelf.length} books`
```

An event is something that happens to an element: a click, a key. This runs the lines between the braces on every click of button:

```js
button.addEventListener("click", () => {
  // your lines here
});
```

```term arrow function
() => { lines }: lines kept to run later, here on each click
```

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/site and press [[Enter]], then nvim index.html and [[Enter]]. In head, below the stylesheet link, add `<script type="module" src="main.js"></script>`. Open a new file with :e main.js and write `console.log("main.js ran");`. Save both and quit with :wqa. In a second terminal, cd ~/dojo/site and type dojo run -t 0 python3 -m http.server 8000. It serves the folder until [[Ctrl+C]], even with its terminal closed. Back in the first, type dojo open, then press [[Ctrl+Shift+K]]. The console, a panel only you see, says main.js ran. Press [[Ctrl+Shift+E]], the Network tab, and tick Disable Cache: while this panel is open, each reload reads your newest files.

Real: Type nvim index.html. In main, add a paragraph: `<button type="button" id="stamp">Stamp the day</button>`, a space, then `<output id="count">Not stamped yet.</output>`. Open :e main.js and delete its line. Find both elements with const and querySelector; name them button and note. Add `let stamps = 0;`. Then a click listener on button, as in the idea: add 1 to stamps, and set note's textContent to `Stamps: ${stamps}`. Save with :wa. Reload with [[Ctrl+R]] and click three times. Predict: what does it say after one more reload?

```term output
an element for a result; most browsers announce its new text to screen readers
```

Stretch: Press [[Tab]] until the button is picked, then [[Space]], then [[Enter]]. Does it count? Would a span with the same click listener? Then, in the console, type setTimeout(() => console.log("later"), 0); console.log("now") and press [[Enter]]. Predict: which word comes first?

```hint
Not stamped yet. A reload starts the page fresh: stamps is 0 until you click. A variable lives as long as the page.
```
```hint
A button takes keys by itself: Tab stops on it, Space and Enter click it. A span is only text: no Tab stop, no keys, and a screen reader never calls it a button.

now comes first. setTimeout puts its line in the queue, even for 0 milliseconds; the event loop takes it when the running lines are done.
```

## check
```check
run: grep -c 'type="module" src="main.js"' index.html; grep -c 'querySelector("#stamp")' main.js; grep -c '^let stamps = 0;' main.js; grep -c 'addEventListener("click"' main.js; dojo run w3m -dump -cols 66 index.html | grep -c 'Stamp the day'
in: site
expect: 1
expect: 1
expect: 1
expect: 1
expect: 1
```

## answer
The page loads main.js; a click counts.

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
```
```do
cat main.js
```

## behind
Open the page with firefox index.html instead, and no module runs: a page from a file has no origin, so the browser refuses its modules. A server gives the page one, http://localhost:8000, and the box's port reaches Firefox.

```term origin
where a page comes from: scheme, host and port, like http://localhost:8000; file:// has none
```

Why Disable Cache? The server says when each file last changed, and a browser may reuse its copy for a while without asking. With the box ticked, a reload asks every time.

```term cache
the copies of files a browser keeps, to use again without asking the server
```

JavaScript does one thing at a time. A click waits in a queue until the lines now running are done; then the event loop takes the next thing.

```term event loop
the browser's round: take one thing from the queue (a click, an answer), run it whole, take the next
```

```picture
<svg viewBox="0 0 440 104" role="img" aria-label="a click reaches the button, the function adds one to stamps, the text changes">
<g data-step="1"><path class="line" d="M20 30H120V70H20Z"/><text class="ink" x="34" y="55">click</text></g>
<g data-step="2"><path class="mark" d="M120 50H170"/><text class="ink" x="176" y="55">stamps + 1</text></g>
<g data-step="3"><path class="mark" d="M290 50H320"/><text class="ink" x="326" y="55">new words</text></g>
</svg>
```

What your module holds, line by line:

```peek
grep -n -e const -e let -e addEventListener main.js
```

## mistakes
- No type="module": the script runs before the body is read, finds nothing, and querySelector gives null.
- `const stamps = 0;` then `stamps = stamps + 1`: a TypeError, you cannot assign to a const.
- querySelector("stamp") without the #: that looks for a stamp element, finds none, and gives null.
- A loop that runs for seconds: the page freezes, as no click is taken from the queue until it ends.

## quiz
```quiz
q: Which word names a value you change later?
a: let
q: Which method finds the first element a CSS selector picks?
a: querySelector
q: Fill the gap: button.addEventListener("___", fn) runs fn on each click.
a: click
```

## next
Next: fetch reads a JSON file, and the page shows your books.

## checked
- MDN, JavaScript modules, 2026-11: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Modules
- MDN, Document.querySelector(), 2026-11: https://developer.mozilla.org/en-US/docs/Web/API/Document/querySelector
- MDN, EventTarget.addEventListener(), 2026-11: https://developer.mozilla.org/en-US/docs/Web/API/EventTarget/addEventListener
- MDN, Node.textContent, 2026-11: https://developer.mozilla.org/en-US/docs/Web/API/Node/textContent
- MDN, const, 2026-11: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Statements/const
- HTML Standard, scripting (WHATWG), 2026-11: https://html.spec.whatwg.org/multipage/scripting.html
- MDN, Template literals, 2026-11: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Template_literals
- MDN, <output>, 2026-11: https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/output
- MDN, CORS request not HTTP (modules from file://), 2026-11: https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CORS/Errors/CORSRequestNotHttp
- MDN, JavaScript execution model (the event loop), 2026-11: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Execution_model
- MDN, HTTP caching, 2026-11: https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/Caching
- Firefox DevTools, All keyboard shortcuts, 2026-11: https://firefox-source-docs.mozilla.org/devtools-user/keyboard_shortcuts/index.html
- Firefox DevTools, Network Monitor toolbar (Disable Cache), 2026-11: https://firefox-source-docs.mozilla.org/devtools-user/network_monitor/toolbar/index.html
- Python docs, http.server, 3.15: https://docs.python.org/3.15/library/http.server.html
