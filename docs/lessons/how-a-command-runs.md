---
id: how-a-command-runs
title: What happens when you type a command
part: 1
minutes: 14
needs: [help-man-tldr]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which key do you press to ask for a command's manual page after typing man and its name?
a: Enter
```

## example
Ask the shell where it finds two words:

```bash
type ls
type cd
```
```output
ls is /usr/bin/ls
cd is a shell builtin
```

## idea
Your PC has three parts that matter here. The CPU runs instructions, one tiny step after another, on each of its cores. RAM holds what is running now and is empty after a power cut. The disk keeps files for good.

```term CPU
the processor: the part of the PC that runs machine code, one instruction after another
```
```term RAM
the PC's working memory: fast, and empty again when the power goes off
```
```term executable file
a program kept on the disk: instructions waiting to be run
```
```term process
a program while it runs; one program started twice is two processes
```
```term PPID
the number of the process that started this one, its parent
```
```term PATH
the list of folders the shell searches, in order, for a command typed by its name
```

A program is only a file. When you run it, the system loads it from the disk into RAM and gives it a number: that running copy is a process. The same program can run twice, as two processes.

When you type ls and press Enter, the shell does not know ls by heart. It reads your PATH, a list of folders, and looks in each one, from the left, for a file named ls. The first match wins: here /usr/bin/ls. Then the shell makes a new process for it and waits until it ends. The number of the shell that started it is the PPID, the parent.

## exercise
Warm-up: Predict first. Type echo $PATH and press [[Enter]] in your head, before you do it: is the folder holding ls in it? Then try.

Real: Press [[Super+Return]]: a terminal opens. Type echo $PATH and press [[Enter]]: folders, separated by colons. Type type ls and press [[Enter]]: where the shell finds it. Type type cd and press [[Enter]]: a different answer. Type ps -o pid,ppid,comm -p $$ and press [[Enter]]: the shell's own number and its parent.

Stretch: Type nproc and press [[Enter]]: how many processors the system shows you. Type free -h and press [[Enter]]: the RAM row, its total and what is free. Type lsblk -d and press [[Enter]]: your disks. Then in your own words: where does a program live while it is not running, and where while it runs? Write two sentences in the file ~/notes/command-runs.txt: use nvim as before.

```hint
type tells you how the shell would run a word: a file in a folder of PATH, a builtin, an alias or a function.
```
```hint
type ls says ls is a file such as /usr/bin/ls. type cd says cd is a shell builtin: the shell does it itself, no new process, no file. Your sentences say: a program waits on the disk; a running process lives in RAM.
```

## check
```check
ask: Which command shows where the shell finds a program?
answer: type
proof: bash -c 'type type' >/dev/null
```

## behind
Behind Enter the shell calls the kernel twice. The first call, fork, makes a copy of the shell: a new process. The second, execve, replaces that copy's program with the one you named. When it ends, the shell, which waited, shows the prompt again. A builtin such as cd skips both, because it must change the shell's own folder, and a copy could not do that.

```picture
<svg viewBox="0 0 472 100" role="img" aria-label="the shell copies itself, the copy becomes ls, and the shell waits until it ends">
<g data-step="1"><rect class="line" x="8" y="30" width="112" height="40" rx="2"/><text class="ink" x="64" y="55" text-anchor="middle">bash</text></g>
<g data-step="2"><path class="line" d="M120 50 H176" fill="none"/><text class="mark" x="148" y="44" text-anchor="middle">fork</text></g>
<g data-step="3"><rect class="line" x="176" y="30" width="112" height="40" rx="2"/><text class="ink" x="232" y="55" text-anchor="middle">bash copy</text></g>
<g data-step="4"><path class="line" d="M288 50 H344" fill="none"/><text class="mark" x="316" y="44" text-anchor="middle">execve</text></g>
<g data-step="5"><rect class="mark" x="344" y="30" width="120" height="40" rx="2"/><text class="mark" x="404" y="55" text-anchor="middle">ls</text></g>
</svg>
```

Peek: the shell's own number and its parent, the terminal that holds it.

```peek
ps -o pid,ppid,comm -p $$
```

## mistakes
- Calling a program and a process the same thing: the file is the program, the running copy is the process.
- Expecting cd to be a file: it is built into the shell, so type shows no folder for it.
- Putting a folder in PATH after the one holding an older copy: the first match wins.

## quiz
```quiz
q: What is the number of a running process called?
a: PID
q: Where does a program live while it is not running?
a: disk
q: Which list of folders does the shell search for a program's name?
a: PATH
```

## next
Next: how Linux boots, from the power button to your login.

## checked
- Bash Reference Manual, command search and execution, 5.3: https://www.gnu.org/software/bash/manual/html_node/Command-Search-and-Execution.html
- Linux man-pages, fork(2): https://man7.org/linux/man-pages/man2/fork.2.html
- Linux man-pages, execve(2): https://man7.org/linux/man-pages/man2/execve.2.html
