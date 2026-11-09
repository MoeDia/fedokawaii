---
id: c-malloc-free
title: malloc and free: ask, use, give back
part: 2
minutes: 25
needs: [c-stack-heap]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: Which keyword makes a variable inside a function last the whole run?
a: static
q: Which call gives back memory from malloc?
a: free
```

## example
A list of scores that grows while the program runs. It starts with room for two and doubles when it is full:

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    size_t count = 0, room = 2;
    int *scores = malloc(room * sizeof *scores);
    if (scores == nullptr) {
        return 1;
    }
    int games[] = {1200, 1208, 1215, 1199, 1230};
    for (size_t i = 0; i < 5; i++) {
        if (count == room) {
            room *= 2;
            int *bigger = realloc(scores, room * sizeof *scores);
            if (bigger == nullptr) {
                free(scores);
                return 1;
            }
            scores = bigger;
            printf("room for %zu\n", room);
        }
        scores[count++] = games[i];
    }
    printf("%zu scores, last %d\n", count, scores[count - 1]);
    free(scores);
    return 0;
}
```

It prints:

```output
room for 4
room for 8
5 scores, last 1230
```

## idea
An array's size is fixed when you write the code. The heap lets the run decide: five games today, fifty tomorrow.

`malloc(n)` gives you n bytes and their address, or `nullptr` when there is no room. For n ints, ask for `n * sizeof *p`: the size of what p points to, so the line stays right if the type changes. Sizes and counts are `size_t`, the unsigned type `sizeof` gives; printf shows it with `%zu`.

```term malloc
asks the heap for bytes and gives their address, or nullptr; they hold leftovers until written
```

`calloc(count, size)` does the same for count things of one size, and sets every byte to 0. `realloc(p, size)` makes a block bigger or smaller. It may have to move it: then it copies your values to the new place, frees the old one, and gives the new address. If it fails, it gives `nullptr` and the old block is still yours, so keep the old address until realloc succeeds. That is why the example writes into `bigger` first.

```term realloc
resizes a heap block, moving and copying it when it must; on failure the old block stays as it was
```

Every block gets exactly one `free`, after its last use. `free(nullptr)` does nothing, so a pointer set to `nullptr` and never filled is safe to free. Doubling the room, not adding one, keeps the copies rare: five scores cost two reallocs, a thousand cost nine.

## exercise
Warm-up: In ~/dojo/c, type nvim grow.c and press [[Enter]]. Type the example by hand, build it with -o grow, and run it with dojo run ./grow. Then start room at 1: predict the lines before you run it.

Real: Write join.c with `char *join(const char *first, const char *last)` that gives a new string on the heap: first, a space, last. `const` says join only reads through those pointers. Measure both with strlen, malloc exactly what is needed (do not forget the byte for '\0'), and copy with memcpy, all from `<string.h>`. In main, join "Mohamed" and "Eldoush", print it and its length, then free it. Print exactly:

```text
Mohamed Eldoush
length 15
```

Stretch: C23 added `strdup` to `<string.h>`: it mallocs a copy of a string. Use it to copy the joined name, change the copy's first letter to 'm', and print both. Count the frees your program now needs.

```hint
Two lengths a and b: the new string needs a + 1 + b + 1 bytes. memcpy(name, first, a); then name[a] = ' '; then memcpy(name + a + 1, last, b); then name[a + 1 + b] = '\0';
```
```hint
The warm-up from 1: room for 2, room for 4, room for 8, then 5 scores, last 1230. In the stretch, strdup's copy is its own block: two mallocs, two frees.
```

## check
```check
run: dojo run ./join
in: c
expect: Mohamed Eldoush
expect: length 15
```

## answer
Measure, malloc one more byte than the letters, copy, end with '\0'.

```file join.c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

char *join(const char *first, const char *last)
{
    size_t a = strlen(first), b = strlen(last);
    char *name = malloc(a + 1 + b + 1);
    if (name == nullptr) {
        return nullptr;
    }
    memcpy(name, first, a);
    name[a] = ' ';
    memcpy(name + a + 1, last, b);
    name[a + 1 + b] = '\0';
    return name;
}

int main(void)
{
    char *name = join("Mohamed", "Eldoush");
    if (name == nullptr) {
        return 1;
    }
    printf("%s\n", name);
    printf("length %zu\n", strlen(name));
    free(name);
    return 0;
}
```
```do
dojo run gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all -o join join.c
```

## behind
malloc is a function in the C library, glibc, not the kernel. It asks the kernel for memory in big pieces and cuts them into your blocks. Small blocks come from the heap you saw on day 102. A big block, 128 KiB or more at first, gets its own pages straight from the kernel with mmap, and free gives them straight back.

Next to each block malloc keeps a few bytes of its own: how big the block is, for free. malloc also rounds up: ask for 20 and you get 24. Writing a few bytes past that lands on the next block's record, and the program breaks later, somewhere else. Day 104 catches that.

```picture
<svg viewBox="0 0 440 72" role="img" aria-label="a heap block: malloc's size record, your 20 bytes where p points, 4 spare bytes from rounding up to 24, then the next block's size record, which a write past the end hits">
<g data-step="1"><rect class="line" x="4" y="32" width="64" height="28" rx="2"/><text class="ink" x="36" y="51" text-anchor="middle">size</text></g>
<g data-step="2"><rect class="mark" x="76" y="32" width="160" height="28" rx="2"/><text class="mark" x="156" y="51" text-anchor="middle">your 20 bytes</text><text class="mark" x="76" y="22">p points here</text><rect class="line" x="244" y="32" width="32" height="28" rx="2"/><text class="ink" x="260" y="51" text-anchor="middle">+4</text></g>
<g data-step="3"><rect class="line" x="284" y="32" width="152" height="28" rx="2"/><text class="ink" x="360" y="51" text-anchor="middle">next block's size</text><text class="ink" x="436" y="22" text-anchor="end">a write past the end</text></g>
</svg>
```

The peek lists the libraries your build loads. Your gcc line adds `libasan.so.8`: AddressSanitizer brings its own malloc and free, and they watch every byte. That is how your builds catch bugs.

```peek
dojo run ldd ./grow
```

## mistakes
- `malloc(n)` for n ints: that is n bytes. Write `n * sizeof *p`.
- `p = realloc(p, size);` loses the old block when realloc fails. Keep it in a second pointer first.
- Forgetting the byte for '\0' when a string goes on the heap.

## quiz
```quiz
q: Which call gives memory with every byte set to 0?
a: calloc
q: Which call makes a heap block bigger, moving it if it must?
a: realloc
q: What does free(nullptr) do?
a: nothing
```

## next
Next: memory bugs. Writing past the end, using freed memory, freeing twice, forgetting to free, and the tools that catch each one.

## checked
- cppreference, malloc, 2026-11: https://en.cppreference.com/w/c/memory/malloc
- cppreference, calloc, 2026-11: https://en.cppreference.com/w/c/memory/calloc
- cppreference, realloc, 2026-11: https://en.cppreference.com/w/c/memory/realloc
- cppreference, strdup (C23), 2026-11: https://en.cppreference.com/w/c/string/byte/strdup
- Linux man-pages, mallopt(3), M_MMAP_THRESHOLD 128*1024, 2026-11: https://man7.org/linux/man-pages/man3/mallopt.3.html
- Jens Gustedt, Modern C (C23 edition), 2025: https://gustedt.gitlabpages.inria.fr/modern-c/
- Beej's Guide to C Programming, manual memory allocation, 2025: https://beej.us/guide/bgc/html/split/manual-memory-allocation.html
