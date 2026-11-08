---
id: input
title: Read the user's answer
part: 2
minutes: 13
needs: [text]
standard: 2
software: python 3.14
---
## remember
```quiz
q: word = "sun". What does print(f"{word}!") write?
a: sun!
```

## example
A program that asks two questions. The cat lines write it into ask.py; the last line runs it, with printf typing the answers:

```bash
cat > ask.py <<'EOF'
name = input("name? ")
years = int(input("years? "))
print(f"{name} {years + 1}")
EOF
printf 'Dia\n11\n' | python3 ask.py
```
```output
name? years? Dia 12
```

## idea
Until now a program knew everything before it ran. input lets it ask.

input("name? ") prints the question and waits. The user types a line and presses [[Enter]]. input gives back what they typed, without the [[Enter]]. Keep it in a variable, like any value.

```term input
the Python order that prints a question, waits for a typed line, and gives that line back
```

What comes back is always a string, even when the user types digits. "11" + 1 is an error. int turns a string of digits into a number. int("11") is 11, and now + 1 gives 12.

```term int
turns a string of digits into a whole number: int("11") is 11
```

The example's two questions run together on one line. A typed answer would end each line with its [[Enter]]. printf's answers are not shown, so nothing breaks the line.

```term pipe
the | sign: the output of the program on its left becomes the input of the one on its right
```

## exercise
Warm-up: Predict first. In a terminal, type python3 -c 'print(input("? ") * 2)' and press [[Enter]]. Type 4 and press [[Enter]]. Will you see 8 or 44? Then try it with int around the input.

Real: Type cd ~/dojo/py and press [[Enter]], then nvim tea.py and [[Enter]], then i. Ask "cups? ", turn the answer into a number with int, and keep it in cups. Print cups times 2, then the word spoons, a space between. Press [[Esc]], type :wq and press [[Enter]]. Run python3 tea.py, type 3 and press [[Enter]]: cups? 6 spoons.

Stretch: Run it again and answer cups? with three, in letters. Read the last line of the error. Which order failed, and why?

```hint
input's answer is a string. A string times 2 is the string twice.
```
```hint
int(input("cups? ")) does both at once. Then f"{cups * 2} spoons". In the stretch, int cannot read letters, so int fails.
```

## check
```check
run: printf '3\n' | python3 tea.py
in: py
expect: cups? 6 spoons
```

## answer
int turns the typed text into a number, so times 2 gives 6. Without it, "3" * 2 is the text 33.

```file tea.py
cups = int(input("cups? "))
print(f"{cups * 2} spoons")
```

## behind
Typed keys do not go straight to the program. The terminal keeps the line until [[Enter]], so [[Backspace]] can fix it first. Then the whole line goes to the program's standard input. A pipe, the | sign, puts another program's output there instead. That is how printf answers for you.

```picture
<svg viewBox="0 0 400 90" role="img" aria-label="a pipe: printf's two lines flow through the | sign into ask.py's input, which reads them in turn">
<g data-step="1"><rect class="line" x="8" y="8" width="96" height="40" rx="2"/><text class="ink" x="56" y="33" text-anchor="middle">printf</text><text class="soft" x="56" y="74" text-anchor="middle">Dia, 11</text></g>
<g data-step="2"><line class="line" x1="108" y1="28" x2="186" y2="28"/><text class="mark" x="199" y="34" text-anchor="middle">|</text><line class="line" x1="212" y1="28" x2="290" y2="28"/></g>
<g data-step="3"><rect class="mark" x="294" y="8" width="98" height="40" rx="2"/><text class="mark" x="343" y="33" text-anchor="middle">ask.py</text><text class="soft" x="343" y="74" text-anchor="middle">input, input</text></g>
</svg>
```

Peek at what int makes of a typed line with its spaces:

```peek
python3 -c 'print(int(" 11 ") + 1)'
```

## mistakes
- Adding to input's answer without int: a string and a number do not add.
- Putting int around a word: int("ten") is an error; only digits turn into a number.

## quiz
```quiz
q: What type of value does input give back?
a: a string
q: What does int("7") + 1 give?
a: 8
q: Which sign sends one program's output into another's input?
a: |
```

## next
Next: a program that chooses what to do by the answer.

## checked
- The Python Tutorial, 3.14: https://docs.python.org/3.14/tutorial/inputoutput.html
- Built-in Functions, 3.14: https://docs.python.org/3.14/library/functions.html
- Bash Reference Manual, 5.3: https://www.gnu.org/software/bash/manual/bash.html
