---
id: json-and-csv
title: JSON and CSV
part: 2
minutes: 13
needs: [files-writing]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Which word opens a file safely and closes it for you?
a: with
```

## example
One book as JSON text and back, then a table read as CSV:

```python
import csv
import io
import json

book = {"title": "Kokoro", "year": 1914}
text = json.dumps(book)
print(text)
print(json.loads(text)["year"])
table = io.StringIO("title,year\nKokoro,1914\n")
print(list(csv.reader(table))[1])
```
```output
{"title": "Kokoro", "year": 1914}
1914
['Kokoro', '1914']
```

## idea
Other programs cannot read your Python variables. They read text. Two plain text shapes are everywhere.

```term JSON
text with a fixed shape for data: braces for things, brackets for lists, quotes around words
```
```term CSV
a table as text: one row a line, the cells between commas
```

json.dumps turns a value into JSON text. json.loads turns it back. csv reads one row at a time, as a list of cells. Every cell is text, even 1914.

## exercise
Warm-up: Predict first. In the example, what type is the year after json.loads, and what is it after csv? The second hint tells.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim books.csv and press [[Enter]], then i. Write three lines: title,year then Kokoro,1914 then Snow Country,1948. Press [[Esc]], type :wq and press [[Enter]]. Type nvim tojson.py and press [[Enter]], then i. Write import csv and import json. Then with open("books.csv", newline="") as f: and, indented, books = list(csv.DictReader(f)). Then, at the left edge, print(json.dumps(books)). Press [[Esc]], type :wq and press [[Enter]]. Type python3 tojson.py and press [[Enter]]. One line of JSON?

Stretch: The years print in quotes: they are text. Type cp tojson.py ints.py and press [[Enter]], then open ints.py in nvim. Under the books line, add a loop that sets book["year"] = int(book["year"]) for each book. Run python3 ints.py: do the quotes go? Last, in your own words: why is every csv cell text? Write three sentences in the file ~/notes/json-csv.txt: use nvim as before.

```hint
json.loads gives back what dumps took: the number stays a number. csv has no types: all text.
```
```hint
After json.loads the year is an int, 1914. After csv it is a str, '1914'. tojson.py prints [{"title": "Kokoro", "year": "1914"}, {"title": "Snow Country", "year": "1948"}]. The loop, in ints.py: for book in books: book["year"] = int(book["year"]), at one indent. Your own words should say: other programs read text, not variables; a csv is a table, one row a line; it has no types, so every cell is text; int() makes a number.
```

## check
```check
run: python3 tojson.py
in: py
expect: [{"title": "Kokoro", "year": "1914"}, {"title": "Snow Country", "year": "1948"}]
```

## answer
The table and the program, before the years become numbers.

```file books.csv
title,year
Kokoro,1914
Snow Country,1948
```
```file tojson.py
import csv
import json

with open("books.csv", newline="") as f:
    books = list(csv.DictReader(f))
print(json.dumps(books))
```

## behind
DictReader uses the first row as the keys, so each later row becomes a dictionary. json.dumps then writes that list of dictionaries as one line of text any language can read.

```picture
<svg viewBox="0 0 496 100" role="img" aria-label="a CSV row becomes a dictionary and then a JSON object">
<g data-step="1"><rect class="line" x="8" y="30" width="136" height="40" rx="2"/><text class="ink" x="76" y="55" text-anchor="middle">Kokoro,1914</text></g>
<g data-step="2"><path class="line" d="M144 50 H176" fill="none"/><rect class="line" x="176" y="30" width="112" height="40" rx="2"/><text class="ink" x="232" y="55" text-anchor="middle">a dictionary</text></g>
<g data-step="3"><path class="line" d="M288 50 H320" fill="none"/><rect class="mark" x="320" y="30" width="168" height="40" rx="2"/><text class="mark" x="404" y="55" text-anchor="middle">{"title": "Kokoro"}</text></g>
</svg>
```

Peek at JSON's shape with a tool made for it.

```peek
python3 -m json.tool <<< '{"title": "Kokoro", "year": 1914}'
```

## mistakes
- Using single quotes in JSON: JSON only knows double quotes.
- Expecting numbers from csv: every cell is text until you call int().
- Opening a csv without newline="": rows with line breaks inside cells come out wrong.

## quiz
```quiz
q: Which function turns a value into JSON text?
a: json.dumps
q: What type is every csv cell, int or str?
a: str
q: Which sign separates cells in a CSV row?
a: ,
```

## next
Next: where a script finds its files, with paths in code.

## checked
- The Python Standard Library (json), 3.15: https://docs.python.org/3.15/library/json.html
- The Python Standard Library (csv), 3.15: https://docs.python.org/3.15/library/csv.html
