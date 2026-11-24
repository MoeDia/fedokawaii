---
id: harmony-same-program
title: Harmony, one program in five languages
part: 3
minutes: 15
needs: [harmony-stack-map]
standard: 2
software: strace 7.3
---
## remember
```quiz
q: Which layer do C, Rust and Python programs all call to reach the kernel?
a: libc
q: Who owns the pipe between echo and wc?
a: the kernel
```

## example
A C program prints hi. strace, in the dojo box, shows each time it asks the kernel to write.

```bash
printf '#include <stdio.h>\nint main(void){puts("hi");return 0;}\n' > hi.c
gcc -o hi_c hi.c
strace -e trace=write ./hi_c 2>&1 > /dev/null
```

The program's own hi goes to /dev/null, where bytes vanish. strace writes on the error stream, and 2>&1 sends that where the output went before. So strace's lines stay:

```output
write(1, "hi\n", 3)                     = 3
+++ exited with 0 +++
```

## idea
A program cannot touch the screen. It asks the kernel, and such a request is a system call. strace shows each one: the name, the arguments in brackets, the answer after the equals sign.

Here write(1, "hi\n", 3) says: write to file descriptor 1, the standard output, these 3 bytes (h, i and a newline). The kernel answers 3: all three written.

```term system call
a request a program makes to the kernel, like stat for a file's mtime
```

```term strace
the tool that prints every system call another program makes
```

```term file descriptor
the small number the kernel gives for an open file: 0 in, 1 out, 2 errors
```

The same one line, hi, in five languages:

- C: puts("hi") in hi.c, built with gcc.
- Rust: println!("hi") in hi.rs, built with rustc.
- Python: print("hi") in hi.py, run by python3.
- Lua: print("hi") in hi.lua, run by lua.
- Bash: echo hi in hi.sh, run by bash.

Five syntaxes. Run strace on each, and the same line shows in every one: write(1, "hi\n", 3). The languages differ in what they do around it. C makes about 30 calls to load libc, start and end. Rust makes about 60, Lua 80. Bash makes 200 and Python 360: they open more libraries and files of their own before they read your text.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/harmony and press [[Enter]]. Type dojo shell . and press [[Enter]]: a shell inside the box, in this folder. Your PC has no strace; the box has. Make the five programs. Type each line and press [[Enter]]:

```bash
printf '#include <stdio.h>\nint main(void){puts("hi");return 0;}\n' > hi.c
printf 'fn main(){println!("hi");}\n' > hi.rs
printf 'print("hi")\n' > hi.py
printf 'print("hi")\n' > hi.lua
printf 'echo hi\n' > hi.sh
gcc -o hi_c hi.c
rustc -o hi_rs hi.rs
```

Real: Predict: which parts of the five lines will be the same? Type strace -e trace=write ./hi_c > /dev/null and press [[Enter]]. Do the same with ./hi_rs, python3 hi.py, lua hi.lua and bash hi.sh in place of ./hi_c. Each time you see write(1, "hi\n", 3) and its answer, 3.

Stretch: Count the calls. Type strace -c ./hi_c and press [[Enter]]: a table, one row for each kind of call; the calls column ends with the total. Predict which of the five makes the most, then count them all. Type exit and press [[Enter]] to leave the box.

```hint
strace -c prints its table after the program's own output. The last row is the total.
```
```hint
Real: the five lines are the same, letter for letter. No such file means a build line was skipped; gcc and rustc say nothing when all is well. The stretch: python3 hi.py makes the most, more than ten times as many as ./hi_c. It opens its own libraries before it reads hi.py.
```

## check
```check
run: dojo run bash -c 'for p in ./hi_c ./hi_rs "python3 hi.py" "lua hi.lua" "bash hi.sh"; do strace -e trace=write $p 2>&1 >/dev/null | grep -c "^write(1, .hi.n., 3)"; done'
in: harmony
expect: 1
expect: 1
expect: 1
expect: 1
expect: 1
```

## answer
Every language ends in the same system call. What differs is the work before it.

```file hi.c
#include <stdio.h>
int main(void){puts("hi");return 0;}
```
```file hi.rs
fn main(){println!("hi");}
```
```file hi.py
print("hi")
```
```file hi.lua
print("hi")
```
```file hi.sh
echo hi
```
```do
dojo run bash -c 'gcc -o hi_c hi.c && rustc -o hi_rs hi.rs'
```

## behind
C and Rust are compiled: the work is in your own program. Python, Lua and Bash text is run by a program, which reads it and does what it says. python3 is itself a C program, and it makes the calls, not your hi.py.

```picture
<svg viewBox="0 0 520 176" role="img" aria-label="five languages, C, Rust, Python, Lua and Bash, all pointing to one system call, write, then the kernel">
<g data-step="1"><rect class="line" x="20" y="8" width="64" height="28" rx="4"/><text class="ink" x="52" y="27" text-anchor="middle">C</text><rect class="line" x="94" y="8" width="64" height="28" rx="4"/><text class="ink" x="126" y="27" text-anchor="middle">Rust</text><rect class="line" x="168" y="8" width="84" height="28" rx="4"/><text class="ink" x="210" y="27" text-anchor="middle">Python</text><rect class="line" x="262" y="8" width="64" height="28" rx="4"/><text class="ink" x="294" y="27" text-anchor="middle">Lua</text><rect class="line" x="336" y="8" width="64" height="28" rx="4"/><text class="ink" x="368" y="27" text-anchor="middle">Bash</text></g>
<g data-step="2"><rect class="mark" x="120" y="68" width="280" height="30" rx="4"/><text class="mark" x="260" y="88" text-anchor="middle">write(1, "hi\n", 3)</text></g>
<g data-step="3"><rect class="line" x="120" y="130" width="280" height="30" rx="4"/><text class="ink" x="260" y="150" text-anchor="middle">kernel</text></g>
</svg>
```

In the same way every command you type ends in system calls: execve starts a program, openat opens a file, read and write move bytes.

Peek at the calls of a program of one line, echo hi:

```peek
cd ~/dojo && dojo run strace echo hi > /dev/null
```

execve comes first. At the end stand the write you know, two calls that close files, and exit_group, the end.

## mistakes
- Thinking the language decides what the kernel sees: it sees system calls, whoever made them.
- Reading strace output as the program's output: strace prints on the error stream, the program on the output stream.
- Forgetting -f for a script that starts other programs: strace then shows only the script's own calls.

## quiz
```quiz
q: What does write(1, "hi\n", 3) = 3 mean?
a: write 3 bytes to the standard output; the kernel wrote all 3
q: Which of the five languages end in the same write call?
a: all of them
q: Why does Python make far more calls than C before it prints?
a: python3 loads its libraries and reads the script first
```

## next
Next: data between programs, the bytes under text, UTF-8 and JSON.

## checked
- strace, 7.3: https://strace.io/
- strace(1), 7.1: https://man7.org/linux/man-pages/man1/strace.1.html
- Linux man-pages, write(2), 6.19: https://man7.org/linux/man-pages/man2/write.2.html
- Linux man-pages, syscalls(2), 6.19: https://man7.org/linux/man-pages/man2/syscalls.2.html
