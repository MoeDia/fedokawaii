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
q: Which command runs a Python tool without installing it?
a: uvx
```

## example
Textual draws a screen from widgets. Here the app runs with no screen (headless). The pilot acts in place of your hands: look has it leave the app with the Static's text, and print shows it.

```python
from textual.app import App
from textual.widgets import Static


class Hello(App):
    def compose(self):
        yield Static("hello, dojo")


def look(pilot):
    return pilot.exit(pilot.app.query_one(Static).content)


print(Hello().run(headless=True, auto_pilot=look))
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

```term self
a method's first name in its brackets: the value the method belongs to, here the app itself
```
```term yield
hands one value out of a function, then goes on from there for the next one
```

Textual is not part of Python. uv brings it for each run:

```term uv run --with
uv run --with textual FILE runs a Python file with that package, kept apart from your PC's Python
```

## exercise
Warm-up: Predict first. In the example, which text will the screen show? Find the line that says so.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim hello_tui.py and press [[Enter]], then i. Type from textual.app import App and press [[Enter]]. Type from textual.widgets import Footer, Static and press [[Enter]] three times. Type class HelloApp(App): and press [[Enter]]: nvim indents. Type def compose(self): and press [[Enter]]. Type yield Static("hello, dojo") and press [[Enter]], then yield Footer() and press [[Enter]]. Press [[Backspace]] until the cursor is at the left edge, then press [[Enter]] twice. Type if __name__ == "__main__": and press [[Enter]], then HelloApp().run() and press [[Esc]]. nvim may mark the imports with an E: it does not see uv's packages. Type :wq and press [[Enter]]. Type uv run --with textual hello_tui.py and press [[Enter]]. The first time, uv fetches Textual. You see hello, dojo. Press [[Ctrl+Q]] to leave.

Stretch: Predict first: where would a second Static appear? Type nvim hello_tui.py and press [[Enter]]. Type /Static(" and press [[Enter]], then o. Type yield Static("Mohamed") and press [[Esc]]. Type :wq and press [[Enter]], then run the app again.

```hint
yield gives Textual one widget. Widgets stack from the top, in the order you yield them.
```
```hint
The screen shows the text that Static was given: hello, dojo, at the top. The Footer is the bottom line; it lists keys, here ^p, which is Ctrl+P, for a palette of commands. A second yield Static("Mohamed") puts the name under the first line, above the Footer.
```

## check
```check
run: uv run -q --with textual python3 -c "from hello_tui import HelloApp; print(HelloApp().run(headless=True, auto_pilot=lambda p: p.exit(p.app.query_one('Static').content)))"
in: py
expect: hello, dojo
```

## answer
The app. The check looks at it with no screen, as in the example.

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

## behind
run() takes over the terminal. It sends the keys to the app, redraws when a widget changes, and gives the terminal back when you quit. The if __name__ line keeps run() from starting when other code only imports HelloApp, as the check does.

```picture
<svg viewBox="0 0 440 120" role="img" aria-label="compose lists the widgets, Textual draws them top to bottom">
<g data-step="1"><rect class="line" x="8" y="12" width="136" height="96" rx="2"/><text class="ink" x="76" y="32" text-anchor="middle">compose</text><text class="soft" x="76" y="60" text-anchor="middle">yield Static</text><text class="soft" x="76" y="84" text-anchor="middle">yield Footer</text></g>
<g data-step="2"><path class="line" d="M144 60 H200" fill="none"/></g>
<g data-step="3"><rect class="line" x="200" y="12" width="232" height="96" rx="2"/><rect class="mark" x="212" y="24" width="208" height="24" rx="2"/><text class="mark" x="316" y="41" text-anchor="middle">hello, dojo</text><rect class="line" x="212" y="76" width="208" height="24" rx="2"/><text class="soft" x="412" y="93" text-anchor="end">^p palette</text></g>
</svg>
```

Peek at the widgets the screen holds, from the file you wrote. Textual adds two of its own: ToastRack for messages, Tooltip for hints at the mouse.

```peek
cd ~/dojo/py && uv run --with textual python3 -c "from hello_tui import HelloApp
print(HelloApp().run(headless=True, auto_pilot=lambda p: p.exit([type(w).__name__ for w in p.app.screen.children])))"
```

## mistakes
- Forgetting self in def compose(self): Textual stops, for compose() takes 0 positional arguments but 1 was given.
- Writing return for the first yield: compose ends there, and the screen stays empty.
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
- Textual docs, Tutorial, 8.2: https://textual.textualize.io/tutorial/
- Textual docs, App Basics, 8.2: https://textual.textualize.io/guide/app/
- Textual docs, App API (run, headless, auto_pilot), 8.2: https://textual.textualize.io/api/app/
- Textual docs, Pilot API (exit), 8.2: https://textual.textualize.io/api/pilot/
- uv docs, running scripts with dependencies, 0.13: https://docs.astral.sh/uv/guides/scripts/
