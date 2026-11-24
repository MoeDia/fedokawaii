---
id: bash-if-test
title: If the test says yes
part: 2
minutes: 14
needs: [bash-exit-codes]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: What code does a command give when it worked?
a: 0
```

## example
[ is a command. It asks a question and gives 0 for yes, 1 for no. if reads that code:

```bash
echo "Kyoto" > trip.txt
n=3
if [ "$n" -gt 2 ]; then echo "big"; else echo "small"; fi
if [ -f trip.txt ]; then echo "trip.txt is a file"; fi
if [ -d trip.txt ]; then echo "folder"; else echo "not a folder"; fi
```
```output
big
trip.txt is a file
not a folder
```

## idea
An if runs its test. If the test gives 0, the part after then runs. If not, the part after else runs, when there is one. fi closes the if: it is if written backwards.

```term test
[ -f name ] is yes for a file; [ -d name ] is yes for a folder; [ a -gt b ] is yes when a is bigger
```
```term test-text
[ a = b ] is yes when the two texts match, and [ a -eq b ] when the numbers are equal
```

Spaces are part of the syntax. [ -f trip.txt ] works; [-f trip.txt] does not. Put "$n" in quotes, so an empty value or a name with a space does not break the test.

## exercise
Warm-up: Predict first. Type [ 2 -gt 5 ] and press [[Enter]], then echo $? and [[Enter]]. Why does the answer say 1, and why does nothing else print?

Real: Type cd ~/dojo/sh and press [[Enter]]. Type nvim packing-check.sh and press [[Enter]], then i. Write six lines. The first is the shebang, #!/usr/bin/env bash. Then: if [ -f packing.txt ]; then, echo "packing list found", else, echo "no packing list", and fi. Press [[Esc]], type :wq and press [[Enter]]. Type chmod +x packing-check.sh and press [[Enter]], then ./packing-check.sh and [[Enter]].

Stretch: Predict, then try. Change -f to -d in the script and run it again. What does it print now? Put -f back. Now explain it in your own words: type nvim ~/notes/explain-if.md and press [[Enter]], then i. Write how an if decides which part runs. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
[ 2 -gt 5 ] asks whether 2 is bigger than 5. The answer is no, so the command gives 1. $? shows that 1.
```
```hint
packing.txt is a file, so -f says yes and the first echo runs. With -d the test asks whether it is a folder: it is not, so the else runs. Your note says: the test is a command that gives 0 or 1; 0 runs the then part, else the else part; -f and -d ask about a file or folder; fi closes the if.
```

## check
```check
run: ./packing-check.sh
in: sh
expect: packing list found
```

## answer
The script from the exercise. A test in if decides which branch runs, and the else is the other branch.

```file packing-check.sh
#!/usr/bin/env bash
if [ -f packing.txt ]; then
  echo "packing list found"
else
  echo "no packing list"
fi
```
```do
chmod +x packing-check.sh
```

## behind
A test is a command with a yes or no answer, and if is the command that reads it. The bracket is not special syntax for bash: it is a program named [ that must end with ], which is why its spaces matter. Numbers are compared with words such as -gt and -lt. = compares text, so "10" = "9" is false. A numeric test on 10 and 9 says 10 is bigger.

```picture
<svg viewBox="0 0 440 110" role="img" aria-label="a test gives 0 and the then branch runs; it gives 1 and the else branch runs">
<g data-step="1"><rect class="line" x="8" y="36" width="112" height="38" rx="2"/><text class="ink" x="64" y="60" text-anchor="middle">[ -f x ]</text></g>
<g data-step="2"><path class="line" d="M120 46 H152 V26 H184" fill="none"/><rect class="mark" x="184" y="10" width="232" height="32" rx="2"/><text class="mark" x="300" y="31" text-anchor="middle">0: the then part runs</text></g>
<g data-step="3"><path class="line" d="M120 66 H152 V84 H184" fill="none"/><rect class="line" x="184" y="68" width="232" height="32" rx="2"/><text class="ink" x="300" y="89" text-anchor="middle">1: the else part runs</text></g>
</svg>
```

Peek at the code a test leaves.

```peek
[ -f packing.txt ]; echo "code $?"
```

## mistakes
- Writing [-f file]: without the space after [, bash looks for a command named [-f and says command not found.
- Using = for numbers: "10" = "9" is false as text. Use -gt for numbers.
- Forgetting fi: bash waits for it and the prompt shows a > sign.

## quiz
```quiz
q: Which test asks whether a name is a folder?
a: -d
q: Which test compares two numbers, is the first bigger?
a: -gt
q: Which word closes an if?
a: fi
```

## next
Next: bash loops, which repeat a command for each item in a list.

## checked
- Bash Reference Manual, conditional constructs, 5.3: https://www.gnu.org/software/bash/manual/html_node/Conditional-Constructs.html
- Bash Reference Manual, bash conditional expressions, 5.3: https://www.gnu.org/software/bash/manual/html_node/Bash-Conditional-Expressions.html
- The fedokawaii Guide, Learn, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
