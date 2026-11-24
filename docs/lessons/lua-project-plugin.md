---
id: lua-project-plugin
title: A small Neovim plugin of your own
part: 2
minutes: 25
needs: [lua-nvim-autocmds-commands, lua-modules-require, lua-errors-pcall]
standard: 2
software: nvim 0.12
---
## remember
```quiz
q: What does a Lua module file end with?
a: return M
q: What does a user command's function receive?
a: A table about the call
```

## example
A plugin is a module: one pure function that does the work, and a small test that fails loudly when it is wrong.

```lua
local M = {}
function M.count(text)
  local n = 0
  for _ in text:gmatch("%S+") do
    n = n + 1
  end
  return n
end

local passed = 0
local function check(got, want)
  assert(got == want, "wanted " .. want .. ", got " .. got)
  passed = passed + 1
end
check(M.count(""), 0)
check(M.count("red  blue\nred"), 3)
print(passed .. " passed")
```
```output
2 passed
```

## idea
```term plugin
a Lua module that Neovim code loads with require and that adds one thing to the editor
```

Three parts make this one: wordcount.lua, the module; test.lua, which proves it; README.md, which tells the next reader what it is. The module has two functions on M. count(text) is pure: text in, number out, no editor needed, so the test needs no editor either. setup() is the only one that touches Neovim: it makes the command :WordCount, and the command only calls count.

```term gmatch
text:gmatch(pattern) walks each piece that matches; %S+ is a run of non-space characters
```

This split is the lesson. The pure function is easy to test. The editor part is a few lines you can read at a glance. test.lua calls count with known text and uses assert, which stops with a message when a result is wrong.

5.1 / 5.5: this runs the same in both. The file is loaded by Neovim's Lua 5.1 with nvim -l, which finds wordcount.lua in the folder you are in.

## exercise
Warm-up: Predict first. count("a  b") is called. How many pieces does %S+ find, and why is it not 3? Press [[Super+Return]], type cd ~/dojo/lua, press [[Enter]]. Type nvim warm.lua, press [[Enter]], ggdG, i. Type local n = 0 for _ in ("a  b"):gmatch("%S+") do n = n + 1 end print(n). Save with [[Esc]], :wq, [[Enter]]. Type nvim --clean -l warm.lua 2>&1, press [[Enter]]. Compare it with your guess.

Real: Type nvim wordcount.lua, press [[Enter]], i. Write local M = {}. Add M.count(text), which returns how many pieces text:gmatch("%S+") finds. Add M.setup(), which makes the command WordCount with nvim_create_user_command. Its function reads the buffer with vim.api.nvim_buf_get_lines(0, 0, -1, false), joins the lines with table.concat(lines, "\n") and prints M.count(...) .. " words". The last argument is {}. End with return M. Save with [[Esc]], :wq, [[Enter]].

Type nvim test.lua, press [[Enter]], i. Require wordcount. Write check(got, want) that asserts and counts. Check count("") is 0 and count("red  blue\nred") is 3. Call setup(). Put two lines in the buffer with vim.api.nvim_buf_set_lines(0, 0, -1, false, { "one two", "three" }). Run vim.cmd("WordCount"). Print the passed count and " passed". Save it. Then type nvim README.md, press [[Enter]], i, write one line on what it does, and save. Type nvim --clean -l test.lua 2>&1 and press [[Enter]].

Stretch: Make one expected number wrong and run it. Which line does it name? Put it back. Then explain it back in nvim ~/notes/explain-lua-plugin.md: why is count apart from the command? Save, then read the second hint.

```hint
check(got, want) is assert(got == want, "wanted " .. want .. ", got " .. got) followed by passed = passed + 1; passed is a local above it.
```
```hint
The warm-up prints 2. %S+ takes a whole run of characters that are not spaces, so the double space only ends the first run: pieces "a" and "b". The Stretch names the line of the wrong check call in test.lua. Your note should say: count is pure, text in and number out; the test calls it without an editor; the command only calls count; setup is the only part that touches Neovim.
```

## check
```check
run: nvim --clean -l test.lua 2>&1; test -s README.md && echo readme
in: lua
expect: 3 words
expect: 3 passed
expect: readme
```

## answer
A module, a test that runs headless, and a README.

```file wordcount.lua
local M = {}

function M.count(text)
  local n = 0
  for _ in text:gmatch("%S+") do
    n = n + 1
  end
  return n
end

function M.setup()
  vim.api.nvim_create_user_command("WordCount", function()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    print(M.count(table.concat(lines, "\n")) .. " words")
  end, {})
end

return M
```

```file test.lua
local wc = require("wordcount")
local passed = 0
local function check(got, want)
  assert(got == want, "wanted " .. want .. ", got " .. got)
  passed = passed + 1
end

check(wc.count(""), 0)
check(wc.count("red  blue\nred"), 3)
wc.setup()
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "one two", "three" })
check(vim.fn.exists(":WordCount"), 2)
vim.cmd("WordCount")
print(passed .. " passed")
```

```file README.md
# wordcount

Counts the words in the current buffer: run :WordCount. Test: nvim --clean -l test.lua
```

## behind
A plugin other people install keeps its module under a folder named lua/. Neovim finds it through the runtimepath. Here the files sit flat in one folder so that nvim -l finds them without any setup. The shape is the same either way: pure work in functions, a setup that registers the command, a test that needs no editor, a README. Later, a server can run the same test on every change, with one command.

```picture
<svg viewBox="0 0 520 112" role="img" aria-label="the test calls count directly; the command calls the same count">
<g data-step="1"><rect class="line" x="24" y="14" width="200" height="84" rx="2" fill="none"/><text class="ink" x="40" y="40">count(text)</text></g>
<g data-step="2"><rect class="mark" x="40" y="54" width="120" height="32" rx="2"/><text class="ink" x="56" y="76">:WordCount</text><text class="soft" x="264" y="76">and test.lua call the same function</text></g>
</svg>
```

Ask Neovim whether the command exists:

```peek
nvim --clean --headless +'lua print(vim.fn.exists(":WordCount"))' +'qa' 2>&1
```

## mistakes
- Putting the counting inside the command's function: the test then needs a running editor to reach it.
- Forgetting to call setup(): the command does not exist, and the test says so.
- Running nvim -l from another folder: wordcount.lua is not found. Use cd ~/dojo/lua first.

## quiz
```quiz
q: Why is count a separate function from the command?
a: A pure function can be tested without the editor
q: What does assert do when its first argument is false?
a: It stops with the message
q: Which flag runs a Lua file headless?
a: nvim -l
```

## next
Next: Python's functions again, now with a second language behind you.

## checked
- Lua 5.5 Reference Manual §6.5.1 Patterns and string.gmatch, 5.5.1: https://www.lua.org/manual/5.5/manual.html#6.5.1
- Neovim API reference (nvim_create_user_command, nvim_buf_get_lines, nvim_buf_set_lines), 0.12.6: https://neovim.io/doc/user/api/
- Neovim starting.txt (the -l argument), 0.12.6: https://neovim.io/doc/user/starting/
