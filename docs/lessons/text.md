---
id: text
title: Text is a value too
part: 2
minutes: 13
needs: [numbers]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What does print(7 % 2) write?
a: 1
```

## example
One word, four things done with it:

```python
word = "moon"
print(len(word))
print(word.upper())
print(word + "light")
print(f"{word} on desk {2 + 1}")
```
```output
4
MOON
moonlight
moon on desk 3
```

## idea
A string is a value, the same as a number. A variable can hold it, and Python has tools for it.

len counts the characters in a string. "moon" has 4. A method is a tool that belongs to a value. You write it after a dot. word.upper() gives the same letters, made capital.

```term method
a tool that belongs to a value, written after it with a dot: word.upper()
```

+ joins two strings into one. "moon" + "light" is "moonlight". But a string and a number do not join. "desk " + 3 is an error. str(3) turns the number into the text "3" first.

The easiest way to build a sentence is an f-string. Put an f before the first quote. Anything inside curly braces is worked out, and its value goes in its place.

```term f-string
a string with f before its quote; each {name} inside is replaced by its value
```

## exercise
Warm-up: Predict first. What does print(len("dojo")) write? And print("star" + "s")? Open a terminal with [[Super+Return]] and check each: type python3 -c 'print(len("dojo"))' and press [[Enter]], then the second the same way.

Real: Type cd ~/dojo/py and press [[Enter]]. Type nvim say.py and press [[Enter]], then i to type. Make two variables: word holding "moon" and count holding the number 3. Print word in capital letters. On the next line, print 3 moon with an f-string. On a third line, print the length of word. Press [[Esc]], type :wq and press [[Enter]]. Run python3 say.py: MOON, 3 moon, 4.

Stretch: Predict, then try. What does print("moon" + 3) do? Run it with python3 -c and read the last line of the error. Then make it print moon3 in two ways: with str, and with an f-string.

```hint
A method goes after the value and a dot. An f-string needs both the f and the curly braces.
```
```hint
Stretch: "moon" + str(3), and f"moon{3}". Real: word.upper() for the first line. f"{count} {word}" for the second: a space between the two braces. len(word) for the third.
```

## check
```check
run: python3 say.py
in: py
expect: MOON
expect: 3 moon
expect: 4
```

## answer
upper gives the capitals, the f-string puts both values into one line, and len counts the four letters.

```file say.py
word = "moon"
count = 3
print(word.upper())
print(f"{count} {word}")
print(len(word))
```

## behind
A string is a row of characters, and each has a number for its place. Python counts from 0, so word[0] is the first letter. A negative number counts from the end: word[-1] is the last. A string never changes. upper does not change word: it makes a new string.

```picture
<svg viewBox="0 0 400 104" role="img" aria-label="moon as four boxes, m o o n, numbered 0 1 2 3 from the front and -4 to -1 from the back">
<g data-step="1"><rect class="line" x="100" y="30" width="44" height="44" rx="2"/><text class="ink" x="122" y="58" text-anchor="middle">m</text><rect class="line" x="148" y="30" width="44" height="44" rx="2"/><text class="ink" x="170" y="58" text-anchor="middle">o</text><rect class="line" x="196" y="30" width="44" height="44" rx="2"/><text class="ink" x="218" y="58" text-anchor="middle">o</text><rect class="line" x="244" y="30" width="44" height="44" rx="2"/><text class="ink" x="266" y="58" text-anchor="middle">n</text></g>
<g data-step="2"><text class="mark" x="122" y="20" text-anchor="middle">0</text><text class="soft" x="170" y="20" text-anchor="middle">1</text><text class="soft" x="218" y="20" text-anchor="middle">2</text><text class="soft" x="266" y="20" text-anchor="middle">3</text></g>
<g data-step="3"><text class="soft" x="122" y="96" text-anchor="middle">-4</text><text class="soft" x="170" y="96" text-anchor="middle">-3</text><text class="soft" x="218" y="96" text-anchor="middle">-2</text><text class="mark" x="266" y="96" text-anchor="middle">-1</text></g>
</svg>
```

Peek at both ends of the word:

```peek
python3 -c 'w = "moon"; print(w[0], w[-1], len(w))'
```

## mistakes
- Joining a number to a string with +: use str(3) or an f-string.
- Forgetting the f: "{word}" prints the braces and the name, not the value.
- Leaving out the brackets: print(word.upper) shows the method itself, not capitals.

## quiz
```quiz
q: What does print(len("sakura")) write?
a: 6
q: What does print("ab" + "cd") write?
a: abcd
q: What does print("sun".upper()) write?
a: SUN
```

## next
Next: a program that asks a question and reads the answer.

## checked
- The Python Tutorial, 3.15: https://docs.python.org/3.15/tutorial/introduction.html
- Built-in Types, 3.15: https://docs.python.org/3.15/library/stdtypes.html
- Lexical analysis, 3.15: https://docs.python.org/3.15/reference/lexical_analysis.html
