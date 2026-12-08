---
id: c-first-program
title: A first C program
part: 2
minutes: 25
needs: [web-publish]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: Which number does a program give back when it went well?
a: 0
```

## example
A whole C program. It says one line, then ends:

```c
#include <stdio.h>

int main(void)
{
    int day = 115;
    printf("Day %d: hello from C\n", day);
    return 0;
}
```

Built with gcc and run, it prints:

```output
Day 115: hello from C
```

## idea
Python reads your file and runs it, every time. C does not. A compiler reads the whole file first and turns it into machine code: the numbers your CPU runs. You run that new file, not the text.

```term compiler
a program that turns source text into machine code, once, before it runs
```
```term machine code
the instructions the processor itself runs, stored as bytes
```
```term executable
a file of machine code you can run, like ./hello
```
```term CPU
the processor: the part of the PC that runs machine code, one instruction after another
```
```term gcc
the C compiler here: it makes a program, such as hello, from a file of C, such as hello.c
```

Every C program starts in `main`. `int main(void)` says main takes nothing and gives back a whole number: the exit code, 0 for went well. That is the same number `$?` showed you in Bash.

`int day = 115;` makes a variable. In C you say its type first, here `int`, a whole number, and a `;` ends it. `printf` prints. Its `%d` is a gap that the next value fills, here `day`, and `\n` ends the line. `#include <stdio.h>` brings in printf.

Your gcc line is long; each word earns its place:

```bash
gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all -o hello hello.c
```

`-std=c23` asks for modern C, the 2023 standard. `-Wall -Wextra` turn on warnings, and `-Werror` makes every warning stop the build: in C a warning is often a real bug. `-g` keeps your line numbers for later. `-fsanitize=address,undefined` adds AddressSanitizer and UBSan: helpers that catch memory mistakes and undefined code, naming the line. `-fno-sanitize-recover=all` stops the program at the first. `-o hello` names the program it makes.

```term AddressSanitizer
a checker gcc builds in with -fsanitize=address; it stops at the first bad memory access
```
```term UBSan
a checker gcc builds in with -fsanitize=undefined; it stops at code C gives no meaning to
```

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type mkdir -p ~/dojo/c and press [[Enter]], then cd ~/dojo/c and [[Enter]]. Type nvim hello.c and press [[Enter]], then i. Type the example by hand, not pasted. Press [[Esc]], type :wq and press [[Enter]].

Real: Type dojo run and a space, then the gcc line from the idea, and press [[Enter]]. It is one line: ↳ only marks where your screen folds it. The dojo has gcc; your PC does not need it. No news is good news: gcc says nothing when the build is clean. Predict first: what will dojo run ./hello print? Type that and press [[Enter]] to see. Then add a second line under the first printf, `printf("Mohamed is learning C\n");`, save, build again and run again.

Stretch: Find the bug. A friend wrote `printf("Day %d: hello from C\n");` without `day`. Predict: does it build? Try it in your file, build, and read what gcc says. Then put `, day` back.

```hint
Build again after every change: ./hello is still the old program until gcc makes a new one.
```
```hint
gcc warns that %d has no value to fill it, and that day is now unused; -Werror turns both warnings into a stop. Without the flags it builds, and prints whatever number happens to lie where day should be.
```

## check
```check
run: dojo run ./hello
in: c
expect: Day 115: hello from C
expect: Mohamed is learning C
```

## answer
The example, with the second printf under the first.

```file hello.c
#include <stdio.h>

int main(void)
{
    int day = 115;
    printf("Day %d: hello from C\n", day);
    printf("Mohamed is learning C\n");
    return 0;
}
```
```do
dojo run gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all -o hello hello.c
```

## behind
gcc works in steps. It turns your C into assembly: the CPU's own instructions, written as words. Then it turns those words into bytes and links them to printf's code in the C library, glibc. Day 125 opens each step.

```term assembly
the processor's instructions written as short words, one per line, like mov and call
```
```term glibc
Fedora's C library: printf, malloc and the other functions every C program can call
```

hello is a program: bytes in a file on the disk. Run it, and the kernel starts a process: it brings those bytes into RAM as they are needed, and the CPU runs them.

```term disk
where files stay when the power is off; far bigger than RAM, and slower
```
```term RAM
the PC's working memory: fast, and empty again when the power goes off
```
```term kernel
the core of the system: it runs programs and keeps the files; programs ask it for things
```
```term process
a program while it runs; one program started twice is two processes
```

```picture
<svg viewBox="0 0 440 64" role="img" aria-label="hello.c goes into gcc, which makes hello; the processor runs hello, which prints a line">
<g data-step="1"><rect class="line" x="4" y="18" width="76" height="28" rx="2"/><text class="ink" x="42" y="37" text-anchor="middle">hello.c</text></g>
<g data-step="2"><path class="line" d="M84 32 H100"/><rect class="mark" x="104" y="18" width="48" height="28" rx="2"/><text class="mark" x="128" y="37" text-anchor="middle">gcc</text><path class="line" d="M156 32 H172"/><rect class="line" x="176" y="18" width="60" height="28" rx="2"/><text class="ink" x="206" y="37" text-anchor="middle">hello</text></g>
<g data-step="3"><path class="line" d="M240 32 H256"/><rect class="line" x="260" y="18" width="176" height="28" rx="2"/><text class="ink" x="348" y="37" text-anchor="middle">Day 115: hello from C</text></g>
</svg>
```

The peek stops gcc after its assembly step and shows main. Look for 115: `movl $115` puts your number where printf will find it, and `call printf` runs the printing. Your second printf shows as `call puts`: with no `%` in it, gcc swaps in a simpler function. Those few lines are what your CPU really does.

```peek
dojo run gcc -std=c23 -O1 -S -fno-asynchronous-unwind-tables -o - hello.c
```

## mistakes
- A missing `;`: gcc says `expected ';'`, and may name the next line, as only there it sees the gap.
- Running ./hello after a change without building again: you run the old program.
- `printf("%d\n")` with no value: always pass one value for each `%d`.

## quiz
```quiz
q: Which function does every C program start in?
a: main
q: Which gcc flag turns every warning into a stop?
a: -Werror
q: In printf, which two characters make a gap for a whole number?
a: %d
```

## next
Next: types. Each one says how many bytes a value takes, and what they mean.

## checked
- C23 working draft N3220 (5.1.2.3 main and its return value, 7.23.6.1 printf's %d), 2024: https://www.open-std.org/jtc1/sc22/wg14/www/docs/n3220.pdf
- GCC manual, C dialect options, 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/C-Dialect-Options.html
- GCC manual, warning options (-Wall, -Wextra, -Werror, -Wformat), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Warning-Options.html
- GCC manual, instrumentation options (-fsanitize, -fno-sanitize-recover), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Instrumentation-Options.html
- GCC manual, overall options (-S, -o), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Overall-Options.html
- Linux man-pages, execve(2), a program run in a process, 6.19: https://man7.org/linux/man-pages/man2/execve.2.html
- Linux man-pages, mmap(2), a file's bytes brought into memory, 6.19: https://man7.org/linux/man-pages/man2/mmap.2.html
