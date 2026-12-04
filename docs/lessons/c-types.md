---
id: c-types
title: Types: how many bytes, and what they mean
part: 2
minutes: 25
needs: [c-first-program]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: Which gcc flag turns every warning into a stop?
a: -Werror
q: In printf, which two characters make a gap for a whole number?
a: %d
```

## example
Four types, each asked its size with sizeof:

```c
#include <stdint.h>
#include <stdio.h>

int main(void)
{
    char letter = 'A';
    int day = 100;
    bool done = false;
    uint8_t level = 255;
    printf("char: %zu byte, 'A' is %d\n", sizeof letter, letter);
    printf("int: %zu bytes, day %d\n", sizeof day, day);
    printf("bool: %zu byte, done is %d\n", sizeof done, done);
    level = level + 1;
    printf("uint8_t: %zu byte, 255 + 1 is %d\n", sizeof level, level);
    return 0;
}
```

It prints:

```output
char: 1 byte, 'A' is 65
int: 4 bytes, day 112
bool: 1 byte, done is 0
uint8_t: 1 byte, 255 + 1 is 0
```

## idea
Memory is a long row of bytes, each a number from 0 to 255. A type tells C two things: how many bytes a value takes, and what those bytes mean.

```term bit
one 0 or 1, the smallest piece of memory
```
```term byte
8 bits, one small number from 0 to 255; memory is a row of them
```
```term C type
how many bytes a value takes, and how C reads them
```
```term sizeof
bytes a value takes: sizeof day, or sizeof(int8_t), a type in brackets; printf shows it with %zu
```

A `char` is one byte. `'A'` is not a letter inside; it is the number 65, and printf's `%d` shows that number. An `int` is 4 bytes here: whole numbers from about minus two billion to plus two billion. In C23, `bool` is built in: `true` is 1, `false` is 0.

`int` has at least 16 bits, and each PC picks the rest. When the size matters, say it: `<stdint.h>` gives fixed widths. `int32_t` is always 32 bits, `uint8_t` always 8. The u means unsigned: no minus sign, so 0 to 255.

```term fixed width
a type whose size is in its name, like int32_t: the same on every PC
```

Past the top, an unsigned type wraps round to 0: 256 does not fit in a uint8_t, so level keeps 0. A signed `int` must never go past its top: that is undefined, and UBSan stops the program.

```term undefined behaviour
code C gives no meaning to: the program may do anything, so it must never happen
```

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/c and press [[Enter]], then nvim types.c and [[Enter]]. Type the example by hand. Press [[Ctrl+R]] and type gcc: your gcc line comes back. Build with -o types types.c at its end, in place of hello's. Type dojo run ./types and press [[Enter]]. In `char letter = 'A';`, change A to B: predict the number first, then build and run.

Real: Make types.c print the fixed widths, one line each, in this order, and nothing else:

```text
int8_t: 8 bits, -128 to 127
int16_t: 16 bits, -32768 to 32767
int32_t: 32 bits, -2147483648 to 2147483647
int64_t: 64 bits
```

Use sizeof times 8 for the bits. `<stdint.h>` names each limit: `INT8_MIN`, `INT8_MAX`, and so on up to 32. Each fits `%d`.

Stretch: In a new file, big.c, put `#include <limits.h>` above `#include <stdio.h>`. In main, set `int big = INT_MAX;`, then `big = big + 1;`, and print big. Predict: does it build? Does it run to the end? Build it with -o big big.c at the end, and run ./big the same way.

```hint
One line is printf("int8_t: %zu bits, %d to %d\n", sizeof(int8_t) * 8, INT8_MIN, INT8_MAX); the int64_t line has no limits.
```
```hint
The stretch builds: gcc does not work out what big holds at each line. UBSan does: it stops at "signed integer overflow" and names the line.
```

## check
```check
run: dojo run ./types
in: c
expect: int8_t: 8 bits, -128 to 127
expect: int16_t: 16 bits, -32768 to 32767
expect: int32_t: 32 bits, -2147483648 to 2147483647
expect: int64_t: 64 bits
```

## answer
Four lines, each a fixed width, its bits and its limits.

