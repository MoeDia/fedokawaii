---
id: harmony-which-language
title: Harmony, which language for which job
part: 3
minutes: 15
needs: [harmony-services]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: What tells systemd what to run?
a: a unit file
q: What do you call a program that asks a service something?
a: a client
```

## example
Your own PC answers the question. Look at the first two bytes of two commands, wc and ldd:

```bash
for p in wc ldd; do printf "%s " $p; head -c 2 /usr/bin/$p | od -An -c; done
```

wc starts with the bytes 177 and E, the mark of machine code. ldd starts with #!, the mark of a script:

```output
wc  177   E
ldd    #   !
```

## idea
Nobody picks a language for its looks. You pick it for the job.

```term glue
a small script that starts other programs and passes data between them
```

```term hot path
the code that runs so often, or must be so fast, that its speed is what you feel
```

```term toolbox
the set of languages you know, each for the jobs it does best
```

Look at your desktop, one job at a time:

- dwl is C. It draws every frame and answers every key: a hot path, so it must be fast.
- Neovim is C, and its settings are Lua. Lua is small, and Neovim embeds it.
- Bash is the glue. Most kawa- commands, such as kawa-volume, start programs and pass their text on.
- Python is for tools that hold data and draw: kawa-panel, kawa-learn.
- Rust is for a tool that must be fast and safe. rg, fd, yazi and your dupefind are Rust.
- SQL is for data that many programs share. PostgreSQL keeps it.
- HTML, CSS and JavaScript are for pages: they are what a browser reads.

A rule: start with the simplest language that does the job. Move to a stronger one only when you can say why: too slow, too fragile, too big to hold in your head.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type the example's line and press [[Enter]]. Which of the two is a script? Type head -n 5 /usr/bin/ldd and press [[Enter]]: which program reads it?

Real: Take a job of yours, such as giving 200 photos better names. Choose its language. Type cd ~/dojo/harmony and press [[Enter]], then nvim choice.txt and [[Enter]]. Write four lines, each ending in your own words:

```text
job: 
language: 
reason: 
switch if: 
```

The last names the sign that would make you take another language. Save and quit.

Stretch: This is the last lesson, so explain the whole of Part 3 back. Type nvim ~/notes/explain-harmony-which-language.md and press [[Enter]], then i. You type echo hello | wc -c and press [[Enter]]. In your own words, from the keyboard to the 6 on the screen: which layers, programs and calls do the work? How do the bytes pass? Save, then read the second hint.

```hint
Three questions choose a language. Does it run once, or all day? Does it hold data? Must it be fast? If the whole job is run these programs in this order, it is glue.
```
```hint
The warm-up: ldd is a script, and bash reads it.

Your words should say: the kernel hands your key to dwl, and dwl to the window with the focus, foot; bash asks the kernel for a pipe and a new process, and runs wc in it; bash and wc call libc, which makes the system calls read and write; the pipe carries 6 bytes, hello and a newline; wc writes 6, foot draws it, and dwl puts foot's picture on the screen.
```

## check
```check
run: grep -oE '^(job|language|reason|switch if): [^ ]' choice.txt | cut -d: -f1
in: harmony
expect: job
expect: language
expect: reason
expect: switch if
```

## answer
One job, and the four lines that say why.

```file choice.txt
job: give 200 photos better names
language: Python
reason: loops, names and dates are easy to write and read
switch if: it takes minutes instead of seconds
```

## behind
Many programs mix several. Neovim is C with Lua on top. Your bookshelf is Python, SQL, HTML and CSS at once. A Rust function can be called from Python through the C ABI. kawa-learn, which shows you this page, is Python; the window it runs in, foot, is C.

The marks of the example are read by the kernel. When you run a file, execve looks at its first bytes. 177 E L F: a program in machine code. #!: start the program named on that line, and give it this file.

```picture
<svg viewBox="0 0 520 150" role="img" aria-label="jobs on the left, languages on the right: speed to C and Rust, glue to Bash, tools to Python, scripting a program to Lua, pages to HTML CSS JS, shared data to PostgreSQL">
<g data-step="1"><rect class="line" x="20" y="10" width="150" height="30" rx="4"/><text class="ink" x="95" y="30" text-anchor="middle">speed</text><rect class="mark" x="350" y="10" width="150" height="30" rx="4"/><text class="mark" x="425" y="30" text-anchor="middle">C, Rust</text><path class="line" d="M170 25 H350"/></g>
<g data-step="2"><rect class="line" x="20" y="50" width="150" height="30" rx="4"/><text class="ink" x="95" y="70" text-anchor="middle">glue</text><rect class="mark" x="350" y="50" width="150" height="30" rx="4"/><text class="mark" x="425" y="70" text-anchor="middle">Bash</text><path class="line" d="M170 65 H350"/></g>
<g data-step="3"><rect class="line" x="20" y="90" width="150" height="30" rx="4"/><text class="ink" x="95" y="110" text-anchor="middle">tools</text><rect class="mark" x="350" y="90" width="150" height="30" rx="4"/><text class="mark" x="425" y="110" text-anchor="middle">Python, Lua</text><path class="line" d="M170 105 H350"/></g>
</svg>
```

Peek at your own desktop: how many kawa- commands say bash on their first line, then how many say python.

```peek
for p in bash python; do head -qn 1 ~/.local/bin/kawa-* | grep -ac "^#!.*$p"; done
```

About sixty, then eight. Bash is the glue.

## mistakes
- Choosing a language because it is new or loved, not because of the job.
- Writing a long program in Bash: once it holds data, Python is easier and safer.
- Rewriting something that works in a faster language before measuring that it is slow.

## quiz
```quiz
q: Which language is the glue on your desktop?
a: Bash
q: Why is dwl written in C?
a: it draws every frame, so it must be fast
q: A script starts to hold data of its own. Which language do you move it to?
a: Python
```

## next
Next: no new lesson. This was the last; the daily review keeps what you learnt.

## checked
- ripgrep (README: written in Rust), 15.2.0: https://github.com/BurntSushi/ripgrep
- fd (README, written in Rust), 10.4.2: https://github.com/sharkdp/fd
- yazi (README, written in Rust), 26.9: https://github.com/sxyazi/yazi
- Neovim, Lua, 0.12: https://neovim.io/doc/user/lua/
- Linux man-pages, execve(2) (interpreter scripts), 6.19: https://man7.org/linux/man-pages/man2/execve.2.html
- Linux man-pages, elf(5) (the first four bytes), 6.19: https://man7.org/linux/man-pages/man5/elf.5.html
- Our bin/kawa-volume, bin/kawa-panel and bin/kawa-learn, 2026-11: https://github.com/MoeDia/fedokawaii/blob/main/bin/kawa-volume
