---
id: c-strings
title: Strings: bytes that end in a zero
part: 2
minutes: 25
needs: [c-arrays]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: In int scores[5], what is the last index?
a: 4
q: What number is 'A' inside a char?
a: 65
```

## example
A name, its bytes, and a zero put in the middle:

```c
#include <stdio.h>
#include <string.h>

int main(void)
{
    char name[] = "Mohamed";
    printf("%s: %zu letters, %zu bytes\n", name, strlen(name), sizeof name);
    printf("%d", name[0]);
    for (size_t i = 1; i < sizeof name; i++) {
        printf(" %d", name[i]);
    }
    printf("\n");
    name[3] = '\0';
    printf("%s\n", name);
    return 0;
}
```

It prints:

```output
Mohamed: 7 letters, 8 bytes
77 111 104 97 109 101 100 0
Moh
```

## idea
C has no string type. A string is an array of `char`, one byte a letter, and a zero byte marks its end. `"Mohamed"` is 7 letters but 8 bytes: C adds the zero for you.

```term C string
an array of char that ends in a zero byte, '\0'
```
```term '\0'
the zero byte: the number 0, written as a char; it marks where a string ends
```

`char name[] = "Mohamed";` leaves out the size, so C counts it: 8. `%s` prints bytes until it meets the zero. `strlen` from `<string.h>` counts them the same way, and leaves the zero out.

```term strlen
counts the bytes before the zero byte; the zero itself is not counted
```

So the zero is the only end a string has. Put `'\0'` at `name[3]` and every tool sees "Moh", though all 8 bytes are still there. Forget the zero, and printf and strlen keep reading past the array. That is the out of bounds read from day 98. Many old security holes began here.

`size_t` is the type sizeof and strlen give back: a count of bytes, never below zero. A loop over bytes uses it for `i`.

```term size_t
an unsigned whole number type for sizes and counts; printf shows it with %zu
```

## exercise
Warm-up: In ~/dojo/c, type nvim strings.c and press [[Enter]]. Type the example by hand, build it with -o strings, and run it with dojo run ./strings. Put your family name in, "Eldoush": predict the bytes line first.

Real: Make strings.c count a word's letters with no strlen. Start with `char word[] = "Fedora";` and `size_t n = 0;`, then a `while` loop that adds 1 to n until `word[n]` is `'\0'`. Then turn each small letter into a capital: a capital is 32 less. Print exactly these two lines:

```text
Fedora: 6 letters, 7 bytes
FEDORA
```

Stretch: Change the start to `char word[6] = "Fedora";`. Predict: is there room for the zero? Build with your gcc line and read what gcc says. Put the old line back.

```hint
while (word[n] != '\0') { n++; } counts. A small letter is between 'a' and 'z': if (word[i] >= 'a' && word[i] <= 'z') { word[i] = word[i] - 32; } In C, `&&` means and.
```
```hint
Six letters fill all six bytes, so the zero has no room. GCC 16's -Wextra says "initializer-string for array of 'char' truncates NUL terminator", and -Werror stops it. Without the flags, printf would read on past the end.
```

## check
```check
run: dojo run ./strings
in: c
expect: Fedora: 6 letters, 7 bytes
expect: FEDORA
```

## answer
A while loop counts to the zero; a for loop makes the capitals.

```file strings.c
#include <stdio.h>

