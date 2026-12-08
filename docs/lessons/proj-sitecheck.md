---
id: proj-sitecheck
title: Week 15 project: the site check in a window
part: 2
minutes: 25
needs: [textual-widgets, web-publish]
standard: 2
software: textual 8.2
---
## remember
```quiz
q: Which folder does publish.py make?
a: public
q: Which method lists the widgets of a screen?
a: compose
```

## example
A tiny site of two pages, made by the program itself. It counts the files and their bytes, then looks for every file a page names:

```python
import re
from pathlib import Path

site = Path("tiny")
site.mkdir()
(site / "index.html").write_text('<a href="log.html">Log</a> <img src="seal.svg" alt="My red seal">')
(site / "log.html").write_text('<a href="index.html">Home</a>')

files = sorted(p for p in site.iterdir() if p.is_file())
print(len(files), "files,", sum(p.stat().st_size for p in files), "bytes")
for page in files:
    for ref in re.findall(r'(?:href|src)="([^"]+)"', page.read_text()):
        if not (site / ref).exists():
            print("missing:", page.name, ref)
```
```output
2 files, 94 bytes
missing: index.html seal.svg
```

## idea
Today there is nothing new. You build one small tool from the week. It checks your published site, ~/dojo/public, and shows the answer in a Textual window in your desktop's colours.

Build it in two files, four pieces, and run after each one.

1. sitecheck.py: a function check(folder). It gives back four things: how many files, their bytes, the largest one's name, and a list of missing links.
2. The same file, run alone, prints them.
3. site_tui.py: a Textual app that imports check and shows two lines.
4. Its CSS: the screen in ink and paper, the links line in the seal's red.

Why two files? check knows nothing of screens. Any program can import it: the window, a test, or a script.

## exercise
Warm-up: Predict first. In the example, add a third page, about.html, that links to log.html. How many lines start with missing:?

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim sitecheck.py and press [[Enter]], then i.

Piece 1: Write def size(path): that returns path.stat().st_size. Then write def check(folder):. Make folder a Path, and collect the files, sorted, as the example does. Add up their sizes. Find the largest with max(files, key=size). Loop over each .html page's href and src, and keep "page: ref" for each one that is missing. Return the four values.

```term key function
max(items, key=f) compares f(item) for each item, and gives back the item itself
```

Piece 2: Under if __name__ == "__main__":, print one line like 6 files, 51 KB, the largest htmx.min.js, then each missing link. Save with :w, and in a second terminal type python3 sitecheck.py.

Piece 3 and 4: Type :e site_tui.py and [[Enter]]. Copy kawa_tui.py's frame. Import Static, and check from sitecheck. compose yields two Statics: the first line, and the missing links or no missing links, with id="links". In CSS, give #links the colour #eb5324. Save with :wq. Type uv run --with textual python3 site_tui.py and [[Enter]]. Leave with [[Ctrl+Q]].

Stretch: Break it on purpose. Delete ../public/seal.svg, run both files, then run publish.py again. Which of the two files did you not need to change, and why?

```hint
The key function tells max what to compare: here each file's size, not its name. Pass size itself, with no brackets.
```
```hint
The warm-up still prints one missing line: about.html's link is there. In the stretch, check changes nothing: the window and the print only show what it returns.
```

## check
```check
run: grep -c 'from sitecheck import check' site_tui.py; python3 -B -c "from sitecheck import check; count, total, largest, missing = check('../public'); print(count, largest, len(missing))"
in: py
expect: 1
expect: 6 htmx.min.js 0
```

## answer
check does the work; the window and the print only show what it returns.

```file sitecheck.py
import re
from pathlib import Path


def size(path):
    return path.stat().st_size


def check(folder):
    folder = Path(folder)
    files = sorted(p for p in folder.iterdir() if p.is_file())
    total = sum(size(p) for p in files)
    largest = max(files, key=size)
    missing = []
    for page in sorted(folder.glob("*.html")):
        for ref in re.findall(r'(?:href|src)="([^"]+)"', page.read_text()):
            if not (folder / ref).exists():
                missing.append(f"{page.name}: {ref}")
    return len(files), total, largest.name, missing


if __name__ == "__main__":
    count, total, largest, missing = check("../public")
    print(f"{count} files, {total // 1024} KB, the largest {largest}")
    for line in missing:
        print("missing:", line)
```
```file site_tui.py
from textual.app import App
from textual.widgets import Static

from sitecheck import check


class SiteCheck(App):
    CSS = """
    Screen { background: #181715; color: #e7cfa1; }
    #links { color: #eb5324; }
    """

    def compose(self):
        count, total, largest, missing = check("../public")
        yield Static(f"{count} files, {total // 1024} KB, the largest {largest}")
        yield Static("\n".join(missing) or "no missing links", id="links")


if __name__ == "__main__":
    SiteCheck().run()
```

## behind
The bytes are the speed of a page you measured last week: fewer bytes, a faster page. htmx.min.js is the largest file, about 51 KB, and the pages are small beside it.

The window runs check once, in compose, before anything is drawn. Textual then draws the two Statics with the colours of the CSS.

```picture
<svg viewBox="0 0 456 96" role="img" aria-label="sitecheck.py reads the public folder; the print and the window both show what it returns">
<g data-step="1"><rect class="line" x="8" y="30" width="112" height="30" rx="2"/><text class="ink" x="64" y="50" text-anchor="middle">public</text></g>
<g data-step="2"><path class="line" d="M120 45 H168"/><rect class="mark" x="168" y="30" width="120" height="30" rx="2"/><text class="mark" x="228" y="50" text-anchor="middle">check</text></g>
<g data-step="3"><path class="line" d="M288 45 H336"/><rect class="line" x="336" y="8" width="112" height="30" rx="2"/><text class="ink" x="392" y="28" text-anchor="middle">print</text><rect class="line" x="336" y="54" width="112" height="30" rx="2"/><text class="ink" x="392" y="74" text-anchor="middle">window</text></g>
</svg>
```

Peek: the sizes check adds up.

```peek
ls -lS ../public
```

## mistakes
- Calling check inside a loop that redraws: it reads the disk each time. Once, in compose, is enough.
- max(files) without key: it compares names, and gives the last name in the alphabet.
- Importing textual in sitecheck.py: then the print needs Textual too.

## quiz
```quiz
q: What does key= tell max to compare?
a: each file's size
q: Which file can run without Textual?
a: sitecheck.py
q: Which method of the app calls check?
a: compose
```

## next
Next: C, a first program that gcc turns into machine code.

## checked
- Textual docs, App Basics (compose, CSS), 8.2: https://textual.textualize.io/guide/app/
- Textual docs, Static, 8.2: https://textual.textualize.io/widgets/static/
- Python, pathlib (iterdir, glob, stat), 3.15: https://docs.python.org/3.15/library/pathlib.html
- Python, built-in functions (max with key), 3.15: https://docs.python.org/3.15/library/functions.html
- Python, re.findall, 3.15: https://docs.python.org/3.15/library/re.html
