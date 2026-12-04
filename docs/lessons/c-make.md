---
id: c-make
title: make: build only what changed
part: 2
minutes: 25
needs: [c-compile-link]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: Which gcc flag makes an object file and stops before linking?
a: -c
q: Which tool lists an object file's names, with U for a hole?
a: nm
```

## example
Day 112's finished program, with a Makefile beside it: a list of what each file is made from, and how.

```file score.h
#ifndef SCORE_H
#define SCORE_H

int average(const int *scores, int count);
int best(const int *scores, int count);

#endif
```

```file score.c
#include "score.h"

int average(const int *scores, int count)
{
    int sum = 0;
    for (int i = 0; i < count; i++) {
        sum += scores[i];
    }
    return sum / count;
}

int best(const int *scores, int count)
{
    int top = scores[0];
    for (int i = 1; i < count; i++) {
        if (scores[i] > top) {
            top = scores[i];
        }
    }
    return top;
}
```

main.c:

```c
#include <stdio.h>
#include "score.h"

int main(void)
{
    int week[] = {1200, 1208, 1215, 1199, 1230};
    printf("average %d\n", average(week, 5));
    printf("best %d\n", best(week, 5));
    return 0;
}
```

```file Makefile
CC = gcc
CFLAGS = -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all

main: main.o score.o
	$(CC) $(CFLAGS) -o main main.o score.o

main.o: main.c score.h
	$(CC) $(CFLAGS) -c main.c

score.o: score.c score.h
	$(CC) $(CFLAGS) -c score.c
```

dojo run make runs three gcc lines, and ./main prints:

```output
average 1210
best 1230
```

## idea
A Makefile is a list of rules. Each rule has three parts:

```text
target: prerequisites
	recipe
```

```term make rule
a target, its prerequisites after a colon, and its recipe on the lines below
```
```term target
the file a rule makes, named before its colon
```
```term prerequisite
a file a target is made from; when it changes, the target is made again
```
```term recipe
the commands under a rule that make its target; each line starts with a Tab
```

make starts at the first target, main. main needs main.o and score.o; each of those needs its .c file and score.h. make walks down to the files you wrote, then makes its way back up.

At each rule it compares times. Every file keeps the time its contents last changed. A target that is missing, or older than one of its prerequisites, is made again; the rest is skipped.

```term mtime
the time a file's contents last changed; make compares these
```

So change score.c, and make runs two lines: score.o, then main. main.o stays. Change score.h, and both objects are made again: both files include it. Change nothing, and make says `make: 'main' is up to date.`

`CC = gcc` sets a make variable; `$(CC)` puts its value in. `CFLAGS` holds the track's flags once, for every line.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/c and press [[Enter]]. Start clean: type dojo run rm -f main *.o and press [[Enter]]. Day 112's objects were built without the track's flags, and make trusts times, not flags. Then open nvim Makefile and type the example's. Each recipe line starts with a press of [[Tab]], not spaces. Save and quit. Type dojo run make and press [[Enter]]: three gcc lines. Predict, then run it again. Then type dojo run touch score.c and press [[Enter]]: it sets score.c's mtime to now, as a save does. Which lines does dojo run make print now?

Real: Below the three rules, add two targets that name no file; main stays first, as make starts there. `clean` removes main and every .o. `run` needs main and runs it. List both after `.PHONY:` on a line of its own, so a file called clean can never stop them. Then type dojo run make clean and press [[Enter]], then dojo run make -s run and [[Enter]]; -s stops make printing each command. Print exactly:

```text
average 1210
best 1230
```

Stretch: make knows how to turn a .c into a .o by itself, with your `CC` and `CFLAGS`. Delete the recipe under main.o and under score.o; keep both rule lines, for score.h. Predict the lines dojo run make clean and dojo run make print. Then explain it back in nvim ~/notes/explain-c-make.md and press i. In your own words: how does make know what to build again? Save, then read the second hint.

```hint
clean's recipe is rm -f main *.o. run's prerequisite is main, its recipe ./main. The last line: .PHONY: clean run
```
```hint
In the warm-up, the second make says make: 'main' is up to date. After touch score.c, two lines: gcc ... -c score.c, then the link. In the stretch, make's own rule prints gcc, your flags, then -c -o main.o main.c.

Your words should say: a rule names a target and its prerequisites; make compares their mtimes; a target that is missing or older is made again; so is all that is made from it; the rest is left alone.
```

## check
```check
run: dojo run make -s run
in: c
expect: average 1210
expect: best 1230
```

## answer
Two targets that are not files, listed after `.PHONY:`.

```file Makefile
CC = gcc
CFLAGS = -std=c23 -Wall -Wextra -Werror -g -fsanitize=address,undefined -fno-sanitize-recover=all

