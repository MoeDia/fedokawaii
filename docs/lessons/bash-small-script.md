---
id: bash-small-script
title: A small script that finds things
part: 2
minutes: 14
needs: [bash-functions-args]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which name holds a function's second argument?
a: $2
```

## example
ripgrep counts the files that hold a word. A script can keep that answer in a name:

```bash
printf 'red\nblue\n' > a.txt
printf 'red\n' > b.txt
n=$(rg -l --sort path red . | wc -l)
echo "red is in $n files"
```
```output
red is in 2 files
```

## idea
rg searches inside files, and fd finds files by name. fzf lets you pick one line out of many, with the keyboard. They are small tools that do one job each. A script joins them with the pipes you know.

```term command substitution
$(command): bash runs the command and writes what it printed in its place
```

The $( ) in the example runs the whole pipe, and n gets its answer. A script can then use n like any name, in an echo or in an if.

## exercise
Warm-up: Predict first. In the example, which word changes if you search for blue instead of red, and what does the count become? The second hint tells.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/sh and press [[Enter]]. Type nvim seek.sh and press [[Enter]], then i. Write four lines. The shebang, #!/usr/bin/env bash. Then word=$1. Then n=$(rg -c "$word" packing.txt). Then echo "$word: $n". Press [[Esc]], type :wq and press [[Enter]]. Type chmod +x seek.sh and press [[Enter]], then ./seek.sh passport and [[Enter]]. Which line prints?

Stretch: Run ./seek.sh charger, then ./seek.sh umbrella. The second shows an empty count: rg prints nothing when a word is missing. Change the third line to n=$(rg -c "$word" packing.txt || echo 0) and run umbrella again. What does it print now, and why does the echo 0 only run when rg finds nothing? Now explain it in your own words: type nvim ~/notes/explain-seek.md and press [[Enter]], then i. Write how seek.sh works, line by line. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
$1 is the word you type after the script's name. rg -c counts the lines that hold it.
```
```hint
Blue is in one file, so the count is 1. ./seek.sh passport prints "passport: 1". After the change umbrella prints "umbrella: 0": rg ends with exit code 1 when nothing matches, and || runs its right side only after a failure. Your note says: $1 is the word you type; $( ) keeps what rg -c prints in n; with no match rg prints nothing and gives 1, so || echo 0 fills in; echo shows both.
```

## check
```check
run: ./seek.sh passport
in: sh
expect: passport: 1
```

## answer
The script from the exercise.

```file seek.sh
#!/usr/bin/env bash
word=$1
n=$(rg -c "$word" packing.txt || echo 0)
echo "$word: $n"
```
```do
chmod +x seek.sh
```

## behind
bash starts rg, collects everything it prints into a name, and goes on. The exit code of the command is kept too: inside $( ), that is what || looks at. One script, three tools, no new language.

```picture
<svg viewBox="0 0 456 80" role="img" aria-label="rg finds the word, the script keeps the answer in n, echo shows it">
<g data-step="1"><rect class="line" x="8" y="24" width="136" height="32" rx="2"/><text class="ink" x="76" y="45" text-anchor="middle">rg -c word file</text></g>
<g data-step="2"><path class="line" d="M144 40 H176" fill="none"/><rect class="mark" x="176" y="24" width="96" height="32" rx="2"/><text class="mark" x="224" y="45" text-anchor="middle">n = 1</text></g>
<g data-step="3"><path class="line" d="M272 40 H304" fill="none"/><rect class="line" x="304" y="24" width="144" height="32" rx="2"/><text class="ink" x="376" y="45" text-anchor="middle">echo "word: 1"</text></g>
</svg>
```

Peek at fd listing the files whose names end in .sh.

```peek
fd -e sh . ~/dojo/sh
```

## mistakes
- Spaces around the = in n = $(...): bash then runs a command called n.
- Forgetting the quotes in "$word": a word with a space breaks the search.
- Expecting rg to print 0: with no match it prints nothing and ends with code 1.

## quiz
```quiz
q: Which tool finds files by their name?
a: fd
q: Which tool searches inside files?
a: rg
q: Which sign pair keeps what a command printed?
a: $()
```

## next
Next: Lua, the language Neovim speaks, starting with values and nil.

## checked
- ripgrep GUIDE, 15: https://github.com/BurntSushi/ripgrep/blob/master/GUIDE.md
- fd README, 10: https://github.com/sharkdp/fd
- Bash Reference Manual, command substitution, 5.3: https://www.gnu.org/software/bash/manual/html_node/Command-Substitution.html
