---
id: proj-packcheck
title: Week 3 project: the packing report
part: 2
minutes: 15
needs: [bash-pipes-redirects]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which sign gives the left command's answer to the right command as input?
a: |
```

## example
A loop asks one question about each word, and an if answers it:

```bash
echo "passport" > list.txt
for item in passport umbrella
do
  if grep -q "$item" list.txt; then echo "$item: yes"; else echo "$item: no"; fi
done
```
```output
passport: yes
umbrella: no
```

## idea
Today there is nothing new. You build one small script from the week: a shebang, a loop, an if, a test by exit code, and a pipe.

The script reads your packing list and prints one line for each thing you need: packed or missing. Then, at the prompt, a pipe counts the missing ones.

Never type the whole script, then run it. Build it in three pieces and run after each one.

1. The loop: one line for each item.
2. The if inside it: packed when grep -q finds the item in packing.txt, missing when not.
3. The pipe: at the prompt, ./report.sh | grep missing shows only the missing lines.

## exercise
Warm-up: Predict first. What does grep -q umbrella packing.txt print on the screen? Check it, then type echo $? and press [[Enter]].

Real: Type cd ~/dojo/sh and press [[Enter]]. Type nvim report.sh and press [[Enter]], then i.

Piece 1: Write the shebang, #!/usr/bin/env bash. Then for item in passport charger umbrella, do on the next line, echo "$item" in the middle, and done. Press [[Esc]], type :wq and press [[Enter]]. Type chmod +x report.sh and press [[Enter]], then ./report.sh and [[Enter]]: three names print.

Piece 2: Type nvim report.sh and press [[Enter]]. Replace the echo line with an if: if grep -q "$item" packing.txt; then, then echo "$item: packed", else, echo "$item: missing", and fi. Save and run it.

Piece 3: Type ./report.sh | grep missing and press [[Enter]]. Type ./report.sh > report.txt and press [[Enter]], then wc -l < report.txt and [[Enter]].

Stretch: Predict first. Add sandwich to the list. How does the output of ./report.sh | grep missing change? Run it to see.

```hint
The loop body sits between do and done. The if inside it needs its own fi, before done.
```
```hint
grep -q prints nothing, and gives 1 when the word is not found. packing.txt holds passport and charger, so umbrella is missing. With sandwich added, the pipe shows two lines.
```

## check
```check
run: ./report.sh
in: sh
expect: passport: packed
expect: charger: packed
expect: umbrella: missing
```

## answer
After piece 1 the script only echoed each name. Piece 2 put the if around that line.

```file report.sh
#!/usr/bin/env bash
for item in passport charger umbrella
do
  if grep -q "$item" packing.txt; then
    echo "$item: packed"
  else
    echo "$item: missing"
  fi
done
```
```do
chmod +x report.sh
```

## behind
Four ideas from the week work together. The loop gives one name at a time. The if reads grep's exit code, 0 for found and 1 for not found. The script prints plain lines, so any other command can read them through a pipe. A script that prints simple lines can join in with other programs, which is the way of the shell.

```picture
<svg viewBox="0 0 472 100" role="img" aria-label="a loop feeds each item to an if; the lines go through a pipe to grep">
<g data-step="1"><rect class="line" x="8" y="30" width="112" height="40" rx="2"/><text class="ink" x="64" y="55" text-anchor="middle">for item</text></g>
<g data-step="2"><path class="line" d="M120 50 H152" fill="none"/><rect class="line" x="152" y="30" width="136" height="40" rx="2"/><text class="ink" x="220" y="55" text-anchor="middle">if grep -q</text></g>
<g data-step="3"><path class="line" d="M288 50 H320" fill="none"/><text class="mark" x="304" y="44" text-anchor="middle">|</text><rect class="mark" x="320" y="30" width="144" height="40" rx="2"/><text class="mark" x="392" y="55" text-anchor="middle">grep missing</text></g>
</svg>
```

Peek at the count of missing items.

```peek
cd ~/dojo/sh && ./report.sh | grep -c missing
```

## mistakes
- Forgetting fi before done: bash waits for more and prints a syntax error.
- Writing [grep -q ...]: grep is a command, so the if takes it with no brackets.
- Putting the quotes away: "$item" keeps a name with a space in one piece.

## quiz
```quiz
q: Which word closes an if?
a: fi
q: Which exit code does grep -q give when the word is not found?
a: 1
q: Which sign gives a script's lines to grep?
a: |
```

## next
Next: functions and arguments, which make a script do one job with any input.

## checked
- Bash Reference Manual, looping and conditional constructs, 5.3: https://www.gnu.org/software/bash/manual/html_node/Looping-Constructs.html
- Bash Reference Manual, pipelines, 5.3: https://www.gnu.org/software/bash/manual/html_node/Pipelines.html
