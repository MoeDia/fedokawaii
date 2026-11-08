---
id: bash-exit-codes
title: Every command answers with a number
part: 2
minutes: 14
needs: [bash-variables-quotes]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which quotes let bash expand $book?
a: double
```

## example
grep looks for a word in a file. It prints nothing here, as -q keeps it quiet, but it still answers:

```bash
echo "Kyoto Osaka Nara" > trip.txt
grep -q Kyoto trip.txt
echo "Kyoto: $?"
grep -q Sapporo trip.txt
echo "Sapporo: $?"
grep -q Nara trip.txt && echo "Nara is in the plan"
grep -q Hakone trip.txt || echo "Hakone is not"
```
```output
Kyoto: 0
Sapporo: 1
Nara is in the plan
Hakone is not
```

## idea
Every command ends with a whole number, its answer to bash. 0 means it worked. Any other number means it did not.

```term exit code
the number a command ends with: 0 when it worked, 1 to 255 when it did not
```

$? holds the exit code of the command just before. Read it at once: the next command, even an echo, replaces it.

Each program says what its numbers mean. grep gives 0 when it found a line, 1 when it found none, and 2 on an error, such as a missing file.

Two signs act on the code. A && B runs B only if A gave 0. A || B runs B only if A did not give 0.

A script ends with the code of its last command. exit 1 ends it at once, with the code 1.

## exercise
Warm-up: Predict first. Press [[Super+Return]] and type false, then [[Enter]]. What does the prompt show now? Type echo $? and press [[Enter]]. Then type echo $? and [[Enter]] again: why is it 0 this time?

Real: Type cd ~/dojo/sh and press [[Enter]]. Type nvim packing.txt and press [[Enter]], then i. Write two lines, passport and charger, then press [[Esc]], type :wq and press [[Enter]]. Type nvim packed.sh and press [[Enter]], then i. Write five lines: the shebang; item="passport"; grep -q "$item" packing.txt && echo "$item: packed" && exit 0; echo "$item: missing"; and exit 1. Press [[Esc]], type :wq and press [[Enter]]. Type chmod +x packed.sh and press [[Enter]]. Type ./packed.sh and press [[Enter]], then echo $? and [[Enter]].

Stretch: Predict, then try. Type nvim packed.sh and press [[Enter]]. Move to line 2 with [[Up]] or [[Down]], then press i. With the arrow keys and [[Backspace]], change passport to umbrella. Press [[Esc]], type :wq and press [[Enter]]. What will ./packed.sh print, and what will echo $? say? Put passport back when you are done.

```hint
false is a command that does nothing and fails. The first echo $? shows its code; the second shows the first echo's.
```
```hint
The prompt shows 1, in red. With umbrella, grep finds no line and gives 1, so && skips the rest: the script prints umbrella: missing, and $? is 1.
```

## check
```check
run: ./packed.sh; echo "code $?"
in: sh
expect: passport: packed
expect: code 0
```

## answer
A list of two things, then a script that looks for one of them and answers with its code.

```file packing.txt
passport
charger
```
```file packed.sh
#!/usr/bin/env bash
item="passport"
grep -q "$item" packing.txt && echo "$item: packed" && exit 0
echo "$item: missing"
exit 1
```
```do
chmod +x packed.sh
```

## behind
When a program ends, it hands Linux one number, and Linux passes it to the program that started it: here bash. bash keeps it in $? until the next command ends. This prompt reads it too: after a failure it shows the code in red. The desktop's scripts lean on codes all the time: a bar tile asks a program a question and acts on its answer.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="grep ends with a code; 0 lets the command after &amp;&amp; run, 1 lets the one after || run">
<g data-step="1"><rect class="line" x="8" y="44" width="104" height="32" rx="2"/><text class="ink" x="60" y="65" text-anchor="middle">grep -q</text></g>
<g data-step="2"><path class="line" d="M112 52 H152 V36 H176" fill="none"/><rect class="mark" x="176" y="20" width="40" height="32" rx="2"/><text class="mark" x="196" y="41" text-anchor="middle">0</text><line class="line" x1="216" y1="36" x2="240" y2="36"/><text class="ink" x="248" y="41">&amp;&amp; runs</text></g>
<g data-step="3"><path class="line" d="M112 68 H152 V84 H176" fill="none"/><rect class="mark" x="176" y="68" width="40" height="32" rx="2"/><text class="mark" x="196" y="89" text-anchor="middle">1</text><line class="line" x1="216" y1="84" x2="240" y2="84"/><text class="ink" x="248" y="89">|| runs</text></g>
</svg>
```

Peek at three codes, one after another; before the third, grep says what is wrong:

```peek
true; echo $?; false; echo $?; grep -q x /nothing-here; echo $?
```

## mistakes
- Reading $? after another command: it holds that command's code now, not the one you meant.
- Reading 0 as a failure: in bash, 0 is the one code that means it worked.
- Forgetting exit 1 at the end: the script ends with echo's code, 0, even though the item is missing.

## quiz
```quiz
q: Which exit code means a command worked?
a: 0
q: Which variable holds the last command's exit code?
a: $?
q: In A || B, when does B run?
a: when A fails
```

## next
Next: test and if, which read a code and choose what to do.

## checked
- Bash Reference Manual, exit status, 5.3: https://www.gnu.org/software/bash/manual/html_node/Exit-Status.html
- Bash Reference Manual, lists of commands, 5.3: https://www.gnu.org/software/bash/manual/html_node/Lists.html
- Bash Reference Manual, special parameters, 5.3: https://www.gnu.org/software/bash/manual/html_node/Special-Parameters.html
- GNU grep manual, exit status, 3.12: https://www.gnu.org/software/grep/manual/html_node/Exit-Status.html
