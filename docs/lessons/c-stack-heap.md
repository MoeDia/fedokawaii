---
id: c-stack-heap
title: Stack and heap: where values live, how long
part: 2
minutes: 25
needs: [c-structs]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: Which sign reaches a field through a pointer?
a: ->
q: How many bytes does a pointer take on your PC?
a: 8
```

## example
Three values with three lifetimes: one per call, one for the whole run, one until you free it:

```c
#include <stdio.h>
#include <stdlib.h>

int visit(void)
{
    static int count = 0;
    int fresh = 0;
    count++;
    fresh++;
    printf("count %d, fresh %d\n", count, fresh);
    return count;
}

int main(void)
{
    visit();
    visit();
    int *kept = malloc(sizeof *kept);
    if (kept == nullptr) {
        return 1;
    }
    *kept = visit();
    printf("kept %d on the heap\n", *kept);
    free(kept);
    return 0;
}
```

It prints:

```output
count 1, fresh 1
count 2, fresh 1
count 3, fresh 1
kept 3 on the heap
```

## idea
A variable lives somewhere in RAM, and for a while. C has three places that matter: the stack, static memory, and the heap.

The stack holds a function's own variables. Each call gets a fresh frame on top; when the function returns, its frame is gone. So `fresh` starts at 0 on every call.

```term stack
memory for each call's own variables; a frame is added on a call and gone on its return
```
```term frame
one call's space on the stack: its variables and where to go back to
```

A `static` variable lives in static memory: it is made once, before main, and lasts the whole run. So `count` keeps counting.

```term static
a variable made once that lasts the whole run, even inside a function
```

The heap is memory you ask for while the program runs. `malloc` gives you bytes there and their address; they stay until you hand them back with `free`. Both come from `<stdlib.h>`. Here the int outlives the call that made its value. `sizeof *kept` asks for exactly what kept points to. malloc can fail and give `nullptr`, so check it. Day 109 is all malloc and free.

```term heap
memory asked for while the program runs; it stays until it is freed
```

Python decides all this for you and cleans up after you. C makes you choose, which is why it is fast and why it is easy to get wrong. The classic slip: handing back the address of a stack variable. Its frame is gone, so the address points at whatever the next call puts there.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/c and press [[Enter]], then nvim stack.c and [[Enter]]. Type the example by hand. Build it: your gcc line, with -o stack stack.c at its end. Type dojo run ./stack and press [[Enter]]. Then take `static` out: predict the four lines first.

Real: Make stack.c hand out numbers. Write `int next_id(void)` that gives 1, then 2, then 3 on each call, using a static. Then write `int *new_score(int value)` that puts value in a malloc'd int and returns its address. In main, print three ids, then make a score of 42, print it, and free it. Print exactly:

```text
id 1
id 2
id 3
score 42 on the heap
```

Stretch: In a new file, gone.c, write `int *make(void)` that returns `&n` for a local `int n = 5;`. Let main return `*make()`. Predict: does it build? Build it with -o gone gone.c and read what gcc says. Then explain it back: type nvim ~/notes/explain-c-stack-heap.md and press [[Enter]], then i. In a few sentences of your own: which values would you put on the stack, which on the heap, and why? Press [[Esc]], type :wq and press [[Enter]], then read the second hint.

```hint
In next_id: static int id = 0; id++; return id; In new_score: int *score = malloc(sizeof *score); then the nullptr check, *score = value; return score; In main, keep it: int *score = new_score(42); and free(score); after printing.
```
```hint
It does not build. gcc says "function returns address of local variable", and -Werror stops it. n's frame is gone the moment make returns.

Your words should say: the stack holds a call's own variables and is cleared on return; it is fast and small, about 8 MB; the heap holds what must outlive its call, or is big, or has a size known only while running; heap memory stays until free.
```

## check
```check
run: dojo run ./stack
in: c
expect: id 1
expect: id 2
expect: id 3
expect: score 42 on the heap
```

## answer
A static counts across calls; malloc's int outlives new_score.

```file stack.c
#include <stdio.h>
#include <stdlib.h>

int next_id(void)
{
    static int id = 0;
    id++;
    return id;
}

