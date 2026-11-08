---
id: comparisons
title: True and False
part: 2
minutes: 13
needs: [if-else]
standard: 2
software: python 3.14
---
## remember
```quiz
q: Which sign asks whether two values are equal?
a: ==
```

## example
One number, asked four questions:

```python
n = 7
print(n == 7)
print(n != 7)
print(n > 5 and n < 10)
print(n < 5 or n > 10)
```
```output
True
False
True
False
```

## idea
Every condition is worked out to a value: True or False. You can print it, as here.

Six signs compare two values. == asks equal, and != not equal. < asks less than, and > more than. <= and >= add or equal: 3 >= 3 is True.

```term boolean
one of the two values True and False; every condition is worked out to one
```

Conditions join with three words. and is True only when both sides are True. or is True when at least one side is. not turns True into False, and False into True.

n > 5 and n < 10 asks: is n between 5 and 10? For 7, both sides are True, so the whole is True.

Strings compare too, letter by letter, in alphabet order: "ant" < "bee" is True.

## exercise
Warm-up: Predict first: True or False? 4 != 4, not 4 == 4, "b" > "a". Check each in a terminal, such as python3 -c 'print(4 != 4)' and [[Enter]].

Real: In ~/dojo/py, type nvim truth.py and press [[Enter]], then i. Put 7 in a variable n. Print four comparisons, one a line. First: n equal to 7. Second: n not equal to 7. Third: n more than 5 and less than 10. Fourth: n less than 5 or more than 10. Write down your four guesses. Press [[Esc]], type :wq and press [[Enter]]. Run python3 truth.py and compare.

Stretch: Find the bug. This line should print True for 7, but prints False: print(n > 5 and < 10). It is not even run: Python stops with a SyntaxError. Fix it. Then predict what print(5 < n < 10) writes, and try it.

```hint
Each side of and is a whole question: n > 5 is one, n < 10 is the other.
```
```hint
print(n > 5 and n < 10). And 5 < n < 10 is how Python lets you write the same question in one go: True.
```

## check
```check
run: python3 truth.py
in: py
expect: True
expect: False
expect: True
expect: False
```

## answer
The last one is False because 7 is neither under 5 nor over 10: both sides of or are False.

```file truth.py
n = 7
print(n == 7)
print(n != 7)
print(n > 5 and n < 10)
print(n < 5 or n > 10)
```

## behind
and stops early. If its left side is False, the whole cannot be True, so Python does not even look at the right side. or stops early too, at the first True. That is why age > 0 and 100 / age > 2 never divides by zero: for age 0 the left side is already False.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="age > 0 and 100 / age > 2 for age 0: the left side is False, so the whole is False and the right side is never worked out">
<g data-step="1"><rect class="line" x="8" y="8" width="110" height="30" rx="2"/><text class="ink" x="63" y="28" text-anchor="middle">age &gt; 0</text><text class="ink" x="140" y="28">and</text><rect class="line" x="180" y="8" width="150" height="30" rx="2"/><text class="soft" x="255" y="28" text-anchor="middle">100 / age &gt; 2</text></g>
<g data-step="2"><line class="line" x1="63" y1="38" x2="63" y2="62"/><rect class="line" x="8" y="62" width="110" height="24" rx="2"/><text class="ink" x="63" y="79" text-anchor="middle">False</text><text class="soft" x="180" y="79">never worked out</text></g>
<g data-step="3"><rect class="mark" x="8" y="94" width="110" height="22" rx="2"/><text class="mark" x="63" y="110" text-anchor="middle">whole: False</text></g>
</svg>
```

Strings compare by each character's number. Every capital comes before every small letter, so "Zebra" < "ant" is True.

Peek at the numbers behind three letters:

```peek
python3 -c 'print(ord("Z"), ord("a"), ord("b"))'
```

## mistakes
- One = where you mean ==: n = 7 stores, n == 7 asks.
- Half a question after and: n > 5 and < 10 is an error; write n on both sides.
- Writing true or false in small letters: Python knows only True and False.

## quiz
```quiz
q: What does print(3 != 4) write?
a: True
q: What does print(not 2 > 1) write?
a: False
q: What does print(1 > 2 or 2 > 1) write?
a: True
```

## next
Next: lists, one name for many values, and in, a question that answers True or False.

## checked
- The Python Tutorial, 3.14: https://docs.python.org/3.14/tutorial/controlflow.html
- Expressions, comparisons and boolean operations, 3.14: https://docs.python.org/3.14/reference/expressions.html#comparisons
