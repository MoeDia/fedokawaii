---
id: reading-errors
title: Read the error, not the panic
part: 1
minutes: 13
needs: [copy-move-remove]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which command takes a file away for good?
a: rm
```

## example
cp fails when the folder japan is missing. 2>/dev/null hides the error, so only the code shows:

```bash
echo "Kyoto" > plan.txt
cp plan.txt japan/ 2>/dev/null
echo "code $?"
cat plan.txt nothing.txt 2>/dev/null
echo "code $?"
```
```output
code 1
Kyoto
code 1
```

## idea
An error line is a short sentence with three parts: who spoke, what it was doing, and the name it could not use.

```term error
bash: cd: japn: No such file or directory
```

bash spoke. cd was the command. japn is the name it did not find, and No such file or directory is what went wrong. The name is the thing to fix.

Errors travel on their own channel, called stderr, so they still show when a command's normal answer goes into a file or a pipe. 2>/dev/null throws them away: use it only when you already know the error and do not need it.

Read the first error, not the last. One mistake often causes three more lines below it.

## exercise
Warm-up: Predict first. Type cd japn and press [[Enter]]. Which word in the error is the one you typed wrong? Then type cd ~ and press [[Enter]] to go home.

Real: Type cd ~/dojo/sh and press [[Enter]]. Type cat packing.txt nothing.txt and press [[Enter]]. Which name does the error give? Then type ls packed.sh packing.tx and press [[Enter]]. Read the error line: packing.tx is the wrong spelling. Type ls packing.txt and press [[Enter]].

Stretch: Predict, then try. Type ./nothing.sh and press [[Enter]]. Then type bash nothing.sh and press [[Enter]]. The two errors name the same file. What is different about how each one writes the name?

```hint
The name the error points at is the one that is wrong. bash says japn: it did not find a folder with that name.
```
```hint
In the stretch, the first error writes ./nothing.sh with its ./. The second writes nothing.sh, because bash itself opened the file.
```

## check
```check
ask: You type cd japn and bash answers: bash: cd: japn: No such file or directory. Which word is the wrong name?
answer: japn
proof: t=$(mktemp -d) && cd "$t" && cd japn 2>&1 | grep -q "cd: japn: No such file or directory"; r=$?; rm -r "$t"; exit $r
```

## behind
Every error line has the same shape: the program's name, the command, the name it could not use, and then the reason. The reason is the part a search engine can help with, and the name is the part you can usually fix in a second.

```picture
<svg viewBox="0 0 464 100" role="img" aria-label="the error line split into who spoke, the command, the name, and what went wrong">
<g data-step="1"><rect class="line" x="8" y="20" width="72" height="30" rx="2"/><text class="ink" x="44" y="40" text-anchor="middle">bash:</text><text class="ink" x="44" y="72" text-anchor="middle">who</text></g>
<g data-step="2"><rect class="line" x="88" y="20" width="56" height="30" rx="2"/><text class="ink" x="116" y="40" text-anchor="middle">cd:</text><text class="ink" x="116" y="72" text-anchor="middle">command</text></g>
<g data-step="3"><rect class="mark" x="152" y="20" width="80" height="30" rx="2"/><text class="mark" x="192" y="40" text-anchor="middle">japn</text><text class="ink" x="192" y="72" text-anchor="middle">the name</text></g>
<g data-step="4"><rect class="line" x="240" y="20" width="216" height="30" rx="2"/><text class="ink" x="348" y="40" text-anchor="middle">No such file or directory</text><text class="ink" x="348" y="72" text-anchor="middle">what went wrong</text></g>
</svg>
```

Peek at one failure, then read its last line first:

```peek
cd japn; cat nothing.txt
```

## mistakes
- Reading only the last line: the first error is usually the cause.
- Fixing the reason before the name: the error names the thing to change.
- Hiding every error with 2>/dev/null while you still need to read it.

## quiz
```quiz
q: In bash: cd: japn: No such file or directory, which word is the missing folder?
a: japn
q: Which channel do error messages travel on?
a: stderr
q: What code does cat give when a file is missing?
a: 1
```

## next
Next: help pages, and where the options of a command are written down.

## checked
- Bash Reference Manual, redirections, 5.3: https://www.gnu.org/software/bash/manual/html_node/Redirections.html
- Bash Reference Manual, exit status, 5.3: https://www.gnu.org/software/bash/manual/html_node/Exit-Status.html
- The fedokawaii Guide, Learn, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
