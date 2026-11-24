---
id: lua-nvim-autocmds-commands
title: Lua in Neovim: autocommands and commands
part: 2
minutes: 25
needs: [lua-nvim-options-keymaps]
standard: 2
software: nvim 0.12
---
## remember
```quiz
q: Which call binds a key?
a: vim.keymap.set
q: Why set vim.g.mapleader first?
a: Keys that use <leader> read it when they are made
```

## example
Some things should happen by themselves: when a file is saved, when a window opens. Neovim names those moments events, and a function can wait for one:

```lua
local group = vim.api.nvim_create_augroup("mine", { clear = true })
vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "Ping",
  callback = function(ev)
    print("got " .. ev.match)
  end,
})
vim.api.nvim_create_user_command("Hello", function(o)
  print("hello " .. o.args)
end, { nargs = 1 })
vim.api.nvim_exec_autocmds("User", { pattern = "Ping" })
vim.cmd("Hello world")
```
```output
got Ping
hello world
```

## idea
```term Neovim autocommand
a function Neovim calls each time an event happens, made with nvim_create_autocmd
```

The first argument is the event, such as BufWritePre (before a file is saved), FileType, or User, which only your own code fires. The second is a table: pattern says which files or names, callback is the function. Neovim gives the function one table, here ev, with ev.match, ev.file and ev.buf.

```term augroup
a named bucket of autocommands; making it again with clear = true replaces them, no twins
```

Without the group, sourcing the file twice would run the callback twice. His config's autocmds.lua puts every one in a group for that reason.

```term Neovim user command
a colon command of your own, made with nvim_create_user_command; its name starts with a capital
```

nargs = 1 means one word after it. The function receives a table; o.args is the text typed. Return nothing: the command's job is its effect.

5.1 / 5.5: both calls are Neovim's API, the same in either Lua. In the dojo's plain lua there is no vim, so the lines only run with nvim -l.

```term API
the functions a program offers for other code to call
```

## exercise
Warm-up: Predict first. The three lines below make a group, an autocommand in it, and fire the event once. How many times does x print? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/lua and press [[Enter]]. Type nvim warm.lua and press [[Enter]]. Type ggdG to empty the file, then press i. Type three lines. First: local g = vim.api.nvim_create_augroup("w", { clear = true }). Second: vim.api.nvim_create_autocmd("User", { group = g, pattern = "X", callback = function() print("x") end }). Third: vim.api.nvim_exec_autocmds("User", { pattern = "X" }). Press [[Esc]], type :wq and press [[Enter]]. Type nvim --clean -l warm.lua 2>&1 and press [[Enter]]. Compare with your prediction.

Real: Type nvim cmds.lua and press [[Enter]], then i. Make an augroup "mine". In it, an autocommand on the User event with pattern "Saved" whose callback prints "saved". Make the user command Greet with nargs = 1 that prints "hi " .. o.args. Fire the event with vim.api.nvim_exec_autocmds and run vim.cmd("Greet dia"). Save with [[Esc]], :wq, [[Enter]]. Type nvim --clean -l cmds.lua 2>&1 and press [[Enter]].

Stretch: Run the user command twice, and fire the event twice. Does saved print twice? Why is clear = true safe here?

```hint
vim.api.nvim_create_autocmd("User", { group = g, pattern = "Saved", callback = function() print("saved") end })
```
```hint
Yes, twice: two events, two calls. clear = true only matters when the group is made again; it removes the old autocommands first.
```

## check
```check
run: nvim --clean -l cmds.lua 2>&1
in: lua
expect: saved
expect: hi dia
```

## answer
An event with a function waiting, and a command of your own.

```file cmds.lua
local g = vim.api.nvim_create_augroup("mine", { clear = true })
vim.api.nvim_create_autocmd("User", {
  group = g,
  pattern = "Saved",
  callback = function()
    print("saved")
  end,
})
vim.api.nvim_create_user_command("Greet", function(o)
  print("hi " .. o.args)
end, { nargs = 1 })
vim.api.nvim_exec_autocmds("User", { pattern = "Saved" })
vim.cmd("Greet dia")
```

## behind
An autocommand is a registration: Neovim stores the group, event, pattern and function, and calls it when the event comes. :autocmd lists them, and :help autocmd-events lists the events. A user command is the same idea for the colon line. Keep the work in a module's function and let the autocommand or command only call it; the next lesson's plugin is built that way.

```picture
<svg viewBox="0 0 520 112" role="img" aria-label="an event makes Neovim call the functions waiting in its group">
<g data-step="1"><rect class="line" x="24" y="14" width="200" height="84" rx="2" fill="none"/><text class="ink" x="40" y="40">event: Saved</text></g>
<g data-step="2"><rect class="mark" x="40" y="54" width="120" height="32" rx="2"/><text class="ink" x="56" y="76">callback</text><text class="soft" x="264" y="76">called with ev</text></g>
</svg>
```

Ask Neovim what waits on an event:

```peek
nvim --clean --headless +'autocmd BufWritePre' +'qa' 2>&1
```

## mistakes
- Leaving out the group, or making it with clear = false: sourcing the file again runs every callback twice.
- Naming a user command in lower case: Neovim says it must start with an upper case letter.
- Forgetting nargs: the command refuses an argument.

## quiz
```quiz
q: What does clear = true do?
a: Empties the group before it is filled again
q: What is passed to an autocommand's callback?
a: A table about the event
q: How must a user command's name start?
a: With a capital letter
```

## next
Next: your own small plugin, tested headless.

## checked
- Neovim API reference (nvim_create_autocmd, nvim_create_augroup, nvim_create_user_command), 0.12.6: https://neovim.io/doc/user/api/
