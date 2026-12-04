---
id: c-dwl-config
title: dwl's config.h: your desktop in C
part: 2
minutes: 25
needs: [c-make]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: Which gdb command, as a full word, runs one line without going into a call?
a: next
q: Which key starts every recipe line in a Makefile?
a: Tab
```

## example
dwl has no settings file. Its settings are C, in config.h, built into the program. This is config.h's style in miniature: a colour macro, a union, a table of keys that hold functions.

```c
#include <stdint.h>
#include <stdio.h>

#define COLOR(hex) { ((hex >> 24) & 0xFF) / 255.0f, \
                     ((hex >> 16) & 0xFF) / 255.0f, \
                     ((hex >> 8) & 0xFF) / 255.0f, \
                     (hex & 0xFF) / 255.0f }
#define LENGTH(X) (sizeof X / sizeof X[0])

typedef union {
    int i;
    uint32_t ui;
    float f;
    const void *v;
} Arg;

typedef struct {
    char key;
    void (*func)(const Arg *arg);
    const Arg arg;
} Key;

static void spawn(const Arg *arg)
{
    const char *const *cmd = arg->v;
    printf("spawn %s\n", cmd[0]);
}

static void view(const Arg *arg)
{
    printf("view tags %u\n", arg->ui);
}

static const float rootcolor[] = COLOR(0x181715ff);
static const char *termcmd[] = {"footclient", nullptr};

static const Key keys[] = {
    {'r', spawn, {.v = termcmd}},
    {'2', view, {.ui = 1 << 1}},
};

int main(void)
{
    printf("rootcolor %.3f %.3f %.3f %.3f\n",
           rootcolor[0], rootcolor[1], rootcolor[2], rootcolor[3]);
    for (size_t i = 0; i < LENGTH(keys); i++) {
        printf("%c: ", keys[i].key);
        keys[i].func(&keys[i].arg);
    }
    return 0;
}
```

```output
rootcolor 0.094 0.090 0.082 1.000
r: spawn footclient
2: view tags 2
```

## idea
`COLOR` takes one number, 0x181715ff, and cuts it into four bytes: red, green, blue and alpha, how solid it is. `>> 16` moves green's byte to the bottom; `& 0xFF` keeps only that byte. Each byte divided by 255.0f is a float from 0 to 1, as wlroots wants: 0x18 is 24, and 24 / 255 is 0.094.

```term macro
a name #define gives to a piece of code; the preprocessor pastes the code wherever the name is used
```
```term mask
a number whose 1 bits pick the bits to keep, as & 0xFF keeps the lowest byte
```

A key needs one argument, but spawn wants a command and view a tag number. Arg is a union: its members share one place in memory, and a key fills the one it needs. `{.v = termcmd}` names it: a designated initializer.

```term union
a type whose members share one place in memory; it holds one of them at a time
```
```term designated initializer
a value given by its member's name, as {.ui = 2}, in any order; the rest start at zero
```

`void (*func)(const Arg *arg)` is a function pointer: an address of code to call. The keys table maps a key to a function and its argument, so dwl needs no switch over every key. dwl.c's keybinding() walks that table with a for loop.

```term function pointer
a variable that holds the address of a function; calling it runs that function
```

dwl writes `NULL` where the example writes nullptr, C23's own null pointer. Day 119's make rule holds here too: dwl's Makefile lists config.h as a prerequisite, so changing a colour builds dwl again.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo and press [[Enter]]. Type dojo run git clone --depth 1 --branch v0.9 https://codeberg.org/dwl/dwl.git and press [[Enter]]. Its long note about a detached HEAD is harmless. That is dwl 0.9, as your desktop's. Type cd dwl and press [[Enter]]. Open nvim config.mk, dwl's build settings, and add the track's flags at its end.

```text
CFLAGS = -std=c23 -Werror -fsanitize=address,undefined -fno-sanitize-recover=all
LDFLAGS = -fsanitize=address,undefined
```

dwl's Makefile already adds -g, -Wall, -Wextra and a few more. Type dojo run make and press [[Enter]]. It copies config.def.h to config.h, makes the protocol headers and builds dwl. dojo run ./dwl -v prints dwl v0.9-dirty: git describe sees the edit to config.mk.

Then open nvim nest.sh and type it. It runs dwl inside the box on wlroots' headless backend: a 1280x720 screen in memory, nothing on your own screen. grim saves the screen as shot.png and reads two pixels.

```term headless
running with no real screen: the picture is drawn into memory alone
```
```term Wayland
the language a program and dwl speak: windows, keys and the screen's pictures go through it
```

```text
#!/bin/sh
# nest.sh: dwl in the box, a headless screen, a screenshot, two pixels
if [ "${1:-}" = inside ]; then
    grim shot.png
    for y in 0 719; do
        printf 'y=%d #' "$y"
        grim -g "0,$y 1x1" -t ppm - | tail -c 3 | od -An -tx1 | tr -d ' \n'
        echo
    done > corners.txt
    kill "$PPID"
    exit