main: main.o score.o
	$(CC) $(CFLAGS) -o main main.o score.o

main.o: main.c score.h
	$(CC) $(CFLAGS) -c main.c

score.o: score.c score.h
	$(CC) $(CFLAGS) -c score.c

clean:
	rm -f main *.o

run: main
	./main

.PHONY: clean run
```
```do
dojo run make clean
```

## behind
make never reads your code. It asks the kernel for each file's mtime, with the stat system call, and compares numbers.

```term kernel
the core of the system: it runs programs and keeps the files; programs ask it for things
```
```term system call
a request a program makes to the kernel, like stat for a file's mtime
```

Its rules join the files like a family tree, though score.h has two parents: main at the top, the files you wrote at the bottom. A change at the bottom marks its path up, and only that path is made again.

The picture is the tree after touch score.c.

```picture
<svg viewBox="0 0 440 140" role="img" aria-label="main is made from main.o and score.o; main.o from main.c and score.h; score.o from score.h and score.c. After score.c changes, score.o and main are made again">
<g data-step="1"><rect class="line" x="180" y="4" width="80" height="28" rx="2"/><text class="ink" x="220" y="23" text-anchor="middle">main</text><path class="line" d="M120 52 V44 H320 V52 M220 44 V32 M215 38 L220 32 L225 38"/><rect class="line" x="80" y="52" width="80" height="28" rx="2"/><text class="ink" x="120" y="71" text-anchor="middle">main.o</text><rect class="line" x="280" y="52" width="80" height="28" rx="2"/><text class="ink" x="320" y="71" text-anchor="middle">score.o</text><path class="line" d="M60 108 V96 H200 V108 M120 96 V80 M115 86 L120 80 L125 86 M240 108 V96 H380 V108 M320 96 V80 M315 86 L320 80 L325 86"/><rect class="line" x="20" y="108" width="80" height="28" rx="2"/><text class="ink" x="60" y="127" text-anchor="middle">main.c</text><rect class="line" x="180" y="108" width="80" height="28" rx="2"/><text class="ink" x="220" y="127" text-anchor="middle">score.h</text><rect class="line" x="340" y="108" width="80" height="28" rx="2"/><text class="ink" x="380" y="127" text-anchor="middle">score.c</text></g>
<g data-step="2"><path class="mark" d="M380 108 V96 H320 V80 M315 86 L320 80 L325 86 M320 52 V44 H220 V32 M215 38 L220 32 L225 38"/><rect class="mark" x="340" y="108" width="80" height="28" rx="2"/><rect class="mark" x="280" y="52" width="80" height="28" rx="2"/><rect class="mark" x="180" y="4" width="80" height="28" rx="2"/></g>
</svg>
```

dwl's own Makefile lists config.h among dwl's prerequisites. Change a key in config.h, and make builds dwl again: day 115.

The peek builds everything, touches score.c, and asks make why it works. Its debug output names each newer prerequisite and each target it must remake.

```peek
dojo run sh -c 'make -s && touch score.c && make --debug=basic | grep -E "newer|Must remake"'
```

## mistakes
- Spaces where the Tab goes: make stops with `missing separator`, and may add `did you mean TAB`.
- A prerequisite left out, like score.h: change it, and make calls a stale program up to date.
- No `.PHONY`: a file named clean, and make clean says `'clean' is up to date`.
- Old objects built with other flags: make compares times, not flags; make clean first.

## quiz
```quiz
q: What is a file's last-change time called, the one make compares?
a: mtime
q: Which key starts every recipe line?
a: Tab
q: Which special target, written with its dot but without its colon, lists targets that name no file?
a: .PHONY
```

## next
Next: gdb. Stop a running program at a line and look at its variables.

## checked
- GNU make manual, rules, recipes, phony targets, implicit rules, variables, 4.4.1: https://www.gnu.org/software/make/manual/make.html
- GCC manual, overall options (-c, -o), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Overall-Options.html
- Linux man-pages, stat(2), 6.19: https://man7.org/linux/man-pages/man2/stat.2.html
- Linux man-pages, inode(7), mtime, 6.19: https://man7.org/linux/man-pages/man7/inode.7.html
- dwl Makefile, v0.9: https://codeberg.org/dwl/dwl/src/tag/v0.9/Makefile
