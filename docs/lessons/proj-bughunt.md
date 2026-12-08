---
id: proj-bughunt
title: Week 8 project: the trip that is too slow
part: 2
minutes: 25
needs: [git-commit]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Which command saves the files you chose, with a message?
a: git commit
q: What does print(f"{total=}") show?
a: the name, an equals sign and the value
```

## example
A loop that should add, and a print that shows it does not:

```python
total = 0
for n in [4, 6]:
    total = n
    print(f"{total=}")
```
```output
total=4
total=6
```

## idea
Today there is nothing new. You build one small program from the week, and it has a bug in it on purpose. You find the bug with the week's method, then save the fix with git.

The program works out the average speed of a trip: the kilometres added up, divided by the hours added up. Three legs: 120 km in 1.5 hours, 80 km in 1 hour, 100 km in 2 hours. You expect 300 / 4.5, which is 66.7.

Build it in four pieces and run after each one.

1. The program, with the bug, in its own folder.
2. The first commit: the buggy program as it is, so the history shows where you started.
3. The hunt: say what you expect, print inside the loop, read what you see.
4. The fix and the second commit, so the history tells the story in two lines.

## exercise
Warm-up: Predict first. In the example, what is total after the loop if the line says total += n?

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type mkdir trip and press [[Enter]], then cd trip and [[Enter]]. Type nvim trip.py and press [[Enter]], then i.

Piece 1: Type km = [120, 80, 100] and press [[Enter]], then hours = [1.5, 1, 2], [[Enter]], and total = 0, [[Enter]]. Type for k in km: and, indented, total = k. At the left edge type print(f"{total / sum(hours):.1f} km/h"). Press [[Esc]], type :wq and press [[Enter]]. Run python3 trip.py: it says 22.2 km/h. You expected 66.7.

Piece 2: Type git init and press [[Enter]]. Set git config user.name and user.email as before. Type git add trip.py and [[Enter]], then git commit -m "add trip" and [[Enter]].

Piece 3: Type nvim trip.py and press [[Enter]]. Under total = k type print(f"{total=}") with the same indent. Save and run it: total=120, total=80, total=100. The total is never a sum: each turn throws the old one away.

Piece 4: In nvim, take the print line out again and change total = k into total += k. Save and run: 66.7 km/h. Type git add trip.py and [[Enter]], then git commit -m "fix total" and [[Enter]]. Type git log --format=%s and press [[Enter]]: two messages, newest first.

Stretch: Predict first. You change the third leg to 90 km. What does the fixed program print? Work it out by hand.

```hint
The two commits hold one idea each: the first the program as it was, the second only the one-character fix. Do not git add before the fix is saved.
```
```hint
The hunt prints 120, 80, 100: the last value, not a sum. The report is 66.7 km/h once the line reads total += k; the stretch gives 290 / 4.5, which is 64.4.
```

## check
```check
run: cd trip && python3 -B trip.py && git log --format=%s
in: py
expect: 66.7 km/h
expect: fix total
expect: add trip
```

## answer
The program with its bug, the first commit, then the fix and the second commit.

```file trip/trip.py
km = [120, 80, 100]
hours = [1.5, 1, 2]
total = 0
for k in km:
    total = k
print(f"{total / sum(hours):.1f} km/h")
```
```do
cd trip && git init -q -b main && git config user.name Dia && git config user.email dia@example.org && git add trip.py && git commit -q -m "add trip"
```
```file trip/trip.py
km = [120, 80, 100]
hours = [1.5, 1, 2]
total = 0
for k in km:
    total += k
print(f"{total / sum(hours):.1f} km/h")
```
```do
cd trip && git add trip.py && git commit -q -m "fix total"
```

## behind
The week's ideas are one habit seen from four sides. You said what you expected first, so 22.2 was a surprise you could name. A print inside the loop showed the value at each turn, and the values were the legs, not their sum. That one question, what did the program hold at this point, found the line without reading all of them. Then git kept the story: the buggy file stays in the first commit, and the second holds only the fix.

```picture
<svg viewBox="0 0 400 112" role="img" aria-label="expect 66.7, see 22.2, print the loop, fix, commit twice">
<g data-step="1"><text class="ink" x="8" y="24">expect 66.7, see 22.2</text><text class="soft" x="280" y="24">the surprise</text></g>
<g data-step="2"><text class="ink" x="8" y="56">total=120, 80, 100</text><text class="soft" x="280" y="56">the print</text></g>
<g data-step="3"><text class="mark" x="8" y="88">add trip, fix total</text><text class="soft" x="220" y="88">two commits</text></g>
</svg>
```

Peek: the same history, with the codes.

```peek
git -C ~/dojo/py/trip log --oneline
```

## mistakes
- Fixing the file before the first commit: the history then shows only the good program, and the bug is never recorded.
- Leaving the print in after the fix: the real output drowns in your notes. Take it out before the second commit.
- One commit for the fix and some other change: the message cannot say both in one sentence.

## quiz
```quiz
q: What did the print inside the loop show?
a: the last leg each turn
q: Which commit holds the one-character fix?
a: fix total
q: What does the stretch print?
a: 64.4 km/h
```

## next
Next: git log and diff, to read what changed between two commits.

## checked
- The Python Tutorial, 4.2 for statements, 3.15: https://docs.python.org/3.15/tutorial/controlflow.html#for-statements
- Python Reference, f-string = specifier, 3.15: https://docs.python.org/3.15/reference/lexical_analysis.html#f-strings
- Git manual (git commit), 2.56: https://git-scm.com/docs/git-commit
- Git manual (git log, pretty formats), 2.56: https://git-scm.com/docs/pretty-formats
