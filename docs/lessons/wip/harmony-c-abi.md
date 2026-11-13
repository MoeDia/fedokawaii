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
a: A pipe
q: How many bytes is é in UTF-8?
a: Two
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
Pipes pass bytes. A call passes more: a number goes in a register, the callee runs, a number comes back. For two pieces of machine code to call each other they must agree on where the numbers go. That agreement is the ABI, and the one every language speaks is the C one.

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

So C is the common tongue. Rust declares a function as extern "C" and calls add. Python's ctypes opens the .so and calls add. Lua lives inside a C program through the Lua C API: C starts the engine, hands it text, takes a number back.

Neovim is that last case, a C program with LuaJIT inside. Your init.lua is a script it runs through that very API.

The price: C ABI carries only numbers and pointers. A string is a pointer to bytes ending in 0. Who made it, and who frees it, the call does not say. That is the next lesson.

## exercise
Warm-up: Press [[Super+Return]], then type mkdir -p ~/dojo/harmony and press [[Enter]], and cd ~/dojo/harmony. Type the three example lines above, one by one, until nm prints add.

Real: Call it from Python. Type python3 -c 'import ctypes; print(ctypes.CDLL("./libadd.so").add(2, 3))' and press [[Enter]]: 5. Python never saw C source: it opened a file and called a name.

Stretch: Call it from Rust. Type printf 'unsafe extern "C" { fn add(a: i32, b: i32) -> i32; }\nfn main() { println!("{}", unsafe { add(2, 3) }); }\n' > m.rs. Then rustc -L . -l add m.rs, then LD_LIBRARY_PATH=. ./m. It prints 5. Then ask the real question: why does the program stop with an error if you leave out LD_LIBRARY_PATH=.?

```hint
The linker found libadd.so while building, but at run time the loader looks only in its standard folders. LD_LIBRARY_PATH adds one.
```
```hint
Run ldd m and read the line for libadd.so.
```

## check
```check
run: python3 -c 'import ctypes; print(ctypes.CDLL("./libadd.so").add(2, 3))'
in: harmony
expect: 5
```

## answer
One C library, three callers: they agree on the C ABI, not on a language.

```file add.c
int add(int a, int b) { return a + b; }
```

```do
gcc -shared -fPIC -o libadd.so add.c
```

## behind
Rust can export too: a function marked extern "C" and #[no_mangle] becomes a name Python or C can call. PyO3 is a Rust library that builds Python modules this way, so Rust can be a Python module. Lua goes the other way: in LuaJIT the same ctypes-like door is called ffi. Neovim exposes its own C functions to Lua and you reach them as vim.api.

```picture
<svg viewBox="0 0 520 170" role="img" aria-label="Python, Rust and Lua all reach a C library through the C ABI">
<g data-step="1"><rect class="line" x="20" y="20" width="110" height="32" rx="4"/><text class="ink" x="75" y="41" text-anchor="middle">Python ctypes</text><rect class="line" x="20" y="70" width="110" height="32" rx="4"/><text class="ink" x="75" y="91" text-anchor="middle">Rust extern</text><rect class="line" x="20" y="120" width="110" height="32" rx="4"/><text class="ink" x="75" y="141" text-anchor="middle">Lua C API</text></g>
<g data-step="2"><path class="line" d="M130 36 H250 M130 86 H250 M130 136 H250"/><rect class="mark" x="250" y="20" width="110" height="132" rx="4"/><text class="mark" x="305" y="90" text-anchor="middle">C ABI</text></g>
<g data-step="3"><path class="line" d="M360 86 H400"/><rect class="line" x="400" y="70" width="100" height="32" rx="4"/><text class="ink" x="450" y="91" text-anchor="middle">libadd.so</text></g>
</svg>
```

Peek at who is inside Neovim:

```peek
nvim --headless -c 'lua print(jit.version, 6 * 7)' -c q
```

LuaJIT and 42 print: Neovim ran your Lua through its embedded engine.

## mistakes
- Forgetting -fPIC or -shared, then the library will not load.
- Calling with the wrong types: the ABI checks nothing, a wrong guess gives garbage or a crash.
- Expecting a string to cross by itself: only a pointer crosses.

## quiz
```quiz
q: What do Rust, Python and Lua agree on when they call a C library?
a: The C ABI
q: What is Neovim, seen from the Lua inside it?
a: A C program that embeds LuaJIT
q: What does ctypes.CDLL open?
a: A shared library
```

## next
Next: memory side by side, who owns a thing and who frees it.

## checked
- nm, GNU Binutils, 2.47: https://sourceware.org/binutils/docs/binutils/nm.html
- Python ctypes, 3: https://docs.python.org/3/library/ctypes.html
- Rust FFI, nomicon: https://doc.rust-lang.org/nomicon/ffi.html
- LuaJIT FFI, 2.1: https://luajit.org/ext_ffi.html
