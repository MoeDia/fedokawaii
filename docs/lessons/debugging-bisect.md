---
id: debugging-bisect
title: Cut the problem in halves
part: 2
minutes: 15
needs: [debugging-prints]
standard: 2
software: git 2.56
---
## remember
```quiz
q: What does print(f"{n=}") show when n is 96?
a: n=96
```

## example
A file name for your notes on a book, made in four steps. You expected The-Hobbit.md.

```python
name = "  the hobbit  "
name = name.replace(" ", "-")
name = name.strip()
name = name.title()
name = name + ".md"
print(name)
```
```output
--The-Hobbit--.md
```

## idea
Each step is a method on text. .replace(" ", "-") turns every space into a dash. .strip() takes spaces off both ends. .title() starts each word with a capital.

The answer is wrong, and any of the steps could be to blame. Do not read them one by one: check the middle.

```term halving
check the value in the middle; wrong there, the bug is above; right, it is below
```

After line 3, name should be the-hobbit. A print there shows name='--the-hobbit--'. Already wrong, so the bug is in lines 1 to 3. Cut again. After line 2, the ends should not be dashes yet; they are. Line 1 is the plain title, so line 2 is where it goes wrong.

Each step does its own job well. The order is the bug: the spaces at the ends became dashes before .strip() could take them away. Swap lines 2 and 3.

Every cut throws away half of what is left. Ten cuts find one line among a thousand.

## exercise
Warm-up: Predict first. What does "  a b  ".strip() give, and what does "a b".replace(" ", "-")? Check: python3 -c 'print("  a b  ".strip(), "a b".replace(" ", "-"))' and [[Enter]].

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim slug.py and press [[Enter]], then i. Type the example line by line. Press [[Esc]], type :wq and press [[Enter]]. Type python3 slug.py and press [[Enter]]: --The-Hobbit--.md. Open slug.py again. Cut in the middle: type gg, j, j, then A, [[Enter]], print(f"{name=}") and [[Esc]]. Type :w and press [[Enter]]. Type :!python3 % and press [[Enter]]; % stands for the file you are in: the print and the name show. [[Enter]] takes you back. Wrong already? Then cut again: type dd, k, then P: the print is now after line 2. Type :w, [[Enter]], and run it the same way. Now swap the steps: type dd, then gg, j, dd and p: strip comes first. :wq, [[Enter]], then python3 slug.py, [[Enter]]: The-Hobbit.md.

Stretch: Think it through. A program has 1000 lines, and its last line prints a wrong value. Each run, you print one value in the middle of what is left. At most how many runs until one line is left? And why does halving need you to know what the value should be there?

```hint
In the real one, :!python3 % runs the file you are in. After the first cut, ask what name should hold after line 3. In the stretch, halve 1000 again and again: 500, 250, and on.
```
```hint
The warm-up gives a b, then a-b. The stretch: 10 runs, since 1 doubled ten times is 1024. Without knowing the right value in the middle, a print there cannot tell right from wrong.
```

## check
```check
run: python3 slug.py
in: py
expect: The-Hobbit.md
```

## answer
After the swap, strip takes the spaces off first, then replace turns the one space left into a dash.

```file slug.py
name = "  the hobbit  "
name = name.strip()
name = name.replace(" ", "-")
name = name.title()
name = name + ".md"
print(name)
```

## behind
Halving works on anything you can cut in two: lines of a program, the commands of a shell pipe, the days in a project's history. A pipe is halved by running only its first commands and reading what comes out. Git, which you meet on day 60, halves its history with git bisect.

```picture
<svg viewBox="0 0 400 128" role="img" aria-label="six lines: the first cut after line 3 finds the value already wrong, the second cut after line 2 finds the bad line">
<g data-step="1"><text class="soft" x="8" y="16">1 name = "  the hobbit  "</text><text class="soft" x="8" y="36">2 replace(" ", "-")</text><text class="soft" x="8" y="56">3 strip()</text><text class="soft" x="8" y="76">4 title()</text><text class="soft" x="8" y="96">5 + ".md"</text><text class="soft" x="8" y="116">6 print(name)</text></g>
<g data-step="2"><path class="mark" d="M0 62 H184"/><text class="mark" x="200" y="66">after 3: wrong</text></g>
<g data-step="3"><path class="mark" d="M0 42 H184"/><text class="mark" x="200" y="46">after 2: wrong, so 2</text></g>
</svg>
```

Peek: the first half of a pipe, run alone. tr ' ' '-' turns spaces into dashes; whatever comes after it would read this.

```peek
printf '  the hobbit  \n' | tr ' ' '-'
```

## mistakes
- Checking every line from the top: ten cuts beat a thousand looks.
- Printing in the middle without knowing what the value should be there.
- Fixing a step that works: here replace and strip were each right; their order was not.

## quiz
```quiz
q: The value is right in the middle. Is the bug above or below?
a: below
q: About how many cuts find one line among a thousand?
a: 10
q: Which nvim command runs the file you are in?
a: :!python3 %
```

## next
Next: power and session, the five ways to leave the desktop.

## checked
- The Python Standard Library (str.strip, str.replace, str.title), 3.15: https://docs.python.org/3.15/library/stdtypes.html#string-methods
- Neovim reference manual (:!cmd), 0.12: https://neovim.io/doc/user/various.html#%3A%21cmd
- Git manual (git bisect), 2.56: https://git-scm.com/docs/git-bisect
