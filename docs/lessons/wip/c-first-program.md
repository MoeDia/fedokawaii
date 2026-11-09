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
    int day = 85;
    printf("Day %d: hello from C\n", day);
    return 0;
}
```

Built with gcc and run, it prints:

```output
Day 85: hello from C
```

## idea
Python reads your file and runs it line by line. C does not. A compiler reads the whole file first and turns it into machine code: the numbers your processor runs. You run that new file, not the text.

```term compiler
a program that turns source text into machine code, once, before it runs
```
```term machine code
the instructions the processor itself runs, stored as bytes
```
```term executable
a file of machine code you can run, like ./hello
```

Every C program starts in `main`. `int main(void)` says main takes nothing and gives back a whole number: the exit code, 0 for went well. That is the same number `$?` showed you in Bash.

`int day = 85;` makes a variable. In C you say its type first, here `int`, a whole number, and every line ends with `;`. `printf` prints. Its `%d` is a gap that the next value fills, here `day`, and `\n` ends the line. `#include <stdio.h>` brings in printf.

Your gcc line is long; each word earns its place:

```bash
gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all -o hello hello.c
```

`-std=c23` asks for modern C, the 2023 standard. `-Wall -Wextra` turn on warnings, and `-Werror` makes every warning stop the build: in C a warning is often a real bug. `-g` keeps your line numbers for later. `-fsanitize=address,undefined` adds AddressSanitizer and UBSan: helpers that catch memory mistakes and undefined code, naming the line. `-fno-sanitize-recover=all` stops the program at the first. `-o hello` names the program it makes.

## exercise
Warm-up: Type mkdir -p ~/dojo/c and press [[Enter]], then cd ~/dojo/c and [[Enter]]. Type nvim hello.c and press [[Enter]], then i. Type the example by hand, not pasted. Press [[Esc]], type :wq and press [[Enter]].

Real: Type the gcc line from the idea, but start it with dojo run, and press [[Enter]]. The dojo has gcc; your PC does not need it. No news is good news: gcc says nothing when the build is clean. Predict first: what will dojo run ./hello print? Type it and press [[Enter]] to see. Then add a second line under the first printf, `printf("Mohamed is learning C\n");`, save, build again and run again.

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
expect: Day 85: hello from C
expect: Mohamed is learning C
```

## answer
The example, with the second printf under the first.

```file hello.c
#include <stdio.h>

int main(void)
{
    int day = 85;
    printf("Day %d: hello from C\n", day);
    printf("Mohamed is learning C\n");
    return 0;
}
```
```do
dojo run gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all -o hello hello.c
```

## behind
gcc works in steps. It turns your C into assembly: the processor's own instructions, written as words. Then it turns those words into bytes and links them to printf's code in the C library, glibc. Day 105 opens each step; today, just look at the middle one.

```term assembly
the processor's instructions written as short words, one per line, like mov and call
```

```picture
<svg viewBox="0 0 440 64" role="img" aria-label="hello.c goes into gcc, which makes hello; the processor runs hello, which prints a line">
<g data-step="1"><rect class="line" x="4" y="18" width="76" height="28" rx="2"/><text class="ink" x="42" y="37" text-anchor="middle">hello.c</text></g>
<g data-step="2"><path class="line" d="M84 32 H100"/><rect class="mark" x="104" y="18" width="48" height="28" rx="2"/><text class="mark" x="128" y="37" text-anchor="middle">gcc</text><path class="line" d="M156 32 H172"/><rect class="line" x="176" y="18" width="60" height="28" rx="2"/><text class="ink" x="206" y="37" text-anchor="middle">hello</text></g>
<g data-step="3"><path class="line" d="M240 32 H256"/><rect class="line" x="260" y="18" width="176" height="28" rx="2"/><text class="ink" x="348" y="37" text-anchor="middle">Day 85: hello from C</text></g>
</svg>
```

The peek stops gcc after that step and shows main as assembly. Look for 85: `movl $85` puts your number where printf will find it, and `call printf` runs the printing. Your second printf shows as `call puts`: with no `%` in it, gcc swaps in a simpler function. Those few lines are what your processor really does.

```peek
dojo run gcc -std=c23 -O1 -S -fno-asynchronous-unwind-tables -o - hello.c
```

## mistakes
- A missing `;`: gcc names the next line, because only there does it see that one ended.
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
- GCC manual, C dialect options, 16.2: https://gcc.gnu.org/onlinedocs/gcc/C-Dialect-Options.html
- GCC manual, warning options, 16.2: https://gcc.gnu.org/onlinedocs/gcc/Warning-Options.html
- GCC manual, instrumentation options, 16.2: https://gcc.gnu.org/onlinedocs/gcc/Instrumentation-Options.html
- cppreference, main function, 2026-11: https://en.cppreference.com/w/c/language/main_function
- Jens Gustedt, Modern C (C23 edition), chapter 1, 2025: https://gustedt.gitlabpages.inria.fr/modern-c/
