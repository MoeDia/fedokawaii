---
id: web-publish
title: Your site as plain files
part: 2
minutes: 25
needs: [web-speed-a11y]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Which pseudo-class styles what has the keys, but not what was clicked?
a: :focus-visible
```

## example
A small site with one broken link. A loop asks for every file the pages name and reports what is not there:

```file index.html
<a href="log.html">Log</a> <img src="seal.svg" alt="My red seal">
```
```file log.html
<a href="index.html">Home</a>
```
```bash
for ref in $(grep -oh -E '(href|src|hx-get)="[^"]*"' *.html | cut -d '"' -f 2 | sort -u); do
  [[ -e $ref ]] || echo "missing: $ref"
done
```
```output
missing: seal.svg
```

## idea
To put a site online you need a host, a server that hands out files. The cheapest and safest kind is static: it serves a folder as it is and runs none of your code. None of your code runs there, so there is none to attack.

```term static host
a server that hands out a folder's files as they are and runs no code of yours
```

Your site has one part that needs code: the Reading list. htmx asks /books, and FastAPI answers from your database. On a static host /books is a 404, and the list stays empty.

So you publish a copy. A small script copies the site into ~/dojo/public and writes the list in, as plain li lines, the day you run it. The list is then a dated record, like the log: true as of that day.

```term build
the step that makes the folder you publish from the folder you work in
```

```python
page = page.replace(empty, f'<ul id="books">\n{books()}\n</ul>')
```

The loop in the example checks the folder before it leaves. grep finds every href, src and hx-get; cut keeps what is between the quotes. `[[ -e $ref ]]` asks if that file is there; `||` runs echo only when it is not. A ref starting with / is looked for at the computer's root, so the loop reports /books, as a static host would.

```term cut
cut -d '"' -f 2 splits each line at the quotes and keeps the second piece
```

```term [[ -e ]]
[[ -e NAME ]] is true when a file or folder NAME is there
```

```term link check
asking for every file a page names; a missing one is a broken link
```

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/site and [[Enter]]. Type the example's loop, three lines, and [[Enter]] after each. Predict: which line does it print for your site?

Real: Type cd ~/dojo/sql, then nvim publish.py. Import shutil, Path from pathlib, and books from app. Make ../public fresh: shutil.rmtree it with ignore_errors=True, then mkdir it. Copy the six files the site needs: index.html, log.html, style.css, main.js, seal.svg and htmx.min.js. Read the copied index.html, replace the empty ul that asks /books with one that holds books(), and write it back. Save and quit with :wq. Type dojo db, then dojo run python3 publish.py. Type cd ../public and run the loop there: it prints nothing now.

Stretch: Prove it as a static host would serve it. Stop uvicorn if it runs. Type cd ~/dojo/sql, then dojo run -t 0 python3 -m http.server 8000 -d ../public. In a second terminal, dojo open, then [[Ctrl+R]]: is the list there? Then date the copy, in publish.py: with `from datetime import date`, one more replace puts `<p>Published {date.today()}.</p>` after `<footer>`, in an f-string.

```term replace
s.replace(old, new) gives a copy of s with each old changed to new
```

```term shutil
Python's file tools: copy copies a file, rmtree removes a folder and all inside it
```

```hint
Only one line: missing: /books. Everything else the pages name is in the folder.
```
```hint
public = Path("../public"); for name in [...]: shutil.copy(Path("../site") / name, public / name). The empty ul is exactly as on day 102: '<ul id="books" hx-get="/books" hx-trigger="load"></ul>'. read_text and write_text read and write a whole file.

The list is there, as plain lines: no request for /books. The date: page = page.replace('<footer>', f'<footer>\n    <p>Published {date.today()}.</p>') before write_text; then run publish.py again.
```

## check
```check
run: dojo db >/dev/null && dojo run bash -c 'psql -X -q -c "TABLE shelf.books" >/dev/null 2>&1 || psql -X -q -f bookshelf.sql 2>/dev/null; python3 -B publish.py'; cd ../public && ls; for ref in $(grep -oh -E '(href|src|hx-get)="[^"]*"' *.html | cut -d '"' -f 2 | sort -u); do [[ -e $ref ]] || echo "missing: $ref"; done; grep -c '^<li>Kokoro, Natsume Soseki: ' index.html
in: sql
expect: htmx.min.js
expect: index.html
expect: log.html
expect: main.js
expect: seal.svg
expect: style.css
expect: 1
```

## answer
publish.py makes ~/dojo/public: your site with the list written in, and nothing else.

```file publish.py
import shutil
from pathlib import Path

from app import books

site, public = Path("../site"), Path("../public")
shutil.rmtree(public, ignore_errors=True)
public.mkdir()
for name in ["index.html", "log.html", "style.css", "main.js", "seal.svg", "htmx.min.js"]:
    shutil.copy(site / name, public / name)

index = public / "index.html"
empty = '<ul id="books" hx-get="/books" hx-trigger="load"></ul>'
index.write_text(index.read_text().replace(empty, f'<ul id="books">\n{books()}\n</ul>'))
```

## behind
Why name the six files, not copy the whole folder? A copy of all takes what you never meant to publish: a backup, a note, a test page. What goes online is then public for good, copied by others before you can take it back. A list of names is a decision you made.

Where it goes is your own decision, made outside the dojo. GitHub Pages and Codeberg Pages serve a git repository's files; any web server serves a folder. The dojo never puts anything online for you.

```picture
<svg viewBox="0 0 440 104" role="img" aria-label="publish.py copies six files from site into public and writes the list from the database into index.html; public goes to a static host">
<g data-step="1"><path class="line" d="M10 30H110V70H10Z"/><text class="ink" x="44" y="55">site</text></g>
<g data-step="2"><path class="line" d="M170 30H270V70H170Z"/><text class="ink" x="194" y="55">public</text><path class="mark" d="M110 50H170"/><text class="ink" x="96" y="92">publish.py, the list in</text></g>
<g data-step="3"><path class="line" d="M330 30H430V70H330Z"/><text class="ink" x="340" y="55">static host</text><path class="mark" d="M270 50H330"/></g>
</svg>
```

What publish.py made:

```peek
ls -l ../public
```

## mistakes
- Publishing ~/dojo/site as it is: the Reading list stays empty, /books is a 404.
- Copying the whole folder: whatever else lies there goes online too.
- An absolute link like /log.html: on a host that serves you under /yourname/, it points outside your site.

## quiz
```quiz
q: Which kind of host serves files as they are and runs no code?
a: static
q: Fill the gap: [[ ___ $ref ]] asks whether a file is there.
a: -e
q: Which folder does publish.py make?
a: public
```

## next
Next: a terminal app of your own, drawn with Textual.

## checked
- GitHub Pages, What is GitHub Pages, 2026-11: https://docs.github.com/en/pages/getting-started-with-github-pages/what-is-github-pages
- Codeberg Pages, 2026-11: https://docs.codeberg.org/codeberg-pages/
- Python, shutil (copy, rmtree), 3.15: https://docs.python.org/3.15/library/shutil.html
- Python, pathlib (read_text, write_text), 3.15: https://docs.python.org/3.15/library/pathlib.html
- Python, http.server (--directory), 3.15: https://docs.python.org/3.15/library/http.server.html
- Bash manual, Bash Conditional Expressions (-e), 5.3: https://www.gnu.org/software/bash/manual/html_node/Bash-Conditional-Expressions.html
- GNU grep manual (-o, -h, -E), 3.12: https://www.gnu.org/software/grep/manual/grep.html
- htmx, hx-get, 2026-11: https://htmx.org/attributes/hx-get/