fi
export XDG_RUNTIME_DIR="$(mktemp -d)"
export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_HEADLESS_OUTPUTS=1
unset WAYLAND_DISPLAY DISPLAY
./dwl -s 'exec sh nest.sh inside' > /dev/null
cat corners.txt
```

Type dojo run sh nest.sh and press [[Enter]]. It prints y=0 #222222 and y=719 #222222: dwl's stock grey. Open shot.png in yazi.

Real: Make the copy wear your desktop's colours, `SUMI` and `SHU` in ~/.local/src/dwl/config.h. In the copy's config.h, set rootcolor to 0x181715ff, your ink, and focuscolor to 0xeb5324ff, your vermilion. Set repeat_rate to 35 and repeat_delay to 300, as yours. Predict how many cc lines dojo run make prints. Then dojo run sh nest.sh prints exactly:

```text
y=0 #181715
y=719 #181715
```

Stretch: Where does dwl use rootcolor? Type dojo run grep -n rootcolor dwl.c and press [[Enter]]. Which function makes the background, and what kind of thing is it?

```hint
In config.h the line reads static const float rootcolor[] = COLOR(0x222222ff); change only the number. focuscolor is two lines below it; repeat_rate and repeat_delay are near the keyboard settings.
```
```hint
make prints one line: cc dwl.c, then the flags. The headers are made already, and config.h exists, so make does not copy config.def.h over it again. In the stretch, setup() calls wlr_scene_rect_create: a rectangle in the scene, made 0x0; updatemons() sizes it to the screen.
```

## check
```check
run: dojo run sh nest.sh
in: dwl
expect: y=0 #181715
expect: y=719 #181715
```

## answer
The whole day as commands, run from an empty ~/dojo/dwl: the clone, the two files, then the four edits.

```do
dojo run git clone --depth 1 --branch v0.9 https://codeberg.org/dwl/dwl.git .
printf '\nCFLAGS = -std=c23 -Werror -fsanitize=address,undefined -fno-sanitize-recover=all\nLDFLAGS = -fsanitize=address,undefined\n' >> config.mk
```
```file nest.sh
#!/bin/sh
# nest.sh: dwl in the box, a headless screen, a screenshot, two pixels
if [ "${1:-}" = inside ]; then
    grim shot.png
    for y in 0 719; do
        printf 'y=%d #' "$y"
        grim -g "0,$y 1x1" -t ppm - | tail -c 3 | od -An -tx1 | tr -d ' \n'
        echo
    done > corners.txt
    kill "$PPID"
    exit
