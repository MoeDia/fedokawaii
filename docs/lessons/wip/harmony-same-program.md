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
a: The kernel
```

## example
Print hi from a C program. Ask strace to show each time it calls the kernel to write:

```bash
printf '#include <stdio.h>\nint main(void){puts("hi");return 0;}\n' > hi.c
gcc -o hi_c hi.c
strace -e trace=write ./hi_c 2>&1 > /dev/null
```

The program's own hi goes to /dev/null. strace writes its lines on the error stream; 2>&1 sends them where the output went before, so they stay:

```output
write(1, "hi\n", 3)                     = 3
+++ exited with 0 +++
```

## idea
A program cannot touch the screen. It asks the kernel, and a request to the kernel is a system call. strace shows each one: the name, the arguments in brackets, the answer after the equals sign.

Here write(1, "hi\n", 3) says: write to number 1, the standard output, these 3 bytes (h, i and a newline). The kernel answers 3: all three written.

```term system call
a request from a program to the kernel; write, openat and execve are three of them
```

```term strace
the tool that prints every system call another program makes
```

```term fd
a file descriptor, the small number the kernel gives for an open file: 0 in, 1 out, 2 errors
```

The same one line, hi, in five languages:

- C: puts("hi") in hi.c, built with gcc.
- Rust: println!("hi") in hi.rs, built with rustc.
- Python: print("hi") in hi.py, run by python3.
- Lua: print("hi") in hi.lua, run by lua.
- Bash: echo hi in hi.sh, run by bash.
Five syntaxes. Run strace on each and the same line shows up in every one: write(1, "hi\n", 3). The languages differ in how much they do around it. C and Rust make a few dozen calls to load libc and start. Python and Bash make hundreds: they open their libraries and read the script first.

## exercise
Warm-up: Make the five programs. Press [[Super+Return]], then type mkdir -p ~/dojo/harmony and press [[Enter]], then cd ~/dojo/harmony. Create the files with printf. Type each line and press [[Enter]]:

```bash
printf '#include <stdio.h>\nint main(void){puts("hi");return 0;}\n' > hi.c
printf 'fn main(){println!("hi");}\n' > hi.rs
printf 'print("hi")\n' > hi.py
printf 'print("hi")\n' > hi.lua
printf 'echo hi\n' > hi.sh
```

Then build the two compiled ones: gcc -o hi_c hi.c and rustc -o hi_rs hi.rs.

Real: Trace all five and look for the one line they share. Type strace -f -e trace=write ./hi_c > /dev/null and press [[Enter]]. Do the same with ./hi_rs, python3 hi.py, lua hi.lua and bash hi.sh, each with > /dev/null at the end. Each prints write(1, "hi\n", 3) = 3. Add -f so strace follows any child the program starts.

Stretch: Count the calls. Type strace -c ./hi_c and press [[Enter]]: a table with every call and its count at the bottom. Repeat for python3 hi.py and compare the totals. Which language does the most before it prints?

```hint
strace -c prints its table at the end, on the error stream, below the program's own output.
```
```hint
The total is the last row of the table. Compare C with Python: Python reads its own libraries first.
```

## check
```check
run: strace -f -e trace=write bash hi.sh 2>&1 | grep -c 'write(1, "hi'
in: harmony
expect: 1
```

## answer
Every language ends in the same system call. What differs is the work before it.

```file hi.sh
echo hi
```

## behind
Compiled programs (C, Rust) carry the work in the binary. Interpreted ones (Python, Lua, Bash) are programs that read your text and run it. python3 itself is a C program, and it makes the calls, not your hi.py.

```picture
<svg viewBox="0 0 520 176" role="img" aria-label="five languages, C, Rust, Python, Lua and Bash, all pointing to one system call, write, then the kernel">
<g data-step="1"><rect class="line" x="20" y="8" width="64" height="28" rx="4"/><text class="ink" x="52" y="27" text-anchor="middle">C</text><rect class="line" x="94" y="8" width="64" height="28" rx="4"/><text class="ink" x="126" y="27" text-anchor="middle">Rust</text><rect class="line" x="168" y="8" width="84" height="28" rx="4"/><text class="ink" x="210" y="27" text-anchor="middle">Python</text><rect class="line" x="262" y="8" width="64" height="28" rx="4"/><text class="ink" x="294" y="27" text-anchor="middle">Lua</text><rect class="line" x="336" y="8" width="64" height="28" rx="4"/><text class="ink" x="368" y="27" text-anchor="middle">Bash</text></g>
<g data-step="2"><rect class="mark" x="120" y="68" width="280" height="30" rx="4"/><text class="mark" x="260" y="88" text-anchor="middle">write(1, "hi\n", 3)</text></g>
<g data-step="3"><rect class="line" x="120" y="130" width="280" height="30" rx="4"/><text class="ink" x="260" y="150" text-anchor="middle">kernel</text></g>
</svg>
```

Peek at the calls a real command makes:

```peek
strace -c -o /dev/null echo hi
```

The table goes to a file here. Drop the -o and it prints.

## mistakes
- Thinking the language decides what the kernel sees: it sees system calls, whoever made them.
- Reading strace output as the program's output: strace prints on the error stream, the program on the output stream.
- Forgetting -f for a script: the child it starts makes the calls you are looking for.

## quiz
```quiz
q: What does write(1, "hi\n", 3) = 3 mean?
a: Write 3 bytes to the standard output; the kernel wrote all 3
q: Which languages make the same write call for print?
a: All of them; the call is the kernel's, not the language's
q: Why does Python make far more calls than C before it prints?
a: python3 loads its libraries and reads the script first
```

## next
Next: data between programs, the bytes under text, UTF-8 and JSON.

## checked
- strace(1), 7.3: https://man7.org/linux/man-pages/man1/strace.1.html
- Linux man-pages, write(2), 6.16: https://man7.org/linux/man-pages/man2/write.2.html
- strace project, 7.3: https://strace.io/
