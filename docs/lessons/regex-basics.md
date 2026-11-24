---
id: regex-basics
title: A pattern finds text
part: 2
minutes: 13
needs: [cli-arguments]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does a CSV cell always hold, text or a number?
a: text
```

## example
A pattern for a date, then the same pattern used to hide the digits:

```python
import re

line = "backup on 2026-11-09"
print(re.findall(r"\d\d\d\d-\d\d-\d\d", line))
print(re.sub(r"\d", "#", line))
```
```output
['2026-11-09']
backup on ####-##-##
```

## idea
Find a word with a search box. Find a shape, like any date, with a pattern.

```term regex
a pattern that describes a shape of text; \d is one digit, \w one letter, digit or _
```
```term raw string
a string with an r before the quote, r"\d": Python leaves each backslash alone
```

Letters in a pattern match themselves. \d matches one digit. A count after a piece repeats it: \d{4} is four digits, \d+ is one or more. findall gives back every match as a list. sub replaces every match.

## exercise
Warm-up: Predict first. What does re.findall(r"\d+", "room 12 floor 3") give: how many items, and which? The second hint tells.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim dates.py and press [[Enter]], then i. Type import re and press [[Enter]]. Type line = "backup ran on 2026-11-09 and again on 2026-11-10" and press [[Enter]]. Type print(re.findall(r"\d{4}-\d{2}-\d{2}", line)) and press [[Enter]]. Press [[Esc]], type :wq and press [[Enter]]. Type python3 dates.py and press [[Enter]]: a list of two dates.

Stretch: Change the pattern to r"\d{4}-\d{2}" and run again. What do you get, and why does a shorter pattern still match? Then try r"\d{4}-\d{2}-\d{2}$". Which matches survive, and what does the $ mean?

```hint
\d+ takes every run of digits. The line has two runs: one for the room, one for the floor.
```
```hint
Two items: ['12', '3'], both text. The shorter pattern gives ['2026-11', '2026-11']: it matches the start of each date and stops. With $, the pattern must end at the end of the line, so only the last date survives.
```

## check
```check
run: python3 dates.py
in: py
expect: ['2026-11-09', '2026-11-10']
```

## answer
The program from the exercise.

```file dates.py
import re

line = "backup ran on 2026-11-09 and again on 2026-11-10"
print(re.findall(r"\d{4}-\d{2}-\d{2}", line))
```

## behind
Python reads the pattern into a small machine. It then walks along the text, one place at a time, and asks at each place: do the pieces fit here? A match is the first place where they all do. Then it carries on after that match.

```picture
<svg viewBox="0 0 440 100" role="img" aria-label="the pattern slides along the text until every piece fits">
<g data-step="1"><text class="ink" x="8" y="32">backup on 2026-11-09</text></g>
<g data-step="2"><rect class="line" x="8" y="44" width="80" height="24" rx="2"/><text class="soft" x="48" y="61" text-anchor="middle">no digit</text></g>
<g data-step="3"><rect class="mark" x="152" y="44" width="152" height="24" rx="2"/><text class="mark" x="228" y="61" text-anchor="middle">\d{4}-\d{2}-\d{2}</text></g>
</svg>
```

Peek at the same search with ripgrep: -o prints only the matching part.

```peek
echo "backup on 2026-11-09" | rg -o '\d{4}-\d{2}-\d{2}'
```

## mistakes
- Writing "\d" without the r: Python warns, because \d is not a string escape.
- Forgetting that a dot in a pattern means any character. To match a dot, write \.
- Trying a regex for everything: for a fixed word, a plain search is simpler.

## quiz
```quiz
q: Which piece of a pattern matches one digit?
a: \d
q: What does \d+ mean: one digit, or one or more?
a: one or more
q: Which function replaces every match?
a: re.sub
```

## next
Next: HTTP, how a browser and a server talk.

## checked
- The Python Standard Library (re), 3.15: https://docs.python.org/3.15/library/re.html
- Regular Expression HOWTO, 3.15: https://docs.python.org/3.15/howto/regex.html
