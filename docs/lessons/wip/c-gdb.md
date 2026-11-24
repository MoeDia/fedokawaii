---
id: c-gdb
title: gdb: stop a program and look inside
part: 2
minutes: 25
needs: [c-make]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: What must every recipe line in a Makefile start with?
a: Tab
q: Which gcc flag keeps your line numbers in the program?
a: -g
```

## example
A program that finds your longest streak of chess days in a week: 1 is a day you played, 0 a day you did not. now counts the streak you are in.

```c
#include <stdio.h>

int longest(const int *played, int days)
{
    int best = 0;
    int now = 0;
    for (int d = 0; d < days; d++) {
        if (played[d]) {
            now++;
            if (now > best) {
                best = now;
            }
        } else {
            now = 0;
        }
    }
    return best;
}

int main(void)
{
    int week[] = {1, 1, 0, 1, 1, 1, 0};
    printf("longest streak %d\n", longest(week, 7));
    return 0;
}
```

Saved as streak.c and built with dojo run make streak, it prints:

```output
longest streak 3
```

## idea
printf shows what you thought to print. A debugger shows everything, while the program runs: it stops it at a line, and you look.

```term debugger
a program that runs another, stops it where you say, and shows its variables
```

gdb is the debugger on Linux. Your -g put the map it needs into the program: which line is at which address, and which name is which variable. Its commands:

- `break longest` sets a breakpoint: stop when longest starts. `break 17` stops at line 17.
- `run` starts the program; `continue` runs on to the next stop.
- `next` runs one line; `step` runs one line but goes into a call.
- `print now` shows a variable; `info locals` shows them all.
- `bt`, the backtrace: who called whom.
- `quit` leaves.

```term breakpoint
a place where the debugger stops the program before that line runs
```
```term backtrace
the list of frames on the stack, newest first: the call you are in, and who called it
```

After break longest, run, next three times, info locals and bt, gdb shows this. Your played= address differs each run; the others may differ too.

```text
8	        if (played[d]) {
d = 0
best = 0
now = 0
#0  longest (played=0x7bcb103f0020, days=7) at streak.c:8
#1  0x0000000000401549 in main () at streak.c:23
```

The line shown has not run yet. #0 is longest's frame, #1 main's, waiting at line 23. In the box, gdb first prints a few warnings, such as one about address space randomization: the box keeps ASLR. They are harmless. ASan's leak check cannot work under a debugger: start gdb with it off, ASAN_OPTIONS=detect_leaks=0, as the warm-up does.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/c and press [[Enter]]. Type nvim streak.c and press [[Enter]]. Type the example, save and quit. Type dojo run make streak and press [[Enter]]: make's own rule uses your Makefile's `CC` and `CFLAGS`. Then type dojo run -t 0 env ASAN_OPTIONS=detect_leaks=0 gdb ./streak and press [[Enter]]; -t 0 lifts dojo run's time limit. At gdb's prompt, (gdb), type break longest and [[Enter]], then run and [[Enter]]. Type next and [[Enter]] six times, predicting each line first. Then print now and [[Enter]], print best and [[Enter]], bt and [[Enter]]. End with continue and quit the same way.

Real: Type this copy into a new file, week.c (nvim week.c makes it). Its week ends on a streak, and it prints longest streak 2.

```c
#include <stdio.h>

int longest(const int *played, int days)
{
    int best = 0;
    int now = 0;
    for (int d = 0; d < days; d++) {
        if (played[d]) {
            now++;
        } else {
            if (now > best) {
                best = now;
            }
            now = 0;
        }
    }
    return best;
}

int main(void)
{
    int week[] = {1, 1, 0, 1, 1, 1, 1};
    printf("longest streak %d\n", longest(week, 7));
    return 0;
}
```

Build it: dojo run make week and [[Enter]]. Open week in gdb as in the warm-up. Type break 17 and [[Enter]] (the return line), then run, print now and print best the same way. quit asks Quit anyway? Type y and [[Enter]]. Find why, fix it, and print exactly:

```text
longest streak 4
```

Stretch: Back in streak, after break longest, run and one next, type watch best and [[Enter]]. A watchpoint stops whenever its variable changes and shows Old value and New value. It stops just after the write, so the line it shows has already run. Give continue until gdb says the watchpoint is deleted: longest has returned. Predict: how many times does it show Old value and New value?

```term watchpoint
a stop set on a variable: the program halts each time its value changes
```

```hint
At line 17, print now gives 4 and print best gives 2. Which branch compares now with best, and does it run after the last day?
```
```hint
best is only updated when a day is missed, and this week ends on a played day. Compare in the played branch, right after now++, as the example does. The stretch stops three times: 0 to 1, 1 to 2, 2 to 3.
```

## check
```check
run: dojo run ./week
in: c
expect: longest streak 4
```

## answer
best is compared on every played day, so a streak that runs to the end counts too.

```file week.c
#include <stdio.h>

int longest(const int *played, int days)
{
    int best = 0;
    int now = 0;
    for (int d = 0; d < days; d++) {
        if (played[d]) {
            now++;
            if (now > best) {
                best = now;
            }
        } else {
            now = 0;
        }
    }
    return best;
}

int main(void)
{
    int week[] = {1, 1, 0, 1, 1, 1, 1};
    printf("longest streak %d\n", longest(week, 7));
    return 0;
}
```
```do
dojo run make week
```

## behind
gdb does not run your program slowly, line by line. It runs at full speed, with a trap set.

-g wrote a line table: line 5 starts at address 0x4011e5. break longest looks that up. Line 4, at 0x4011d6, only sets up longest's frame; gdb skips it. When run starts the program, gdb writes one byte there, 0xcc: the x86 instruction int3. The CPU reaches it and traps. The kernel stops the program and tells gdb, which holds it through ptrace: the system call debuggers use.

```term ptrace
the system call one program uses to stop, read and change another
```

gdb puts the real byte back, moves the program back one byte, and shows you line 5. On continue, it runs that one instruction, then writes cc again. A watchpoint uses the CPU's own debug registers, hence Hardware watchpoint.

```term debug registers
a few slots in the CPU that hold addresses to watch for a read or a write
```

```picture
<svg viewBox="0 0 440 112" role="img" aria-label="Line 5's code starts with byte c7 at address 0x4011e5; gdb writes cc there; the CPU hits cc, the kernel stops the program, gdb shows line 5">
<g data-step="1"><text class="soft" x="4" y="23">line 5</text><text class="soft" x="64" y="23">0x4011e5</text><rect class="line" x="152" y="4" width="224" height="28" rx="2"/><text class="ink" x="168" y="23" text-anchor="middle">c7</text><text class="ink" x="200" y="23" text-anchor="middle">45</text><text class="ink" x="232" y="23" text-anchor="middle">f4</text><text class="ink" x="264" y="23" text-anchor="middle">00</text><text class="ink" x="296" y="23" text-anchor="middle">00</text><text class="ink" x="328" y="23" text-anchor="middle">00</text><text class="ink" x="360" y="23" text-anchor="middle">00</text></g>
<g data-step="2"><text class="soft" x="4" y="63">break</text><text class="soft" x="64" y="63">0x4011e5</text><rect class="line" x="152" y="44" width="224" height="28" rx="2"/><rect class="mark" x="152" y="44" width="32" height="28" rx="2"/><text class="mark" x="168" y="63" text-anchor="middle">cc</text><text class="ink" x="200" y="63" text-anchor="middle">45</text><text class="ink" x="232" y="63" text-anchor="middle">f4</text><text class="ink" x="264" y="63" text-anchor="middle">00</text><text class="ink" x="296" y="63" text-anchor="middle">00</text><text class="ink" x="328" y="63" text-anchor="middle">00</text><text class="ink" x="360" y="63" text-anchor="middle">00</text></g>
<g data-step="3"><rect class="line" x="4" y="84" width="112" height="24" rx="2"/><text class="ink" x="60" y="101" text-anchor="middle">CPU hits cc</text><path class="line" d="M120 96 H160 M152 90 L160 96 L152 102 M280 96 H320 M312 90 L320 96 L312 102"/><rect class="line" x="164" y="84" width="112" height="24" rx="2"/><text class="ink" x="220" y="101" text-anchor="middle">kernel stops</text><rect class="mark" x="324" y="84" width="112" height="24" rx="2"/><text class="mark" x="380" y="101" text-anchor="middle">gdb: line 5</text></g>
</svg>
```

The peek prints that line table: each line of streak.c, and the address where its code starts.

```peek
dojo run sh -c 'readelf --debug-dump=decodedline streak | head -12'
```

## mistakes
- A program built without -g: gdb finds no line numbers and no variable names.
- Reading the shown line as done: it runs on your next `next`.
- `run` a second time: it starts over from the beginning; `continue` goes on.
- Forgetting detect_leaks=0: as the program ends, LeakSanitizer stops it with a fatal error.

## quiz
```quiz
q: Which two-letter gdb command shows the frames on the stack?
a: bt
q: Which gdb command, as a full word, runs one line without going into a call?
a: next
q: Which x86 instruction does gdb write to set a breakpoint?
a: int3
```

## next
Next: dwl's own config.h. Change it, build dwl in the box, and run it there.

## checked
- Debugging with GDB, breakpoints (a special instruction put in the program), 18.1: https://sourceware.org/gdb/download/onlinedocs/gdb.html/Set-Breaks.html
- Debugging with GDB, watchpoints (hardware), 18.1: https://sourceware.org/gdb/download/onlinedocs/gdb.html/Set-Watchpoints.html
- Debugging with GDB, continuing and stepping, 18.1: https://sourceware.org/gdb/download/onlinedocs/gdb.html/Continuing-and-Stepping.html
- Debugging with GDB, backtraces, 18.1: https://sourceware.org/gdb/download/onlinedocs/gdb.html/Backtrace.html
- GCC manual, debugging options (-g), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Debugging-Options.html
- Linux man-pages, ptrace(2), 6.19: https://man7.org/linux/man-pages/man2/ptrace.2.html
- GNU Binutils, readelf --debug-dump, 2.47: https://sourceware.org/binutils/docs/binutils/readelf.html
- Linux kernel, int3 is the byte 0xCC on x86, v7.3: https://github.com/torvalds/linux/blob/v7.3/arch/x86/include/asm/text-patching.h
