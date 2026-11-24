---
id: bash-variables-quotes
title: Names for values, quotes that keep them whole
part: 2
minutes: 14
needs: [bash-first-script]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which command gives a file its execute permission?
a: chmod +x
```

## example
Two names, two kinds of quotes, and one surprise from a space. Run as a script in an empty folder, it prints:

```bash
book="Kokoro"
author='Natsume Soseki'
echo "$author wrote $book"
echo 'Single quotes keep $book as it is'
title="Norwegian Wood"
touch $title
ls -1
```
```output
Natsume Soseki wrote Kokoro
Single quotes keep $book as it is
Norwegian
Wood
```

## idea
A variable in bash works as in Python: book="Kokoro" puts the value into the name. There is no space on either side of the =.

```term expansion
bash putting a variable's value where its name stands with a $ in front: $book becomes Kokoro
```

Inside double quotes, bash still expands $book. Inside single quotes, nothing is expanded: every character stays as you typed it.

Without quotes, bash expands $title and then cuts the result at every space. So touch $title got two words, Norwegian and Wood, and made two files.

```term word splitting
bash cutting an unquoted value at each space, tab or new line, so it becomes several words
```

Inside double quotes, the value stays one word. touch "$title" makes one file, named Norwegian Wood. So the habit is simple: write "$name", in double quotes, every time.

## exercise
Warm-up: Predict first. With city="Kyoto", what does echo 'I am in $city' print? And echo "I am in $city"? Press [[Super+Return]], type city="Kyoto" and press [[Enter]], then try both.

Real: Type cd ~/dojo/sh and press [[Enter]]. Type nvim shelf.sh and press [[Enter]], then i. Write five lines: the shebang; title="Norwegian Wood"; author="Haruki Murakami"; touch "$title.txt"; and echo "$author wrote $title". Press [[Esc]], type :wq and press [[Enter]]. Type chmod +x shelf.sh and press [[Enter]], then run ./shelf.sh. Type ls and press [[Enter]]: beside hello.sh and shelf.sh, one new file, shown as 'Norwegian Wood.txt'. ls adds the quotes to show the space is part of one name.

Stretch: Find the bug. A friend wrote title = "Kafka on the Shore" and bash said title: command not found. Why? Type the friend's line at the prompt and read the error, then type it fixed and run echo "$title". Now explain it in your own words: type nvim ~/notes/explain-quotes.md and press [[Enter]], then i. Write what no quotes, double quotes and single quotes each do to $title. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
In single quotes the $ is only a character. Look at both sides of the friend's =.
```
```hint
The warm-up prints I am in $city, then I am in Kyoto. With spaces around the =, bash reads title as a command and = as its first word: write title="Kafka on the Shore". Your note says: no quotes, bash expands then splits at spaces; double quotes expand and keep one word; single quotes keep every character; so write "$name".
```

## check
```check
run: ./shelf.sh && ls "Norwegian Wood.txt"
in: sh
expect: Haruki Murakami wrote Norwegian Wood
expect: Norwegian Wood.txt
```

## answer
Two variables, one quoted touch, one echo, then the execute permission.

```file shelf.sh
#!/usr/bin/env bash
title="Norwegian Wood"
author="Haruki Murakami"
touch "$title.txt"
echo "$author wrote $title"
```
```do
chmod +x shelf.sh
```

## behind
bash reads each line in steps. First it splits the line into words at the spaces, keeping quoted parts whole. Then it expands every $name. Then it splits the unquoted results again. Only then does it start the command, with the words it is left with. touch never sees your quotes: it only gets one word, or two.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="touch $title gives touch two words, touch with double quotes gives it one">
<g data-step="1"><rect class="line" x="8" y="20" width="136" height="32" rx="2"/><text class="ink" x="76" y="41" text-anchor="middle">touch $title</text><line class="line" x1="144" y1="36" x2="160" y2="36"/><rect class="mark" x="160" y="20" width="104" height="32" rx="2"/><text class="mark" x="212" y="41" text-anchor="middle">Norwegian</text><rect class="mark" x="272" y="20" width="64" height="32" rx="2"/><text class="mark" x="304" y="41" text-anchor="middle">Wood</text></g>
<g data-step="2"><rect class="line" x="8" y="68" width="136" height="32" rx="2"/><text class="ink" x="76" y="89" text-anchor="middle">touch "$title"</text><line class="line" x1="144" y1="84" x2="160" y2="84"/><rect class="mark" x="160" y="68" width="176" height="32" rx="2"/><text class="mark" x="248" y="89" text-anchor="middle">Norwegian Wood</text></g>
</svg>
```

Peek at the words a command really gets, one per line:

```peek
title="Norwegian Wood"; printf '[%s]\n' $title "$title"
```

## mistakes
- Spaces around the =: bash runs the name as a command.
- Single quotes around a variable: '$book' prints $book, not its value.
- A variable with no quotes: a space inside the value splits it into words.

## quiz
```quiz
q: Which quotes let bash expand $book?
a: double
q: How many files does touch $title make when title="Norwegian Wood"?
a: 2
q: What does bash run when you type name = "Kokoro"?
a: name
```

## next
Next: every command answers with an exit code, and bash can act on it.

## checked
- Bash Reference Manual, shell parameters, 5.3: https://www.gnu.org/software/bash/manual/html_node/Shell-Parameters.html
- Bash Reference Manual, quoting, 5.3: https://www.gnu.org/software/bash/manual/html_node/Quoting.html
- Bash Reference Manual, word splitting, 5.3: https://www.gnu.org/software/bash/manual/html_node/Word-Splitting.html
- Bash Reference Manual, shell expansions, 5.3: https://www.gnu.org/software/bash/manual/html_node/Shell-Expansions.html
