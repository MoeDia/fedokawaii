---
id: lists
title: One name for many things
part: 2
minutes: 13
needs: [comparisons]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does print(3 > 2 and 3 == 4) write?
a: False
```

## example
Desks, kept in one list:

```python
desks = ["code", "web", "games"]
desks.append("music")
print(desks[0], len(desks))
print(desks[-1])
print("web" in desks)
```
```output
code 4
music
True
```

## idea
A list keeps several values under one name, in order. Write them between square brackets, with commas between.

```term list
several values in order under one name, written between square brackets: ["code", "web"]
```

You reach one value by its place, its index, in square brackets after the name. Counting starts at zero: desks[0] is the first, desks[1] the second. desks[-1] counts from the end: the last.

```term list index
a value's place in a list, counted from 0; a negative one counts from the end
```

len gives how many values a list holds, as it gave the length of a string. .append is a method: it adds one value at the end, and the list grows. in asks whether a value is in the list, and answers True or False.

## exercise
Warm-up: Predict first. For desks = ["code", "web", "games"], what are desks[1] and desks[-1]? Check in a terminal: python3 -c 'desks = ["code", "web", "games"]; print(desks[1], desks[-1])' and [[Enter]].

Real: In ~/dojo/py, type nvim shelf.py and press [[Enter]], then i. Make a list called books with three titles of your choice, but not Dune. Add a fourth, "Emma", with append. Print the last one using [-1]. Print how many there are. Print whether "Dune" is in the list. Press [[Esc]], type :wq and press [[Enter]]. Run python3 shelf.py. Then change one title to Dune and run it again: the last line turns True. Change it back.

Stretch: Find the bug. A list of three books, and print(books[3]) stops with IndexError. Why? Fix it two ways: with a number, and with -1.

```hint
Count from zero: three values have the places 0, 1 and 2.
```
```hint
books[2] is the third and last; books[-1] is the last too, however long the list.
```

## check
```check
run: python3 shelf.py
in: py
expect: Emma
expect: 4
expect: False
```

## answer
Four titles, none of them Dune, so the last line is False.

```file shelf.py
books = ["Kokoro", "Snow Country", "Sanshiro"]
books.append("Emma")
print(books[-1])
print(len(books))
print("Dune" in books)
```

## behind
An index is how many steps a value is from the start. The first is no steps away, so it is 0. A negative index counts back from the end: -1 is the last, -2 the one before it.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="the list desks holds four values in a row; their places are 0 to 3 counted from the start, and -4 to -1 from the end">
<g data-step="1"><rect class="line" x="16" y="40" width="88" height="36" rx="2"/><text class="ink" x="60" y="63" text-anchor="middle">"code"</text><rect class="line" x="108" y="40" width="88" height="36" rx="2"/><text class="ink" x="152" y="63" text-anchor="middle">"web"</text><rect class="line" x="200" y="40" width="88" height="36" rx="2"/><text class="ink" x="244" y="63" text-anchor="middle">"games"</text><rect class="line" x="292" y="40" width="88" height="36" rx="2"/><text class="ink" x="336" y="63" text-anchor="middle">"music"</text></g>
<g data-step="2"><text class="ink" x="60" y="28" text-anchor="middle">0</text><text class="ink" x="152" y="28" text-anchor="middle">1</text><text class="ink" x="244" y="28" text-anchor="middle">2</text><text class="ink" x="336" y="28" text-anchor="middle">3</text></g>
<g data-step="3"><text class="soft" x="60" y="100" text-anchor="middle">-4</text><text class="soft" x="152" y="100" text-anchor="middle">-3</text><text class="soft" x="244" y="100" text-anchor="middle">-2</text><text class="mark" x="336" y="100" text-anchor="middle">-1</text></g>
</svg>
```

Peek at everything a list can do; append is among them:

```peek
python3 -c 'print([m for m in dir([]) if not m.startswith("_")])'
```

## mistakes
- Counting from 1: the first value is [0].
- An index past the end: three values end at [2]; IndexError says so.
- Forgetting the dot: append is a method, books.append("Emma").

## quiz
```quiz
q: For ["a", "b", "c"], what is [0]?
a: a
q: What does len(["a", "b", "c"]) give?
a: 3
q: What does "z" in ["a", "b"] give?
a: False
```

## next
Next: loops, doing the same thing once for each value of a list.

## checked
- The Python Tutorial, lists, 3.15: https://docs.python.org/3.15/tutorial/introduction.html#lists
- More on lists, 3.15: https://docs.python.org/3.15/tutorial/datastructures.html
