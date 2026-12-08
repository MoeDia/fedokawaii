---
id: proj-growlog
title: Week 17 project: a log that grows
part: 2
minutes: 25
needs: [c-gdb]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: Which call makes a heap block bigger, moving it if it must?
a: realloc
q: Which key starts every recipe line?
a: Tab
```

## example
A list of minutes on the heap that makes room as it fills: four places first, then twice as many each time.

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int *days = nullptr;
    int count = 0;
    int room = 0;
    for (int m = 1; m <= 5; m++) {
        if (count == room) {
            room = room == 0 ? 4 : room * 2;
            int *bigger = realloc(days, room * sizeof(int));
            if (bigger == nullptr) {
                free(days);
                return 1;
            }
            days = bigger;
            printf("room for %d\n", room);
        }
        days[count] = m * 10;
        count++;
    }
    printf("%d days, the last %d minutes\n", count, days[count - 1]);
    free(days);
    return 0;
}
```
```output
room for 4
room for 8
5 days, the last 50 minutes
```

## idea
Today there is nothing new. You build a reading log that grows on the heap, from the week. It is split into a header and two files, and make builds it.

Build it in four pieces and build after each one.

1. minutes.h: struct log, the address of the days, their count and the room, and three declarations.
2. minutes.c: log_add makes room with realloc when the log is full, then adds. log_total adds up the minutes. log_free gives the memory back.
3. days.c: main adds a fortnight of minutes, prints the count, the room and the total, then frees.
4. The Makefile: three new rules, days from days.o and minutes.o, each object from its .c and the header.

The struct starts as {0}: no days, no room. The first log_add makes the first room.

## exercise
Warm-up: Predict first. You add 14 days. Room comes as 4, then twice as much each time. How much room is there at the end?

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/c and press [[Enter]].

Piece 1 and 2: Type nvim minutes.h and press [[Enter]]. Write the guard as in score.h, and the struct. Then three declarations: bool log_add(struct log *l, int minutes), int log_total(const struct log *l), void log_free(struct log *l). Then :e minutes.c and write the three bodies. Take log_add's growing from the example; return false when realloc fails. log_free frees days and sets everything back to nothing.

Piece 3: :e days.c. The fortnight is 25, 30, 0, 25, 28, 30, 25, 30, 30, 0, 25, 28, 30, 30. Print a line like 14 days, room for 16, then total and the minutes. Free before return 0.

Piece 4: :e Makefile. Add the three rules beside main's, each recipe line starting with a [[Tab]], and add days to clean. Save with :wq. Type dojo run make days, then dojo run ./days.

Stretch: Break it on purpose. Delete the log_free line before return 0, run make days and ./days. What does AddressSanitizer say, and how many bytes? Then find which line made the block, and put the free back.

```hint
4, then 8, then 16: each time the room is full, it doubles.
```
```hint
Room for 16. In the stretch, LeakSanitizer reports a leak of 64 bytes: 16 ints of 4 bytes. It names minutes.c's realloc line, called from log_add.
```

## check
```check
run: dojo run sh -c 'make -s days && ./days'
in: c
expect: 14 days, room for 16
expect: total 336 minutes
```

## answer
The header says what the log is; minutes.c does the growing; make builds days from both.

```file minutes.h
#ifndef MINUTES_H
#define MINUTES_H

struct log {
    int *days;
    int count;
    int room;
};

bool log_add(struct log *l, int minutes);
int log_total(const struct log *l);
void log_free(struct log *l);

#endif
```
```file minutes.c
#include <stdlib.h>
#include "minutes.h"

bool log_add(struct log *l, int minutes)
{
    if (l->count == l->room) {
        int room = l->room == 0 ? 4 : l->room * 2;
        int *bigger = realloc(l->days, room * sizeof(int));
        if (bigger == nullptr) {
            return false;
        }
        l->days = bigger;
        l->room = room;
    }
    l->days[l->count] = minutes;
    l->count++;
    return true;
}

int log_total(const struct log *l)
{
    int sum = 0;
    for (int i = 0; i < l->count; i++) {
        sum += l->days[i];
    }
    return sum;
}

void log_free(struct log *l)
{
    free(l->days);
    l->days = nullptr;
    l->count = l->room = 0;
}
```
```file days.c
#include <stdio.h>
#include "minutes.h"

int main(void)
{
    int fortnight[] = {25, 30, 0, 25, 28, 30, 25, 30, 30, 0, 25, 28, 30, 30};
    struct log l = {0};
    for (int i = 0; i < 14; i++) {
        if (!log_add(&l, fortnight[i])) {
            log_free(&l);
            return 1;
        }
    }
    printf("%d days, room for %d\n", l.count, l.room);
    printf("total %d minutes\n", log_total(&l));
    log_free(&l);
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

days: days.o minutes.o
	$(CC) $(CFLAGS) -o days days.o minutes.o

days.o: days.c minutes.h
	$(CC) $(CFLAGS) -c days.c

minutes.o: minutes.c minutes.h
	$(CC) $(CFLAGS) -c minutes.c

clean:
	rm -f main days *.o

run: main
	./main

.PHONY: clean run
```

## behind
The struct l lives on main's stack. The days it points at live on the heap. realloc may move them to a bigger block: that is why log_add keeps its answer in bigger first. On a failure, the old block stays where it was, and l->days still owns it.

Doubling makes few moves: 14 days cost three reallocs, not fourteen.

```picture
<svg viewBox="0 0 456 96" role="img" aria-label="the struct on the stack points at a block on the heap; realloc moves it to a block twice as big">
<g data-step="1"><rect class="line" x="8" y="14" width="112" height="30" rx="2"/><text class="ink" x="64" y="34" text-anchor="middle">struct log</text><text class="soft" x="8" y="66">the stack</text></g>
<g data-step="2"><path class="line" d="M120 29 H168"/><rect class="line" x="168" y="14" width="96" height="30" rx="2"/><text class="ink" x="216" y="34" text-anchor="middle">4 days</text><text class="soft" x="168" y="66">the heap</text></g>
<g data-step="3"><path class="line" d="M264 29 H296"/><rect class="mark" x="296" y="14" width="152" height="30" rx="2"/><text class="mark" x="372" y="34" text-anchor="middle">8 days</text><text class="soft" x="296" y="66">after realloc</text></g>
</svg>
```

Peek: what make would run, without running it.

```peek
dojo run make -n days
```

## mistakes
- l->days = realloc(l->days, ...): on a failure the old address is lost, and its block leaks.
- Spaces in front of a recipe line: make stops with missing separator.
- minutes.h missing from days.o's line: change the struct, and days.o is not built again.

## quiz
```quiz
q: Where does struct l live, and where do its days live?
a: the stack, the heap
q: Why does log_add keep realloc's answer in bigger first?
a: a failure keeps the old block
q: How many reallocs do 14 days cost?
a: three
```

## next
Next: dwl's own config.h. Change it, build dwl in the box, and run it there.

## checked
- C23 working draft N3220 (7.24.3.7 realloc: on failure the old object is unchanged), 2024: https://www.open-std.org/jtc1/sc22/wg14/www/docs/n3220.pdf
- GNU make manual, rule syntax and prerequisites (Tab; 4.4.1 in the dojo), 4.4: https://www.gnu.org/software/make/manual/make.html
- GCC manual, instrumentation options (-fsanitize=address, leak detection), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Instrumentation-Options.html
- AddressSanitizer wiki, LeakSanitizer (on by default in x86_64 Linux builds; page of 2026-08-25), 2026-12: https://github.com/google/sanitizers/wiki/AddressSanitizerLeakSanitizer
