---
id: bash-pipes-redirects
title: Pass the answer along
part: 2
minutes: 14
needs: [bash-loops, copy-move-remove]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which sign sends a command's answer into a file, replacing what it held?
a: >
```

## example
A pipe | takes what the left command prints and gives it to the right one as input. >> adds to a file instead of replacing it:

```bash
echo "Kyoto" > trip.txt
echo "Osaka" >> trip.txt
sort trip.txt | head -n 1
wc -l < trip.txt
```
```output
Kyoto
2
```

## idea
Each program reads from one place and writes to another. By default: input from the keyboard, output to the screen. Signs change the places.

```term pipe
a | b: what a prints becomes what b reads
```
```term pipe-file
a > f: a's answer goes into the file f, replacing its old contents
```
```term pipe-append
a >> f: a's answer is added to the end of f; a < f: a reads from f
```

A pipe chains programs into a line. sort sorts, and head -n 1 keeps the first line of what it gets. The line therefore shows the first name in alphabetical order.

## exercise
Warm-up: Predict first. Type echo "one" > dojo-test.txt, then echo "two" >> dojo-test.txt, then cat dojo-test.txt. What lines show? Then type echo "three" > dojo-test.txt and cat dojo-test.txt again: what has changed, and why? Then type rm dojo-test.txt and press [[Enter]].

Real: Type cd ~/dojo/sh and press [[Enter]]. Type nvim pipe-count.sh and press [[Enter]], then i. Write three lines: the shebang #!/usr/bin/env bash; sort packing.txt | head -n 1 > first.txt; cat first.txt. Add a fourth line: wc -l < packing.txt. Press [[Esc]], type :wq and press [[Enter]]. Type chmod +x pipe-count.sh and press [[Enter]], then ./pipe-count.sh and [[Enter]].

Stretch: Predict, then try. Change head -n 1 to tail -n 1 in the script and run it again. Which name does the script print now, and is first.txt still the first line only? Put head back. Now explain it in your own words: type nvim ~/notes/explain-pipes.md and press [[Enter]], then i. Write what |, > and >> each do. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
Each echo overwrites with > the first time, and adds with >> the second. The third echo with > throws away both lines, so only three remains.
```
```hint
packing.txt holds passport and charger. Sorted, charger comes first. tail -n 1 keeps the last line instead, which is passport, and first.txt now holds it, as > replaced the old line. Your note says: | gives one command's answer to the next; > replaces a file; >> adds to its end; < reads from a file; errors skip the pipe.
```

## check
```check
run: ./pipe-count.sh
in: sh
expect: charger
expect: 2
```

## answer
The script from the exercise, with each line joined to the next by a pipe or a file.

```file pipe-count.sh
#!/usr/bin/env bash
sort packing.txt | head -n 1 > first.txt
cat first.txt
wc -l < packing.txt
```
```do
chmod +x pipe-count.sh
```

## behind
The shell sets up the places before a program starts. It opens the file for > or >>, and it connects the two programs of a pipe with a channel in memory. The programs never know. sort just reads stdin and writes stdout, so the same sort works at the keyboard, in a file or in a pipe. Errors use a third place of their own, stderr, which is why a pipe still shows them.

The rule that trips people up: > is done before the program starts, so sort packing.txt > packing.txt empties the file before sort reads it.

```picture
<svg viewBox="0 0 472 100" role="img" aria-label="sort feeds head through a pipe; head writes its line into the file first.txt">
<g data-step="1"><rect class="line" x="8" y="30" width="144" height="40" rx="2"/><text class="ink" x="80" y="55" text-anchor="middle">sort packing.txt</text></g>
<g data-step="2"><path class="line" d="M152 50 H184" fill="none"/><text class="mark" x="168" y="44" text-anchor="middle">|</text></g>
<g data-step="3"><rect class="line" x="184" y="30" width="112" height="40" rx="2"/><text class="ink" x="240" y="55" text-anchor="middle">head -n 1</text></g>
<g data-step="4"><path class="line" d="M296 50 H328" fill="none"/><text class="mark" x="312" y="44" text-anchor="middle">&gt;</text></g>
<g data-step="5"><rect class="mark" x="328" y="30" width="136" height="40" rx="2"/><text class="mark" x="396" y="55" text-anchor="middle">first.txt</text></g>
</svg>
```

Peek at a pipe and a redirect together.

```peek
sort packing.txt | head -n 1 > first.txt; cat first.txt
```

## mistakes
- Using > when you meant >>: the older lines are gone at once.
- Writing into the file you read, as in sort f > f: the > empties f before sort reads it.
- Forgetting that a pipe passes only the normal output: errors still show on the screen, not in the next command.

## quiz
```quiz
q: Which sign adds to a file instead of replacing it?
a: >>
q: Which sign makes the left command's answer the right command's input?
a: |
q: Which place do error messages use?
a: stderr
```

## next
Next: functions and arguments, which make a script do one job with any input.

## checked
- Bash Reference Manual, redirections, 5.3: https://www.gnu.org/software/bash/manual/html_node/Redirections.html
- Bash Reference Manual, pipelines, 5.3: https://www.gnu.org/software/bash/manual/html_node/Pipelines.html
- GNU coreutils manual, sort invocation, 9.11: https://www.gnu.org/software/coreutils/manual/html_node/sort-invocation.html
