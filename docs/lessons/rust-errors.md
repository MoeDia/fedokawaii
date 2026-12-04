---
id: rust-errors
title: Result and Option, errors as values
part: 2
minutes: 20
needs: [rust-ownership]
standard: 2
software: rust 1.99
---
## remember
```quiz
q: let a = String::from("x"); let b = a; Can you still print a?
a: No: the String moved to b
q: In Python, what catches a failure such as int("ten")?
a: try and except
```

## example
Two pieces of text, read as numbers:

```rust
fn main() {
    for text in ["42", "ten"] {
        match text.parse::<i32>() {
            Ok(n) => println!("{text} is the number {n}"),
            Err(e) => println!("{text}: {e}"),
        }
    }
}
```
```output
42 is the number 42
ten: invalid digit found in string
```

## idea
Rust has no exceptions. A step that can fail gives back a value that says how it went.

```term Result
Ok(value) when a step worked, Err(why) when it failed: what a step that can fail gives back
```
```term Option
Some(value), or None when there is nothing to give; Rust has no null
```

text.parse::<i32>() reads text as an i32. It gives a Result. You cannot use the number until you look inside, and match is how. It tries each case in turn and runs the first that fits.

```term match arm
one case of a match: a pattern such as Ok(n), then =>, then what to do when it fits
```

rustc checks that the arms cover every case. Python let you forget the except. Here, forgetting the Err arm does not build.

["42", "ten"] is a fixed list of two texts. The for line runs once for each, as in Python.

A function names what it gives back after ->. Its last line, without a ;, is the value it gives: day 123's ; is left out there. fn half(text: &str) -> Option<i32> gives back Some number or None.

if gives a value as well: if n > 0 { 1 } else { 2 } is 1 or 2. And % is what is left over, as in Python: 7 % 2 is 1.

## exercise
Warm-up: Predict first. What does rustc do with a match that has no Err arm? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/rs and press [[Enter]]. Type nvim try.rs and press [[Enter]], then i. Type the example, but leave out the Err line. Press [[Esc]], type :wq and press [[Enter]]. Type rustc try.rs and press [[Enter]]. You see error[E0004]: non-exhaustive patterns: `Err(_)` not covered. Further down, help: suggests Err(_) => todo!(), a stand-in that stops the program. Open try.rs again and write the real Err line. Save. Type rustc try.rs && ./try and press [[Enter]]: the two lines of the example.

Real: Type nvim err.rs and press [[Enter]], then i. Write fn half(text: &str) -> Option<i32>. Inside, match text.parse::<i32>(). The Ok(n) arm gives Some(n / 2), the Err(_) arm gives None. In main, for each of "10" and "ten", match half(t). Print half is 5 for Some(h), using h, and none for None. Save: [[Esc]], :wq, [[Enter]]. Type rustc err.rs && ./err and press [[Enter]]. You see half is 5, then none.

Stretch: Predict first: what does half("7") give? Type nvim err.rs and press [[Enter]], and add "7" to main's list. Build and run. Then change half so an odd number gives None too. Build and run. At the end take "7" out of the list again.

```hint
What did C give for 7 / 2 between two ints? And how can the Ok arm tell an odd n from an even one?
```
```hint
Some(3): / between whole numbers drops the rest. An even n leaves n % 2 == 0. Let the Ok arm choose: Ok(n) => if n % 2 == 0 { Some(n / 2) } else { None },
```

## check
```check
run: rustc err.rs && ./err
in: rs
expect: half is 5
expect: none
```

## answer
match makes both outcomes explicit; the Err arm turns a failed parse into None.

```file err.rs
fn half(text: &str) -> Option<i32> {
    match text.parse::<i32>() {
        Ok(n) => Some(n / 2),
        Err(_) => None,
    }
}

fn main() {
    for t in ["10", "ten"] {
        match half(t) {
            Some(h) => println!("half is {}", h),
            None => println!("none"),
        }
    }
}
```

## behind
Result and Option are enums: a type that is one of a few named cases. Each case may carry a value. A Result is either an Ok holding the number or an Err holding why. Never both, never neither.

```term enum
a type that is one of a few named cases, each able to carry a value, such as Ok(42) or Err(why)
```

```picture
<svg viewBox="0 0 520 128" role="img" aria-label="parse gives a Result; match sends Ok(42) to the arm that prints the number, Err to the arm that prints why">
<g data-step="1"><text class="ink" x="8" y="68">"42".parse()</text><path class="soft" d="M136 62H168"/></g>
<g data-step="2"><text class="mark" x="176" y="68">match</text><path class="mark" d="M232 56L272 32M232 68L272 92"/></g>
<g data-step="3"><text class="ink" x="280" y="36">Ok(42) =&gt; prints 42</text><text class="soft" x="280" y="100">Err(why) =&gt; prints why</text></g>
</svg>
```

.unwrap() takes the value out without a match. On an Err it panics.

```term panic
Rust stopping the program on purpose, with a message and exit code 101
```

```peek
cd ~/dojo/rs && echo 'fn main() { let n: i32 = "ten".parse().unwrap(); println!("{n}"); }' > boom.rs && rustc boom.rs && ./boom; echo "exit $?"
```

It names the line, and why: InvalidDigit.

## mistakes
- .unwrap() where a failure is expected: the program panics instead of handling it.
- n / 2 where the function promised an Option: write Some(n / 2).
- A match that covers only Ok: add the Err arm, as rustc's help shows.

## quiz
```quiz
q: What are the two cases of a Result?
a: Ok(value) and Err(why)
q: A match on an Option has only a Some arm. Does it build?
a: No: None is not covered
q: What does "ten".parse::<i32>().unwrap() do?
a: It panics: the program stops with exit code 101
```

## next
Next: day 55's word counter, rebuilt in Rust.

## checked
- The Rust Book ch. 6.1 Defining an Enum, 1.99: https://doc.rust-lang.org/1.99.1/book/ch06-01-defining-an-enum.html
- The Rust Book ch. 9.2 Recoverable Errors with Result, 1.99: https://doc.rust-lang.org/1.99.1/book/ch09-02-recoverable-errors-with-result.html
- rustc --explain E0004, 1.99.1: https://doc.rust-lang.org/1.99.1/error_codes/E0004.html
