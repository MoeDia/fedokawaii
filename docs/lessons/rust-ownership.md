---
id: rust-ownership
title: Ownership, Rust's one big idea
part: 2
minutes: 19
needs: [rust-variables]
standard: 2
software: rust 1.99
---
## remember
```quiz
q: let n = 5; then n = 6; in Rust. Does it compile?
a: No: a let name cannot change unless it is let mut
q: Which command turns hello.rs into a program called hello?
a: rustc hello.rs
```

## example
A book, lent to a function to read, then given to the shelf:

```rust
fn show(title: &String) {
    println!("reading {title}");
}

fn main() {
    let book = String::from("Dune");
    show(&book);
    let shelf = book;
    println!("on the shelf: {shelf}");
}
```
```output
reading Dune
on the shelf: Dune
```

show only looked at the book. Then shelf took it for good.

## idea
Every value in Rust has exactly one owner. The owner is the name that holds it.

```term String
Rust text that can grow, its letters on the heap; made with String::from("Dune")
```

```term owner
the one name that holds a value in Rust; when it goes away, the value is freed
```
```term scope
the part of a program where a name can be used
```

In Rust, a name's scope runs from its let to the closing }.

let shelf = book; gives the book away. Now shelf owns it, and Rust no longer lets you use book. That is a move.

```term move
handing a value to a new owner; the old name can no longer be used
```

To let someone only look, lend it with &. show(&book) is a borrow: show reads the book, and main still owns it afterwards.

```term borrow
lending a value with &: the borrower may look at it, the owner keeps it
```

When the owner's scope ends, at its closing }, Rust frees the value. Nobody runs behind you to clean up. The compiler checks every move before the program ever runs.

It checks every borrow too. A borrow has a lifetime, and may not outlive its owner.

```term lifetime
the part of a program where a borrow is used; its owner must still be there for all of it
```

Small numbers such as i32 are copied, not moved. Copying four bytes costs almost nothing.

```term clone
a full second copy of a value, letters and all, with its own owner; written word.clone()
```

## exercise
Warm-up: Predict first. Read these five lines. Will rustc accept them? If not, which line does it point at?

```rust
fn main() {
    let a = String::from("ember");
    let b = a;
    println!("{a}");
}
```

Then check. Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/rs and press [[Enter]]. Type nvim warm.rs and press [[Enter]]. Type ggdG to empty the file, then press i. Type the lines, press [[Esc]], type :wq and press [[Enter]]. Type rustc warm.rs and press [[Enter]]. You see error[E0382]: borrow of moved value: `a`. Under it, three marked lines. Line 2: a is a String, which cannot be copied. Line 3: value moved here. Line 4: value borrowed here after move. A warning about b follows; ignore it.

Real: In ~/dojo/rs, type nvim own.rs and press [[Enter]], then press i. Write a function shout(s: &String) that prints s.to_uppercase(). In main, let word be String::from("ember"). Call shout(&word). Then let other be word.clone(). Print other and word on one line, a space between. Save: press [[Esc]], type :wq and press [[Enter]]. Type rustc own.rs && ./own and press [[Enter]]. You see `EMBER`, then ember ember.

Stretch: Find the bug. Add two & signs, and nothing else, so it prints 5, then ember. -> usize means letters gives back a count; s.len() counts the bytes in s.

```rust
fn letters(s: String) -> usize {
    s.len()
}

fn main() {
    let word = String::from("ember");
    println!("{}", letters(word));
    println!("{word}");
}
```

```term usize
Rust's type for counts and sizes: a whole number, never negative
```

Then choose: letters(word.clone()) also compiles. Which fix is better here, and why? Last, predict: does this build? let r; makes a name that gets its value later.

```rust
fn main() {
    let r;
    {
        let s = String::from("ember");
        r = &s;
    }
    println!("{r}");
}
```

```hint
letters only needs to look at word. How did show look at book in the example? And who owns the ember that r borrows, until where?
```
```hint
In the example, & appears twice: in show's fn line and in the call show(&book). letters needs the same two places. & is better: clone copies all the letters, only to count them. The last one does not build: s does not live long enough. Its scope ends at the inner }, and r would look at freed memory.
```

