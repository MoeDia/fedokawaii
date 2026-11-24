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
q: Which Python library drew a terminal app in day 94?
a: Textual
```

## example
A terminal screen is a grid of cells. This program makes a grid of 3 rows and puts a word in the middle one:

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
ratatui does that for you, with colours, borders and the keyboard. You draw a whole frame each time around a loop. It compares the frame with the last one and sends only the cells that changed.

```term ratatui
a Rust crate that draws terminal apps: you describe each frame, it updates the screen
```
```term crate
a Rust package of code that other programs can use
```
```term cargo
Rust's tool that fetches crates, builds a project and runs it
```

yazi, his file manager, is drawn by ratatui. The loop has three steps: draw the frame, wait for a key, decide what to do.

## exercise
Warm-up: Predict first. In the example, which row and which column does the letter h land in? The second hint tells.

Real: Press [[Super+Return]]: a terminal opens. Type mkdir -p ~/dojo/rs and press [[Enter]], then cd ~/dojo/rs and [[Enter]]. Type cargo new tui and press [[Enter]], then cd tui and [[Enter]]. Type cargo add ratatui and press [[Enter]]. Type nvim src/main.rs and press [[Enter]]. Type ggdG to clear the file, then i. Write use ratatui::crossterm::event::{self, Event}; and use ratatui::widgets::Paragraph;. Then fn main() -> std::io::Result<()> { and ratatui::run(|terminal| { and loop {. Inside, terminal.draw(|frame| { frame.render_widget(Paragraph::new("hello, dojo"), frame.area()); })?;. Then if matches!(event::read()?, Event::Key(_)) { break Ok(()); } and close each brace. Press [[Esc]], type :wq and press [[Enter]]. Type cargo run and press [[Enter]]. Press any key to leave.

Stretch: Add Block to the use line: use ratatui::widgets::{Block, Paragraph};. Change the paragraph to Paragraph::new("hello, dojo").block(Block::bordered()). Run again. Where does the word sit now, and why?

```hint
Rows and columns count from 0, from the top left. The word is on the middle row, the second.
```
```hint
The h is on row 1, column 0. With the border, one cell on every side belongs to the line, so the word moves one cell right and one cell down, inside the box.
```

## check
```check
ask: Which crate draws the screens of yazi, his file manager?
answer: ratatui
proof: grep -q ratatui src/yazi/yazi.patch
```

## behind
The loop is the whole app. draw builds the frame, read waits until a key comes, and the match decides to stop. ratatui::run switches the terminal to raw mode, so keys arrive one at a time. It switches back when the loop ends.

```picture
<svg viewBox="0 0 440 100" role="img" aria-label="the loop: draw a frame, wait for a key, decide, draw again">
<g data-step="1"><rect class="line" x="8" y="30" width="96" height="40" rx="2"/><text class="ink" x="56" y="55" text-anchor="middle">draw</text></g>
<g data-step="2"><path class="line" d="M104 50 H168" fill="none"/><rect class="line" x="168" y="30" width="104" height="40" rx="2"/><text class="ink" x="220" y="55" text-anchor="middle">wait for key</text></g>
<g data-step="3"><path class="line" d="M272 50 H336" fill="none"/><rect class="mark" x="336" y="30" width="96" height="40" rx="2"/><text class="mark" x="384" y="55" text-anchor="middle">decide</text></g>
</svg>
```

Peek at what cargo fetched for the app.

```peek
cd ~/dojo/rs/tui && cargo tree --depth 1
```

## mistakes
- Leaving out the ? after draw: Rust warns that a Result is unused.
- Forgetting the break: with no way out of the loop, only closing the window stops the app.
- Drawing only on a key: draw each time round, so the screen is never stale.

## quiz
```quiz
q: Which tool fetches crates and builds a Rust project?
a: cargo
q: What does ratatui send to the terminal, the whole frame or only the changed cells?
a: only the changed cells
q: Which call waits for a key?
a: event::read
```

## next
Next: projects, with the captures tool: tests, code and a README, each its own commit.

## checked
- Ratatui, README and Quickstart, 0.30: https://github.com/ratatui/ratatui/blob/main/README.md
- Ratatui docs, 0.30: https://docs.rs/ratatui/0.30.2/ratatui/
