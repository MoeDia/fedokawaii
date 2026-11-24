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
q: Which keyword hands one widget to Textual?
a: yield
```

## example
An input box and a button, coloured with CSS in the desktop's ink and paper. As yesterday, look runs with no screen. It leaves the app with two colours, and print shows them:

```python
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


def look(pilot):
    screen = pilot.app.screen.styles.background.hex
    button = pilot.app.query_one(Button).styles.background.hex
    return pilot.exit(screen + "\n" + button)


print(Kawa().run(headless=True, auto_pilot=look))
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

Screen is the whole window, so its background is the page behind all the widgets. A widget's name picks every widget of that kind.

Three double quotes open a Python string of many lines; three more close it.

```term hex colour
# and six digits, 0 to 9 and a to f: two each for red, green and blue; #ff0000 is pure red
```

Your web page used them too. The dark theme's ground is 181715, its text e7cfa1, and the seal's red eb5324. The light theme has its own paper, e8e3c2, and ink, 122625.

## exercise
Warm-up: Predict first. In the example, which widget is red, and which colour are its letters? Find the line that says so.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim kawa_tui.py and press [[Enter]], then i. Type these lines. Where nvim puts the cursor too far right, press [[Backspace]].

```python
from textual.app import App
from textual.widgets import Button, Input


class Kawa(App):
    CSS = """
    Screen { background: #181715; color: #e7cfa1; }
    """

    def compose(self):
        yield Input(placeholder="a note")
        yield Button("keep")


if __name__ == "__main__":
    Kawa().run()
```

Press [[Esc]], type :wq and press [[Enter]]. Type uv run --with textual kawa_tui.py and press [[Enter]]. You see an input box and a dark grey button. Press [[Tab]]: the button now gets your keys. Press [[Ctrl+Q]] to leave. Now the red. Type nvim kawa_tui.py and press [[Enter]]. Type /Screen and press [[Enter]], then o. Write the rule for Button: ground #eb5324, letters #181715. Press [[Esc]], type :wq and press [[Enter]]. Run it again: the button is red.

Stretch: Predict first: on which red are the letters easier to read, #eb5324 or the darker #82241f? Open the file, change the rule, run it. Then put #eb5324 back.

```hint
Look at Screen's rule. A rule is a name, then braces; each declaration inside ends with a semicolon.
```
```hint
The Button is red, and its letters are #181715, nearly black. The rule: Button { background: #eb5324; color: #181715; }. The bright red is easier: dark letters want a light ground. If nothing starts, Textual names the line of the CSS it could not read.
```

## check
```check
run: uv run -q --with textual python3 -c "from kawa_tui import Kawa; print(Kawa().run(headless=True, auto_pilot=lambda p: p.exit(p.app.screen.styles.background.hex + '\n' + p.app.query_one('Button').styles.background.hex)))"
in: py
expect: #181715
expect: #EB5324
```

## answer
The app. The check looks at its colours with no screen, as in the example.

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

## behind
Textual reads the CSS as the app starts, and matches each rule to the widgets by name. A rule on Screen reaches the whole window. Textual has CSS of its own for each widget: that is where the grey button came from. Your rules win over those. The widget your keys go to changes its look too: an Input's edge lights up, a Button's letters swap their two colours.

```picture
<svg viewBox="0 0 440 120" role="img" aria-label="the Screen rule colours the ground, the Button rule colours the button on it">
<g data-step="1"><rect class="line" x="8" y="8" width="424" height="104" rx="2"/><text class="soft" x="20" y="28">Screen</text></g>
<g data-step="2"><rect class="line" x="24" y="40" width="392" height="28" rx="2"/><text class="soft" x="36" y="59">Input</text></g>
<g data-step="3"><rect class="mark" x="24" y="76" width="96" height="28" rx="2"/><text class="mark" x="72" y="95" text-anchor="middle">Button</text></g>
</svg>
```

Peek at the red, as Textual understands it: the three numbers are how much red, green and blue, 0 to 255 each.

```peek
uv run --with textual python3 -c "from textual.color import Color; c = Color.parse('#eb5324'); print(c.hex, c.rgb)"
```

## mistakes
- Writing button for Button: Textual stops with Expected selector, and shows the line.
- No semicolon between two declarations: Textual stops and asks whether you forgot one.
- A colour without its #: Textual stops with Invalid value.

## quiz
```quiz
q: Which rule name colours the whole window?
a: Screen
q: Which key hands your keys to the next widget?
a: Tab
q: Which method runs the app?
a: run
```

## next
Next: C, a first program that gcc turns into something the machine runs.

## checked
- Textual docs, Textual CSS, 8.2: https://textual.textualize.io/guide/CSS/
- Textual docs, Button, 8.2: https://textual.textualize.io/widgets/button/
- Textual docs, Input (focus), 8.2: https://textual.textualize.io/guide/input/
- Textual docs, Color API (hex, rgb), 8.2: https://textual.textualize.io/api/color/
- Textual source (default CSS of button.py and input.py), 8.2: https://github.com/Textualize/textual/tree/v8.2.8/src/textual/widgets
- Fedokawaii design system (ground and text and accent), 2026: https://github.com/MoeDia/fedokawaii/blob/main/docs/design-system.md
