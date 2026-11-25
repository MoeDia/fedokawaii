---
id: c-memory-bugs
title: Memory bugs: ASan and valgrind catch them
part: 2
minutes: 25
needs: [c-malloc-free]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: Which call makes a heap block bigger, moving it if it must?
a: realloc
q: What does free(nullptr) do?
a: nothing
```

## example
A habit that makes two bugs harmless. Free through the pointer's address and leave `nullptr` behind:

```c
#include <stdio.h>
#include <stdlib.h>

void drop(int **p)
{
    free(*p);
    *p = nullptr;
}

int main(void)
{
    int *best = malloc(sizeof *best);
    if (best == nullptr) {
        return 1;
    }
    *best = 1230;
    printf("best %d\n", *best);
    drop(&best);
    drop(&best);
    printf("best is %s\n", best == nullptr ? "gone" : "still here");
    return 0;
}
```

It prints:

```output
best 1230
best is gone
```

The second drop frees `nullptr`, which does nothing. `int **p` is the address of a pointer, so drop can change the caller's own pointer. `c ? a : b` is Python's `a if c else b`.

## idea
Four memory bugs. Bugs like these are around 70% of the Chromium browser's serious security holes.

- Overflow: reading or writing past the end of a block.
- Use after free: touching a block after its free.
- Double free: freeing one block twice.
- Leak: never freeing a block.

The first three may do nothing visible for weeks, then break something far away. So you build with a checker that stops at the first wrong byte.

Your gcc line has one. `-fsanitize=address` builds AddressSanitizer, ASan, into the program: every load and store is checked. The `ERROR` line of its report names the bug: `heap-buffer-overflow`, `heap-use-after-free` or `attempting double-free`. The first `#` line naming your file gives the function and line. At exit it lists blocks never freed: `Direct leak of 4 byte(s)`.

```term AddressSanitizer
a checker gcc builds in with -fsanitize=address; it stops at the first bad memory access
```

gcc catches some bugs before the run: `free(p)` then `p[0]` in one function is a `-Wuse-after-free` error. ASan catches the rest, across functions.

valgrind is a second checker. It runs a build without -fsanitize on a simulated CPU, 20 to 30 times slower. It does not stop: it reports every bug, and with `--leak-check=full` the bytes "definitely lost".

```term valgrind
runs an unchanged program on a simulated CPU and reports every bad access and leak, slowly
```

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/c and press [[Enter]], then nvim drop.c and [[Enter]]. Type the example by hand. Build it: your gcc line, with -o drop drop.c at its end. Type dojo run ./drop and press [[Enter]]. Then delete the line `*p = nullptr;`, build and run again: predict ASan's `ERROR` line.

Real: This program has three memory bugs. Type it into a new file, scores.c, then type cp scores.c broken.c and press [[Enter]]: the copy is for the stretch. Build and run scores.c as scores. Fix the bug ASan reports, build, run, and repeat until ASan says nothing.

The program.

```c
#include <stdio.h>
#include <stdlib.h>

int *week(void)
{
    int *days = malloc(5 * sizeof *days);
    if (days == nullptr) {
        return nullptr;
    }
    for (int i = 0; i <= 5; i++) {
        days[i] = 20 + i * 5;
    }
    return days;
}

int total(int *days)
{
    int sum = 0;
    for (int i = 0; i < 5; i++) {
        sum += days[i];
    }
    free(days);
    return sum;
}

int main(void)
{
    int *days = week();
    int *goal = malloc(sizeof *goal);
    if (days == nullptr || goal == nullptr) {
        return 1;
    }
    *goal = 150;
    printf("total %d minutes\n", total(days));
    printf("first day %d minutes\n", days[0]);
    printf("goal %d met\n", *goal);
    return 0;
}
```

It must print exactly this.

```text
total 150 minutes
first day 21 minutes
goal 150 met
```

Stretch: Build broken.c without the sanitizer: `dojo run gcc -std=c23 -Wall -Wextra -g -o broken broken.c`. Then run `dojo run valgrind --leak-check=full ./broken`. Find all three bugs in one report, and see that the three lines print anyway.

```hint
ASan's reports come one at a time: heap-buffer-overflow in week at line 11 (the loop's <= 5), then heap-use-after-free in main at line 35 (total freed days), then a leak of 4 bytes, goal's line. Let total only add; free days in main after its last use, and free goal.
```
```hint
The warm-up: the second drop frees the same block again, and ASan stops with "attempting double-free". In the stretch, valgrind says Invalid write of size 4, Invalid read of size 4, and definitely lost: 4 bytes in 1 blocks.
```

## check
```check
run: dojo run ./scores
in: c
expect: total 150 minutes
expect: first day 21 minutes
expect: goal 150 met
```

## answer
The loop stops at 4, total only reads, main frees each block once, after its last use.