## check
```check
run: rustc own.rs && ./own
in: rs
expect: EMBER
expect: ember ember
```

## answer
shout only borrows word, so main still owns it; the clone is a second, separate copy.

```file own.rs
fn shout(s: &String) {
    println!("{}", s.to_uppercase());
}

fn main() {
    let word = String::from("ember");
    shout(&word);
    let other = word.clone();
    println!("{} {}", other, word);
}
```

## behind
A String has two parts. Three numbers sit on the stack: where the letters are, how many, and how much room. The letters sit on the heap.

```term stack
memory for each call's own variables; a frame is added on a call and gone on its return
```
```term heap
memory asked for while the program runs; it stays until it is freed
```

A move copies only the three numbers. The letters stay where they are. Rust then forbids the old name. Otherwise two names would free the same letters twice.

```picture
<svg viewBox="0 0 560 184" role="img" aria-label="book's three numbers point at the letters Dune on the heap; a move copies them to shelf and book is crossed out; at shelf's closing brace the letters are freed once">
<text class="soft" x="8" y="20">stack</text><text class="soft" x="360" y="20">heap</text>
<text class="ink" x="8" y="57">book</text>
<rect class="line" x="72" y="36" width="120" height="32" rx="4"/><path class="line" d="M112 36V68M152 36V68"/>
<text class="ink" x="92" y="57" text-anchor="middle">ptr</text><text class="ink" x="132" y="57" text-anchor="middle">4</text><text class="ink" x="172" y="57" text-anchor="middle">4</text>
<rect class="line" x="360" y="68" width="128" height="40" rx="4"/><text class="ink" x="424" y="93" text-anchor="middle">D u n e</text>
<g data-step="1"><path class="soft" d="M196 52L356 80"/></g>
<g data-step="2"><path class="mark" d="M4 42L60 64M60 42L4 64"/><text class="ink" x="8" y="137">shelf</text>
<rect class="line" x="72" y="116" width="120" height="32" rx="4"/><path class="line" d="M112 116V148M152 116V148"/>
<text class="ink" x="92" y="137" text-anchor="middle">ptr</text><text class="ink" x="132" y="137" text-anchor="middle">4</text><text class="ink" x="172" y="137" text-anchor="middle">4</text>
<path class="mark" d="M196 132L356 100"/></g>
<g data-step="3"><text class="mark" x="360" y="140">} frees it, once</text></g>
</svg>
```

Ask rustc how big those three numbers are, in bytes:

```peek
cd ~/dojo/rs && echo 'fn main() { println!("{}", std::mem::size_of::<String>()); }' > size.rs && rustc size.rs && ./size
```

It prints 24: three numbers of 8 bytes each.

## mistakes
- Using a name after it moved: give a borrow, &word, instead, or clone on purpose.
- Writing & in the call but not in the function's line, or the other way round: both need it.
- Keeping a borrow after its owner's closing }: rustc says the owner does not live long enough.
- Cloning everything to quiet the compiler: each clone copies all the letters.

## quiz
```quiz
q: let x = String::from("a"); let y = x; Who owns the String now?
a: y
q: What does the & in f(&s) do?
a: It lends s to f; the caller keeps it
q: let n = 3; let m = n; println!("{n}"); Does it compile, and why?
a: Yes: an i32 is copied, not moved
```

## next
Next: errors in Rust, and how Result makes you handle a missing file.

## checked
- The Rust Book ch. 4.1 What Is Ownership, 1.99: https://doc.rust-lang.org/1.99.1/book/ch04-01-what-is-ownership.html
- The Rust Book ch. 4.2 References and Borrowing, 1.99: https://doc.rust-lang.org/1.99.1/book/ch04-02-references-and-borrowing.html
- The Rust Book ch. 10.3 Validating References with Lifetimes, 1.99: https://doc.rust-lang.org/1.99.1/book/ch10-03-lifetime-syntax.html
- rustc --explain E0382, 1.99.1: https://doc.rust-lang.org/1.99.1/error_codes/E0382.html
