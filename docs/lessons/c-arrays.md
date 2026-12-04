---
id: c-arrays
title: Arrays: side by side, and one past the end
part: 2
minutes: 25
needs: [c-types]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: How many bytes does an int take on your PC?
a: 4
q: Which printf gap shows a sizeof?
a: %zu
```

## example
Five scores in one array, added up in a loop:

```c
#include <stdio.h>

int main(void)
{
    int scores[5] = {3, 1, 4, 1, 5};
    int total = 0;
    for (int i = 0; i < 5; i++) {
        total += scores[i];
    }
    printf("first %d, last %d\n", scores[0], scores[4]);
    printf("%zu scores in %zu bytes, total %d\n",
           sizeof scores / sizeof scores[0], sizeof scores, total);
    return 0;
}
```

It prints:

```output
first 3, last 5
5 scores in 20 bytes, total 14
```

## idea
An array is many values of one type, side by side in memory. `int scores[5]` asks for 5 ints in a row: 5 times 4, so 20 bytes. Its size is fixed once it is made.

```term array
values of one type side by side in memory, each reached by its number, like scores[0]
```
```term array index
the number in the brackets: how many values from the start
```

The index counts from the start, so the first is `scores[0]` and the last is `scores[4]`. There is no `scores[5]`. `sizeof scores` is the whole array's bytes; divided by one value's bytes, it gives the count.

```term for loop
for (start; test; step): runs its block while the test holds, doing the step after each turn
```

The loop starts `i` at 0, runs while `i < 5`, and `i++` adds 1 to `i` after each turn. Python's list knows its length and stops you at the end. A C array does not: `scores[5]` reads whatever lies in the next 4 bytes. That is undefined behaviour, and one of the commonest security holes. AddressSanitizer and UBSan catch it while you learn.

```term out of bounds
an index before the start or past the end: undefined in C
```

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/c and press [[Enter]], then nvim arrays.c and [[Enter]]. Type the example by hand. Build it: your gcc line, with -o arrays arrays.c at its end. Type dojo run ./arrays and press [[Enter]]. Then change the 4 in `scores[4]` to 2: predict what prints.

Real: Make arrays.c hold your practice week, `int minutes[7] = {25, 30, 0, 25, 28, 30, 25};`. Print the total, then the best day, numbered from 1, and only those two lines:

```text
total 163 minutes
best day 2: 30 minutes
```

Two days have 30; keep the first.

Stretch: Type the example again in a new file, past.c, but with `i <= 5` in the loop. Predict: does it build? What happens when it runs? Build it with -o past past.c at the end and run it.

```hint
Keep the best index in int best = 0;. In the loop: if (minutes[i] > minutes[best]) { best = i; }. Print best + 1.
```
```hint
It builds. UBSan stops the run with "index 5 out of bounds for type 'int [5]'" and the line. Without -fsanitize it runs and adds whatever lies past the end.
```

## check
```check
run: dojo run ./arrays
in: c
expect: total 163 minutes
expect: best day 2: 30 minutes
```

## answer
One loop adds every day and keeps the first best one.

```file arrays.c
#include <stdio.h>

int main(void)
{
    int minutes[7] = {25, 30, 0, 25, 28, 30, 25};
    int total = 0;
    int best = 0;
    for (int i = 0; i < 7; i++) {
        total += minutes[i];
        if (minutes[i] > minutes[best]) {
            best = i;
        }
    }
    printf("total %d minutes\n", total);
    printf("best day %d: %d minutes\n", best + 1, minutes[best]);
    return 0;
}
```
```do
dojo run gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all -o arrays arrays.c
```

## behind
`scores[i]` is simple arithmetic. The CPU takes the address of `scores[0]` and adds `i` times 4. Nothing checks `i`: the CPU reads whatever bytes it lands on.

AddressSanitizer guards each array with poisoned bytes around it, called a red zone. Touch one and it stops the program.

```term address
a byte's number in memory; each variable starts at one
```
```term red zone
bytes AddressSanitizer marks around each array; touching one stops the program
```

```picture
<svg viewBox="0 0 440 72" role="img" aria-label="scores 0 to 4 are five 4-byte boxes side by side; scores 5 falls in a red zone past the end">
<g data-step="1"><rect class="line" x="4" y="32" width="64" height="28" rx="2"/><text class="ink" x="36" y="51" text-anchor="middle">3</text><rect class="line" x="72" y="32" width="64" height="28" rx="2"/><text class="ink" x="104" y="51" text-anchor="middle">1</text><rect class="line" x="140" y="32" width="64" height="28" rx="2"/><text class="ink" x="172" y="51" text-anchor="middle">4</text><rect class="line" x="208" y="32" width="64" height="28" rx="2"/><text class="ink" x="240" y="51" text-anchor="middle">1</text><rect class="line" x="276" y="32" width="64" height="28" rx="2"/><text class="ink" x="308" y="51" text-anchor="middle">5</text><text class="ink" x="4" y="22">[0] +0</text><text class="ink" x="276" y="22">[4] +16</text></g>
<g data-step="2"><rect class="mark" x="344" y="32" width="92" height="28" rx="2"/><text class="mark" x="390" y="51" text-anchor="middle">red zone</text><text class="mark" x="344" y="22">[5] +20</text></g>
</svg>
```

The peek builds the stretch's past.c with AddressSanitizer alone. Its report counts from the start of main's memory, where `scores` sits at 32. So `[5]`, at +20, is offset 52, and the report says it overflows `scores`.

```peek
dojo run sh -c 'gcc -std=c23 -g -fsanitize=address -o past past.c && ./past'
```

## mistakes
- `scores[5]` in a 5-long array: the last is `scores[4]`.
- `i <= 5` in the loop: one turn too many.
- `sizeof` on an array handed to a function: there it gives an address's size, 8, not the array's; day 110.

## quiz
```quiz
q: In int scores[5], what is the last index?
a: 4
q: How many bytes does int scores[5] take?
a: 20
q: What are AddressSanitizer's guard bytes around an array called?
a: red zone
```

## next
Next: strings. Text in C is an array of bytes, ending in a zero byte.

## checked
- C23 working draft N3220 (6.5.3.2 array subscripting, 6.5.7 one past the end, 6.7.7.3 array declarators, 6.8.6.4 for), 2024: https://www.open-std.org/jtc1/sc22/wg14/www/docs/n3220.pdf
- GCC manual, instrumentation options (-fsanitize=address, undefined), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Instrumentation-Options.html
- AddressSanitizer, its algorithm (red zones, poisoned bytes), 2026-11: https://github.com/google/sanitizers/wiki/AddressSanitizerAlgorithm
- MITRE, CWE Top 25 software weaknesses (out-of-bounds write 5th, read 8th), 2025: https://cwe.mitre.org/top25/archive/2025/2025_cwe_top25.html
