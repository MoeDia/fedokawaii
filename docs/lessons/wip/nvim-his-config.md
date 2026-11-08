---
id: nvim-his-config
title: Your editor's config, line by line
part: 2
minutes: 20
needs: [nvim-never-stuck]
standard: 2
software: nvim 0.12
---
## remember
```quiz
q: Which key brings you back to normal mode?
a: Esc
q: Which command leaves and throws your changes away?
a: :q!
```

## example
A config of three lines, and Neovim asked what it made of them. -u init.lua starts with this file instead of yours. Each lua line prints one answer: the option's value, what Space w does, and the words the menu shows for it.

```file init.lua
vim.g.mapleader = " "
vim.o.scrolloff = 4
vim.keymap.set("n", "<leader>w", "<Cmd>write<CR>", { desc = "save" })
```
```bash
nvim --clean -u init.lua --headless \
  +'lua io.stdout:write(vim.o.scrolloff, "\n")' \
  +'lua io.stdout:write(vim.fn.maparg("<Space>w", "n"), "\n")' \
  +'lua io.stdout:write(vim.fn.maparg("<Space>w", "n", false, true).desc, "\n")' +q
```
```output
4
<Cmd>write<CR>
save
```

## idea
Your editor is a few small Lua files in ~/.config/nvim. Every line, or group of lines, has a comment above it saying why it is there. Read it like a book.

init.lua is where Neovim starts. First it sets the leader to [[Space]].

```term leader
the key that begins your own commands; yours is Space, so Space e is leader, then e
```

Then it names four files, in order: options.lua, keymaps.lua, autocmds.lua, lazy.lua. They live in lua/config.

options.lua is how the editor behaves. vim.o.scrolloff = 4 sets one option.

```term option
one setting of Neovim's, with a name and a value; :set name? shows it, :help 'name' explains it
```

keymaps.lua is your keys. map({ "n", "i", "x" }, "<C-s>", ...) says: in normal, insert and selection mode, [[Ctrl+S]] does this. Each line ends with a desc. For a leader key, the [[Space]] menu shows it: [[Space]] q q says quit everything. autocmds.lua is what happens by itself, like the cursor coming back where you left it. lazy.lua starts lazy.nvim, and lazy.nvim loads the plugins in lua/plugins.

## exercise
Warm-up: Predict first. init.lua sets the leader before it names keymaps.lua. What would go wrong the other way round? Write your guess. Press [[Super+Return]]: a terminal opens. Type nvim ~/.config/nvim/init.lua and press [[Enter]]. Read every line, then type :q and press [[Enter]].

Real: Type nvim ~/.config/nvim/lua/config/options.lua and press [[Enter]]. Type /scrolloff and press [[Enter]]: the cursor jumps to it. Read the comment above. Press n: the next match is sidescrolloff, because the word is inside it. Type :set scrolloff? and press [[Enter]]: Neovim says scrolloff=4. Type :help 'scrolloff' and press [[Enter]]: the help opens in a window of its own. Type :q and [[Enter]] to close the help. Now press [[Space]], then f, then k: a list of every key. Type save. Your [[Ctrl+S]] is there, named save. Press [[Esc]] twice: the list closes. Then type :q and press [[Enter]]. Change nothing.

Stretch: Find the line. Which option makes 5j land where the number says? Search options.lua for a word of its comment, not its name. Then think: the four files run in order. Why could autocmds.lua come after keymaps.lua, but the leader not after them?

```hint
The warm-up: a key line reads the leader at the moment it runs. The stretch: the comment speaks of the distance to the other lines.
```
```hint
The warm-up: keymaps.lua would run with the old leader, backslash, so Space e would not open the tree. The stretch: /distance lands on the comment; of the two lines under it, relativenumber is the one. The autocmds use no leader, so their place among the four does not change them.
```

## check
```check
ask: How many lines of air does scrolloff keep above and below the cursor?
answer: 4
proof: grep -q 'vim.o.scrolloff = 4' configs/home/.config/nvim/lua/config/options.lua
```

## behind
require("config.options") is how init.lua names a file. Lua turns the dot into a slash and adds .lua. Neovim looks in the lua folder of your config, so it finds lua/config/options.lua. Lua runs a file once: a second require hands back what the first one made. That is why a change shows only in a new Neovim.

```picture
<svg viewBox="0 0 400 148" role="img" aria-label="init.lua sets the leader, then runs options, keymaps, autocmds and lazy in order">
<g data-step="1"><text class="mark" x="8" y="16">init.lua</text><text class="soft" x="120" y="16">leader = Space</text></g>
<g data-step="2"><text class="soft" x="24" y="46">1 options.lua</text><text class="soft" x="240" y="46">how it behaves</text></g>
<g data-step="3"><text class="soft" x="24" y="76">2 keymaps.lua</text><text class="soft" x="240" y="76">your keys</text></g>
<g data-step="4"><text class="soft" x="24" y="106">3 autocmds.lua</text><text class="soft" x="240" y="106">by itself</text></g>
<g data-step="5"><text class="soft" x="24" y="136">4 lazy.lua</text><text class="soft" x="240" y="136">the plugins</text></g>
</svg>
```

Peek: the folder Neovim reads your config from.

```peek
nvim --clean --headless +'lua io.stdout:write(vim.fn.stdpath("config"), "\n")' +q
```

## mistakes
- Changing a file and expecting it at once: start a new Neovim.
- A typo in a Lua file: Neovim starts with an error naming the file and its line. Read it, fix that line.
- Searching for a word that is inside another: n shows each match in turn, read the line.

## quiz
```quiz
q: Which file does Neovim start from?
a: init.lua
q: Which command shows an option's value, for scrolloff?
a: :set scrolloff?
q: Which key is your leader?
a: Space
```

## next
Next: moving and changing text with a few keys.

## checked
- Neovim manual (Lua guide, modules), 0.12: https://neovim.io/doc/user/lua-guide.html#lua-guide-modules
- Neovim manual (mapleader), 0.12: https://neovim.io/doc/user/map.html#mapleader
- Neovim manual (options, :set), 0.12: https://neovim.io/doc/user/options.html#%3Aset
- Neovim manual (maparg), 0.12: https://neovim.io/doc/user/builtin.html#maparg()
- lazy.nvim docs, 85c7ff3: https://lazy.folke.io/
