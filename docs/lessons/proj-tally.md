---
id: proj-tally
title: Week 2 project: counting votes
part: 2
minutes: 15
needs: [dictionaries]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does {"a": 1}.get("b", 0) give?
a: 0
```

## example
Count the letters of a short word:

```python
counts = {}
for letter in "tea":
    counts[letter] = counts.get(letter, 0) + 1
print(counts)
```
```output
{'t': 1, 'e': 1, 'a': 1}
```

## idea
Today there is nothing new. You build one small program from the week: a list, a loop, a dictionary, a comparison and a running value.

The program counts votes. A list holds what each person chose. A dictionary counts each choice. A last loop finds the winner.

Never type the whole program, then run it. Build it in three pieces and run after each one.

1. The list of votes, and an empty dictionary.
2. The counting loop: counts.get(vote, 0) + 1 adds one for each vote.
3. The winner: loop over counts.items(), and keep the biggest number with an if.

## exercise
Warm-up: Predict first. What does print({}.get("x", 0) + 1) print? Check with python3 -c 'print({}.get("x", 0) + 1)'.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim tally.py and press [[Enter]], then i.

Piece 1: Type votes = ["tea", "milk", "tea", "juice", "tea", "milk"] and press [[Enter]]. Type counts = {} and press [[Enter]]. Type print(votes). Press [[Esc]], type :wq and press [[Enter]]. Run python3 tally.py: it prints the list.

Piece 2: Type nvim tally.py and press [[Enter]]. Type Gdd to delete the print line, then o. Type the loop: for vote in votes: and, on the next line, counts[vote] = counts.get(vote, 0) + 1. Then print(counts) at the left edge. Save and run it: {'tea': 3, 'milk': 2, 'juice': 1}.

Piece 3: Type nvim tally.py and press [[Enter]]. Type Gdd, then o. Type best = "" and top = 0. Then loop over counts.items(): print each name and number. Add an if that keeps the bigger number. Last, print the winner. Save and run it.

Stretch: Predict first. If two choices tie for the most, which one wins with n > top? Add one more "juice" and "juice" to votes to see, then run it.

```hint
Inside the loop, the if is n > top: and under it top = n and best = name. The last line, at the left edge, is print("winner:", best).
```
```hint
With a tie, the first one that reached the number stays the winner: n > top is false for the second. Use >= and the last one wins.
```

## check
```check
run: python3 tally.py
in: py
expect: tea 3
expect: milk 2
expect: juice 1
expect: winner: tea
```

## answer
After piece 2, the file ended with print(counts). Piece 3 swaps that line for the winner loop.

```file tally.py
votes = ["tea", "milk", "tea", "juice", "tea", "milk"]
counts = {}
for vote in votes:
    counts[vote] = counts.get(vote, 0) + 1
best = ""
top = 0
for name, n in counts.items():
    print(name, n)
    if n > top:
        top = n
        best = name
print("winner:", best)
```

## behind
The winner loop is a running value, like a total, but it keeps the biggest instead of the sum. top remembers the best number so far, best remembers whose it was. Each turn, one comparison decides whether to replace them.

```picture
<svg viewBox="0 0 400 112" role="img" aria-label="votes go into a dictionary of counts, then one loop keeps the biggest">
<g data-step="1"><text class="ink" x="8" y="24">tea milk tea juice tea milk</text><text class="soft" x="280" y="24">votes</text></g>
<g data-step="2"><text class="ink" x="8" y="56">tea 3, milk 2, juice 1</text><text class="soft" x="280" y="56">counts</text></g>
<g data-step="3"><text class="mark" x="8" y="88">tea</text><text class="soft" x="64" y="88">the biggest: n &gt; top</text></g>
</svg>
```

Peek: Python counts for you in the standard library.

```peek
python3 -c 'from collections import Counter; print(Counter(["tea", "milk", "tea"]).most_common(1))'
```

## mistakes
- Writing counts[vote] += 1 for a vote not seen yet: KeyError; .get gives the 0 to start from.
- Putting top = 0 inside the loop: it forgets the best on each turn.
- Printing the winner inside the loop: it prints on every turn, not once at the end.

## quiz
```quiz
q: What does counts.get("tea", 0) give when "tea" is not in counts?
a: 0
q: Which loop gives each name with its number?
a: for name, n in counts.items()
q: Where does print("winner:", best) go, inside the loop or after it?
a: after
```

## next
Next: the terminal, and the first script of the shell, bash.

## checked
- The Python Tutorial (dictionaries, loops), 3.15: https://docs.python.org/3.15/tutorial/datastructures.html#dictionaries
- The Python Standard Library (collections.Counter), 3.15: https://docs.python.org/3.15/library/collections.html#collections.Counter
