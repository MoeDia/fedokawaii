---
id: dictionaries
title: A small tool of data
part: 2
minutes: 13
needs: [loops-2]
standard: 2
software: python 3.15
---
## remember
```quiz
q: total = 0, then for n in range(1, 4): total = total + n. What is total after the loop?
a: 6
```

## example
Two books and the year each came out, then a third:

```python
years = {"Kokoro": 1914, "Emma": 1815}
years["Dune"] = 1965
print(years["Kokoro"])
for title, year in years.items():
    print(title, year)
print(years.get("Ulysses", "not here"))
```
```output
1914
Kokoro 1914
Emma 1815
Dune 1965
not here
```

## idea
A list finds a value by its place. A dictionary finds it by a name.

```term dictionary
pairs of a name and its value between curly braces: {"Kokoro": 1914}
```

```term dictionary key
the name a dictionary finds a value by; each one is there once
```

Read a value with its key in square brackets: years["Kokoro"] is 1914. Assign to a key to add a pair, or to change the value of one that is there. The pairs stay in the order you added them.

.items() gives every pair, key and value together. So for title, year in years.items(): takes two names, one for each half.

Asking for a key that is not there stops the program with a KeyError. .get(key, other) is the safe way: it gives the value, or other when the key is missing.

## exercise
Warm-up: Predict first. What does python3 -c 'd = {"a": 1}; d["a"] = 2; print(d)' print, one pair or two? Run it and press [[Enter]].

Real: In ~/dojo/py, type nvim ages.py and press [[Enter]], then i. Make a dictionary ages with Dia, 11, and Moe, 30. On the next line, add Ken, 7, by assigning. Print Dia's age by key. Loop over ages.items() and print each as Dia is 11, with an f-string. Last, print ages.get("Nobody", 0). Press [[Esc]], type :wq and press [[Enter]]. Run python3 ages.py.

Stretch: Find the bug. Add print(ages["Nobody"]) as the last line and run it. Read the last line of the error: which word names the problem? Then remove the line.

```hint
ages = {"Dia": 11, "Moe": 30}, then ages["Ken"] = 7. The loop: for name, age in ages.items():
```
```hint
The warm-up prints one pair, {'a': 2}: the new value replaced the old. Inside the loop: print(f"{name} is {age}"). The stretch ends in KeyError: 'Nobody', the key that is missing.
```

## check
```check
run: python3 ages.py
in: py
expect: 11
expect: Dia is 11
expect: Moe is 30
expect: Ken is 7
expect: 0
```

## answer
Three pairs in the order they were added, then the safe lookup of a name that is missing.

```file ages.py
ages = {"Dia": 11, "Moe": 30}
ages["Ken"] = 7
print(ages["Dia"])
for name, age in ages.items():
    print(f"{name} is {age}")
print(ages.get("Nobody", 0))
```

## behind
A dictionary does not search its pairs one by one. It turns each key into a number, its hash, and that number says where the pair is kept. So finding one key among a million is as quick as among three. This is also why each key is there once: the same key always gives the same place.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="the key Kokoro is hashed to a number, which points straight at its pair">
<g data-step="1"><rect class="line" x="8" y="44" width="100" height="32" rx="2"/><text class="ink" x="58" y="65" text-anchor="middle">"Kokoro"</text></g>
<g data-step="2"><line class="line" x1="108" y1="60" x2="146" y2="60"/><rect class="line" x="146" y="44" width="120" height="32" rx="2"/><text class="soft" x="206" y="65" text-anchor="middle">hash: a place</text></g>
<g data-step="3"><line class="line" x1="266" y1="60" x2="296" y2="60"/><rect class="mark" x="296" y="44" width="96" height="32" rx="2"/><text class="mark" x="344" y="65" text-anchor="middle">1914</text></g>
</svg>
```

Peek at the hash of a key; a string's hash changes each time Python starts:

```peek
python3 -c 'print(hash("Kokoro"))'
```

## mistakes
- Reading a missing key with square brackets: KeyError; use .get.
- Looping over the dictionary itself and expecting the values: it gives the keys; use .items().
- Using the same key twice: the second value replaces the first.

## quiz
```quiz
q: Which brackets hold a dictionary's pairs?
a: curly
q: Which method gives every key and value together?
a: items
q: What does {"a": 1}.get("b", 0) give?
a: 0
```

## next
Next: the terminal, and the first script of the shell, bash.

## checked
- The Python Tutorial, dictionaries, 3.15: https://docs.python.org/3.15/tutorial/datastructures.html#dictionaries
- The Python Standard Library, mapping types: dict, frozendict, 3.15: https://docs.python.org/3.15/library/stdtypes.html#mapping-types-dict-frozendict
- The Python Language Reference, object.__hash__ (string hashes are salted), 3.15: https://docs.python.org/3.15/reference/datamodel.html#object.__hash__