int *new_score(int value)
{
    int *score = malloc(sizeof *score);
    if (score == nullptr) {
        return nullptr;
    }
    *score = value;
    return score;
}

int main(void)
{
    for (int i = 0; i < 3; i++) {
        printf("id %d\n", next_id());
    }
    int *score = new_score(42);
    if (score == nullptr) {
        return 1;
    }
    printf("score %d on the heap\n", *score);
    free(score);
    return 0;
}
```
```do
dojo run gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all -o stack stack.c
```

## behind
The kernel gives every process its own map of memory. The stack sits near the top of it and grows down as calls nest. The heap sits low, above the program's own code, and grows up as you malloc.

```picture
<svg viewBox="0 0 440 72" role="img" aria-label="a memory strip: program code and statics at the low end, the heap growing up from it, free space, and the stack growing down from the high end">
<g data-step="1"><rect class="line" x="4" y="32" width="112" height="28" rx="2"/><text class="ink" x="60" y="51" text-anchor="middle">code, static</text><text class="ink" x="4" y="22">low addresses</text></g>
<g data-step="2"><rect class="mark" x="120" y="32" width="72" height="28" rx="2"/><text class="mark" x="156" y="51" text-anchor="middle">heap</text><path class="line" d="M196 46 H228 M220 40 L228 46 L220 52"/></g>
<g data-step="3"><text class="ink" x="268" y="51" text-anchor="middle">free</text><path class="line" d="M308 46 H340 M316 40 L308 46 L316 52"/><rect class="mark" x="344" y="32" width="92" height="28" rx="2"/><text class="mark" x="390" y="51" text-anchor="middle">stack</text><text class="ink" x="436" y="22" text-anchor="end">high addresses</text></g>
</svg>
```

The stack is small and fast: a call moves one CPU register, `%rsp`, by the frame's size. Its limit is about 8 MB: `ulimit -s` says 8192, in pieces of 1024 bytes. A function that calls itself with no end fills it, and the program dies of a stack overflow. The heap can take the RAM that is free, but each malloc has to find room, and each needs a free.

```term stack overflow
calls nested so deep the stack is full; the program is killed
```
```term ASLR
address space layout randomization: the kernel puts stack and heap at new addresses each run
```

The peek reads a running program's own memory map from the kernel: here grep's own. Find `[heap]`, low, and `[stack]`, high, starting with 7ff. Run it twice: ASLR moves the addresses, so attackers cannot guess them.

```peek
dojo run grep -E 'heap|stack' /proc/self/maps
```

## mistakes
- Returning `&` of a local: its frame is gone; gcc refuses.
- A malloc with no free: the bytes stay taken until the program ends; LeakSanitizer, part of AddressSanitizer, reports it at exit.
- Using a malloc'd pointer without checking for `nullptr`.

## quiz
```quiz
q: Which keyword makes a variable inside a function last the whole run?
a: static
q: Which call gives back memory from malloc?
a: free
q: Which grows down as calls nest, the stack or the heap?
a: stack
```

## next
Next: malloc and free in full. Memory you ask for, use, and give back.

## checked
- C23 working draft N3220 (6.2.4 storage durations and lifetime, 7.24.3 malloc and free), 2024: https://www.open-std.org/jtc1/sc22/wg14/www/docs/n3220.pdf
- GCC manual, warning options (-Wreturn-local-addr, on by default), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Warning-Options.html
- Linux man-pages, proc_pid_maps(5), 6.19: https://man7.org/linux/man-pages/man5/proc_pid_maps.5.html
- Linux man-pages, getrlimit(2), RLIMIT_STACK, 6.19: https://man7.org/linux/man-pages/man2/getrlimit.2.html
- Linux man-pages, malloc(3), the heap and sbrk, 6.19: https://man7.org/linux/man-pages/man3/malloc.3.html
- Linux man-pages, proc_sys_kernel(5), randomize_va_space, 6.19: https://man7.org/linux/man-pages/man5/proc_sys_kernel.5.html
- GCC manual, instrumentation options (LeakSanitizer in -fsanitize=address), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Instrumentation-Options.html
