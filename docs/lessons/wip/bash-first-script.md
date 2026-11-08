---
id: bash-first-script
title: The terminal's orders in a file
part: 2
minutes: 13
needs: [terminal-first-steps]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which command prints the folder you are in?
a: pwd
```

## example
A file of two commands, morning.sh. Run as ./morning.sh, it prints two lines:

```bash
#!/usr/bin/env bash
# morning.sh: two orders, one file
echo "Ohayou"
echo "Today the terminal works for me"
```
```output
Ohayou
Today the terminal works for me
```

## idea
Every line you type at the prompt can live in a file instead. The shell then reads the file and runs its lines, top to bottom.

```term script
a text file of shell commands, run from the top line down
```

```term shebang
the first line, #!/usr/bin/env bash: it names the program that runs the file
```

echo prints the words after it. A line that starts with # is a comment: bash skips it, so it is a note for people.

A new file may be read, but not run. chmod +x gives it the mark that lets it run.

```term execute permission
the mark that lets a file run as a program; chmod +x sets it
```

Then run it as ./morning.sh. The ./ means this folder. A bare name, morning.sh, is looked for only in the folders that hold programs, not where you are.

## exercise
Warm-up: Predict first. What does echo ls print: the word ls, or your files? Press [[Super+Return]], type it and press [[Enter]].

Real: Type mkdir -p ~/dojo/sh and press [[Enter]], then cd ~/dojo/sh and [[Enter]]. Type nvim hello.sh and press [[Enter]], then i. Write four lines: the shebang; echo "Konbanwa"; echo "In this folder:"; and ls. Press [[Esc]], type :wq and press [[Enter]]. Type chmod +x hello.sh and press [[Enter]]. Run ./hello.sh.

Stretch: Predict, then try. Type chmod -x hello.sh, then ./hello.sh. What does bash say? Now try bash hello.sh: does it run? Type chmod +x hello.sh to put the mark back.

```hint
The first line is exactly #!/usr/bin/env bash, with no space before the #.
```
```hint
echo ls prints the word ls: echo never runs it. Without the mark, ./hello.sh gives Permission denied. bash hello.sh still runs: bash only reads the file, it is not run as a program.
```

## check
```check
run: ./hello.sh
in: sh
expect: Konbanwa
expect: In this folder:
expect: hello.sh
```

## answer
The shebang, two echo lines and ls, then the execute permission.

```file hello.sh
#!/usr/bin/env bash
echo "Konbanwa"
echo "In this folder:"
ls
```
```do
chmod +x hello.sh
```

## behind
When you run ./hello.sh, Linux opens the file and reads its first two characters. #! means: run the program named on this line, and give it the file. So /usr/bin/env starts bash, and bash reads hello.sh line by line. Most of this desktop is made of such scripts: the bar's tiles, the screenshot key, the Calculator.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="./hello.sh: Linux reads #!, starts bash, and bash runs the lines one by one">
<g data-step="1"><rect class="line" x="8" y="44" width="100" height="32" rx="2"/><text class="ink" x="58" y="65" text-anchor="middle">./hello.sh</text></g>
<g data-step="2"><line class="line" x1="108" y1="60" x2="146" y2="60"/><rect class="line" x="146" y="44" width="124" height="32" rx="2"/><text class="ink" x="208" y="65" text-anchor="middle">#! starts bash</text></g>
<g data-step="3"><line class="line" x1="270" y1="60" x2="296" y2="60"/><rect class="mark" x="296" y="8" width="96" height="30" rx="2"/><text class="mark" x="344" y="28" text-anchor="middle">echo</text><rect class="mark" x="296" y="45" width="96" height="30" rx="2"/><text class="mark" x="344" y="65" text-anchor="middle">echo</text><rect class="mark" x="296" y="82" width="96" height="30" rx="2"/><text class="mark" x="344" y="102" text-anchor="middle">ls</text></g>
</svg>
```

Peek at the first line of the screenshot key's own script:

```peek
head -n 1 ~/.local/bin/kawa-screenshot
```

## mistakes
- Forgetting chmod +x: Permission denied.
- Typing hello.sh with no ./: command not found, as this folder is not searched.
- A space or an empty line before #!: the shebang must be the very first characters.

## quiz
```quiz
q: Which command gives a file its execute permission?
a: chmod +x
q: What does the ./ in ./hello.sh mean?
a: this folder
q: Which character starts a comment in bash?
a: #
```

## next
Next: variables in bash, and the quotes that keep a value whole.

## checked
- Bash Reference Manual, shell scripts, 5.3: https://www.gnu.org/software/bash/manual/html_node/Shell-Scripts.html
- Bash Reference Manual, comments, 5.3: https://www.gnu.org/software/bash/manual/html_node/Comments.html
- GNU coreutils manual, chmod invocation, 9.10: https://www.gnu.org/software/coreutils/manual/html_node/chmod-invocation.html
- The fedokawaii Guide §25.5 and §25.6, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
