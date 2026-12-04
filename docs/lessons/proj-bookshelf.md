---
id: proj-bookshelf
title: The bookshelf project and its README
part: 2
minutes: 25
needs: [proj-captures]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Which comes first in a project others can trust: the code, the tests or the README?
a: the tests
```

## example
A README for a tiny project, and two ways to read it: its headings, then its commands.

```file README.md
# bookshelf

Counts the books on your shelf.

## Run

    python3 app.py

## Tests

    python3 test_shelf.py
```
```bash
grep '^#' README.md
grep '^    ' README.md
```
```output
# bookshelf
## Run
## Tests
    python3 app.py
    python3 test_shelf.py
```

## idea
A README answers three questions in order: what is this, how do I run it, how do I know it works.

It is often the first file a visitor opens, and GitHub shows it on the project's own page. It is written in Markdown.

```term Markdown
plain text with light marks: # starts a heading, four spaces in front make a line code
```

The first line is the project's name, and one sentence under it says what the project does. Run holds the command that starts it. Tests holds the command that proves it.

Each command stands on a line of its own, with four spaces in front. So a visitor can copy it, and a program can find it.

Those commands must be true. A visitor types them as they stand. If the first one fails, nothing else in the project is believed. So a README is tested like code: take its commands out and run them.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd /usr/local/lib/fedokawaii/docs/projects/bookshelf and press [[Enter]]. Type grep '^#' README.md and press [[Enter]]: the finished bookshelf's headings. Which two answer how do I run it and how do I know it works?

Real: Type mkdir -p ~/dojo/projects/bookshelf and press [[Enter]], then cd ~/dojo/projects/bookshelf and [[Enter]]. Type git init -b main and press [[Enter]], then the two git config lines of day 118. The test first: write test_shelf.py with nvim.

```python
from shelf import pages

assert pages([310, 96]) == 406
print("ok")
```

Add it and commit it as "add tests". Then write shelf.py:

```python
def pages(books):
    return sum(books)
```

And app.py:

```python
from shelf import pages

print(pages([310, 96, 224]), "pages")
```

Add both and commit them as "add code". Last, write README.md, shaped like the example's: the same three headings and two commands, the sentence in your own words. Add it and commit it as "add README". Type grep '^    ' README.md | bash and press [[Enter]]: the pipe hands the README's commands to bash. You see 630 pages, then ok.

Stretch: Think it through, change nothing. A friend renames app.py to main.py and commits it, with no word in the README. Who finds out, and when? Which line you typed today would have told the friend first?

```hint
Four spaces stand between the two marks of grep '^    '. In the stretch, what does the README still tell a visitor to type?
```
```hint
The warm-up: Run, and Tests. For Real, python3 test_shelf.py must print ok before you commit the code. The stretch: the next visitor, on the first command they type. grep '^    ' README.md | bash would have said it: No such file or directory.
```

## check
```check
run: cd bookshelf && git log --reverse --format=%s | grep -x -e 'add tests' -e 'add code' -e 'add README' && grep '^#' README.md && grep '^    ' README.md | bash
in: projects
expect: add tests
expect: add code
expect: add README
expect: # bookshelf
expect: ## Run
expect: ## Tests
expect: 630 pages
expect: ok
```

## answer
The README's own commands run, and the second one proves the code.

```do
mkdir -p bookshelf
git -C bookshelf init -q -b main
git -C bookshelf config user.name "Dia"
git -C bookshelf config user.email "dia@example.org"
```
```file bookshelf/test_shelf.py
from shelf import pages

assert pages([310, 96]) == 406
print("ok")
```
```do
git -C bookshelf add test_shelf.py
git -C bookshelf commit -q -m "add tests"
```
```file bookshelf/shelf.py
def pages(books):
    return sum(books)
```
```file bookshelf/app.py
from shelf import pages

print(pages([310, 96, 224]), "pages")
```
```do
git -C bookshelf add shelf.py app.py
git -C bookshelf commit -q -m "add code"
```
```file bookshelf/README.md
# bookshelf

Adds up the pages of your books.

## Run

    python3 app.py

## Tests

    python3 test_shelf.py
```
```do
git -C bookshelf add README.md
git -C bookshelf commit -q -m "add README"
```

## behind
Markdown was made to be read as it is: a README needs no program to make sense. GitHub turns its headings and code lines into a page. Your check does less: it only looks at how each line begins.

```picture
<svg viewBox="0 0 440 116" role="img" aria-label="a README in three parts: the name says what it is, Run says how to run it, Tests says how you know it works">
<g data-step="1"><rect class="line" x="8" y="8" width="150" height="28" rx="2"/><text class="ink" x="83" y="27" text-anchor="middle"># bookshelf</text><path class="mark" d="M158 22H226M220 17L226 22L220 27"/><text class="ink" x="236" y="27">what is this</text></g>
<g data-step="2"><rect class="line" x="8" y="44" width="150" height="28" rx="2"/><text class="ink" x="83" y="63" text-anchor="middle">## Run</text><path class="mark" d="M158 58H226M220 53L226 58L220 63"/><text class="ink" x="236" y="63">how do I run it</text></g>
<g data-step="3"><rect class="line" x="8" y="80" width="150" height="28" rx="2"/><text class="ink" x="83" y="99" text-anchor="middle">## Tests</text><path class="mark" d="M158 94H226M220 89L226 94L220 99"/><text class="ink" x="236" y="99">how do I know</text></g>
</svg>
```

The peek reads the finished bookshelf's commands. They stand between lines of three backticks, Markdown's other way to mark code.

```peek
sed -n '/^```sh/,/^```$/p' /usr/local/lib/fedokawaii/docs/projects/bookshelf/README.md
```

## mistakes
- A README that starts with how it was built: a visitor wants to know what it is.
- A command that only works on your PC, such as a path in your own home folder.
- A file renamed in the code and not in the README: the first command a visitor types fails.

## quiz
```quiz
q: Which question does a README answer first?
a: what is this
q: In Markdown, which sign starts a heading?
a: #
q: How many spaces in front of a line make it code in Markdown?
a: four
```

## next
Next: the site project and its licence.

## checked
- GitHub Docs (about READMEs), 2026-11: https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-readmes
- CommonMark (headings, indented and fenced code blocks), 0.31.2: https://spec.commonmark.org/0.31.2/
- The Python Standard Library (sum), 3.15: https://docs.python.org/3.15/library/functions.html#sum
- Git manual (git log), 2.56: https://git-scm.com/docs/git-log
