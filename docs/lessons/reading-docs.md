---
id: reading-docs
title: Reading documentation without fear
part: 2
minutes: 15
needs: [security-basics-2]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Which permission bits keep a file of keys readable by you alone?
a: 600
```

## example
The first lines of a tool's help: the whole grammar of the command, before a single option is explained.

```bash
python3 -m json.tool --help | head -n 4
```
```output
usage: python3 -m json.tool [-h] [--sort-keys] [--no-ensure-ascii]
                            [--json-lines] [--indent INDENT | --tab |
                            --no-indent | --compact]
                            [infile] [outfile]
```

## idea
Documentation is made to be searched, not read from the top. Read the first lines, then jump to the one word you need.

```term synopsis
the usage lines at the top of a help or man page: every way the command can be written
```

Its grammar is small. Square brackets hold what you may leave out. A bar | between options means one of them, never two. A word in capitals, INDENT, is a value you supply. In the example, all is optional, and --indent, --tab, --no-indent and --compact exclude each other.

Below the synopsis comes the list of options, one line each. Do not read it: search it. Think of the word the line must contain, such as sort or space, and let grep find it.

Python documents itself the same way. python3 -m pydoc NAME shows the page for NAME, such as str.split. Its third line holds the signature.

```term signature
a function's name and parameters, each default after =: split(self, /, sep=None, maxsplit=-1)
```

A / means the parameters before it are given by position only, never by name.

## exercise
Warm-up: Predict first, from the example alone. Can --indent 2 and --compact go in one command? Press [[Super+Return]]: a terminal opens. Type mkdir -p ~/dojo/docs and press [[Enter]], then cd ~/dojo/docs and [[Enter]]. Type printf '{"b": 1, "a": 2}\n' > a.json and press [[Enter]]. Type python3 -m json.tool --indent 2 --compact a.json and press [[Enter]], and read the last line.

Real: You want the keys in order and no spaces at all. Type python3 -m json.tool --help | grep sort and press [[Enter]]: two lines, the usage line and --sort-keys. Spaces may be named otherwise. Type python3 -m json.tool --help | grep space and press [[Enter]]: three lines; the last is --compact, suppress all whitespace separation. Type python3 -m json.tool --sort-keys --compact a.json and press [[Enter]]: {"a":2,"b":1}. Now Python's own pages. Type python3 -m pydoc str.split and press [[Enter]]: the page opens in nvim, as man pages do here. Read the line that starts str.split =: what is maxsplit if you leave it out? Type q to leave.

Stretch: Find it in the docs alone. Which sort option orders sizes like 2K and 1G correctly? Use only sort --help and grep. The option and its text sit on two lines. Think first: which word do you search for? And how do you see the line above it? Type man grep and press [[Enter]], then /before-context and [[Enter]]: that option. Type q to leave.

```hint
In the warm-up, look at the bar between --indent INDENT and --compact. In the stretch, such sizes are called human-readable. For the line above a match, the grep page's option list has a word for before.
```
```hint
The warm-up: no; python3 says argument --compact: not allowed with argument --indent. maxsplit is -1: no limit. The stretch: sort --help | grep -B 1 human shows -h, --human-numeric-sort. du -h . | sort -h lists the sizes in order.
```

## check
```check
run: python3 -m json.tool --sort-keys --compact a.json
in: docs
expect: {"a":2,"b":1}
```

## answer
The help names --sort-keys and --compact; together they print the keys in order with no spaces.

```do
printf '{"b": 1, "a": 2}\n' > a.json
```

## behind
The usage line of json.tool is not written by hand. The tool lists its options in code with Python's argparse, and argparse prints the usage and option lines from that list. --compact and --indent are in one group of options that exclude each other, so argparse draws the bars and refuses the pair. pydoc works alike: it reads the function's signature and its docstring. A docstring is the text a function carries about itself; in Python code, the string right under def. The usage line cannot drift away from the program, because the program makes it.

```picture
<svg viewBox="0 0 400 104" role="img" aria-label="json.tool's options, written in code, become the usage line; the group of options that exclude each other becomes the bars">
<g data-step="1"><text class="soft" x="8" y="20">options in code</text><text class="ink" x="160" y="20">--indent, --compact</text></g>
<g data-step="2"><text class="soft" x="8" y="48">one group, one choice</text><path class="mark" d="M184 43 H200"/></g>
<g data-step="3"><text class="mark" x="208" y="48">[--indent INDENT | --compact]</text><text class="soft" x="8" y="76">argparse writes the usage line</text><text class="soft" x="8" y="100">the help comes from the program itself</text></g>
</svg>
```

Peek: a two-option tool written with argparse, and the usage it prints for itself.

```peek
python3 -c 'import argparse; p = argparse.ArgumentParser(prog="tool"); g = p.add_mutually_exclusive_group(); g.add_argument("--loud", action="store_true"); g.add_argument("--quiet", action="store_true"); p.print_usage()'
```

## mistakes
- Reading the whole page from the top: search for the word instead.
- Two options from one [ a | b ] group: the tool refuses them.
- Trusting a forum answer over the --help of the version you have: options change between versions.

## quiz
```quiz
q: In a synopsis, what does the bar | between two options mean?
a: one of them
q: Which command shows Python's own page for str.split?
a: python3 -m pydoc str.split
q: Which grep option shows one line before each match?
a: -B 1
```

## next
Next: SQL, a database and a first question to it.

## checked
- The Python Standard Library (json.tool, command line interface), 3.15: https://docs.python.org/3.15/library/json.html#module-json.tool
- The Python Standard Library (argparse, mutual exclusion), 3.15: https://docs.python.org/3.15/library/argparse.html#mutual-exclusion
- The Python Standard Library (pydoc), 3.15: https://docs.python.org/3.15/library/pydoc.html
- GNU grep manual (context line control), 3.12: https://www.gnu.org/software/grep/manual/grep.html#Context-Line-Control
- GNU coreutils manual (sort invocation), 9.12: https://www.gnu.org/software/coreutils/manual/html_node/sort-invocation.html
