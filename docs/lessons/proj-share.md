---
id: proj-share
title: Week 1 project: sharing a bill
part: 2
minutes: 15
needs: [if-else, input]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does 17 % 5 give?
a: 2
```

## example
Seven sweets shared between two friends:

```python
sweets = 7
friends = 2
print(sweets // friends)
print(sweets % friends)
```
```output
3
1
```

## idea
Today there is nothing new. You build one small program from the week: input, int, numbers, an f-string and if with else.

The program shares a bill. It asks for the bill and for the number of people. Each person pays the whole part. If something is left over, the first person adds it.

Never type the whole program, then run it. Build it in three pieces and run after each one. When a run goes wrong, the bug is in the few lines you just typed.

1. Ask the two questions and turn the answers into numbers.
2. Work out what each pays and what is left over.
3. Print the answer, with an if for the left over.

## exercise
Warm-up: Predict first. What do 17 // 5 and 17 % 5 give? Check with python3 -c 'print(17 // 5, 17 % 5)'.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim share.py and press [[Enter]], then i.

Piece 1: Type bill = int(input("bill? ")) and press [[Enter]]. Type people = int(input("people? ")) and press [[Enter]]. Type print(bill, people) and press [[Enter]]. Press [[Esc]], type :wq and press [[Enter]]. Type python3 share.py and press [[Enter]]. Answer 10, then 3. It prints 10 3.

Piece 2: Type nvim share.py and press [[Enter]]. Type Gdd to delete the print line, then o. Type each = bill // people and press [[Enter]]. Type left = bill % people and press [[Enter]]. Type print(each, left). Save and run it with 10 and 3: 3 1.

Piece 3: Type nvim share.py and press [[Enter]]. Type Gdd, then o. Type the answer's last five lines. After a line that ends with a colon, nvim indents by itself. Before else, press [[Backspace]] until the cursor is under the i of if. Save and run it.

Stretch: Predict first. Which two lines change so the first person's own share prints too? Then run it with 10 and 3.

```hint
The first person pays each plus left. Print it with another f-string, below the if and else.
```
```hint
Add print(f"the first one pays {each + left}") as the last line, not indented. With 10 and 3 it says 4.
```

## check
```check
run: printf '10\n3\n' | python3 share.py
in: py
expect: bill? people? each pays 3
expect: 1 left over: the first one adds it
```

## answer
After piece 2, the file ended with print(each, left). Piece 3 swaps that line for the last five lines.

```file share.py
bill = int(input("bill? "))
people = int(input("people? "))
each = bill // people
left = bill % people
print(f"each pays {each}")
if left > 0:
    print(f"{left} left over: the first one adds it")
else:
    print("nothing left over")
```

## behind
// and % are a pair: each times people, plus left, always gives the bill back. 3 times 3 is 9, and 1 more is 10. That is why the first person pays each plus left: together, the people pay exactly the bill.

```picture
<svg viewBox="0 0 400 112" role="img" aria-label="10 is shared between 3 people: 3, 3 and 3, with 1 left over">
<g data-step="1"><text class="mark" x="8" y="24">10</text><text class="soft" x="64" y="24">the bill</text></g>
<g data-step="2"><text class="ink" x="8" y="56">3 3 3</text><text class="soft" x="104" y="56">each pays, 10 // 3</text></g>
<g data-step="3"><text class="ink" x="8" y="88">1</text><text class="soft" x="64" y="88">left over, 10 % 3</text></g>
</svg>
```

Peek: Python gives both numbers in one call.

```peek
python3 -c 'print(divmod(10, 3))'
```

## mistakes
- Forgetting int: input gives text, and "10" // 3 is an error.
- One = in the if line: left == 0 asks, left = 0 puts a value in.
- Printing inside the questions' lines: the answers belong after both input lines.

## quiz
```quiz
q: What does 10 // 3 give?
a: 3
q: What does 10 % 3 give?
a: 1
q: What turns the typed text "10" into the number 10?
a: int
```

## next
Next: comparisons, the questions an if can ask.

## checked
- The Python Tutorial (Numbers, Input), 3.15: https://docs.python.org/3.15/tutorial/introduction.html#numbers
- The Python Standard Library (divmod), 3.15: https://docs.python.org/3.15/library/functions.html#divmod
