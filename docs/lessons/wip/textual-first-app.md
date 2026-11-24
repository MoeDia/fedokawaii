---
id: textual-first-app
title: A first Textual app
part: 2
minutes: 15
needs: [web-publish]
standard: 2
software: textual 8.2
---
## remember
```quiz
q: Which tool starts a Python program with a package it fetches for that run?
a: uv
```

## example
Textual draws a screen from widgets. Here the app runs with no screen, and we look inside it:

```python
import asyncio

from textual.app import App
from textual.widgets import Static


class Hello(App):
    def compose(self):
        yield Static("hello, dojo")


async def look():
    async with Hello().run_test() as pilot:
        print(pilot.app.query_one(Static).content)


asyncio.run(look())
```
```output
hello, dojo
```

## idea
Your terminal can show more than lines of text. It can show a whole app.

```term Textual
a Python library that draws apps in the terminal, in colour, with keys and a mouse
```
```term widget
one part of a Textual screen: a line of text, an input box, a button
```
```term Python class
a recipe for a kind of thing: class Hello(App) is an App with your changes added
```

Write class Hello(App). Inside it, a method named compose says which widgets the screen holds, one yield for each. Textual calls compose once and draws what it finds.

## exercise
Warm-up: Predict first. In the example, which text will the screen show? Find the line that says so.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim hello_tui.py and press [[Enter]], then i. Write from textual.app import App, then from textual.widgets import Footer, Static. Press [[Enter]] twice. Write class HelloApp(App):, [[Enter]]. Indented once: def compose(self):, [[Enter]]. Indented twice: yield Static("hello, dojo"), [[Enter]], then yield Footer(). Press [[Backspace]] until the cursor is at the left edge, [[Enter]], and write if __name__ == "__main__":. On the next line, indented: HelloApp().run(). Press [[Esc]], type :wq and press [[Enter]]. Type uv run --with textual hello_tui.py and press [[Enter]]. The first time uv fetches Textual. Press [[Ctrl+Q]] to leave.

Stretch: Add a second Static line under the first, with your own name. Run again: where does it appear?

```hint
yield gives Textual one widget. Widgets stack from the top, in the order you yield them.
```
```hint
The screen shows hello, dojo at the top, and the Footer at the bottom, where it lists the key Ctrl+Q for quit. A second yield Static("Mohamed") puts the name under the first line.
```

## check
```check
run: python3 look.py
in: py
expect: hello, dojo
```

## answer
The app, and a look at it with no screen, as in the example.

```file hello_tui.py
from textual.app import App
from textual.widgets import Footer, Static


class HelloApp(App):
    def compose(self):
        yield Static("hello, dojo")
        yield Footer()


if __name__ == "__main__":
    HelloApp().run()
```
```file look.py
import asyncio

from textual.widgets import Static

from hello_tui import HelloApp


async def look():
    async with HelloApp().run_test() as pilot:
        print(pilot.app.query_one(Static).content)


asyncio.run(look())
```

## behind
run() takes over the terminal. It sends the keys to the app, redraws when a widget changes, and gives the terminal back when you quit. The if __name__ line keeps run() from starting when another file only imports HelloApp, as look.py does.

```picture
<svg viewBox="0 0 440 120" role="img" aria-label="compose lists the widgets, Textual draws them top to bottom">
<g data-step="1"><rect class="line" x="8" y="12" width="136" height="96" rx="2"/><text class="ink" x="76" y="32" text-anchor="middle">compose</text><text class="soft" x="76" y="60" text-anchor="middle">yield Static</text><text class="soft" x="76" y="84" text-anchor="middle">yield Footer</text></g>
<g data-step="2"><path class="line" d="M144 60 H200" fill="none"/></g>
<g data-step="3"><rect class="line" x="200" y="12" width="232" height="96" rx="2"/><rect class="mark" x="212" y="24" width="208" height="24" rx="2"/><text class="mark" x="316" y="41" text-anchor="middle">hello, dojo</text><rect class="line" x="212" y="76" width="208" height="24" rx="2"/><text class="soft" x="316" y="93" text-anchor="middle">^q Quit</text></g>
</svg>
```

Peek at the widgets the screen holds, from the file you wrote.

```peek
cd ~/dojo/py && uv run --with textual python3 -c "import asyncio; from hello_tui import HelloApp
async def f():
    async with HelloApp().run_test() as p: print([type(w).__name__ for w in p.app.screen.children])
asyncio.run(f())"
```

## mistakes
- Forgetting self in def compose(self): Textual then fails when it calls the method.
- Writing return instead of yield: compose must hand out each widget with yield.
- Closing the window to leave: press [[Ctrl+Q]] so Textual gives the terminal back clean.

## quiz
```quiz
q: Which method lists the widgets of a screen?
a: compose
q: Which keyword hands one widget to Textual?
a: yield
q: Which keys leave a Textual app?
a: Ctrl+Q
```

## next
Next: more widgets, and the desktop's colours through Textual's CSS.

## checked
- Textual docs, Getting started and Tutorial, 8.2: https://textual.textualize.io/tutorial/
- Textual docs, App Basics, 8.2: https://textual.textualize.io/guide/app/
- uv docs, running scripts with dependencies, 0.12: https://docs.astral.sh/uv/guides/scripts/