fi
export XDG_RUNTIME_DIR="$(mktemp -d)"
export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_HEADLESS_OUTPUTS=1
unset WAYLAND_DISPLAY DISPLAY
./dwl -s 'exec sh nest.sh inside' > /dev/null
cat corners.txt
```
```do
dojo run make
sed -i -e 's/COLOR(0x222222ff)/COLOR(0x181715ff)/' -e 's/COLOR(0x005577ff)/COLOR(0xeb5324ff)/' -e 's/repeat_rate = 25/repeat_rate = 35/' -e 's/repeat_delay = 600/repeat_delay = 300/' config.h
dojo run make
```

## behind
config.h is not read when dwl starts. dwl.c includes it, at line 480 in 0.9, and the compiler turns it into bytes inside the program. That is why a change needs a build, and why a broken setting is a compile error, not a crash at login.

A `static const` table goes into the program's read-only data, .rodata. The kernel maps those pages read-only, so a stray write to keys stops dwl at once.

```term .rodata
the part of a program that holds constant data; it is loaded read-only
```

The picture follows rootcolor from text to pixel. The pixman renderer draws it on the CPU, into the headless screen's memory. grim asks dwl for a copy through a Wayland protocol, as on your desktop.

```picture
<svg viewBox="-12 0 452 128" role="img" aria-label="config.def.h is copied once to config.h; dwl.c includes config.h; cc builds dwl with rootcolor in read-only data; dwl draws it as the screen's background; grim reads the pixel 181715">
<g data-step="1"><rect class="line" x="-12" y="4" width="112" height="28" rx="2"/><text class="ink" x="44" y="23" text-anchor="middle">config.def.h</text><path class="line" d="M100 18 H128 M120 12 L128 18 L120 24"/><text class="soft" x="114" y="48" text-anchor="middle">cp once</text><rect class="mark" x="132" y="4" width="88" height="28" rx="2"/><text class="mark" x="176" y="23" text-anchor="middle">config.h</text></g>
<g data-step="2"><path class="line" d="M220 18 H248 M240 12 L248 18 L240 24"/><text class="soft" x="234" y="48" text-anchor="middle">#include</text><rect class="line" x="252" y="4" width="72" height="28" rx="2"/><text class="ink" x="288" y="23" text-anchor="middle">dwl.c</text><path class="line" d="M324 18 H352 M344 12 L352 18 L344 24"/><text class="soft" x="338" y="48" text-anchor="middle">cc</text><rect class="line" x="356" y="4" width="80" height="28" rx="2"/><text class="ink" x="396" y="23" text-anchor="middle">dwl</text></g>
<g data-step="3"><path class="line" d="M396 32 V72 M390 64 L396 72 L402 64"/><rect class="line" x="132" y="76" width="304" height="44" rx="2"/><text class="soft" x="144" y="103">headless screen</text><rect class="mark" x="300" y="84" width="128" height="28" rx="2"/><text class="mark" x="364" y="103" text-anchor="middle">#181715</text></g>
</svg>
```

The peek asks nm for the table names in your build. r means read-only data. termcmd shows d, writable: its strings are const, but the array of pointers to them is not.

```peek
dojo run sh -c 'nm dwl | grep -w -e rootcolor -e keys -e termcmd'
```

## mistakes
- Editing config.def.h and expecting a change: make copied it once; config.h is the one built.
- A colour written with six digits, 0x181715: red becomes 0 and alpha 0x15, nearly see-through; `COLOR` wants all eight.
- A key line without its comma: the compiler points at the line after it.
- Running ./dwl in the box without nest.sh: it stops with XDG_RUNTIME_DIR must be set, and the box has no real screen for it.

## quiz
```quiz
q: Which kind of type lets its members share one place in memory?
a: union
q: In COLOR, which operator keeps only the lowest byte, with 0xFF?
a: &
q: Which nm letter marks a static symbol in read-only data?
a: r
```

## next
Next: a patch. Change dwl.c itself, save the change as a file, and see it on the headless screen.

## checked
- dwl 0.9 (98bea2c), README, config.def.h, config.mk, Makefile and dwl.c, v0.9: https://codeberg.org/dwl/dwl/src/tag/v0.9
- wlroots environment variables (WLR_BACKENDS WLR_RENDERER WLR_HEADLESS_OUTPUTS), 0.20.2: https://gitlab.freedesktop.org/wlroots/wlroots/-/blob/0.20.2/docs/env_vars.md
- grim man page (-g, -t ppm), 1.5: https://gitlab.freedesktop.org/emersion/grim/-/blob/v1.5.0/doc/grim.1.scd
- C23 working draft N3220 (6.2.5 unions and function pointers, 6.10.5 macros, 6.5.8 shift, 6.5.11 bitwise AND), 2024: https://www.open-std.org/jtc1/sc22/wg14/www/docs/n3220.pdf
- GCC manual, C dialect options (-std=c23), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/C-Dialect-Options.html
- GCC manual, instrumentation options (-fsanitize), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Instrumentation-Options.html
- GNU Binutils, nm symbol types, 2.47: https://sourceware.org/binutils/docs/binutils/nm.html
- Our src/dwl/config.h (SUMI, SHU, repeat_rate, repeat_delay), 2026-11: https://github.com/MoeDia/fedokawaii/blob/main/src/dwl/config.h
