---
id: c-structs
title: Structs: your own types, fields side by side
part: 2
minutes: 25
needs: [c-pointers]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: Which sign gives a variable's address?
a: &
q: What is C23's pointer to nothing called?
a: nullptr
```

## example
A type of your own, an array of it, and a function that changes one:

```c
#include <stdio.h>

struct session {
    char app[8];
    int minutes;
};

void add(struct session *s, int minutes)
{
    s->minutes += minutes;
}

int main(void)
{
    struct session week[] = {
        {.app = "chess", .minutes = 25},
        {.app = "typing", .minutes = 15},
    };
    add(&week[1], 10);
    for (size_t i = 0; i < sizeof week / sizeof week[0]; i++) {
        printf("%s %d min\n", week[i].app, week[i].minutes);
    }
    printf("one session: %zu bytes\n", sizeof week[0]);
    return 0;
}
```

It prints:

```output
chess 25 min
typing 25 min
one session: 12 bytes
```

## idea
An array holds many values of one type. A struct holds a few values of different types, under one name. `struct session` is a new type: 8 bytes of name, then an int.

```term struct
a type you make: named fields of any types, kept side by side
```
```term field
one named value inside a struct, like app or minutes
```

The braces with dots fill it by name: `{.app = "chess", .minutes = 25}`. Fields you leave out start at zero. A dot reads a field: `week[0].minutes`.

```term designated initializer
a value given by its member's name, as {.ui = 2}, in any order; the rest start at zero
```

Hand a function a struct and it gets a copy, as with an int. So `add` takes a pointer, `&week[1]`. Through a pointer, a field is reached with an arrow: `s->minutes` is short for `(*s).minutes`.

```term ->
a field through a pointer: s->minutes is (*s).minutes
```

Python's classes bundle fields with methods. A C struct is only the bytes; functions that take it live beside it. dwl is built this way: its `Client` struct holds a window's place and state, and dwl's functions take a `Client *`. dwl names it with `typedef`, so it writes `Client *` where you write `struct session *`. You read dwl's own code on days 108 and 109.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/c and press [[Enter]], then nvim structs.c and [[Enter]]. Type the example by hand. Build it: your gcc line, with -o structs structs.c at its end. Type dojo run ./structs and press [[Enter]]. Add a third session, `{.app = "learn"}`, with no minutes: predict its line first.

Real: Make structs.c score a game. Make `struct player` with `char name[16]` and `int rating`. Write `void play(struct player *winner, struct player *loser)` that moves 8 points from loser to winner. Start Mohamed at 1200 and bot at 1100. Let Mohamed win, and print exactly:

```text
Mohamed 1208
bot 1092
```

Stretch: In a new file, pad.c, make `struct pad { char c; int n; };` and print its sizeof. Predict: 1 byte plus 4 is 5. What does it print? Build it with -o pad pad.c at the end and run it.

```hint
Make them in main: struct player me = {.name = "Mohamed", .rating = 1200}; then a second one for bot. In play: winner->rating += 8; and loser->rating -= 8; Call it with play(&me, &bot);
```
```hint
It prints 8. An int must start at an address that divides by 4, so the compiler puts 3 empty bytes after c. Those empty bytes are padding.
```

## check
```check
run: dojo run ./structs
in: c
expect: Mohamed 1208
expect: bot 1092
```

## answer
`play` gets two pointers and moves the points with arrows.

```file structs.c
#include <stdio.h>

struct player {
    char name[16];
    int rating;
};

void play(struct player *winner, struct player *loser)
{
    winner->rating += 8;
    loser->rating -= 8;
}

int main(void)
{
    struct player me = {.name = "Mohamed", .rating = 1200};
    struct player bot = {.name = "bot", .rating = 1100};
    play(&me, &bot);
    printf("%s %d\n", me.name, me.rating);
    printf("%s %d\n", bot.name, bot.rating);
    return 0;
}
```
```do
dojo run gcc -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all -o structs structs.c
```

## behind
A struct's fields lie in memory in the order you wrote them. But each basic type likes to start at an address that divides by its size, its alignment: an int at a multiple of 4. So the compiler adds empty bytes where needed, called padding.

```term padding
empty bytes the compiler puts between fields so each starts where its type needs
```

```picture
<svg viewBox="0 0 440 72" role="img" aria-label="struct pad: char c is one byte, three padding bytes follow, then int n fills four bytes; 8 bytes in all">
<g data-step="1"><text class="ink" x="4" y="22">c</text><rect class="line" x="4" y="32" width="48" height="28" rx="2"/><text class="ink" x="28" y="51" text-anchor="middle">byte</text></g>
<g data-step="2"><text class="mark" x="56" y="22">padding</text><rect class="mark" x="56" y="32" width="48" height="28" rx="2"/><rect class="mark" x="108" y="32" width="48" height="28" rx="2"/><rect class="mark" x="160" y="32" width="48" height="28" rx="2"/></g>
<g data-step="3"><text class="ink" x="212" y="22">n at +4</text><rect class="line" x="212" y="32" width="204" height="28" rx="2"/><text class="ink" x="314" y="51" text-anchor="middle">4 bytes</text></g>
</svg>
```

Your session struct needs none: 8 bytes of name end where an int may start. Put the fields of a big struct largest first and padding mostly goes away. In an array of a million, 3 padding bytes each are 3 MB of RAM.

The peek asks gcc to name every padding it adds to the stretch's pad.c. Find "padding struct to align 'n'".

```peek
dojo run gcc -std=c23 -Wpadded -c pad.c
```

## mistakes
- `s.minutes` on a pointer: a pointer needs `s->minutes`.
- A struct handed over without `&`: the function changes its own copy.
- `char app[8]` with an 8-letter name: no room for the zero; gcc refuses.

## quiz
```quiz
q: Which sign reaches a field through a pointer?
a: ->
q: What are the empty bytes between fields called?
a: padding
q: How many bytes does struct { char c; int n; } take?
a: 8
```

## next
Next: the stack and the heap. Where your variables live, and for how long.

## checked
- C23 working draft N3220 (6.7.3.2 structs and padding, 6.5.3.4 the dot and the arrow, 6.7.11 designated initializers), 2024: https://www.open-std.org/jtc1/sc22/wg14/www/docs/n3220.pdf
- GCC manual, warning options (-Wpadded), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Warning-Options.html
- x86-64 psABI, alignment and padding, 2026-11: https://gitlab.com/x86-psABIs/x86-64-ABI/-/blob/master/x86-64-ABI/low-level-sys-info.tex
- dwl 0.9, dwl.c (typedef struct Client), v0.9: https://codeberg.org/dwl/dwl/src/tag/v0.9/dwl.c
