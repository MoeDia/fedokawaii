---
id: proj-pagesleft
title: Week 18 project: pages left, in Rust
part: 2
minutes: 25
needs: [rust-errors]
standard: 2
software: rust 1.99
---
## remember
```quiz
q: What are the two cases of a Result?
a: Ok(value) and Err(why)
q: let x = 4; x = 5; What makes it build?
a: let mut x = 4;
```

## example
Two pieces of text, read as page numbers. A function turns the parse's Result into an Option:

```rust
fn number(text: &str) -> Option<i32> {
    match text.parse::<i32>() {
        Ok(n) => Some(n),
        Err(_) => None,
    }
}

fn main() {
    for text in ["248", "9x7"] {
        match number(text) {
            Some(n) => println!("{} pages", n),
            None => println!("{} is not a number", text),
        }
    }
}
```
```output
248 pages
9x7 is not a number
```

## idea
Today there is nothing new. You build one small tool in Rust from the week. It says how many pages are left in each book, and says plainly what is wrong with a bad line.

Build it in four pieces and build and run after each one.

1. number(text: &str) -> Option<i32>, from the example.
2. left(pages: &str, read: &str) -> Result<i32, String>. It gives back the pages left, or an Err with the reason.
3. main: three books as tuples of a title, the pages and the pages read, as text. It matches each answer.
4. A running total, in a variable that changes: the pages still to go.

The two functions only borrow the text, with &str. main keeps it.

## exercise
Warm-up: Predict first. Snow Country has 175 pages, and the line says 200 read. What should left answer: a number, or an Err?

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/rs and press [[Enter]]. Type nvim left.rs and press [[Enter]], then i.

Piece 1 and 2: Copy number from the example. Write left: match number(pages), keep n in p, or return Err(String::from("pages is not a number")). Do the same for read, in r. If r is more than p, return Err(String::from("read past the end")). Otherwise give back Ok(p - r).

Piece 3 and 4: In main, make total, a variable that changes, at 0. Loop over three tuples: ("Kokoro", "248", "124"), ("Musashi", "970", "9x7") and ("Snow Country", "175", "200"). Match left(book.1, book.2). For Ok(n), add n to total and print Kokoro: 124 pages left. For Err(why), print the title and why. Last, print the total and pages to go. Save with [[Esc]] and :wq. Type rustc left.rs and [[Enter]], then ./left and [[Enter]].

Stretch: Find the bug before rustc does. Take mut away from total, and predict what rustc says. Then put it back.

```hint
A read past the last page is not a number of pages left. left says why, and main decides what to print.
```
```hint
The warm-up is an Err: read past the end. In the stretch, rustc stops with E0384: cannot assign twice to immutable variable total.
```

## check
```check
run: rustc left.rs && ./left
in: rs
expect: Kokoro: 124 pages left
expect: Musashi: read is not a number
expect: Snow Country: read past the end
expect: 124 pages to go
```

## answer
left returns early with an Err for each thing that can be wrong; main matches both cases.

```file left.rs
fn number(text: &str) -> Option<i32> {
    match text.parse::<i32>() {
        Ok(n) => Some(n),
        Err(_) => None,
    }
}

fn left(pages: &str, read: &str) -> Result<i32, String> {
    let p = match number(pages) {
        Some(n) => n,
        None => return Err(String::from("pages is not a number")),
    };
    let r = match number(read) {
        Some(n) => n,
        None => return Err(String::from("read is not a number")),
    };
    if r > p {
        return Err(String::from("read past the end"));
    }
    Ok(p - r)
}

fn main() {
    let mut total = 0;
    for book in [("Kokoro", "248", "124"), ("Musashi", "970", "9x7"), ("Snow Country", "175", "200")] {
        match left(book.1, book.2) {
            Ok(n) => {
                total = total + n;
                println!("{}: {} pages left", book.0, n);
            }
            Err(why) => println!("{}: {}", book.0, why),
        }
    }
    println!("{} pages to go", total);
}
```

## behind
left has three ways out: two early returns with an Err, and the Ok at the end. The match in main must name both Ok and Err, so no bad line slips through unseen.

The text of each book stays owned by main. left only borrows it, so main can still print book.0 after the call.

```picture
<svg viewBox="0 0 456 96" role="img" aria-label="two numbers are read; a bad one or a read past the end gives an Err; otherwise Ok with the pages left">
<g data-step="1"><rect class="line" x="8" y="14" width="112" height="30" rx="2"/><text class="ink" x="64" y="34" text-anchor="middle">number</text><text class="soft" x="8" y="66">pages, read</text></g>
<g data-step="2"><path class="line" d="M120 29 H168"/><rect class="line" x="168" y="14" width="112" height="30" rx="2"/><text class="ink" x="224" y="34" text-anchor="middle">r &gt; p?</text></g>
<g data-step="3"><path class="line" d="M280 29 H328"/><rect class="mark" x="328" y="14" width="120" height="30" rx="2"/><text class="mark" x="388" y="34" text-anchor="middle">Ok(p - r)</text><text class="soft" x="328" y="66">or an Err</text></g>
</svg>
```

Peek: the size of the program rustc made.

```peek
ls -l left
```

## mistakes
- Using unwrap on number(read): the 9x7 line stops the whole program with a panic.
- Forgetting the Err arm in main: rustc refuses a match that leaves a case out.
- Leaving out the r > p check: Snow Country then prints -25 pages left.

## quiz
```quiz
q: How many ways out does left have?
a: three
q: left takes &str. Who still owns the text after the call?
a: main
q: What does rustc say when total has no mut?
a: E0384: cannot assign twice to immutable variable
```

## next
Next: day 55's word counter, rebuilt in Rust.

## checked
- The Rust Book ch. 3.1 Variables and Mutability, 1.99: https://doc.rust-lang.org/1.99.1/book/ch03-01-variables-and-mutability.html
- The Rust Book ch. 4.2 References and Borrowing, 1.99: https://doc.rust-lang.org/1.99.1/book/ch04-02-references-and-borrowing.html
- The Rust Book ch. 6.2 The match Control Flow Construct, 1.99: https://doc.rust-lang.org/1.99.1/book/ch06-02-match.html
- The Rust Book ch. 9.2 Recoverable Errors with Result, 1.99: https://doc.rust-lang.org/1.99.1/book/ch09-02-recoverable-errors-with-result.html
- rustc --explain E0384, 1.99.1: https://doc.rust-lang.org/1.99.1/error_codes/E0384.html
