---
id: rust-small-tool
title: A small tool in Rust
part: 2
minutes: 25
needs: [rust-errors]
standard: 2
software: rust 1.99
---
## remember
```quiz
q: What are the two cases of an Option?
a: Some(value) and None
q: What does .unwrap() do with an Err?
a: It panics: the program stops
```

## example
A file read, its words counted, and a missing file handled:

```file words.txt
red blue red
```
```rust
fn main() {
    for path in ["words.txt", "none.txt"] {
        match std::fs::read_to_string(path) {
            Ok(text) => println!("{path}: {} words", text.split_whitespace().count()),
            Err(e) => println!("{path}: {e}"),
        }
    }
}
```
```output
words.txt: 3 words
none.txt: No such file or directory (os error 2)
```

## idea
Day 48's word counter again, in Rust. std::fs::read_to_string(path) reads a whole file. It gives a Result: a missing file is an Err you handle, not a crash. A match gives a value too, here kept in text:

```rust
let text = match std::fs::read_to_string(path) {
    Ok(t) => t,
    Err(_) => return Vec::new(),
};
```

The ; after its } ends the let.

```term return
return VALUE ends the function and hands VALUE back to where it was called
```

text.split_whitespace() walks the words.

The counts live in a Vec of pairs, such as ("red", 3).

```term Vec
a list of values of one type that can grow; Vec::new() is empty, .push(x) adds x at the end
```
```term tuple
a few values held together, written (a, b); p.0 is the first, p.1 the second
```

A Vec keeps the order you pushed, as Python's dictionary did. So red, blue, green print in the order first seen.

counts.iter_mut().find(|p| p.0 == word) looks for the pair of word. It gives an Option. iter_mut lends each pair with &mut. Some(p) is that pair, yours to change: p.1 += 1. None means a new word: push it with 1.

```term mutable borrow
lending with &mut: the borrower may change the value; only one such borrow at a time
```
```term closure
a small function without a name, such as |p| p.0 == word: p goes in, the test comes out
```

A second let with the same name makes a new variable, and hides the old one.

The pair keeps its word after the text is gone. So it must own it: word.to_string() makes a String of its own.

## exercise
Warm-up: Predict first. There is no words.txt in ~/dojo/rs yet. What will both lines say? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/rs and press [[Enter]]. Type nvim total.rs and press [[Enter]], then i. Type the example's program. Press [[Esc]], type :wq and press [[Enter]]. Type rustc total.rs && ./total and press [[Enter]]. There is no words.txt yet: both lines say No such file or directory (os error 2).

Real: Type printf 'red blue red green blue red\n' > words.txt and press [[Enter]]. Type ./total and press [[Enter]]: now the first line says words.txt: 6 words. Type nvim count.rs and press [[Enter]], then i. Write fn count(path: &str) -> Vec<(String, usize)>. First the let text = match from the idea. Then a mut counts, empty. For each word, the find and its match from the idea. Last line: counts, without ;. In main, for p in count("words.txt"), print p.0 and p.1 as red 3. Then print count("none.txt").len(). Save, then type rustc count.rs && ./count and press [[Enter]]. You see red 3, blue 2, green 1, then 0.

Stretch: Predict first. Type nvim words.txt and press [[Enter]]. Type ggdG, press i, type Red red, press [[Esc]], type :wq and press [[Enter]]. How many pairs does ./count print now? Type ./count and press [[Enter]]. Then make count treat Red and red as one word, and run it: red 2. At the end, make words.txt again: type the printf line of the Real and press [[Enter]].

```hint
To a computer, R and r are different letters. Make every word small before you compare it.
```
```hint
word.to_lowercase() gives a new String. The line before the find: let word = word.to_lowercase(); The new word hides the old one.
```

## check
```check
run: rustc count.rs && ./count
in: rs
expect: red 3
expect: blue 2
expect: green 1
expect: 0
```

## answer
The match on read_to_string is the Rust twin of Python's try; the Err arm returns early with an empty Vec.

```do
printf 'red blue red green blue red\n' > words.txt
```

```file count.rs
fn count(path: &str) -> Vec<(String, usize)> {
    let text = match std::fs::read_to_string(path) {
        Ok(t) => t,
        Err(_) => return Vec::new(),
    };
    let mut counts: Vec<(String, usize)> = Vec::new();
    for word in text.split_whitespace() {
        match counts.iter_mut().find(|p| p.0 == word) {
            Some(p) => p.1 += 1,
            None => counts.push((word.to_string(), 1)),
        }
    }
    counts
}

fn main() {
    for p in count("words.txt") {
        println!("{} {}", p.0, p.1);
    }
    println!("{}", count("none.txt").len());
}
```

## behind
Each word is one walk along the Vec: found, it adds 1; not found, it adds a pair at the end. For a few hundred words that walk is quick.

```picture
<svg viewBox="0 0 440 128" role="img" aria-label="the words red, blue, red go into the Vec one by one: red 1, then blue 1 is pushed, then red becomes 2">
<text class="soft" x="8" y="20">word</text><text class="soft" x="160" y="20">counts</text>
<g data-step="1"><text class="mark" x="8" y="48">red</text><text class="ink" x="160" y="48">[("red", 1)]</text></g>
<g data-step="2"><text class="mark" x="8" y="80">blue</text><text class="ink" x="160" y="80">[("red", 1), ("blue", 1)]</text></g>
<g data-step="3"><text class="mark" x="8" y="112">red</text><text class="ink" x="160" y="112">[("red", 2), ("blue", 1)]</text></g>
</svg>
```

Rust's HashMap finds a word without the walk. But it does not keep the order, and the order may change from run to run. The peek runs it three times:

```peek
cd ~/dojo/rs && echo 'fn main() { let mut m = std::collections::HashMap::new(); for w in ["red", "blue", "green"] { m.insert(w, 1); } println!("{:?}", m.keys()); }' > order.rs && rustc order.rs && ./order && ./order && ./order
```

## mistakes
- read_to_string(path).unwrap(): a missing file panics instead of giving an empty Vec.
- Pushing word without .to_string(): rustc says mismatched types, expected `String`, found `&str`.
- A ; after the last line counts: the function then gives back nothing, and rustc says mismatched types.

## quiz
```quiz
q: What does std::fs::read_to_string give back?
a: A Result: Ok with the text, or Err with why
q: Why does the Vec keep word.to_string() and not word?
a: The pair must own its word; word only borrows from text
q: In |p| p.0 == word, what is p.0?
a: The first value of the pair: its word
```

## next
Next: a first terminal app in Rust, with ratatui.

## checked
- std::fs::read_to_string, 1.99.1: https://doc.rust-lang.org/1.99.1/std/fs/fn.read_to_string.html
- The Rust Book ch. 8.1 Storing Lists of Values with Vectors, 1.99: https://doc.rust-lang.org/1.99.1/book/ch08-01-vectors.html
- The Rust Book ch. 13.1 Closures, 1.99: https://doc.rust-lang.org/1.99.1/book/ch13-01-closures.html
- std::collections::HashMap, 1.99.1: https://doc.rust-lang.org/1.99.1/std/collections/struct.HashMap.html
