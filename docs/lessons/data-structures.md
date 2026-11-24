---
id: data-structures
title: Sets and tuples
part: 2
minutes: 13
needs: [scope]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does a dictionary look a value up by?
a: key
```

## example
A list can repeat a book. A set cannot:

```python
books = ["Kokoro", "Snow Country", "Kokoro"]
print(len(books))
print(len(set(books)))
spot = (3, 4)
x, y = spot
print(x, y)
```
```output
3
2
3 4
```

## idea
A list keeps order and repeats. A dictionary finds a value by its key. Two more ways to hold data answer two other questions.

```term set
values with no repeats and no order, written {"a", "b"}; set(list) drops the repeats
```
```term Python tuple
a few values held together, written (3, 4); it cannot be changed once made
```

Ask three questions. Can a value repeat? Does the order matter? Will it change? A list says yes, yes, yes. A set says no, no, yes. A Python tuple says yes, yes, no. Pick the one that fits, and Python guards the rest for you.

## exercise
Warm-up: Predict first. What does len({"a", "b", "a"}) give? The second hint tells.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim unique.py and press [[Enter]], then i. Write the list: names = ["Kokoro", "Snow Country", "Kokoro"], [[Enter]]. Then unique = set(names), [[Enter]]. Then print(len(unique)), [[Enter]]. A set has no order, so sorted puts the names in order. Type for n in sorted(unique):, [[Enter]], and on the next line, indented, print(n). Press [[Esc]], type :wq and press [[Enter]]. Type python3 unique.py and press [[Enter]]. Three lines?

Stretch: In the terminal, type python3 -c "p = (3, 4); p[0] = 9" and press [[Enter]]. Read the last line. Which word says why it failed? Last, in your own words: when do you pick a list, a set or a tuple? Write three sentences in the file ~/notes/sets.txt: use nvim as before.

```hint
Count each different value once: a and b, so two.
```
```hint
len({"a", "b", "a"}) is 2. unique.py prints 2, then Kokoro, then Snow Country. The tuple line ends in TypeError: 'tuple' object does not support item assignment. Its word: tuple, it cannot be changed. Your own words should say: ask three questions, repeat, order, change; a set drops repeats and has no order; a tuple cannot change; a list does all three.
```

## check
```check
run: python3 unique.py
in: py
expect: 2
expect: Kokoro
expect: Snow Country
```

## answer
The program from the exercise.

```file unique.py
names = ["Kokoro", "Snow Country", "Kokoro"]
unique = set(names)
print(len(unique))
for n in sorted(unique):
    print(n)
```

## behind
A set keeps its values in a table, so asking "is this value in?" takes the same short time however many it holds. That is why a set drops repeats so quickly. A tuple is stored once and never touched, which is why it is safe to share.

```picture
<svg viewBox="0 0 440 100" role="img" aria-label="a list of three names becomes a set of two: the second Kokoro is dropped">
<g data-step="1"><rect class="line" x="8" y="12" width="120" height="28" rx="2"/><text class="ink" x="68" y="31" text-anchor="middle">Kokoro</text><rect class="line" x="136" y="12" width="120" height="28" rx="2"/><text class="ink" x="196" y="31" text-anchor="middle">Snow Country</text><rect class="line" x="264" y="12" width="120" height="28" rx="2"/><text class="ink" x="324" y="31" text-anchor="middle">Kokoro</text></g>
<g data-step="2"><line class="mark" x1="324" y1="40" x2="324" y2="60"/></g>
<g data-step="3"><rect class="mark" x="8" y="64" width="120" height="28" rx="2"/><text class="mark" x="68" y="83" text-anchor="middle">Kokoro</text><rect class="mark" x="136" y="64" width="120" height="28" rx="2"/><text class="mark" x="196" y="83" text-anchor="middle">Snow Country</text></g>
</svg>
```

Peek at the table's work: in asks a set and answers at once.

```peek
python3 -c 'print("Kokoro" in {"Kokoro", "Snow Country"})'
```

## mistakes
- Expecting a set to keep its order: it does not, so sort when you print.
- Writing {} for an empty set: that is an empty dictionary. Use set().
- Trying to change a tuple: make a new one instead.

## quiz
```quiz
q: Which holds no repeats, a list or a set?
a: set
q: Can a tuple be changed once made, yes or no?
a: no
q: What does set(["a", "a"]) have in it, one value or two?
a: one
```

## next
Next: reading a file, line by line, into the lists and sets you now know.

## checked
- The Python Tutorial (Data Structures: Sets, Tuples), 3.15: https://docs.python.org/3.15/tutorial/datastructures.html
- The Python Standard Library (Built-in Types: Set Types), 3.15: https://docs.python.org/3.15/library/stdtypes.html#set-types-set-frozenset
