---
id: textual-widgets
title: Textual widgets in the desktop's colours
part: 2
minutes: 15
needs: [textual-first-app]
standard: 2
software: textual 8.2
---
## remember
```quiz
q: Which method lists a Textual screen's widgets?
a: compose
```

## example
An input box and a button, coloured with CSS in the desktop's ink and paper. We read the colours back:

```python
import asyncio

from textual.app import App
from textual.widgets import Button, Input


class Kawa(App):
    CSS = """
    Screen { background: #181715; color: #e7cfa1; }
    Button { background: #eb5324; color: #181715; }
    """

    def compose(self):
        yield Input(placeholder="a note")
        yield Button("keep")


async def look():
    async with Kawa().run_test() as pilot:
        print(pilot.app.screen.styles.background.hex)
        print(pilot.app.query_one(Button).styles.background.hex)


asyncio.run(look())
```
```output
#181715
#EB5324
```

## idea
Widgets bring their own look. CSS changes it, with the same words you used for a web page.

```term Textual CSS
rules in a string called CSS: a widget's name, then braces holding colours and sizes
```

Screen is the whole window, so its background is the page behind all the widgets. A widget's name picks every widget of that kind. The colours are hex numbers: the dark theme's ground is 181715, its text e7cfa1, and the seal's red eb5324. The light theme has its own paper: e8e3c2 and ink 122625.

## exercise
Warm-up: Predict first. In the example, which widget has the red seal colour, and which text colour sits on it? Find the lines that say so.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim kawa_tui.py and press [[Enter]], then i. Write the three imports: from textual.app import App, then from textual.widgets import Button, Input. Press [[Enter]] twice. Write class Kawa(App):, and the CSS string as in the example, three lines inside triple quotes. Add the compose method with the Input and the Button. Add the two lines that run the app, as yesterday. Press [[Esc]], type :wq and press [[Enter]]. Type uv run --with textual kawa_tui.py and press [[Enter]]. Press [[Tab]]: the focus moves from the input to the button. Press [[Ctrl+Q]] to leave.

Stretch: In the CSS, change the Button's background to #82241f, the seal's dark red. Run again. Which of the two reds suits ink-black better to your eye?

```hint
CSS wants a semicolon after each property, and Button { ... } must close its brace.
```
```hint
The Button has the red, #eb5324, with the ground colour #181715 on it. Tab moves focus; a focused widget gets a brighter edge. If nothing starts, look for a missing brace in the CSS string.
```

## check
```check
run: python3 look_kawa.py
in: py
expect: #181715
expect: #EB5324
```

## answer
The app, and a look at its colours with no screen.

```file kawa_tui.py
from textual.app import App
from textual.widgets import Button, Input


class Kawa(App):
    CSS = """
    Screen { background: #181715; color: #e7cfa1; }
    Button { background: #eb5324; color: #181715; }
    """

    def compose(self):
        yield Input(placeholder="a note")
        yield Button("keep")


if __name__ == "__main__":
    Kawa().run()
```
```file look_kawa.py
import asyncio

from textual.widgets import Button

from kawa_tui import Kawa


async def look():
    async with Kawa().run_test() as pilot:
        print(pilot.app.screen.styles.background.hex)
        print(pilot.app.query_one(Button).styles.background.hex)


asyncio.run(look())
```

## behind
Textual reads the CSS once, when the app starts, and matches each rule to the widgets by name. A rule on Screen reaches the whole window. When a widget changes, only its own cells are drawn again, which is why a terminal app can feel as quick as a native one.

```picture
<svg viewBox="0 0 440 120" role="img" aria-label="the Screen rule colours the ground, the Button rule colours the button on it">
<g data-step="1"><rect class="line" x="8" y="8" width="424" height="104" rx="2"/><text class="soft" x="20" y="28">Screen</text></g>
<g data-step="2"><rect class="line" x="24" y="40" width="392" height="28" rx="2"/><text class="soft" x="36" y="59">Input</text></g>
<g data-step="3"><rect class="mark" x="24" y="76" width="96" height="28" rx="2"/><text class="mark" x="72" y="95" text-anchor="middle">Button</text></g>
</svg>
```

Peek at the CSS rule's value, as Textual understands it.

```peek
uv run --with textual python3 -c "from textual.color import Color; c = Color.parse('#eb5324'); print(c.hex, c.rgb)"
```

## mistakes
- Naming a widget wrongly in CSS: Button is a name, button is not.
- Forgetting the semicolon between properties.
- Writing a colour without the # in front of the hex.

## quiz
```quiz
q: Which rule name colours the whole window?
a: Screen
q: Which key moves focus to the next widget?
a: Tab
q: Which method runs the app?
a: run
```

## next
Next: C, a first program that gcc turns into something the machine runs.

## checked
- Textual docs, CSS guide, 8.2: https://textual.textualize.io/guide/CSS/
- Textual docs, Widget gallery, 8.2: https://textual.textualize.io/widget_gallery/
