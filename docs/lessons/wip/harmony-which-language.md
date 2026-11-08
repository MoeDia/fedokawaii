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
a: A unit file
q: What is a client?
a: A program that asks a service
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
Nobody picks a language for its looks. You pick it for the job, and the job shows in the marks above.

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
- Neovim is C, but you script it in Lua (35 files). Lua is small, and Neovim embeds it.
- Bash is the glue. The bar modules and menus (kawa-volume and 55 more in bin/) only start programs and pipe their text.
- Python is the tool language. kawa-panel and the tests hold state, parse text and call libraries.
- Rust is for a tool that must be fast and must not crash. ripgrep (rg), fd and your dupefind are Rust.
- PostgreSQL is a service: data many programs share lives there, and SQL asks for it.
- HTML, CSS and JS are the pages. The browser runs them, so nothing else will do.

A rule: start with the simplest language that does the job. Move to a stronger one only when you can say why: too slow, too fragile, too big to hold in your head.

## exercise
Warm-up: Run the example. Which of the two is a script, and why does a script fit a small job like ldd?

Real: Pick one command you use daily (rg, fd, nvim, foot). Type ldd /usr/bin/rg and press [[Enter]], then file /usr/bin/rg. Write one line: the language it is written in and why that fits.

Stretch: Take a job of yours, such as renaming 200 photos. Choose a language from the list and write four lines in ~/dojo/harmony/choice.txt. They start with job: and language: and reason: and switch if: and each ends with your words. The last names the sign that would make you switch.

```hint
Ask three questions: does it run once or all day, does it keep state, must it be fast?
```
```hint
If the whole job is "run these programs in this order", it is glue: Bash.
```

## check
```check
run: grep -c '^language: ' choice.txt
in: harmony
expect: 1
```

## answer
ldd is a script because its whole job is glue: start the loader and print what it finds.

```file choice.txt
job: rename 200 photos
language: Python
reason: loops, names and dates are easy to write and read
switch if: it takes minutes instead of seconds
```

## behind
Many programs mix several. dwl is C with a config.h written in C. Neovim is C with Lua on top. Your lessons site is Python with HTML and JS in the page. A Rust tool may be called from Python through the C ABI (lesson 4). The layers of lesson 1 are the same: each language sits on libc and the kernel.

```picture
<svg viewBox="0 0 520 150" role="img" aria-label="jobs on the left, languages on the right: speed to C and Rust, glue to Bash, tools to Python, scripting a program to Lua, pages to HTML CSS JS, shared data to PostgreSQL">
<g data-step="1"><rect class="line" x="20" y="10" width="150" height="30" rx="4"/><text class="ink" x="95" y="30" text-anchor="middle">speed</text><rect class="mark" x="350" y="10" width="150" height="30" rx="4"/><text class="mark" x="425" y="30" text-anchor="middle">C, Rust</text><path class="line" d="M170 25 H350"/></g>
<g data-step="2"><rect class="line" x="20" y="50" width="150" height="30" rx="4"/><text class="ink" x="95" y="70" text-anchor="middle">glue</text><rect class="mark" x="350" y="50" width="150" height="30" rx="4"/><text class="mark" x="425" y="70" text-anchor="middle">Bash</text><path class="line" d="M170 65 H350"/></g>
<g data-step="3"><rect class="line" x="20" y="90" width="150" height="30" rx="4"/><text class="ink" x="95" y="110" text-anchor="middle">tools</text><rect class="mark" x="350" y="90" width="150" height="30" rx="4"/><text class="mark" x="425" y="110" text-anchor="middle">Python, Lua</text><path class="line" d="M170 105 H350"/></g>
</svg>
```

Peek at how many of your commands are really scripts:

```peek
head -1 ~/repos/fedokawaii/bin/kawa-volume
```

The first line names the program that runs the file: env bash. A script is a text file and a program that reads it.

## mistakes
- Choosing a language because it is new or loved, not because of the job.
- Writing a long program in Bash: past a few dozen lines with real data, Python is easier and safer.
- Rewriting something that works in a faster language before measuring that it is slow.

## quiz
```quiz
q: Which language is the glue on your desktop?
a: Bash
q: Why is dwl written in C?
a: It draws every frame, so it must be fast and close to the machine
q: When do you leave Bash for Python?
a: When the script holds data and state, or grows past a few dozen lines
```

## next
Next: the Part 3 review, all six lessons in one small project.

## checked
- git ls-files, 2: https://git-scm.com/docs/git-ls-files
- ripgrep, 15.2.0: https://github.com/BurntSushi/ripgrep
- fd, 10.4.2: https://github.com/sharkdp/fd
- Neovim Lua, 0.12: https://neovim.io/doc/user/lua.html
