---
id: ratatui-first-app
title: A first ratatui app
part: 2
minutes: 15
needs: [rust-small-tool]
standard: 2
software: ratatui 0.30
---
## remember
```quiz
q: Which Python library drew a terminal app on day 100?
a: Textual
```

## example
A terminal screen is a grid of cells. This program makes a grid of 3 rows and puts a word in the middle one. vec![' '; 11] is a Vec of 11 spaces. chars() walks the letters, and enumerate() numbers them from 0. collect() joins a row into one String.

```rust
fn main() {
    let mut frame = vec![vec![' '; 11]; 3];
    for (i, c) in "hello, dojo".chars().enumerate() {
        frame[1][i] = c;
    }
    for row in &frame {
        println!("[{}]", row.iter().collect::<String>());
    }
}
```
```output
[           ]
[hello, dojo]
[           ]
```

## idea
ratatui does that for you, with colours, borders and the keyboard. You draw the whole screen, a frame, each time around a loop. It compares the frame with the last one and sends only the cells that changed.

```term ratatui
a Rust crate that draws terminal apps: you describe each frame, it updates the screen
```
```term crate
a Rust package of code that other programs can use
```
```term cargo
Rust's tool that fetches crates, builds a project and runs it
```

yazi, your file manager, is drawn by ratatui. The loop has three steps: draw the frame, wait for a key, decide what to do. loop { } goes round until break; break Ok(()) ends it with an Ok that holds nothing.

use brings in a name from a crate, as Python's import does. Drawing and reading keys can fail, so each gives a Result.

```term ? operator
? after a call: Ok(value) becomes the value; an Err ends the function, which gives back that Err
```

## exercise
Warm-up: Predict first. In the example, which row and which column does the letter h land in? The second hint tells.

Real: Press [[Super+Return]]: a terminal opens. Type mkdir -p ~/dojo/rs and press [[Enter]], then cd ~/dojo/rs and [[Enter]]. Type cargo new tui and press [[Enter]], then cd tui and [[Enter]]. Type cargo add ratatui and press [[Enter]]. Type nvim src/main.rs and press [[Enter]]. Type ggdG to clear the file, then i. Type these lines; nvim indents after each {.

```rust
use ratatui::crossterm::event;
use ratatui::widgets::Paragraph;

fn main() -> std::io::Result<()> {
    ratatui::run(|terminal| {
        loop {
            terminal.draw(|frame| {
                frame.render_widget(Paragraph::new("hello, dojo"), frame.area());
            })?;
            if event::read()?.is_key_press() {
                break Ok(());
            }
        }
    })
}
```

Press [[Esc]], type :wq and press [[Enter]]. Type cargo run and press [[Enter]]. The first time, cargo fetches and builds some seventy crates. You see hello, dojo. Press any key to leave.

Stretch: Open src/main.rs. Write use ratatui::widgets::{Block, Paragraph}; and Paragraph::new("hello, dojo").block(Block::bordered()) in their places. Run it. Where does the word sit now, and why? Then explain it back: type nvim ~/notes/explain-ratatui-first-app.md and press [[Enter]], then i. In your own words: how do Textual and ratatui each come to a screen? Save, then read the second hint.

```hint
Rows and columns count from 0, from the top left. The word is on the middle row, the second.
```
```hint
The h is on row 1, column 0. With the border, one cell on every side belongs to the line, so the word moves one cell right and one cell down, inside the box.

Your words should say: in Textual you yield widgets once, and it keeps and redraws them; in ratatui you draw the whole frame each time round; ratatui sends only changed cells; your own loop reads the keys and decides when to stop.
```

## check
```check
ask: Which crate draws the screens of yazi, your file manager?
answer: ratatui
proof: grep -q ratatui src/yazi/yazi.patch
```

## behind
The loop is the whole app. draw builds the frame, read waits until something happens, and the if decides to stop. ratatui::run switches the terminal to raw mode, so each key arrives at once, without [[Enter]]. It switches back when the loop ends.

```picture
<svg viewBox="0 0 440 100" role="img" aria-label="the loop: draw a frame, wait for a key, decide, then back to draw">
<g data-step="1"><rect class="line" x="8" y="30" width="96" height="40" rx="2"/><text class="ink" x="56" y="55" text-anchor="middle">draw</text></g>
<g data-step="2"><path class="line" d="M104 50 H168" fill="none"/><rect class="line" x="168" y="30" width="104" height="40" rx="2"/><text class="ink" x="220" y="55" text-anchor="middle">wait for key</text></g>
<g data-step="3"><path class="line" d="M272 50 H336" fill="none"/><rect class="mark" x="336" y="30" width="96" height="40" rx="2"/><text class="mark" x="384" y="55" text-anchor="middle">decide</text></g>
<g data-step="4"><path class="line" d="M384 70 V88 H56 V70" fill="none"/></g>
</svg>
```

Peek at the crates your app asks for by name; cargo tree alone shows the ones they need.

```peek
cd ~/dojo/rs/tui && cargo tree --depth 1
```

## mistakes
- Leaving out the ? after draw: rustc warns of an unused Result.
- Forgetting the break: with no way out of the loop, only closing the window stops the app.
- Writing use ratatui without cargo add ratatui: rustc cannot find crate ratatui.

## quiz
```quiz
q: Which tool fetches crates and builds a Rust project?
a: cargo
q: What does ratatui send to the terminal, the whole frame or only the changed cells?
a: Only the changed cells
q: Which call waits for a key?
a: event::read
```

## next
Next: projects, with the captures tool: tests, code and a README, each its own commit.

## checked
- Ratatui README (the first program), 0.30: https://github.com/ratatui/ratatui/blob/ratatui-v0.30.2/README.md
- Ratatui docs (run), 0.30: https://docs.rs/ratatui/0.30.2/ratatui/fn.run.html
- Ratatui docs (Terminal, buffers and diffing), 0.30: https://docs.rs/ratatui/0.30.2/ratatui/struct.Terminal.html
- The Rust Book ch. 9.2 (the ? operator), 1.99: https://doc.rust-lang.org/1.99.1/book/ch09-02-recoverable-errors-with-result.html
- The Cargo Book, cargo new and cargo add, 1.99: https://doc.rust-lang.org/1.99.1/cargo/commands/cargo-add.html
