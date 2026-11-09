---
id: bash-loops
title: Do it for each one
part: 2
minutes: 14
needs: [bash-if-test]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which word closes an if?
a: fi
```

## example
for takes a name and a list. The commands between do and done run once for each item, with the name set to that item:

```bash
for city in Kyoto Osaka Nara
do
  echo "visit $city"
done
echo "Kyoto" > trip.txt
for f in *.txt
do
  echo "found $f"
done
```
```output
visit Kyoto
visit Osaka
visit Nara
found trip.txt
```

## idea
for name in list; do ... done. The list can be words you type, or *.txt, which bash fills with every matching file in the folder. The * is a pattern, not a name: bash looks at the folder and writes each match in.

```term loop
lines that run again and again: once for each value (for), or while a condition holds (while)
```
```term loop-glob
for f in *.txt: f is each file whose name ends in .txt, one run each
```

A loop does not stop by itself. It ends when the list has no more items. If the list is empty, the body never runs.

## exercise
Warm-up: Predict first. Type for n in 1 2 3; do echo "run $n"; done and press [[Enter]]. How many lines print, and what is the last one?

Real: Type cd ~/dojo/sh and press [[Enter]]. Type nvim loop-pack.sh and press [[Enter]], then i. Write two lines. The first is the shebang, #!/usr/bin/env bash. The second is the loop: for item in passport charger umbrella; do grep -q "$item" packing.txt && echo "$item: packed" || echo "$item: missing"; done. Press [[Esc]], type :wq and press [[Enter]]. Type chmod +x loop-pack.sh and press [[Enter]], then ./loop-pack.sh and [[Enter]].

Stretch: Predict, then try. Add a fourth item, sandwich, to the list and run the script again. Which line does it add, and why does the loop not need any change?

```hint
Three runs: each one prints a line. The last line is run 3, the number 3.
```
```hint
grep -q prints nothing; its code decides which echo runs. passport and charger are in packing.txt, umbrella is not.
```

## check
```check
run: ./loop-pack.sh
in: sh
expect: passport: packed
expect: charger: packed
expect: umbrella: missing
```

## answer
The script from the exercise, with the loop written out.

```file loop-pack.sh
#!/usr/bin/env bash
for item in passport charger umbrella; do grep -q "$item" packing.txt && echo "$item: packed" || echo "$item: missing"; done
```
```do
chmod +x loop-pack.sh
```

## behind
bash reads the whole loop first, then runs the body for each item in order. The name is set before each run, so $item means the item of that run. The body can be any command, even an if. A loop plus a test is the usual way to go through a list of files, one by one.

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="a loop takes one item at a time from the list and runs its body for each">
<g data-step="1"><rect class="line" x="8" y="24" width="96" height="32" rx="2"/><text class="ink" x="56" y="45" text-anchor="middle">passport</text></g>
<g data-step="2"><rect class="line" x="124" y="24" width="96" height="32" rx="2"/><text class="ink" x="172" y="45" text-anchor="middle">charger</text></g>
<g data-step="3"><rect class="mark" x="240" y="24" width="96" height="32" rx="2"/><text class="mark" x="288" y="45" text-anchor="middle">umbrella</text></g>
<g data-step="4"><rect class="line" x="356" y="24" width="76" height="32" rx="2"/><text class="ink" x="394" y="45" text-anchor="middle">done</text></g>
</svg>
```

Peek at the loop over two items.

```peek
for item in passport charger; do echo "run $item"; done
```

Quote the name when it can hold a space: "$f" passes one file even if its name has a space in it.

## mistakes
- Forgetting done: bash waits for it, and the prompt shows a > sign.
- Writing $item before the loop: the name is set by the for line only.
- Expecting *.txt to stay a pattern: bash replaces it with the matching files. With no match at all, it keeps the pattern as the word *.txt.

## quiz
```quiz
q: Which word ends the body of a loop?
a: done
q: How many times does for x in a b c run its body?
a: 3
q: Which sign in *.txt matches any name?
a: *
```

## next
Next: history and [[Ctrl]]+[[R]], which bring back a command you already typed.

## checked
- Bash Reference Manual, looping constructs, 5.3: https://www.gnu.org/software/bash/manual/html_node/Looping-Constructs.html
- Bash Reference Manual, filename expansion, 5.3: https://www.gnu.org/software/bash/manual/html_node/Filename-Expansion.html
- The fedokawaii Guide, Learn, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