int main(void)
{
    char word[] = "Fedora";
    size_t n = 0;
    while (word[n] != '\0') {
        n++;
    }
    printf("%s: %zu letters, %zu bytes\n", word, n, sizeof word);
    for (size_t i = 0; i < n; i++) {
        if (word[i] >= 'a' && word[i] <= 'z') {
            word[i] = word[i] - 32;
        }
    }
    printf("%s\n", word);
    return 0;
}
```
```do
dojo run gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all -o strings strings.c
```

## behind
printf's format text never changes, so gcc keeps it as bytes in the program file's read-only part, zero and all. Its last bytes are `0a 00`: the newline, then the zero. Letters are numbers by an old agreement, ASCII: 'M' is 77, 'a' is 97. UTF-8, the way your files store text, keeps those same numbers, and gives other scripts more bytes a letter.

```term ASCII
numbers 0 to 127 for English letters, digits, signs and controls like the newline
```
```term UTF-8
the usual way to store text as bytes on Linux: ASCII's numbers kept, one to four bytes a character
```

```picture
<svg viewBox="0 0 440 72" role="img" aria-label="Mohamed is eight bytes: the letters 77 111 104 97 109 101 100, then a zero byte that ends it">
<g data-step="1"><rect class="line" x="4" y="32" width="48" height="28" rx="2"/><text class="ink" x="28" y="51" text-anchor="middle">77</text><rect class="line" x="56" y="32" width="48" height="28" rx="2"/><text class="ink" x="80" y="51" text-anchor="middle">111</text><rect class="line" x="108" y="32" width="48" height="28" rx="2"/><text class="ink" x="132" y="51" text-anchor="middle">104</text><rect class="line" x="160" y="32" width="48" height="28" rx="2"/><text class="ink" x="184" y="51" text-anchor="middle">97</text><rect class="line" x="212" y="32" width="48" height="28" rx="2"/><text class="ink" x="236" y="51" text-anchor="middle">109</text><rect class="line" x="264" y="32" width="48" height="28" rx="2"/><text class="ink" x="288" y="51" text-anchor="middle">101</text><rect class="line" x="316" y="32" width="48" height="28" rx="2"/><text class="ink" x="340" y="51" text-anchor="middle">100</text><text class="ink" x="28" y="22" text-anchor="middle">M</text><text class="ink" x="80" y="22" text-anchor="middle">o</text><text class="ink" x="132" y="22" text-anchor="middle">h</text><text class="ink" x="184" y="22" text-anchor="middle">a</text><text class="ink" x="236" y="22" text-anchor="middle">m</text><text class="ink" x="288" y="22" text-anchor="middle">e</text><text class="ink" x="340" y="22" text-anchor="middle">d</text></g>
<g data-step="2"><rect class="mark" x="368" y="32" width="48" height="28" rx="2"/><text class="mark" x="392" y="51" text-anchor="middle">0</text><text class="mark" x="368" y="22">the end</text></g>
</svg>
```

The peek builds strings.c into an object file and shows its read-only bytes with objdump. Find your first printf's text; it ends in `0a 00`, shown as two dots on the right.

```peek
dojo run sh -c 'gcc -std=c23 -c -o strings.o strings.c && objdump -s -j .rodata strings.o'
```

## mistakes
- `char word[6] = "Fedora";`: no room for the zero.
- Taking `sizeof` for the letters: it counts the zero too; `strlen` does not.
- Comparing strings with `==`: it compares where they are, not their letters; `strcmp` comes later.

## quiz
```quiz
q: How many bytes does "dwl" take, the zero included?
a: 4
q: Which byte ends every C string?
a: '\0'
q: Which printf gap prints a string?
a: %s
```

## next
Next: pointers. The address of a value, kept in a variable of its own.

## checked
- cppreference, string literals, 2026-11: https://en.cppreference.com/w/c/language/string_literal
- cppreference, null-terminated byte strings, 2026-11: https://en.cppreference.com/w/c/string/byte
- cppreference, strlen, 2026-11: https://en.cppreference.com/w/c/string/byte/strlen
- GCC manual, warning options, 16.2: https://gcc.gnu.org/onlinedocs/gcc/Warning-Options.html
- Jens Gustedt, Modern C (C23 edition), chapter 6, 2025: https://gustedt.gitlabpages.inria.fr/modern-c/
- Beej's Guide to C Programming, strings, 2025: https://beej.us/guide/bgc/html/split/strings.html
