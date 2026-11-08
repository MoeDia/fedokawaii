---
id: harmony-stack-map
title: Harmony, one map of the whole stack
part: 3
minutes: 15
needs: [rust-small-tool]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: In C, what turns hello.c into a program you can run?
a: gcc, the compiler
q: In Rust, what do you run before ./hello shows a change?
a: rustc hello.rs again
```

## example
One line of Bash, and four layers at work:

```bash
echo hello | wc -c
```

It prints:

```output
6
```

## idea
Five letters and a newline: 6 bytes. But who did what? Your shell started two programs, echo and wc. Neither talks to the other. A pipe between them carries the bytes, and the pipe belongs to the kernel.

Every program you wrote this year sits in a stack. Read it from the bottom.

```term hardware
the machine itself: the processor, the memory, the disk, the screen
```

```term kernel
Linux, the one program that owns the hardware and lends it to the others
```

```term libc
the C library every program calls to ask the kernel for something; glibc on Fedora
```

```term stack
the layers on top of each other: hardware, kernel, libc, programs, languages, data
```

Above libc come the programs: dwl, nvim, bash, wc. Above them come the languages. C, Rust, Python, Lua and Bash are all ways to write a program. Data sits across the whole stack: files, pipes and tables that programs hand to one another.

Parts 1 and 2 taught you the top. Part 3 follows one thing down and up through every layer.

## exercise
Warm-up: Name the layers. Press [[Super+Return]]: a terminal opens. Type echo hello | wc -c and press [[Enter]]. You see 6. Now say out loud which layer made each part: who ran echo, who carried the bytes, who counted them.

Real: Find the layers on this very PC. Type uname -sr and press [[Enter]]: the kernel's name and version. Type ldd /usr/bin/wc and press [[Enter]]: the list holds libc.so.6, the libc. Type file /usr/bin/wc and press [[Enter]]: a program in machine code.

Stretch: Place five programs of yours. For dwl, nvim, bash, your Rust tool and a Python script, write down the language each is written in and the library it calls. Type ldd /usr/bin/nvim and press [[Enter]] to check your guess for nvim. Which of the five has no libc under it?

Then keep the map: in ~/dojo/harmony write the six layers into stack.txt, bottom first, one to a line (hardware, kernel, libc, programs, languages, data). Type wc -l < stack.txt and press [[Enter]]: 6.

```hint
A Python script is not a program of its own: python3 runs it. Ask what runs first.
```
```hint
Run ldd on /usr/bin/python3, then on the script's first line: the #! line names the program.
```

## check
```check
run: wc -l < stack.txt
in: harmony
expect: 6
```

## answer
The pipe is the kernel's. echo and wc are programs. Both call libc, and libc calls the kernel.

```file stack.txt
hardware
kernel
libc
programs
languages
data
```

## behind
Whenever a program wants something it does not own, it asks the kernel. Printing, reading a file, opening a pipe: all the same kind of ask.

```picture
<svg viewBox="0 0 520 176" role="img" aria-label="six layers from hardware at the bottom to data at the top: hardware, kernel, libc, programs, languages, data">
<g data-step="1"><rect class="line" x="120" y="132" width="280" height="30" rx="4"/><text class="ink" x="260" y="152" text-anchor="middle">hardware</text></g>
<g data-step="2"><rect class="line" x="120" y="100" width="280" height="30" rx="4"/><text class="ink" x="260" y="120" text-anchor="middle">kernel</text></g>
<g data-step="3"><rect class="line" x="120" y="68" width="280" height="30" rx="4"/><text class="ink" x="260" y="88" text-anchor="middle">libc</text></g>
<g data-step="4"><rect class="line" x="120" y="36" width="280" height="30" rx="4"/><text class="ink" x="260" y="56" text-anchor="middle">programs</text></g>
<g data-step="5"><rect class="mark" x="120" y="4" width="280" height="30" rx="4"/><text class="mark" x="260" y="24" text-anchor="middle">languages, data</text></g>
</svg>
```

Peek at the kernel's line of the stack: the pipe is a file the kernel keeps.

```peek
ls -l /proc/self/fd
```

Numbers 0, 1 and 2 are the standard streams. Each is a link the kernel made for this very command.

## mistakes
- Thinking a language is a layer of its own below the programs: it is a way to write one.
- Thinking a pipe is something bash does: the kernel keeps it, bash only asks.
- Counting libc as part of your program: it is shared, and ldd shows where it lives.

## quiz
```quiz
q: Which layer owns the pipe between echo and wc?
a: The kernel
q: Which layer do C, Rust and Python programs all call to reach the kernel?
a: libc
q: Is Python a program or a language?
a: Both: a language, and python3 is the program that runs it
```

## next
Next: the same tiny program in five languages, and the system calls they all end in.

## checked
- Linux man-pages, pipe(7), 6.16: https://man7.org/linux/man-pages/man7/pipe.7.html
- Linux man-pages, syscalls(2), 6.16: https://man7.org/linux/man-pages/man2/syscalls.2.html
- ldd(1), glibc: https://man7.org/linux/man-pages/man1/ldd.1.html
