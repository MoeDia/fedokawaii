---
id: c-pointers
title: Pointers: a value that is an address
part: 2
minutes: 25
needs: [c-strings]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: How many bytes does "dwl" take, the zero included?
a: 4
q: Which byte ends every C string?
a: '\0'
```

## example
One int, a pointer to it, and a function that changes it from afar:

```c
#include <stdio.h>

void add(int *total, int minutes)
{
    *total += minutes;
}

int main(void)
{
    int total = 0;
    int *p = &total;
    *p = 25;
    printf("total %d, through p %d\n", total, *p);
    add(&total, 30);
    printf("after add: %d\n", total);
    printf("p takes %zu bytes, total %zu\n", sizeof p, sizeof total);
    return 0;
}
```

It prints:

```output
total 25, through p 25
after add: 55
p takes 8 bytes, total 4
```

## idea
Every variable lives at an address, a byte's number in memory. A pointer is a variable that holds one. `int *p` reads "p points to an int".

```term pointer
a variable that holds an address; its type says what lives there
```

Two signs do all the work. `&total` gives total's address. `*p` goes to the address in p and uses what is there. So `*p = 25;` writes into total, and total prints 25. In a declaration, `int *p`, the star only says p's type; everywhere else, `*p` means go there.

```term &
"address of": &total is where total lives
```
```term * (dereference)
"go there": *p is the value at the address p holds
```

`add` is your own function, above main so main knows it; `void` means it returns nothing. C hands a function copies of its arguments. Given a plain int, `add` would change its own copy. Given `&total`, it changes yours. So a C function can hand back many results.

An array handed to a function arrives as a pointer to its first value, so there `sizeof` measures the pointer, 8 bytes: day 98's warning. GCC warns about it, `-Wsizeof-array-argument`, on by default, and your -Werror stops the build. So a function that takes an array also takes its count.

A pointer set to `nullptr`, new in C23, points nowhere. Older code, dwl too, writes `NULL`. Going there is undefined behaviour; UBSan stops the program.

```term nullptr
C23's pointer to nothing; never use *p on it
```

## exercise
Warm-up: In ~/dojo/c, type nvim pointers.c and press [[Enter]]. Type the example by hand, build it with -o pointers, and run it with dojo run ./pointers. Then change `*p = 25;` to `*p = *p + 10;`: predict all three lines first.

Real: Make pointers.c swap two ratings. Write `void swap(int *a, int *b)` that trades the two values, then call it from main on `int white = 1200, black = 1350;`. Print exactly:

```text
before: white 1200, black 1350
after: white 1350, black 1200
```

Stretch: Add `int *lost = nullptr;` to main, then `printf("%d\n", *lost);`. Predict: does it build? What happens when it runs? Build with your gcc line and run. Take the two lines out again.

```hint
Keep one value aside first: int kept = *a; *a = *b; *b = kept; Call it with the addresses: swap(&white, &black);
```
```hint
It builds. UBSan stops the run: "runtime error: load of null pointer of type 'int'", with the line. Without sanitizers the kernel kills it: Segmentation fault.
```

## check
```check
run: dojo run ./pointers
in: c
expect: before: white 1200, black 1350
expect: after: white 1350, black 1200
```

## answer
`swap` gets two addresses and trades what lives there.

```file pointers.c
#include <stdio.h>

void swap(int *a, int *b)
{
    int kept = *a;
    *a = *b;
    *b = kept;
}

int main(void)
{
    int white = 1200, black = 1350;
    printf("before: white %d, black %d\n", white, black);
    swap(&white, &black);
    printf("after: white %d, black %d\n", white, black);
    return 0;
}
```
```do
dojo run gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all -o pointers pointers.c
```

## behind
To the processor, a pointer is a plain number: 8 bytes, because addresses on x86-64 are 64 bits. Its type is a promise about what lives at that number, so `*p` knows to read 4 bytes as an int.

```picture
<svg viewBox="0 0 440 72" role="img" aria-label="p is an 8-byte box holding total's address; an arrow leads from it to total, a 4-byte box holding 25">
<g data-step="1"><text class="ink" x="300" y="22">total: 4 bytes</text><rect class="line" x="300" y="32" width="96" height="28" rx="2"/><text class="ink" x="348" y="51" text-anchor="middle">25</text></g>
<g data-step="2"><text class="ink" x="4" y="22">p: 8 bytes</text><rect class="mark" x="4" y="32" width="192" height="28" rx="2"/><text class="mark" x="100" y="51" text-anchor="middle">&amp;total</text><path class="line" d="M200 46 H292 M284 40 L292 46 L284 52"/></g>
</svg>
```

The peek shows gcc's own translation of pointers.c into instructions, before they become machine code. Find two `leaq` lines, `leaq -4(%rbp)` and `leaq -8(%rbp)`: that is main's `swap(&white, &black)`. The instruction loads an address: white and black live 4 and 8 bytes below the frame's base, `%rbp`.

```term leaq
"load effective address": works out an address, the instruction behind &
```

```peek
dojo run sh -c 'gcc -std=c23 -S -o - pointers.c | grep leaq'
```

## mistakes
- `int *p; *p = 25;`: p was never given an address; -Wall says p is used uninitialized, and -Werror stops the build.
- Forgetting the `&`: `swap(white, black)` hands over two ints, not addresses; gcc refuses.
- `sizeof` on an array a function was given: it measures the pointer; pass the count too.

## quiz
```quiz
q: Which sign gives a variable's address?
a: &
q: How many bytes does a pointer take on your PC?
a: 8
q: What is C23's pointer to nothing called?
a: nullptr
```

## next
Next: structs. Your own types, a few fields side by side under one name.

## checked
- cppreference, pointer declaration, 2026-11: https://en.cppreference.com/w/c/language/pointer
- cppreference, member access and indirection operators, 2026-11: https://en.cppreference.com/w/c/language/operator_member_access
- cppreference, nullptr (C23), 2026-11: https://en.cppreference.com/w/c/language/nullptr
- GCC manual, warning options (-Wsizeof-array-argument), 16.2: https://gcc.gnu.org/onlinedocs/gcc/Warning-Options.html
- Jens Gustedt, Modern C (C23 edition), 2025: https://gustedt.gitlabpages.inria.fr/modern-c/
- Beej's Guide to C Programming, pointers, 2025: https://beej.us/guide/bgc/html/split/pointers.html
