---
id: harmony-memory
title: Harmony, memory side by side
part: 3
minutes: 15
needs: [harmony-c-abi]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: What does a string look like when it crosses the C ABI?
a: a pointer to bytes
q: What does ctypes.CDLL open?
a: a shared library
```

## example
Python counts who holds a thing:

```bash
python3 -c 'import sys; a=[]; b=a; print(sys.getrefcount(a)); del b; print(sys.getrefcount(a))'
```

Three, then two. The count includes the call's own argument:

```output
3
2
```

## idea
Every program asks the system for memory. The question in every language is the same: who gives it back, and when?

```term free
to hand memory back so it can be used again; a second free of the same pointer is a bug
```

```term leak
memory nobody can reach and nobody freed: it stays taken until the program ends
```

```term owner
the one name that holds a value in Rust; when it goes away, the value is freed
```

```term garbage collector
a part of the language runtime that finds memory nobody can reach and frees it for you
```

Four answers:

C: you. malloc takes, free gives back. The compiler does not keep count. Forget free, and you leak. Free twice, or use it after, and anything may happen.

Rust: the compiler. Each value has one owner. When the owner goes away, the value is freed, at a place decided while compiling. Hand it on, and the old name is dead: a move.

Python: the runtime, by counting. Every object knows how many hold it. At zero it is freed at once. A garbage collector also runs now and then, for circles of objects that hold each other.

Lua: the runtime, by walking. Its garbage collector starts from the names still in use and frees what it cannot reach.

The price: C is fast and trusts you. Rust is as fast, and its compiler argues with you first. Python and Lua never argue, but spend time and memory on the bookkeeping.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/harmony and press [[Enter]]. Predict, then type the example's line and press [[Enter]]. Two names hold the list: why does it print 3 first?

Real: Write C that gives back what it took. Type nvim own.c and press [[Enter]], then write:

```c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(void)
{
    char *s = strdup("hi");
    puts(s);
    free(s);
    return 0;
}
```

strdup mallocs a copy of a string, as on day 106. Save and quit. Type dojo run gcc -std=c23 -g -fsanitize=address -o own own.c and press [[Enter]], then dojo run ./own and [[Enter]]: hi.

Stretch: Type cp own.c leak.c and press [[Enter]]. In leak.c, take the free line out. Build it as leak, with leak.c, and run it. Which function took the bytes nobody freed, and on which line was it called? Then think: the same slip in Rust or Python. Who would have caught it, and when?

```hint
getrefcount is a function: its own argument holds the list too. In the report, read the lines under Direct leak.
```
```hint
The warm-up: a, b and the call's own argument: three. The stretch: Direct leak of 3 byte(s), in strdup, called from main at leak.c:7. Rust has no free to forget: the compiler puts it in when the owner goes away. Python frees the string when its count reaches zero, while the program runs.
```

## check
```check
run: dojo run ./own
in: harmony
expect: hi
```

## answer
In C, you own it and you free it.

```file own.c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(void)
{
    char *s = strdup("hi");
    puts(s);
    free(s);
    return 0;
}
```

```do
dojo run gcc -std=c23 -g -fsanitize=address -o own own.c
```

## behind
Rust lets you watch it. Drop holds what to do when a value goes away:

```rust
struct Pet(String);

impl Drop for Pet {
    fn drop(&mut self) {
        println!("drop {}", self.0);
    }
}

fn main() {
    let a = Pet(String::from("hi"));
    let b = a;
    println!("moved");
    drop(b);
    println!("end");
}
```

It prints moved, drop hi, end. After let b = a, the compiler refuses any use of a.

When memory crosses the C ABI, the rule must be said out loud: whoever took it frees it, with the same library's free. A Python string lent to C stays Python's to free.

```picture
<svg viewBox="0 0 520 150" role="img" aria-label="Who frees: C you, Rust the compiler, Python the count, Lua the collector">
<g data-step="1"><rect class="line" x="20" y="20" width="110" height="40" rx="4"/><text class="ink" x="75" y="45" text-anchor="middle">C: you</text><rect class="line" x="140" y="20" width="110" height="40" rx="4"/><text class="ink" x="195" y="45" text-anchor="middle">Rust: scope</text></g>
<g data-step="2"><rect class="line" x="270" y="20" width="110" height="40" rx="4"/><text class="ink" x="325" y="45" text-anchor="middle">Python: count</text><rect class="line" x="390" y="20" width="110" height="40" rx="4"/><text class="ink" x="445" y="45" text-anchor="middle">Lua: tracing</text></g>
<g data-step="3"><path class="line" d="M75 60 V100 M195 60 V100 M325 60 V100 M445 60 V100"/><rect class="mark" x="20" y="100" width="480" height="32" rx="4"/><text class="mark" x="260" y="121" text-anchor="middle">free</text></g>
</svg>
```

Peek at the count of a thing nobody else holds:

```peek
python3 -c 'import sys; print(sys.getrefcount([]))'
```

It prints 1: only the call itself holds the list.

## mistakes
- Forgetting free in C: the program grows as long as it runs.
- Freeing twice, or using the pointer after free.
- Giving C's free a thing that another library made: use that library's own free.

## quiz
```quiz
q: Who frees memory in Rust?
a: the owner, when it goes away
q: How does Python know an object can go?
a: its count reaches zero
q: What finds unreachable memory in Lua?
a: the garbage collector
```

## next
Next: programs as services, systemd units, sockets and a database.

## checked
- GCC manual, instrumentation options (-fsanitize=address, LeakSanitizer), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Instrumentation-Options.html
- Linux man-pages, malloc(3), 6.19: https://man7.org/linux/man-pages/man3/malloc.3.html
- The Python Standard Library (sys.getrefcount), 3.15: https://docs.python.org/3.15/library/sys.html#sys.getrefcount
- The Python Standard Library (gc), 3.15: https://docs.python.org/3.15/library/gc.html
- The Rust Book ch. 4.1 What Is Ownership, 1.99: https://doc.rust-lang.org/book/ch04-01-what-is-ownership.html
- The Rust Book ch. 15.3 the Drop trait, 1.99: https://doc.rust-lang.org/book/ch15-03-drop.html
- Lua 5.5 manual, garbage collection, 5.5: https://www.lua.org/manual/5.5/manual.html#2.5
