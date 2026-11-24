---
id: harmony-c-abi
title: Harmony, the C ABI
part: 3
minutes: 15
needs: [harmony-data-between]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: What carries data between echo and jq?
a: a pipe
q: How many bytes is é in UTF-8?
a: two
```

## example
Build one C function into a library and list what it offers to other programs:

```bash
printf 'int add(int a, int b) { return a + b; }\n' > add.c
gcc -shared -fPIC -o libadd.so add.c
nm -D --defined-only --just-symbols libadd.so
```

nm lists the names the library shows to the world:

```output
add
```

## idea
A pipe joins two programs. A call joins two pieces of one program: numbers go into CPU registers, the function runs, a number comes back. For two pieces of machine code to call each other they must agree on where the numbers go. That agreement is the ABI, and the one nearly every language speaks is the C one.

```term ABI
the deal between compiled pieces: where arguments go, where the answer comes back, what a name is
```

```term shared library
a file of compiled functions, ending in .so, that many programs load at run time
```

```term FFI
foreign function interface: the way a language calls a function written in another one
```

```term embed
to put a language's engine inside your program, so your program can run its scripts
```

A library is such a piece, kept in a file of its own. C is the common tongue. Rust declares a function as extern "C" and calls add. Python's ctypes opens the .so and calls add. Lua goes the other way. It is a C library made to be embedded: a C program starts the engine, hands it text and takes a value back.

Neovim is that last case, a C program with LuaJIT inside. It runs your init.lua through that very API.

The price: the C ABI carries only what C has, numbers, pointers and structs of them. A string is a pointer to bytes ending in 0. Who made it, and who frees it, the call does not say. That is the next lesson.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/harmony and press [[Enter]]. Type the example's three lines, with [[Enter]] after each, until nm prints add. Predict: which name would nm print if add.c held a function called twice?

Real: Call it from Python. Type nvim abi.py and press [[Enter]], then write:

```python
import ctypes

lib = ctypes.CDLL("./libadd.so")
print(lib.add(2, 3))
```

Save and quit. Type python3 abi.py and press [[Enter]]: 5. Python never saw the C text: it opened a file of machine code and called a name in it.

Stretch: Call it from Rust. Type nvim m.rs and press [[Enter]], then write:

```rust
unsafe extern "C" { fn add(a: i32, b: i32) -> i32; }

fn main() {
    println!("{}", unsafe { add(2, 3) });
}
```

Save and quit. Type rustc -L . -l add m.rs and press [[Enter]]; -L . looks in this folder, -l add takes libadd.so. Type LD_LIBRARY_PATH=. ./m and press [[Enter]]: 5. Now type ./m alone and press [[Enter]]. Read the error: why does it need LD_LIBRARY_PATH? And why does Rust make you write unsafe?

```hint
Building and running are two moments. Which program looks for libadd.so at each, and where?
```
```hint
The warm-up: twice. The stretch: rustc found libadd.so while building. When m starts, the loader looks for it again, and only in its own folders; LD_LIBRARY_PATH adds one. ldd m says libadd.so => not found. unsafe is there because rustc cannot check code it never saw: you vouch for the types.
```

## check
```check
run: nm -D --defined-only --just-symbols libadd.so && python3 abi.py
in: harmony
expect: add
expect: 5
```

## answer
One C library, three callers: they agree on the C ABI, not on a language.

```file add.c
int add(int a, int b) { return a + b; }
```
```file abi.py
import ctypes

lib = ctypes.CDLL("./libadd.so")
print(lib.add(2, 3))
```

```do
gcc -shared -fPIC -o libadd.so add.c
```

## behind
Rust can give as well as take. A function marked extern "C" and #[unsafe(no_mangle)] keeps its plain name, and Python or C can call it. PyO3, a Rust library, builds Python modules this way. LuaJIT has its own ctypes, called ffi. And Neovim offers its C functions to Lua: you reach them as vim.api.

On this PC the deal is written in the x86-64 ABI. The first six whole numbers of a call go in six named CPU registers, and the answer comes back in one called rax.

```picture
<svg viewBox="0 0 520 170" role="img" aria-label="Python, Rust and Lua all reach a C library through the C ABI">
<g data-step="1"><rect class="line" x="20" y="20" width="110" height="32" rx="4"/><text class="ink" x="75" y="41" text-anchor="middle">Python ctypes</text><rect class="line" x="20" y="70" width="110" height="32" rx="4"/><text class="ink" x="75" y="91" text-anchor="middle">Rust extern</text><rect class="line" x="20" y="120" width="110" height="32" rx="4"/><text class="ink" x="75" y="141" text-anchor="middle">Lua C API</text></g>
<g data-step="2"><path class="line" d="M130 36 H250 M130 86 H250 M130 136 H250"/><rect class="mark" x="250" y="20" width="110" height="132" rx="4"/><text class="mark" x="305" y="90" text-anchor="middle">C ABI</text></g>
<g data-step="3"><path class="line" d="M360 86 H400"/><rect class="line" x="400" y="70" width="100" height="32" rx="4"/><text class="ink" x="450" y="91" text-anchor="middle">libadd.so</text></g>
</svg>
```

Peek at who is inside Neovim:

```peek
nvim --clean --headless -c 'lua print(jit.version, 6 * 7)' -c q
```

LuaJIT's version and 42: Neovim ran your Lua through its embedded engine.

## mistakes
- Forgetting -shared: gcc builds a program instead, and stops because there is no main.
- Forgetting -fPIC: a library with a variable of its own stops with recompile with -fPIC.
- Calling with the wrong types: the ABI checks nothing, so a wrong guess gives garbage or a crash.
- Expecting a string to cross by itself: only a pointer crosses.

## quiz
```quiz
q: What do Rust, Python and Lua agree on when they call a C library?
a: the C ABI
q: What is Neovim, seen from the Lua inside it?
a: a C program that embeds LuaJIT
q: What does ctypes.CDLL open?
a: a shared library
```

## next
Next: memory side by side, who owns a thing and who frees it.

## checked
- GNU Binutils, nm, 2.47: https://sourceware.org/binutils/docs/binutils/nm.html
- GCC manual, code generation options (-fPIC), 16.2: https://gcc.gnu.org/onlinedocs/gcc-16.2.0/gcc/Code-Gen-Options.html
- x86-64 psABI, parameter passing, 2026-11: https://gitlab.com/x86-psABIs/x86-64-ABI/-/blob/master/x86-64-ABI/low-level-sys-info.tex
- The Python Standard Library (ctypes), 3.15: https://docs.python.org/3.15/library/ctypes.html
- The Rustonomicon, FFI, 2026-11: https://doc.rust-lang.org/nomicon/ffi.html
- The Rust Reference, external blocks, no_mangle, 1.99: https://doc.rust-lang.org/reference/items/external-blocks.html
- PyO3 user guide, 2026-11: https://pyo3.rs/
- Lua 5.5 manual, the application program interface, 5.5: https://www.lua.org/manual/5.5/manual.html#4
- LuaJIT, the FFI library, 2.1: https://luajit.org/ext_ffi.html
- Neovim, Lua and the API, 0.12: https://neovim.io/doc/user/api/
- Linux man-pages, ld.so(8), LD_LIBRARY_PATH, 6.19: https://man7.org/linux/man-pages/man8/ld.so.8.html