```file types.c
#include <stdint.h>
#include <stdio.h>

int main(void)
{
    printf("int8_t: %zu bits, %d to %d\n", sizeof(int8_t) * 8, INT8_MIN, INT8_MAX);
    printf("int16_t: %zu bits, %d to %d\n", sizeof(int16_t) * 8, INT16_MIN, INT16_MAX);
    printf("int32_t: %zu bits, %d to %d\n", sizeof(int32_t) * 8, INT32_MIN, INT32_MAX);
    printf("int64_t: %zu bits\n", sizeof(int64_t) * 8);
    return 0;
}
```
```do
dojo run gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all -o types types.c
```

## behind
Your `int day = 100;` takes 4 bytes in a row. Your processor, an x86-64, stores the smallest byte first: 100, then 0, 0, 0. Read in the wrong order, the same bytes would mean a far bigger number. That is why the type matters: the bytes alone say nothing.

```term little-endian
storing a number's smallest byte first, as x86-64 processors do
```

```picture
<svg viewBox="0 0 440 72" role="img" aria-label="char letter is one byte holding 65; int day is four bytes holding 100, 0, 0, 0">
<g data-step="1"><text class="ink" x="4" y="22">char letter</text><rect class="line" x="4" y="32" width="48" height="28" rx="2"/><text class="ink" x="28" y="51" text-anchor="middle">65</text></g>
<g data-step="2"><text class="ink" x="120" y="22">int day: 4 bytes</text><rect class="mark" x="120" y="32" width="48" height="28" rx="2"/><text class="mark" x="144" y="51" text-anchor="middle">100</text><rect class="line" x="172" y="32" width="48" height="28" rx="2"/><text class="ink" x="196" y="51" text-anchor="middle">0</text><rect class="line" x="224" y="32" width="48" height="28" rx="2"/><text class="ink" x="248" y="51" text-anchor="middle">0</text><rect class="line" x="276" y="32" width="48" height="28" rx="2"/><text class="ink" x="300" y="51" text-anchor="middle">0</text></g>
<g data-step="3"><path class="line" d="M330 46 H346"/><text class="ink" x="352" y="51">smallest first</text></g>
</svg>
```

The peek asks gcc itself which sizes it uses on this PC. Find `__SIZEOF_INT__ 4`, `__SIZEOF_SHORT__ 2` and `__CHAR_BIT__ 8`, the bits in one byte.

```peek
dojo run sh -c 'gcc -dM -E - < /dev/null | grep -E "SIZEOF_(SHORT|INT|LONG)__|CHAR_BIT"'
```

## mistakes
- Printing sizeof with `%d`: it is a size, so `%zu`; -Wall warns and -Werror stops the build.
- Thinking `char` holds a letter: it holds a number, and `'A'` is 65.
- Counting on `int` being 4 bytes: when it matters, use `int32_t`.
- Letting a signed `int` pass its top: undefined; UBSan stops it.

## quiz
```quiz
q: How many bytes does a char take?
a: 1
q: What does 255 + 1 give in a uint8_t?
a: 0
q: Which printf gap shows a sizeof?
a: %zu
```

## next
Next: arrays. Many values of one type, side by side in memory, and what lies one past the end.

## checked
- C23 working draft N3220 (6.2.5 and 6.3.1.3 types and unsigned wrap, 6.5.1 overflow, 6.5.4.4 sizeof, 7.22.1.1 exact widths), 2024: https://www.open-std.org/jtc1/sc22/wg14/www/docs/n3220.pdf
- C23 working draft N3220 (5.2.5.3.2 limits.h: an int has 16 bits at least, 6.4.1 bool a keyword), 2024: https://www.open-std.org/jtc1/sc22/wg14/www/docs/n3220.pdf
- GCC manual, C dialect options, 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/C-Dialect-Options.html
- GCC manual, instrumentation options (-fsanitize=undefined, signed overflow), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Instrumentation-Options.html
- GCC manual, preprocessor options (-dM), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Preprocessor-Options.html
- x86-64 psABI, sizes of the basic types, 2026-11: https://gitlab.com/x86-psABIs/x86-64-ABI/-/blob/master/x86-64-ABI/low-level-sys-info.tex
