---
id: c-compile-link
title: Preprocess, compile, link: one program
part: 2
minutes: 25
needs: [c-memory-bugs]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: Which kind of memory bug is touching a block after its free?
a: use after free
q: Which flag adds AddressSanitizer to a gcc build?
a: -fsanitize=address
```

## example
One program in three files: score.h says what average looks like, score.c says what it does, main.c uses it.

```file score.h
#ifndef SCORE_H
#define SCORE_H

int average(const int *scores, int count);

#endif
```

```file score.c
#include "score.h"

int average(const int *scores, int count)
{
    int sum = 0;
    for (int i = 0; i < count; i++) {
        sum += scores[i];
    }
    return sum / count;
}
```

main.c:

```c
#include <stdio.h>
#include "score.h"

int main(void)
{
    int week[] = {1200, 1208, 1215, 1199, 1230};
    printf("average %d\n", average(week, 5));
    return 0;
}
```

Built with both .c files on one gcc line, it prints:

```output
average 1210
```

## idea
`gcc main.c score.c` looks like one step. It is four, and each has its own errors:

1. Preprocess: `#include` pastes a file in, as text.
2. Compile: each .c file, with what was pasted into it, alone becomes assembly. No .c file sees another.
3. Assemble: the assembly becomes an object file, `.o`: machine code with holes where other files' functions go.
4. Link: the linker, ld, puts the objects and the C library together and fills every hole. The result is the program.

```term object file
one .c file compiled to machine code, a .o, with holes where other files' names go
```
```term linker
joins object files and libraries into one program and fills each hole with the right address
```

main.c is compiled alone, so before calling average it must know its name, what it takes and what it gives. That line is a declaration. The function itself, with its body, is the definition, and it lives in exactly one .c file. A header holds the declarations, so every file that includes it agrees.

```term header
a .h file of declarations, pasted into each .c file that includes it
```

The `#ifndef`, `#define` and `#endif` lines are an include guard. Pasted a second time into one file, score.h finds SCORE_H defined and adds nothing. Every header gets one, named after its file.

So an error names its step. A misspelt name: the compiler's `implicit declaration of function`. A file left off the gcc line: the linker's `undefined reference`.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/c and press [[Enter]]. Make score.h, score.c and main.c as in the example, by hand, with nvim. Build both: your gcc line, with -o main main.c score.c at its end. Type dojo run ./main and press [[Enter]]. Then see the paste itself: type dojo run gcc -std=c23 -E -P score.c and press [[Enter]]. -E stops after step 1; -P leaves out its line markers. Predict the first line.

Real: Add `best`: it takes the same two arguments and gives the highest score. Declare it in score.h, define it in score.c, and print both from main. Build and run it as main. Print exactly:

```text
average 1210
best 1230
```

Stretch: Build in steps. -c stops after step 3. Type dojo run gcc -std=c23 -Wall -Wextra -Werror -c score.c and press [[Enter]], then the same with main.c. Type dojo run nm main.o and press [[Enter]]: `U` marks a hole, `T` a function this file defines. Then link main.o alone: type dojo run gcc -o main2 main.o and press [[Enter]]. Which program speaks, and which name does it miss?

```hint
In score.h, under average's line: int best(const int *scores, int count); In score.c: int top = scores[0]; then a loop from 1 that keeps the bigger; return top; In main.c, a second line: printf("best %d\n", best(week, 5));
```
```hint
The warm-up's first line is int average(const int *scores, int count); the header, pasted. In the stretch, nm main.o shows U average, U best, T main and U printf. Alone, ld says undefined reference to `average' and to `best': the linker, not the compiler.
```

## check
```check
run: dojo run ./main
in: c
expect: average 1210
expect: best 1230
```

## answer
The declaration in the header, the body in score.c, the call in main.c; both .c files on the gcc line.

```file score.h
#ifndef SCORE_H
#define SCORE_H

int average(const int *scores, int count);
int best(const int *scores, int count);

#endif
```
```file score.c
#include "score.h"

int average(const int *scores, int count)
{
    int sum = 0;
    for (int i = 0; i < count; i++) {
        sum += scores[i];
    }
    return sum / count;
}

int best(const int *scores, int count)
{
    int top = scores[0];
    for (int i = 1; i < count; i++) {
        if (scores[i] > top) {
            top = scores[i];
        }
    }
    return top;
}
```
```file main.c
#include <stdio.h>
#include "score.h"

