---
id: lua-nvim-options-keymaps
title: Lua in Neovim: options and keymaps
part: 2
minutes: 25
needs: [lua-iterators-metatables]
standard: 2
software: nvim 0.12
---
## remember
```quiz
q: What does a Lua module return?
a: A table
q: A missing key in a table with an __index table gives what?
a: The value from the __index table, or nil when it is in neither
```

## example
Neovim runs Lua itself, so the same language now changes the editor. nvim -l runs a Lua file with no screen. A setting is one assignment, a key is one call:

```lua
vim.o.shiftwidth = 2
vim.opt.listchars = { tab = "> ", trail = "-" }
print(vim.o.shiftwidth .. " " .. vim.opt.listchars:get().trail)
vim.g.mapleader = " "
vim.keymap.set("n", "<leader>w", "<Cmd>write<CR>", { desc = "save the file" })
local k = vim.fn.maparg(" w", "n", false, true)
print(k.lhs .. " " .. k.desc)
```
```output
2 -
<Space>w save the file
```

## idea
vim.o is the table of Neovim's options: vim.o.shiftwidth = 2 is the same as :set shiftwidth=2. Strings, numbers and booleans go in as they are. For an option that is a list, vim.opt takes a Lua table and gives it methods: vim.opt.listchars:get() reads it back as a table.

vim.g holds global variables. vim.g.mapleader is the one Neovim reads when it sees <leader> in a key, so it is set before any key that uses it.

```term Neovim keymap
one key, or a few, bound to an action with vim.keymap.set(mode, key, action, options)
```

The mode is a letter: "n" normal, "i" insert, "x" selection; a table of letters binds several. The action is a string of keys, like "<Cmd>write<CR>", or a Lua function. The options table can say desc, the words a key finder shows. Write one, always.

His own config does exactly this. init.lua sets the leader to Space. Then it loads config/options.lua and config/keymaps.lua with require.

5.1 / 5.5: Neovim's Lua is LuaJIT, which speaks Lua 5.1 plus a few extras. In Neovim 0.12.6 these 5.5 things are missing: //, & and |, <const>, <close>, global, utf8, string.pack, math.tointeger, math.type. LuaJIT's page of extras is below.

## exercise
Warm-up: Predict first. vim.o.number = true is the Lua form of which :set command? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/lua and press [[Enter]]. Type nvim warm.lua and press [[Enter]]. Type ggdG to empty the file, then press i. Type vim.o.tabstop = 3 and then print(vim.o.tabstop) on the next line. Press [[Esc]], type :wq and press [[Enter]]. Type nvim --clean -l warm.lua and press [[Enter]]. Compare with your prediction.

Real: Type nvim keys.lua and press [[Enter]], then i. Write vim.g.mapleader = " ", then vim.o.shiftwidth = 4, then a keymap in mode "n" for <leader>q that runs "<Cmd>quit<CR>" with desc = "quit". Then write local k = vim.fn.maparg(" q", "n", false, true) and print(vim.o.shiftwidth .. " " .. k.desc). Save with [[Esc]], :wq, [[Enter]]. Type nvim --clean -l keys.lua 2>&1 and press [[Enter]].

Stretch: Add vim.keymap.set({ "n", "i" }, "<C-s>", "<Cmd>write<CR>", { desc = "save" }) and print vim.fn.maparg("<C-s>", "i", false, true).desc. Predict what it prints before you run it.

```hint
vim.keymap.set("n", "<leader>q", "<Cmd>quit<CR>", { desc = "quit" })
```
```hint
print goes to the error stream in nvim -l, so add 2>&1 to see it in the terminal and in the check. The Stretch prints save.
```

## check
```check
run: nvim --clean -l keys.lua 2>&1
in: lua
expect: 4 quit
```

## answer
Two options and one key, set from a file Neovim runs.

```file keys.lua
vim.g.mapleader = " "
vim.o.shiftwidth = 4
vim.keymap.set("n", "<leader>q", "<Cmd>quit<CR>", { desc = "quit" })
local k = vim.fn.maparg(" q", "n", false, true)
print(vim.o.shiftwidth .. " " .. k.desc)
```

## behind
vim.o, vim.opt and vim.g are Lua's face on Neovim's own settings; vim.fn calls any Vimscript function, here maparg, which looks up what a key does. The same names live in :help lua-vim-options and :help vim.keymap.set(). In his config the same calls sit in files that require loads in order. A leader set late leaves the earlier keys on the wrong key.

```picture
<svg viewBox="0 0 520 112" role="img" aria-label="vim.keymap.set binds a key in a mode to an action">
<g data-step="1"><rect class="line" x="24" y="14" width="200" height="84" rx="2" fill="none"/><text class="ink" x="40" y="40">Space w, normal</text></g>
<g data-step="2"><rect class="mark" x="40" y="54" width="120" height="32" rx="2"/><text class="ink" x="56" y="76">:write</text><text class="soft" x="264" y="76">the action runs</text></g>
</svg>
```

Ask Neovim what a key does:

```peek
nvim --clean --headless +'nmap <C-w>' +'qa' 2>&1
```

## mistakes
- Setting vim.g.mapleader after the keymaps: they keep the old leader.
- Using a map with no desc: a key finder shows it blank.
- Reading print output without 2>&1: nvim -l writes it to the error stream.

## quiz
```quiz
q: What is vim.o.shiftwidth = 2 the same as?
a: :set shiftwidth=2
q: Which call binds a key?
a: vim.keymap.set
q: Why set vim.g.mapleader first?
a: Keys that use <leader> read it when they are made
```

## next
Next: autocommands and your own commands.

## checked
- Neovim Lua reference (:help lua-vim-options, vim.keymap.set(), lua-compat), 0.12.6: https://neovim.io/doc/user/lua/
- Lua 5.1 Reference Manual, 5.1: https://www.lua.org/manual/5.1/
- LuaJIT extensions beyond Lua 5.1, 2.1: https://luajit.org/extensions.html
