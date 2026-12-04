---
id: rust-first-steps
title: Rust, from the first print
part: 2
minutes: 18
needs: [c-first-program]
standard: 2
software: rust 1.99
---
## remember
```quiz
q: In C, which function does every program start in?
a: main
q: What does gcc turn hello.c into?
a: A program of machine code
```

## example
Day 111's first C program, now in Rust:

```rust
fn main() {
    let day = 113;
    println!("Day {day}: hello from Rust");
    println!("2 plus 3 is {}", 2 + 3);
}
```

Built with rustc and run, it prints:

```output
Day 125: hello from Rust
2 plus 3 is 5
```

## idea
Rust is compiled, like C. rustc hello.rs reads the whole file and writes a program called hello next to it. You run that with ./hello. Two steps, where Python had one.

There is no long flag line this time. rustc checks hard by default, and its messages explain themselves.

fn makes a function. Every program starts in main, as in C. Its body sits between { and }, and each step in it ends with ;.

println! prints a line. The ! says it is a macro, not a plain function.

```term Rust macro
code called with a !, such as println!; rustc expands it before compiling, and checks it
```

Inside the quotes, {} is a hole. The next value after the comma fills it. {day} names the variable to put there instead.

```term hole
a {} inside println!'s text: rustc puts the next value there, or the one named, as in {day}
```

In C, only -Werror stopped a printf with a missing value. rustc stops it with no flag: holes and values must match.

## exercise
Warm-up: Predict first. A hole with no value: will rustc build it? Press [[Super+Return]]: a terminal opens. Type mkdir -p ~/dojo/rs and press [[Enter]], then cd ~/dojo/rs and [[Enter]]. Type nvim warm.rs and press [[Enter]], then i. Type these three lines:

```rust
fn main() {
    println!("Day {}");
}
```

Press [[Esc]], type :wq and press [[Enter]]. Type rustc warm.rs and press [[Enter]]. You see error: 1 positional argument in format string, but no arguments were given. Below it, --> warm.rs:2:19: line 2, column 19. Two ^^ mark the hole. No program was made.

Real: Type nvim hello.rs and press [[Enter]], then i. Write a main that prints Hello from Rust. Under it, print 2 plus 3 is 5, with 2 + 3 in a hole. Save: [[Esc]], :wq, [[Enter]]. Type rustc hello.rs && ./hello and press [[Enter]]. You see your two lines. Type ls and press [[Enter]]: hello sits next to hello.rs.

Stretch: Find the way. Make a program print exactly use {} for a hole. Predict: what does rustc say to println!("use {} for a hole");? Try it: type nvim warm.rs and press [[Enter]], type gg, press j to reach line 2, then cc to retype it. Type the line, press [[Esc]], type :wq and press [[Enter]]. Type rustc warm.rs and press [[Enter]]. Then find what makes rustc print braces as they are.

```hint
rustc read {} as a hole that wants a value. You need a way to say: a brace, not a hole.
```
```hint
Doubled braces are printed as one: println!("use {{}} for a hole"); prints use {} for a hole.
```

## check
```check
run: rustc hello.rs && ./hello
in: rs
expect: Hello from Rust
expect: 2 plus 3 is 5
```

## answer
rustc wrote the program hello next to the source. Run it as many times as you like without compiling again.

```file hello.rs
fn main() {
    println!("Hello from Rust");
    println!("2 plus 3 is {}", 2 + 3);
}
```

## behind
rustc reads your text once and writes machine code. Then it is out of the way: ./hello runs alone, and rustc is not needed for that.

```picture
<svg viewBox="0 0 520 104" role="img" aria-label="hello.rs, a few lines of text, goes into rustc; rustc writes hello, machine code; ./hello prints Hello from Rust">
<g data-step="1"><rect class="line" x="8" y="28" width="104" height="40" rx="4"/><text class="ink" x="60" y="53" text-anchor="middle">hello.rs</text><text class="soft" x="60" y="92" text-anchor="middle">your text</text></g>
<g data-step="2"><path class="mark" d="M116 48H164"/><text class="mark" x="208" y="53" text-anchor="middle">rustc</text><path class="mark" d="M252 48H300"/></g>
<g data-step="3"><rect class="line" x="304" y="28" width="104" height="40" rx="4"/><text class="ink" x="356" y="53" text-anchor="middle">hello</text><text class="soft" x="356" y="92" text-anchor="middle">machine code</text></g>
<g data-step="4"><path class="soft" d="M412 48H436"/><text class="ink" x="440" y="53">prints</text></g>
</svg>
```

Your program holds far more than your few lines. Rust's standard library brings println!, and it arrives with debug notes: which byte came from which line. Compare the sizes, then build once without the notes:

```peek
cd ~/dojo/rs && wc -c hello.rs hello && rustc -C strip=debuginfo -o small hello.rs && wc -c small
```

Tens of bytes of text, millions of bytes of program. Without the notes, a few hundred thousand stay.

## mistakes
- println("hi") without the !: rustc cannot find function println, and shows where the ! goes.
- Running ./hello after an edit without rustc: the old program runs, as in C.
- A line without its ; while another follows: rustc points at the gap.

## quiz
```quiz
q: What does the ! in println! tell you?
a: It is a macro, not a plain function
q: println!("{} and {}", 1); Does it build?
a: No: two holes, one value
q: You changed hello.rs. What comes before ./hello shows the change?
a: rustc hello.rs again
```

## next
Next: variables in Rust, and why a value cannot change unless you say so.

## checked
- The Rust Book ch. 1.2 Hello, World!, 1.99: https://doc.rust-lang.org/1.99.1/book/ch01-02-hello-world.html
- std::fmt, 1.99.1: https://doc.rust-lang.org/1.99.1/std/fmt/index.html
- rustc -C strip, 1.99.1: https://doc.rust-lang.org/1.99.1/rustc/codegen-options/index.html#strip
