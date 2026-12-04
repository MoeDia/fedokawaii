---
id: proj-shelf
title: Week 6 project: the bookshelf by decade
part: 2
minutes: 25
needs: [cli-arguments]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does a dictionary of lists let you do with one key?
a: keep many values under it
q: Which module turns a dictionary into JSON text?
a: json
```

## example
One list per key, made on first use:

```python
shelves = {}
shelves.setdefault("1910s", []).append("Kokoro")
shelves.setdefault("1910s", []).append("Rashomon")
print(shelves)
```
```output
{'1910s': ['Kokoro', 'Rashomon']}
```

## idea
Today there is nothing new. You build one small program from the week. It uses a dictionary of lists, a file read, a file written, a path and a command-line argument.

The program reads a table of books, groups the titles by decade, prints one line a decade, and can save the groups as JSON.

Build it in three pieces and run after each one.

1. Read the table: open the path from the command line and loop over its rows.
2. Group: a dictionary whose keys are decades and whose values are lists of titles.
3. Print the groups in order, then write the JSON when --out is given.

## exercise
Warm-up: Predict first. What is "1914"[:3] + "0s"? Check with python3 -c 'print("1914"[:3] + "0s")'.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim books.csv and press [[Enter]], then i. Type the first line, title,year. Then type one book a line: Kokoro,1914 and Snow Country,1948 and Botchan,1906 and Rashomon,1915 and No Longer Human,1948. Press [[Esc]], type :wq and press [[Enter]].

Piece 1: Type nvim shelf.py and press [[Enter]], then i. Type three lines, import argparse and import csv and import json, then from pathlib import Path. Make the parser: parser = argparse.ArgumentParser(), then parser.add_argument("path"), then args = parser.parse_args(). Next type with Path(args.path).open(newline="") as f: and, indented, for row in csv.DictReader(f): and, indented again, print(row["title"]). Save and run python3 shelf.py books.csv: five titles.

Piece 2: Type nvim shelf.py and press [[Enter]]. Above the with line type shelves = {}. Replace the print with decade = f"{row['year'][:3]}0s", then on the next line shelves.setdefault(decade, []).append(row["title"]). After the loop, at the left edge, type for decade in sorted(shelves): and, indented, print(decade, ", ".join(shelves[decade])). Save and run it.

Piece 3: Type nvim shelf.py and press [[Enter]]. Under the parser line add parser.add_argument("--out"). At the bottom type if args.out: and, indented, Path(args.out).write_text(json.dumps(shelves)), then print("wrote", args.out). Run python3 shelf.py books.csv --out shelf.json, then cat shelf.json.

Stretch: Predict first. What happens when the path does not exist, as in python3 shelf.py nope.csv? Run it and read the last line of the traceback.

```hint
The with line ends in a colon and everything that uses f sits under it, indented. The decade and setdefault lines go inside the for loop, the printing loop after it at the left edge.
```
```hint
The table is: 1900s Botchan, 1910s Kokoro, Rashomon, 1940s Snow Country, No Longer Human. The stretch ends in FileNotFoundError.
```

## check
```check
run: python3 shelf.py books.csv --out shelf.json
in: py
expect: 1900s Botchan
expect: 1910s Kokoro, Rashomon
expect: 1940s Snow Country, No Longer Human
expect: wrote shelf.json
```

## answer
The table and the finished program.

```file books.csv
title,year
Kokoro,1914
Snow Country,1948
Botchan,1906
Rashomon,1915
No Longer Human,1948
```

```file shelf.py
import argparse
import csv
import json
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("path")
parser.add_argument("--out")
args = parser.parse_args()

shelves = {}
with Path(args.path).open(newline="") as f:
    for row in csv.DictReader(f):
        decade = f"{row['year'][:3]}0s"
        shelves.setdefault(decade, []).append(row["title"])

for decade in sorted(shelves):
    print(decade, ", ".join(shelves[decade]))

if args.out:
    Path(args.out).write_text(json.dumps(shelves))
    print("wrote", args.out)
```

## behind
Five ideas from the week work together. A path names the file and Path opens it. The with block closes the file when the loop is done. csv.DictReader hands each row as a dictionary, so row["year"] reads by name. A dictionary of lists keeps many titles under one decade, and setdefault makes the empty list the first time. argparse turns the words after the script into args, so the same program serves any table.

```picture
<svg viewBox="0 0 400 112" role="img" aria-label="the path goes in, rows become decades, decades become lines and a JSON file">
<g data-step="1"><text class="ink" x="8" y="24">books.csv</text><text class="soft" x="280" y="24">argument</text></g>
<g data-step="2"><text class="ink" x="8" y="56">1910s: Kokoro, Rashomon</text><text class="soft" x="280" y="56">dict of lists</text></g>
<g data-step="3"><text class="mark" x="8" y="88">shelf.json</text><text class="soft" x="160" y="88">--out</text></g>
</svg>
```

Peek: the same groups, read back from the file.

```peek
python3 -c 'import json; print(json.load(open("shelf.json")))'
```

## mistakes
- Opening the file without newline="": csv may read blank lines wrongly on some files.
- Putting the printing loop inside the reading loop: each decade prints again on every row.
- Writing the dictionary with write_text directly: it needs a string, so json.dumps goes first.

## quiz
```quiz
q: What does shelves.setdefault(decade, []) do the first time a decade is seen?
a: stores an empty list under it
q: Where does args.path come from?
a: the command line
q: What does json.dumps give back?
a: a string
```

## next
Next: regular expressions, patterns that find text.

## checked
- The Python Standard Library (csv), 3.15: https://docs.python.org/3.15/library/csv.html
- The Python Standard Library (json), 3.15: https://docs.python.org/3.15/library/json.html
- The Python Standard Library (argparse), 3.15: https://docs.python.org/3.15/library/argparse.html
- The Python Standard Library (pathlib), 3.15: https://docs.python.org/3.15/library/pathlib.html
