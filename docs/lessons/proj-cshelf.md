---
id: proj-cshelf
title: Week 16 project: the shelf in C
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
q: In int scores[5], what is the last index?
a: 4
```

## example
One book as a struct, changed through a pointer, then printed:

```c
#include <stdio.h>

struct book {
    char title[16];
    int pages;
    int read;
};

void read_pages(struct book *b, int n)
{
    b->read += n;
}

int main(void)
{
    struct book kokoro = {.title = "Kokoro", .pages = 248, .read = 100};
    read_pages(&kokoro, 24);
    printf("%s: %d of %d, %d %%\n", kokoro.title, kokoro.read, kokoro.pages, kokoro.read * 100 / kokoro.pages);
    return 0;
}
```
```output
Kokoro: 124 of 248, 50 %
```

## idea
Today there is nothing new. You build your shelf in C from the week. A struct is a book, and an array holds three. Functions take pointers, and a string is walked to its zero byte.

Build it in four pieces and build and run after each one.

1. The type: struct book, a title of 16 chars, its pages, and the pages read.
2. The shelf: an array of three books, each with designated initializers.
3. The change: read_pages(struct book *b, int n) adds pages, but never past the last page.
4. The answers: each book's percent, then the longest title and its letters, counted by a function that walks to '\0'.

In printf, %% prints one percent sign.

## exercise
Warm-up: Predict first. Snow Country has 175 pages, and you read 200 of them at once. Without the check in read_pages, what percent would it print?

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/c and press [[Enter]]. Type nvim reading.c and press [[Enter]], then i.

Piece 1 and 2: Copy the example's struct. In main, make struct book shelf[3]: Kokoro 248 pages, 124 read; Musashi 970 pages, 97 read; Snow Country 175 pages, 0 read.

Piece 3: In read_pages, after the +=, add an if: when b->read is more than b->pages, set it to b->pages. In main, read 97 pages of shelf[1] and 200 of shelf[2], passing their addresses with &.

Piece 4: Write int letters(const char *s), which counts until s[n] is '\0'. Loop over the shelf: print each title and its percent, and keep the index of the longest title. Print a last line like longest title: Snow Country, 12 letters. Save with [[Esc]] and :wq. Build with dojo run gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -o reading reading.c, then dojo run ./reading.

Stretch: Find the bug before you make it. Change title[16] to title[6] and predict: does it build? Kokoro has six letters. Build, read what gcc says, and change it back.

```hint
A string needs one byte more than its letters: the zero byte at the end.
```
```hint
Without the check: 114 %. In the stretch gcc refuses: Kokoro needs 7 bytes, and title[6] would lose its zero byte.
```

## check
```check
run: dojo run ./reading
in: c
expect: Kokoro: 50 %
expect: Musashi: 20 %
expect: Snow Country: 100 %
expect: longest title: Snow Country, 12 letters
```

## answer
read_pages changes the book itself, through its address; letters walks the string to its zero byte.

```file reading.c
#include <stdio.h>

struct book {
    char title[16];
    int pages;
    int read;
};

void read_pages(struct book *b, int n)
{
    b->read += n;
    if (b->read > b->pages) {
        b->read = b->pages;
    }
}

int letters(const char *s)
{
    int n = 0;
    while (s[n] != '\0') {
        n++;
    }
    return n;
}

int main(void)
{
    struct book shelf[3] = {
        {.title = "Kokoro", .pages = 248, .read = 124},
        {.title = "Musashi", .pages = 970, .read = 97},
        {.title = "Snow Country", .pages = 175, .read = 0},
    };
    read_pages(&shelf[1], 97);
    read_pages(&shelf[2], 200);
    int longest = 0;
    for (int i = 0; i < 3; i++) {
        printf("%s: %d %%\n", shelf[i].title, shelf[i].read * 100 / shelf[i].pages);
        if (letters(shelf[i].title) > letters(shelf[longest].title)) {
            longest = i;
        }
    }
    printf("longest title: %s, %d letters\n", shelf[longest].title, letters(shelf[longest].title));
    return 0;
}
```
```do
dojo run gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all -o reading reading.c
```

## behind
The shelf is one block of memory: three books side by side, 24 bytes each. Each book is 16 bytes of title, then two ints of 4 bytes. &shelf[2] is the address of the third book, 48 bytes from the start.

read_pages gets that address, so b->read changes the book in the array, not a copy of it.

```picture
<svg viewBox="0 0 456 96" role="img" aria-label="three books side by side in memory, 24 bytes each; the pointer points at the third">
<g data-step="1"><rect class="line" x="8" y="14" width="136" height="30" rx="2"/><text class="ink" x="76" y="34" text-anchor="middle">Kokoro</text><rect class="line" x="152" y="14" width="136" height="30" rx="2"/><text class="ink" x="220" y="34" text-anchor="middle">Musashi</text></g>
<g data-step="2"><rect class="mark" x="296" y="14" width="152" height="30" rx="2"/><text class="mark" x="372" y="34" text-anchor="middle">Snow Country</text></g>
<g data-step="3"><path class="line" d="M372 52 V64"/><text class="soft" x="296" y="84">&amp;shelf[2]</text></g>
</svg>
```

Peek: the size of a book, as gcc sees it.

```peek
printf '#include <stdio.h>\nstruct book { char title[16]; int pages; int read; };\nint main(void) { printf("%%zu\\n", sizeof(struct book)); }\n' > size.c && dojo run gcc -o size size.c && dojo run ./size
```

## mistakes
- Passing shelf[1] in place of &shelf[1]: gcc refuses, because a book is not the address of a book.
- A title array as long as its letters: no room for the zero byte, and gcc refuses it.
- One % before the newline in printf's text: gcc refuses it as an unknown conversion.

## quiz
```quiz
q: How many bytes does a string of 12 letters need?
a: 13
q: Which sign gives the address of shelf[2]?
a: &
q: What does %% print in printf?
a: one percent sign
```

## next
Next: the stack and the heap. Where your variables live, and for how long.

## checked
- C23 working draft N3220 (6.7.11 initialization of character arrays, 6.5.3.4 the arrow), 2024: https://www.open-std.org/jtc1/sc22/wg14/www/docs/n3220.pdf
- GCC manual, warning options (-Wunterminated-string-initialization in -Wextra; -Wformat), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Warning-Options.html
- glibc manual, table of output conversions (%%; read 2026-12-09), 2.44: https://sourceware.org/glibc/manual/latest/html_node/Table-of-Output-Conversions.html
