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
Five letters and a newline: 6 bytes. But who did what? Bash ran echo, which is built into it, and started one more program, wc. A pipe carries the bytes from one to the other, and the pipe belongs to the kernel.

Every program you wrote sits on a stack of layers. Read it from the bottom.

```term hardware
the machine itself: the processor, the memory, the disk, the screen
```

```term kernel
the core of the system: it runs programs and keeps the files; programs ask it for things
```

```term libc
the C library nearly every program calls to ask the kernel for something; glibc on Fedora
```

```term software stack
the layers on top of each other: hardware, kernel, libc, programs, languages, data
```

Above libc come the programs: dwl, nvim, bash, wc. Then the languages, ways to write one more program. C and Rust become programs of their own; Python, Lua and Bash text is run by one. Data sits on top: files and tables that programs hand to one another.

Each layer has its folder. /dev shows the hardware, /boot holds the kernel, /usr/lib64 libc, /usr/bin the programs. /etc holds their settings, /var what they keep, /home your data.

Parts 1 and 2 taught you the top. Part 3 goes down and up through every layer.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type echo hello | wc -c and press [[Enter]]. You see 6. Say out loud who ran echo, who carried the bytes, who counted them.

Real: Find the layers on this PC. Type uname -sr and press [[Enter]]: the kernel's name and version. Type ls /boot and press [[Enter]]: vmlinuz and that version, the kernel's file. Type ldd /usr/bin/wc and press [[Enter]]: libc.so.6, the libc. Type file /usr/bin/wc and press [[Enter]]: `ELF`, the mark of a program in machine code. Type rpm -qf /usr/bin/wc and press [[Enter]]: the package it came in, coreutils. Type rpm -q --requires coreutils | grep libc and press [[Enter]]: that package depends on libc.

```term dependency
a package that another package needs to work; dnf installs it along with the other
```

Then keep the map. Type mkdir -p ~/dojo/harmony and press [[Enter]], then cd ~/dojo/harmony and [[Enter]]. Type nvim stack.txt and press [[Enter]]. Write the six layers of the box, bottom first, one to a line. Save and quit. Type paste -sd ' ' stack.txt and press [[Enter]]: one line, hardware first.

Stretch: Predict which of these four names libc: /usr/local/bin/dwl, /usr/bin/nvim, your ~/dojo/rs/count, your ~/dojo/py/hello.py. Then type ldd and each path. One has no libc of its own. How does it reach the kernel all the same?

```hint
ldd says not a dynamic executable for a text file. Ask which program reads that text.
```
```hint
The six lines: hardware, kernel, libc, programs, languages, data. The stretch: the first three name libc.so.6. hello.py is text: python3 runs it, and ldd /usr/bin/python3 names libc.so.6.
```

## check
```check
run: paste -sd ' ' stack.txt
in: harmony
expect: hardware kernel libc programs languages data
```

## answer
The pipe is the kernel's. bash and wc are programs. Both call libc, and libc asks the kernel.

```file stack.txt
hardware
kernel
libc
programs
languages
data
```

## behind
When the PC starts, it climbs this stack from the bottom. Firmware, a small program on the main board, wakes the hardware and starts the boot loader. The boot loader loads the kernel and a small set of first files, the initrd. The kernel uses them to find your disk, then starts the first program, systemd. systemd starts all the others, up to the login screen, and dwl after you log in.

```term boot loader
the small program that shows the boot menu and loads the kernel into memory
```

```term systemd
the first program of the running system; it starts the others and keeps their log
```

```picture
<svg viewBox="0 0 440 208" role="img" aria-label="six layers, hardware at the bottom, then kernel, libc, programs, languages, and data on top">
<g data-step="1"><rect class="line" x="80" y="172" width="280" height="28" rx="4"/><text class="ink" x="220" y="191" text-anchor="middle">hardware</text></g>
<g data-step="2"><rect class="line" x="80" y="139" width="280" height="28" rx="4"/><text class="ink" x="220" y="158" text-anchor="middle">kernel</text></g>
<g data-step="3"><rect class="line" x="80" y="106" width="280" height="28" rx="4"/><text class="ink" x="220" y="125" text-anchor="middle">libc</text></g>
<g data-step="4"><rect class="line" x="80" y="73" width="280" height="28" rx="4"/><text class="ink" x="220" y="92" text-anchor="middle">programs</text></g>
<g data-step="5"><rect class="line" x="80" y="40" width="280" height="28" rx="4"/><text class="ink" x="220" y="59" text-anchor="middle">languages</text></g>
<g data-step="6"><rect class="mark" x="80" y="7" width="280" height="28" rx="4"/><text class="mark" x="220" y="26" text-anchor="middle">data</text></g>
</svg>
```

Peek at your last start: the seconds each step took, and their sum.

```peek
systemd-analyze
```

## mistakes
- Thinking a pipe is something bash does: the kernel keeps it, bash only asks.
- Counting libc as part of your program: it is shared, and ldd shows where it lies.
- Thinking hello.py is a program of its own: python3 is the program, hello.py is its text.

## quiz
```quiz
q: Which layer owns the pipe between echo and wc?
a: the kernel
q: Which layer do C, Rust and Python programs all call to reach the kernel?
a: libc
q: Which program does the kernel start first?
a: systemd
```

## next
Next: one small program in five languages, and the system call they all end in.

## checked
- Linux man-pages, pipe(7), 6.19: https://man7.org/linux/man-pages/man7/pipe.7.html
- Linux man-pages, libc(7), 6.19: https://man7.org/linux/man-pages/man7/libc.7.html
- Linux man-pages, ldd(1), 6.19: https://man7.org/linux/man-pages/man1/ldd.1.html
- Linux man-pages, hier(7), 6.19: https://man7.org/linux/man-pages/man7/hier.7.html
- systemd, bootup(7), 262: https://www.freedesktop.org/software/systemd/man/262/bootup.html
- systemd, systemd-analyze(1), 262: https://www.freedesktop.org/software/systemd/man/262/systemd-analyze.html
- rpm(8), -qf and --requires, 6.1: https://rpm.org/docs/6.1.x/man/rpm.8
