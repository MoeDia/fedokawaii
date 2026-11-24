---
id: help-man-tldr
title: Ask the command itself
part: 1
minutes: 13
needs: [reading-errors]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which channel do error messages travel on?
a: stderr
```

## example
Most programs print their options with --help. The first line of that page says how to call the command:

```bash
echo "Kyoto" > plan.txt
wc --help | head -n 1
wc -l plan.txt
```
```output
Usage: wc [OPTION]... [FILE]...
1 plan.txt
```

## idea
Three places answer "what can this command do?", from the nearest to the most complete.

```term help
command --help: the options, straight from the program, a screen or two
```
```term man
man command: the full manual, every option, the files it reads, the exit codes
```
```term tldr
tldr command: three to five common examples, written for people in a hurry
```

man opens the manual in Neovim: / finds a word, n goes to the next match, q leaves. tldr is short and can be wrong for your case, so read the options it shows before you trust them.

The option -l in wc -l means lines: the manual says it, and so does the --help line. When you do not know an option, search for it, do not guess.

## exercise
Warm-up: Predict first. Type wc --help | head -n 1 and press [[Enter]]. Which word is the command, and which words show how to call it?

Real: Type cd ~/dojo/sh and press [[Enter]]. Type tldr grep and press [[Enter]]. Read its examples: none of them counts lines. The option -c does, as man grep says. Type grep -c Kyoto packing.txt and press [[Enter]]. The count is 0: why?

Stretch: Predict, then try. Type man wc and press [[Enter]], then /lines and [[Enter]]. Press n to see the next match, then q (it closes the manual). Which option of wc prints the number of lines, and which prints the number of words?

```hint
The first line of an --help page is the usage: the command, its options in [ ], and the files it takes.
```
```hint
grep -c counts matching lines. packing.txt holds passport and charger, not Kyoto, so the count is 0. Try grep -c passport packing.txt.
```

## check
```check
ask: Which command shows a short page of common examples for a command, written for people in a hurry?
answer: tldr
proof: grep -qw tldr lib/manifest.sh
```

## behind
A help page is written by the program's author, and it always matches the version you have installed. The man page is the same author's full manual, kept in sections: 1 for commands, 5 for file formats, 8 for system admin. tldr is a community summary of the common uses. It is short, and it is the place to start when the manual is too long for one question.

Most commands follow the same rules. --help shows the options, and --version the version.

```picture
<svg viewBox="0 0 440 70" role="img" aria-label="three help pages from the shortest to the fullest: tldr, --help, man">
<g data-step="1"><rect class="mark" x="8" y="18" width="110" height="34" rx="2"/><text class="mark" x="63" y="40" text-anchor="middle">tldr</text></g>
<g data-step="2"><rect class="line" x="126" y="18" width="150" height="34" rx="2"/><text class="ink" x="201" y="40" text-anchor="middle">--help</text></g>
<g data-step="3"><rect class="line" x="284" y="18" width="148" height="34" rx="2"/><text class="ink" x="358" y="40" text-anchor="middle">man</text></g>
</svg>
```

Peek at the first line of a help page.

```peek
wc --help | head -n 1
```

## mistakes
- Guessing an option from another command: -l means lines in wc, but a different thing in some other commands.
- Reading only tldr for a rare option: tldr shows common uses, the manual shows all of them.
- Staying in man: press q to leave, or the terminal waits for you.

## quiz
```quiz
q: Which command prints the full manual of a command?
a: man
q: Which option usually prints the options of a command?
a: --help
q: Which key leaves the man page?
a: q
```

## next
Next: bash loops, which repeat one command over a list of items.

## checked
- man-db manual, man(1), 2.13: https://man7.org/linux/man-pages/man1/man.1.html
- tldr pages client (not top tier, a community project with short pages; man holds the rest), 3.4.4: https://github.com/tldr-pages/tldr-python-client
- GNU coreutils manual, wc invocation, 9.11: https://www.gnu.org/software/coreutils/manual/html_node/wc-invocation.html