```file scores.c
#include <stdio.h>
#include <stdlib.h>

int *week(void)
{
    int *days = malloc(5 * sizeof *days);
    if (days == nullptr) {
        return nullptr;
    }
    for (int i = 0; i < 5; i++) {
        days[i] = 20 + i * 5;
    }
    return days;
}

int total(const int *days)
{
    int sum = 0;
    for (int i = 0; i < 5; i++) {
        sum += days[i];
    }
    return sum;
}

int main(void)
{
    int *days = week();
    int *goal = malloc(sizeof *goal);
    if (days == nullptr || goal == nullptr) {
        free(days);
        free(goal);
        return 1;
    }
    *goal = 150;
    printf("total %d minutes\n", total(days));
    printf("first day %d minutes\n", days[0]);
    printf("goal %d met\n", *goal);
    free(days);
    free(goal);
    return 0;
}
```
```do
dojo run gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all -o scores scores.c
```

## behind
ASan keeps a second, smaller copy of memory: the shadow. One shadow byte tells about 8 bytes of yours. `00` means all 8 are yours; `01` to `07`, only that many at the start. Other values mean none: `fa` is a red zone around a heap block, `fd` is freed memory. Before each load and store, gcc's added code reads the shadow byte first.

A malloc of 20 bytes, the five days, looks like this in the shadow. The sixth day's write lands in the byte marked 04 past its 4 good bytes, so the report points there: `[04]`.

```picture
<svg viewBox="0 0 440 120" role="img" aria-label="memory in boxes of 8 bytes: a red zone, 8, 8 and 4 of 8 bytes yours, 20 in all, then red zones; under each box its one shadow byte: fa, 00, 00, 04, fa, fa">
<g data-step="1"><text class="ink" x="8" y="22">memory, 8 bytes a box</text><rect class="line" x="8" y="30" width="64" height="24" rx="2"/><rect class="mark" x="80" y="30" width="64" height="24" rx="2"/><text class="mark" x="112" y="47" text-anchor="middle">8</text><rect class="mark" x="152" y="30" width="64" height="24" rx="2"/><text class="mark" x="184" y="47" text-anchor="middle">8</text><rect class="mark" x="224" y="30" width="64" height="24" rx="2"/><text class="mark" x="256" y="47" text-anchor="middle">4 of 8</text><rect class="line" x="296" y="30" width="64" height="24" rx="2"/><rect class="line" x="368" y="30" width="64" height="24" rx="2"/></g>
<g data-step="2"><rect class="line" x="8" y="66" width="64" height="24" rx="2"/><text class="ink" x="40" y="83" text-anchor="middle">fa</text><rect class="line" x="80" y="66" width="64" height="24" rx="2"/><text class="ink" x="112" y="83" text-anchor="middle">00</text><rect class="line" x="152" y="66" width="64" height="24" rx="2"/><text class="ink" x="184" y="83" text-anchor="middle">00</text><rect class="line" x="224" y="66" width="64" height="24" rx="2"/><text class="mark" x="256" y="83" text-anchor="middle">04</text><rect class="line" x="296" y="66" width="64" height="24" rx="2"/><text class="ink" x="328" y="83" text-anchor="middle">fa</text><rect class="line" x="368" y="66" width="64" height="24" rx="2"/><text class="ink" x="400" y="83" text-anchor="middle">fa</text><text class="ink" x="8" y="114">shadow, 1 byte a box</text></g>
</svg>
```

A freed block stays marked `fd` for a while, in a quarantine, before malloc hands it out again. A use after free in that time is caught. The red zone's size is one of ASan's options; the peek asks a program for its own setting.

```peek
dojo run sh -c 'ASAN_OPTIONS=help=1 ./scores 2>&1 | grep -A1 -E "^\s+redzone$"'
```

## mistakes
- Reading only the last lines of an ASan report: the `ERROR` line says what, the first `#` line with your file says where.
- Freeing inside a helper that only should read: the caller still uses the block.
- Running valgrind on an ASan build: ASan quits and valgrind sees nothing. Build without -fsanitize first.

## quiz
```quiz
q: Which kind of memory bug is touching a block after its free?
a: use after free
q: Which checker runs an unchanged program on a simulated CPU?
a: valgrind
q: Which flag adds AddressSanitizer to a gcc build?
a: -fsanitize=address
```

## next
Next: preprocess, compile, link. Headers and two files make one program.

## checked
- GCC manual, instrumentation options (-fsanitize=address, ASAN_OPTIONS), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Instrumentation-Options.html
- GCC manual, warning options (-Wuse-after-free), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Warning-Options.html
- AddressSanitizer, its algorithm (shadow memory, red zones, quarantine), 2026-11: https://github.com/google/sanitizers/wiki/AddressSanitizerAlgorithm
- Valgrind quick start (20 to 30 times slower, 3.28 here), 2026-11: https://valgrind.org/docs/manual/quick-start.html
- Valgrind Memcheck manual (definitely lost), 2026-11: https://valgrind.org/docs/manual/mc-manual.html
- Chromium project, memory safety (around 70%), 2026-11: https://www.chromium.org/Home/chromium-security/memory-safety/
- C23 working draft N3220 (7.24.3.3 free, 6.5.16 the conditional operator), 2024: https://www.open-std.org/jtc1/sc22/wg14/www/docs/n3220.pdf
