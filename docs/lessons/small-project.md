---
id: small-project
title: A small tool, one piece at a time
part: 2
minutes: 15
needs: [try-except]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Which exception does open("nothing.txt") raise?
a: FileNotFoundError
```

## example
A line of colours, cut into words, then counted.

```python
line = "red blue red"
words = line.split()
print(words)
counts = {}
for word in words:
    counts[word] = counts.get(word, 0) + 1
print(counts)
```
```output
['red', 'blue', 'red']
{'red': 2, 'blue': 1}
```

## idea
Today you build a tool from what you know: a function, a file, a dictionary, a loop and a try. It counts the words in a text file.

```term split()
text.split() cuts the text at spaces and line breaks, and gives a list of the words
```

The counting line reads: the word's count so far, or 0 when it is new, plus 1. That is .get from day 12, at work.

Never type a whole program, then run it. Plan it in pieces, each small enough to check:

1. Read the file's words, or nothing when the file is missing.
2. Count the words in a dictionary.
3. Print each word with its count.

Run after every piece. When a run goes wrong, the bug is in the few lines you just typed.

## exercise
Warm-up: Predict first. What does "a  b\nc".split() give? Check with python3 -c 'print("a  b\nc".split())'.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type printf 'red blue red green blue red\n' > words.txt and press [[Enter]].

Piece 1: Type nvim count.py and press [[Enter]], then i. Type the answer's first six lines, each with [[Enter]]. Before except, press [[Backspace]] until the cursor is under the t of try. After return {}, nvim steps back by itself. Type return words and press [[Enter]] twice. Type print(count_words("words.txt")) and press [[Enter]]. Type print(count_words("none.txt")). Press [[Esc]], type :wq and press [[Enter]]. Type python3 count.py and press [[Enter]]: six words, then {}.

Piece 2: Type nvim count.py and press [[Enter]]. Type gg5j: the cursor is on return {}. Type A and press [[Enter]]: nvim steps back. Type counts = {} and press [[Enter]]. Type for word in words: and press [[Enter]]. Type counts[word] = counts.get(word, 0) + 1 and press [[Esc]]. Type j$bcw: words is cut. Type counts and press [[Esc]]. Type :wq and press [[Enter]], then run python3 count.py.

Piece 3: Type nvim count.py and press [[Enter]]. Type Gkdd: the words.txt print is gone. Type kA and press [[Enter]]. Type the answer's two loop lines. Press [[Esc]], type :wq and press [[Enter]], then run it.

Stretch: Predict first. Type printf 'Red blue\n' >> words.txt and press [[Enter]]. What does the tool print now? Why is Red not counted with red? Which line changes? Then put words.txt back: the first printf.

```hint
In piece 1 the function still returns words, the list; a missing file already gives {}. In the stretch, are "Red" and "red" the same key?
```
```hint
The stretch prints red 3, blue 3, green 1, Red 1: a key must match letter for letter. Line 4 becomes words = f.read().lower().split(): .lower() makes every letter small.
```

## check
```check
run: python3 count.py
in: py
expect: red 3
expect: blue 2
expect: green 1
expect: {}
```

## answer
After piece 1, the lines from counts = {} on were not there yet, and the function ended with return words.

```do
printf 'red blue red green blue red\n' > words.txt
```

```file count.py
def count_words(path):
    try:
        with open(path) as f:
            words = f.read().split()
    except FileNotFoundError:
        return {}
    counts = {}
    for word in words:
        counts[word] = counts.get(word, 0) + 1
    return counts


for word, n in count_words("words.txt").items():
    print(word, n)
print(count_words("none.txt"))
```

## behind
A dictionary keeps its keys in the order they arrived. So the counts print in the order the words were first seen: red, blue, green. The loop walks the words once; each word costs one quick look-up and one store, however long the dictionary grows.

```picture
<svg viewBox="0 0 400 128" role="img" aria-label="the words red, blue, red go into the dictionary one by one: red 1, then blue 1, then red 2">
<text class="soft" x="8" y="20">words</text><text class="soft" x="208" y="20">counts</text>
<g data-step="1"><text class="mark" x="8" y="48">red</text><text class="ink" x="208" y="48">{'red': 1}</text></g>
<g data-step="2"><text class="mark" x="8" y="80">blue</text><text class="ink" x="208" y="80">{'red': 1, 'blue': 1}</text></g>
<g data-step="3"><text class="mark" x="8" y="112">red</text><text class="ink" x="208" y="112">{'red': 2, 'blue': 1}</text></g>
</svg>
```

Peek: Python's own toolbox already holds a word counter.

```peek
python3 -c 'from collections import Counter; print(Counter("red blue red".split()))'
```

## mistakes
- Typing the whole program before the first run: when it fails, the bug could be anywhere.
- counts[word] = counts[word] + 1 for a new word: a KeyError; .get(word, 0) gives 0 instead.
- Putting the loop's print inside count_words: the function answers with a value, the caller prints.

## quiz
```quiz
q: What does "red blue".split() give?
a: ['red', 'blue']
q: What does counts.get("pink", 0) give when pink is not a key?
a: 0
q: When do you run a program you are building?
a: after every piece
```

## next
Next: a method for finding a bug, when a program runs but answers wrong.

## checked
- The Python Tutorial (Dictionaries), 3.15: https://docs.python.org/3.15/tutorial/datastructures.html#dictionaries
- The Python Standard Library (str.split), 3.15: https://docs.python.org/3.15/library/stdtypes.html#str.split
- The Python Standard Library (collections.Counter), 3.15: https://docs.python.org/3.15/library/collections.html#collections.Counter