int main(void)
{
    int week[] = {1200, 1208, 1215, 1199, 1230};
    printf("average %d\n", average(week, 5));
    printf("best %d\n", best(week, 5));
    return 0;
}
```
```do
dojo run gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all -o main main.c score.c
```

## behind
The hole is real bytes. In main.o, the call to average is `e8` and four zero bytes: "call", and an address not known yet. Next to it the object file keeps a relocation, a note for the linker: put average's address here. ld reads every note, lays the functions out in one file, and writes each address in.

```term relocation
a note in an object file: write this name's address at this spot when linking
```

printf's hole is filled later still: it lives in the C library, libc.so.6, which is loaded when the program starts. That is dynamic linking, the ldd list from day 106.

dwl goes through the same four steps. Its Makefile runs one cc line (cc is gcc here) on dwl.c, headers pasted in, linked with wlroots. Day 109 writes such a Makefile.

```term wlroots
the C code dwl is built on: it drives screens, keyboards and the programs' windows
```

```picture
<svg viewBox="0 0 440 84" role="img" aria-label="main.c and score.c are each compiled alone into main.o and score.o; the linker ld joins the two objects into the program main">
<g data-step="1"><rect class="line" x="4" y="8" width="80" height="28" rx="2"/><text class="ink" x="44" y="27" text-anchor="middle">main.c</text><rect class="line" x="4" y="48" width="80" height="28" rx="2"/><text class="ink" x="44" y="67" text-anchor="middle">score.c</text></g>
<g data-step="2"><path class="line" d="M88 22 H124 M116 16 L124 22 L116 28 M88 62 H124 M116 56 L124 62 L116 68"/><rect class="line" x="128" y="8" width="80" height="28" rx="2"/><text class="ink" x="168" y="27" text-anchor="middle">main.o</text><rect class="line" x="128" y="48" width="80" height="28" rx="2"/><text class="ink" x="168" y="67" text-anchor="middle">score.o</text></g>
<g data-step="3"><path class="line" d="M212 22 H230 V62 M212 62 H230 M230 42 H248 M240 36 L248 42 L240 48 M316 42 H352 M344 36 L352 42 L344 48"/><rect class="line" x="252" y="28" width="60" height="28" rx="2"/><text class="ink" x="282" y="47" text-anchor="middle">ld</text><rect class="mark" x="356" y="28" width="80" height="28" rx="2"/><text class="mark" x="396" y="47" text-anchor="middle">main</text></g>
</svg>
```

The peek disassembles main.o and shows each call with its relocation under it: `R_X86_64_PLT32 average-0x4`, then best's and printf's. The -4: a call counts from the end of its four bytes.

```peek
dojo run sh -c 'gcc -std=c23 -c main.c && objdump -dr main.o | grep -A1 call'
```

## mistakes
- A function's body in a header: two .c files include it and the linker finds it twice, `multiple definition`.
- Leaving a .c file off the gcc line: `undefined reference`, from the linker.
- A header with no include guard.

## quiz
```quiz
q: Which gcc flag stops after the preprocessor?
a: -E
q: Which gcc flag makes an object file and stops before linking?
a: -c
q: Which program, two letters, fills the holes in object files?
a: ld
```

## next
Next: make. A Makefile builds only what changed.

## checked
- GCC manual, overall options (-E, -S, -c, -o), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Overall-Options.html
- GCC manual, preprocessor options (-P), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Preprocessor-Options.html
- The C Preprocessor, once-only headers, 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/cpp/Once-Only-Headers.html
- The C Preprocessor, search path, 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/cpp/Search-Path.html
- C23 working draft N3220 (5.1.1.2 translation phases, 6.10.2 conditional inclusion, 6.10.3 source file inclusion), 2024: https://www.open-std.org/jtc1/sc22/wg14/www/docs/n3220.pdf
- GNU Binutils, nm, 2.47: https://sourceware.org/binutils/docs/binutils/nm.html
- GNU Binutils, objdump (-d, -r), 2.47: https://sourceware.org/binutils/docs/binutils/objdump.html
- dwl Makefile, v0.9: https://codeberg.org/dwl/dwl/src/tag/v0.9/Makefile
