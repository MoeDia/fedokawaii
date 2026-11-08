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
a: A pointer to bytes
q: What does ctypes.CDLL open?
a: A shared library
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
Every program asks the system for memory. The question in every language is the same: who owns it, and who gives it back?

```term owner
the one name or scope that is responsible for giving a piece of memory back
```

```term free
to hand memory back so it can be used again; a second free of the same pointer is a crash
```

```term leak
memory nobody can reach and nobody freed: it stays taken until the program ends
```

```term garbage collector
a part of the language runtime that finds memory nobody can reach and frees it for you
```

Four answers:

C: you. malloc takes, free gives back. The compiler does not check. Forget free and you leak; free twice and you crash; use after free and you read garbage.

Rust: the compiler. Each value has one owner. When the owner goes out of scope, Rust frees it, at a spot decided while compiling. Hand it to another name and the first name is dead (a move). No collector, no runtime cost.

Python: the runtime, by counting. Every object counts how many names hold it. At zero it is freed at once. A separate collector catches circles that count each other.

Lua: the runtime, by tracing. A collector now and then walks from the live names and frees what it did not reach. You never free; you cannot say exactly when it runs.

Cost and price: C is fastest and most dangerous, Rust is as fast and the compiler argues with you, Python and Lua are safe and spend time and memory on the bookkeeping. This is why dwl is C, and why the scripts around it are not.

## exercise
Warm-up: In ~/dojo/harmony type the Python example and read both numbers. Why is the first one not 2?

Real: Write C that owns a string. Type cat > own.c, paste the lines below, press [[Ctrl+D]], then gcc -g -o own own.c and ./own: it prints hi.

Stretch: Remove the free(s); line, build with gcc -fsanitize=address -g -o leak own.c and run ./leak. Read what the report names: the function that took the memory and the line.

```hint
The count includes the argument that getrefcount itself was given: a hidden third holder.
```
```hint
The report starts with "Direct leak" and the line below it names strdup and the line of main.
```

## check
```check
run: ./own
in: harmony
expect: hi
```

## answer
In C, you own it and you free it.

```file own.c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) { char *s = strdup("hi"); puts(s); free(s); return 0; }
```

## behind
Rust shows its rule when it runs:

```bash
cat > o.rs <<'EOF'
struct Pet(&'static str);
impl Drop for Pet { fn drop(&mut self) { println!("drop {}", self.0); } }
fn main() { let a = Pet("hi"); let b = a; println!("moved"); drop(b); println!("end"); }
EOF
rustc o.rs && ./o
```

moved, then drop hi, then end. After let b = a the name a is empty: the compiler refuses any use of it. Lua's collector can be seen too: in luajit, collectgarbage("count") gives the kilobytes in use; fill a table, set it to nil, call collectgarbage(), and the number falls.

When memory crosses the C ABI (last lesson), the rule must be said out loud: whoever allocated frees, with the same library's free. A Python string given to C is Python's to free; a malloc from C given to Python is C's.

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

One: the temporary list is held only by the call.

## mistakes
- Forgetting free in C, then the program grows until it dies.
- Freeing twice, or using the pointer after free.
- Freeing in C a thing that another allocator made.

## quiz
```quiz
q: Who frees memory in Rust?
a: The owner, when it leaves scope
q: How does Python know an object can go?
a: Its count reaches zero
q: What finds unreachable memory in Lua?
a: The garbage collector
```

## next
Next: programs as services, systemd units, sockets and a database.

## checked
- gcc 16.2.1 with -fsanitize=address, rustc 1.99.1, Python 3.14.8 and LuaJIT run on this PC; outputs reproduced
- Python: https://docs.python.org/3/library/sys.html#sys.getrefcount
- Rust ownership: https://doc.rust-lang.org/book/ch04-01-what-is-ownership.html
- Lua GC: https://www.lua.org/manual/5.4/manual.html#2.5
