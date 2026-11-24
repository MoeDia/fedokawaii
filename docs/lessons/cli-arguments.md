---
id: cli-arguments
title: A script's keys: command-line arguments
part: 2
minutes: 13
needs: [paths-in-code]
standard: 2
software: python 3.15
---
## remember
```quiz
q: In def hello(name), is name a parameter or an argument?
a: parameter
```

## example
argparse reads the words typed after a script's name. Here we hand it the words ourselves:

```python
import argparse

p = argparse.ArgumentParser()
p.add_argument("name")
p.add_argument("--times", type=int, default=1)
args = p.parse_args(["Aiko", "--times", "2"])
for i in range(args.times):
    print("hello", args.name)
```
```output
hello Aiko
hello Aiko
```

## idea
Commands like mkdir trips or rg -c word take words after their name. Your scripts can too.

```term command-line argument
a word typed after the program's name when you run it
```
```term flag
a command-line argument that starts with - or --, such as --times 2 or -h; it is optional
```

add_argument("name") makes a required word. add_argument("--times", ...) makes a flag. parse_args() reads the real words typed. Give it nothing, and it reads what you typed. It also writes the --help page for free.

## exercise
Warm-up: Predict first. In the example, what does args.times hold if the words were just ["Aiko"]? The second hint tells.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim greet.py and press [[Enter]], then i. Type import argparse and press [[Enter]]. Type p = argparse.ArgumentParser() and press [[Enter]]. Type p.add_argument("name") and press [[Enter]]. Type p.add_argument("--times", type=int, default=1) and press [[Enter]]. Type args = p.parse_args() and press [[Enter]]. Type for i in range(args.times): and press [[Enter]]: nvim indents the next line itself. Type print("hello", args.name). Press [[Esc]], type :wq and press [[Enter]]. Type python3 greet.py Ren --times 2 and press [[Enter]]: two lines, hello Ren.

Stretch: Type python3 greet.py and press [[Enter]]. Python stops and shows a usage line. Then type python3 greet.py -h and press [[Enter]]. Which two things did you not write yourself? Now explain it in your own words: type nvim ~/notes/explain-args.md and press [[Enter]], then i. Write what a command-line argument is, and how a flag differs from the name. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
A flag left out takes its default. The default here is the number 1.
```
```hint
args.times is 1: the default. Without a name, greet.py ends with "error: the following arguments are required: name". -h prints a usage line and a list of arguments, both written by argparse. Your note says: an argument is a word typed after the program's name; add_argument("name") makes a required one; a flag starts with - or -- and is optional; parse_args() reads them all.
```

## check
```check
run: python3 greet.py Ren --times 2
in: py
expect: hello Ren
expect: hello Ren
```

## answer
The program from the exercise.

```file greet.py
import argparse

p = argparse.ArgumentParser()
p.add_argument("name")
p.add_argument("--times", type=int, default=1)
args = p.parse_args()
for i in range(args.times):
    print("hello", args.name)
```

## behind
When the shell starts a program, it hands over the words as a list. Python keeps that list in sys.argv. argparse reads it, matches each word to an add_argument, and turns the text into the type you asked for.

```picture
<svg viewBox="0 0 440 100" role="img" aria-label="the shell splits the line into words, argparse turns them into names">
<g data-step="1"><rect class="line" x="8" y="12" width="424" height="28" rx="2"/><text class="ink" x="220" y="31" text-anchor="middle">python3 greet.py Ren --times 2</text></g>
<g data-step="2"><line class="mark" x1="220" y1="40" x2="220" y2="60"/></g>
<g data-step="3"><rect class="mark" x="60" y="64" width="140" height="28" rx="2"/><text class="mark" x="130" y="83" text-anchor="middle">name = "Ren"</text><rect class="mark" x="220" y="64" width="140" height="28" rx="2"/><text class="mark" x="290" y="83" text-anchor="middle">times = 2</text></g>
</svg>
```

Peek at the list the shell hands over.

```peek
python3 -c 'import sys; print(sys.argv)' Ren --times 2
```

## mistakes
- Forgetting type=int: args.times is then text, and range() refuses it.
- Writing parse_args(["Ren"]) in the real script: it ignores what you typed.
- Typing a flag with one dash: --times needs two.

## quiz
```quiz
q: What does the flag --times start with?
a: --
q: Which call reads the words typed after the script?
a: parse_args
q: Which flag prints the help page?
a: -h
```

## next
Next: regex, a pattern that finds text, when plain words are not enough.

## checked
- The Python Tutorial (Command-line Arguments), 3.15: https://docs.python.org/3.15/tutorial/stdlib.html#command-line-arguments
- The Python Standard Library (argparse), 3.15: https://docs.python.org/3.15/library/argparse.html
