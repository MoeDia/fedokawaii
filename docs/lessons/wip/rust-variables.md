---
id: rust-variables
title: Variables and types in Rust
part: 2
minutes: 18
needs: [rust-first-steps]
standard: 2
software: rust 1.99
---
## remember
```quiz
q: What does {} do inside println!'s text?
a: It is a hole: the next value after the comma goes there
q: What does rustc do when two holes get one value?
a: It refuses to build, and says where
```

## example
A player with a name, lives that change, and a speed:

```rust
fn main() {
    let name = "Dia";
    let mut lives = 3;
    lives = lives - 1;
    let speed: f64 = 1.5;
    println!("{name} has {lives} lives at speed {speed}");
}
```
```output
Dia has 2 lives at speed 1.5
```

## idea
let makes a variable. In Rust it cannot change once made. To let it change, say so: let mut.

```term mutable
able to change after it is made; in Rust, only a name made with let mut
```

Every value has a type, fixed for good. rustc mostly works it out alone. A whole number is i32, a number with a point is f64. Text in quotes is &str.

```term i32
Rust's usual whole number: 4 bytes, from about minus 2.1 billion to 2.1 billion
```
```term f64
a number with a decimal point, in 8 bytes, such as 1.5
```
```term &str
a piece of text that is only looked at, such as "Dia" in quotes; it cannot grow
```

You write the type yourself when you want another one, after a colon: let level: u8 = 7.

```term u8
a whole number in one byte: 0 to 255, never negative
```

Python let a name hold anything, and found mixed-up types while running. rustc refuses 2 + 1.5 before the program exists: an i32 and an f64 do not add. Write 2.0 + 1.5.

## exercise
Warm-up: Predict first. Can you change a name made with plain let? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/rs and press [[Enter]]. Type nvim warm.rs and press [[Enter]]. Type ggdG to empty the file, then press i. Type these lines:

```rust
fn main() {
    let lives = 3;
    lives = lives - 1;
    println!("{lives}");
}
```

Press [[Esc]], type :wq and press [[Enter]]. Type rustc warm.rs and press [[Enter]]. You see error[E0384]: cannot assign twice to immutable variable `lives`. Under help: rustc shows let mut lives = 3; with +++ under mut. Add it: type nvim warm.rs and press [[Enter]]. Type gg, press j, then w twice: the cursor is on lives. Press i, type mut and a space, press [[Esc]], type :wq and press [[Enter]]. Type rustc warm.rs && ./warm and press [[Enter]]: 2.

Real: Type nvim vars.rs and press [[Enter]], then i. In main make a mutable lives at 3 and a name "Dia". Subtract 1 from lives. Print Dia has 2 lives with two holes. Then make level a u8 of 7 and print level 7. Save: [[Esc]], :wq, [[Enter]]. Type rustc vars.rs && ./vars and press [[Enter]]. You see both lines.

Stretch: Lives never go below zero, so lives: u8 seems right. In warm.rs, make it let mut lives: u8 = 0; and keep lives = lives - 1. Predict: does rustc build it? If so, what does ./warm print? Try it. Then explain the message.

```hint
rustc did build it: 0 and 1 are both fine u8 values. The trouble only exists once the program runs.
```
```hint
0 - 1 has no u8 answer. The program stops: attempt to subtract with overflow, exit code 101. rustc without -O builds in this check: loud, not a quiet 255.
```

## check
```check
run: rustc vars.rs && ./vars
in: rs
expect: Dia has 2 lives
expect: level 7
```

## answer
lives is mut because it changes; name and level never do.

```file vars.rs
fn main() {
    let mut lives = 3;
    let name = "Dia";
    lives = lives - 1;
    println!("{} has {} lives", name, lives);
    let level: u8 = 7;
    println!("level {}", level);
}
```

## behind
A type tells rustc how many bytes a value takes, and what each byte means. So every type has its width, decided before the program runs.

```picture
<svg viewBox="0 0 520 152" role="img" aria-label="memory as byte cells: a u8 takes one cell, an i32 four, an f64 eight">
<g data-step="1"><text class="ink" x="8" y="32">u8</text><rect class="mark" x="72" y="14" width="24" height="28" rx="2"/><text class="soft" x="296" y="32">1 byte, 0 to 255</text></g>
<g data-step="2"><text class="ink" x="8" y="80">i32</text><path class="line" d="M72 62H168V90H72ZM96 62V90M120 62V90M144 62V90"/><text class="soft" x="296" y="80">4 bytes</text></g>
<g data-step="3"><text class="ink" x="8" y="128">f64</text><path class="line" d="M72 110H264V138H72ZM96 110V138M120 110V138M144 110V138M168 110V138M192 110V138M216 110V138M240 110V138"/><text class="soft" x="296" y="128">8 bytes</text></g>
</svg>
```

Every error rustc gives has a code, such as E0384. Ask rustc to explain one, with an example and the fix:

```peek
rustc --explain E0384 | head -n 20
```

## mistakes
- Changing a name made without mut: rustc stops, and its help line shows where mut goes.
- Adding an i32 to an f64, such as 2 + 1.5: write both with a point, 2.0 + 1.5.
- A u8 that goes below 0 or above 255: built without -O, the running program stops with overflow.

## quiz
```quiz
q: let x = 4; x = 5; What makes it build?
a: let mut x = 4;
q: What type does rustc give to let n = 7;?
a: i32
q: Can a u8 hold 300?
a: No: a u8 holds 0 to 255
```

## next
Next: ownership, the one idea Rust adds to all you know.

## checked
- The Rust Book ch. 3.1 Variables and Mutability, 1.99: https://doc.rust-lang.org/book/ch03-01-variables-and-mutability.html
- The Rust Book ch. 3.2 Data Types, 1.99: https://doc.rust-lang.org/book/ch03-02-data-types.html
- rustc --explain E0384, 1.99.1: https://doc.rust-lang.org/error_codes/E0384.html
