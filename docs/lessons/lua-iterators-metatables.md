---
id: lua-iterators-metatables
title: Lua iterators and metatables
part: 2
minutes: 25
needs: [lua-errors-pcall]
standard: 2
software: lua 5.5
---
## remember
```quiz
q: What is a closure?
a: A function together with the outer local names it uses
q: What does pcall return when the function fails?
a: false and the error value
```

## example
A for loop calls a function again and again. A closure that remembers its place can be that function. A metatable gives a table a fallback for keys it lacks:

```lua
local function upto(n)
  local i = 0
  return function()
    i = i + 1
    if i <= n then
      return i
    end
  end
end
for k in upto(3) do
  io.write(k, " ")
end
print()
local defaults = { color = "red" }
local cfg = setmetatable({ size = 9 }, { __index = defaults })
print(cfg.size, cfg.color, cfg.shape)
```
```output
1 2 3 
9	red	nil
```

## idea
for k in f do calls f() each round and stops when it gives nil. So any closure that counts is an iterator.

```term Lua iterator
a function the generic for calls each round until it returns nil
```

A metatable is a second table attached to the first with setmetatable. If a key is missing, Lua looks at the metatable's __index. When __index is a table, the key is looked up there.

```term Lua metatable
a table attached to another with setmetatable; its __index names where to look for missing keys
```

That is a default: cfg.color is not in cfg, so Lua finds it in defaults. cfg.shape is in neither, so it is nil. Writing cfg.color = "blue" puts the key in cfg and leaves defaults alone.

Light use is enough. Neovim's own Lua leans on this for options and defaults.

## exercise
Warm-up: Predict first. t = setmetatable({}, { __index = { a = 1 } }). What does print(t.a, t.b) show? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/lua and press [[Enter]]. Type nvim warm.lua and press [[Enter]]. Type ggdG to empty the file, then press i. Type the table above and the print. Press [[Esc]], type :wq and press [[Enter]]. Type lua warm.lua and press [[Enter]]. Compare with your prediction.

Real: Type nvim iter.lua and press [[Enter]], then i. Write local function evens(n) that returns a closure giving 2, 4, 6 and so on up to n, then nil. Use for k in evens(6) do print(k) end. Then make local opts = setmetatable({}, { __index = { tabs = 4 } }) and print(opts.tabs). Save with [[Esc]], :wq, [[Enter]]. Type lua iter.lua and press [[Enter]].

Stretch: After the print, set opts.tabs = 2 and print opts.tabs again. Is the default table changed? Then explain it back: type nvim ~/notes/explain-lua-iterators.md and press [[Enter]], then i. In your own words: how does a for loop know when to stop, and how does a missing key find its default? Save with [[Esc]] and :wq, then read the second hint.

```hint
local function evens(n) local i = 0 return function() i = i + 2 if i <= n then return i end end end
```
```hint
No. The assignment puts tabs = 2 into opts itself. The default table still says 4. Your note should say: the loop calls the function each round and stops at nil; a closure remembers its place; a missing key is looked up in the metatable's __index; writing a key changes only the table itself.
```

## check
```check
run: lua iter.lua
in: lua
expect: 2
expect: 4
expect: 6
expect: 4
```

## answer
An iterator made from a closure, and a table with a default.

```file iter.lua
local function evens(n)
  local i = 0
  return function()
    i = i + 2
    if i <= n then
      return i
    end
  end
end
for k in evens(6) do
  print(k)
end
local opts = setmetatable({}, { __index = { tabs = 4 } })
print(opts.tabs)
```

## behind
The generic for starts from four values: a function, a state, a first control value and a closing value. Each round it calls the function and stops when the first result is nil. A closure needs no state, so one function is enough. ipairs and pairs work the same way.

```picture
<svg viewBox="0 0 520 112" role="img" aria-label="a missing key is looked up in the metatable's __index">
<g data-step="1"><rect class="line" x="24" y="14" width="200" height="84" rx="2" fill="none"/><text class="ink" x="40" y="40">cfg.color ?</text></g>
<g data-step="2"><rect class="mark" x="40" y="54" width="120" height="32" rx="2"/><text class="ink" x="56" y="76">__index</text><text class="soft" x="264" y="76">not in cfg, so ask the defaults</text></g>
</svg>
```

Ask what table a metatable points at:

```peek
lua -e 'local m = {} local t = setmetatable({}, m) print(getmetatable(t) == m)'
```

## mistakes
- Ending the loop with 0 or false instead of nil: the loop does not stop, only nil ends it.
- Expecting # or pairs to see the defaults: they look at the table itself, not at its __index.
- Writing __index on the table itself instead of in the metatable: the lookup never happens.

## quiz
```quiz
q: What ends a generic for loop?
a: The function returning nil
q: Where does Lua look for a missing key?
a: In the metatable's __index
q: Does assigning cfg.color change the defaults table?
a: No
```

## next
Next: Lua inside Neovim, options and keymaps.

## checked
- Lua 5.5 Reference Manual §3.3.5 The for Statement (generic for), 5.5.1: https://www.lua.org/manual/5.5/manual.html#3.3.5
- Lua 5.5 Reference Manual §2.4 Metatables and Metamethods (__index), 5.5.1: https://www.lua.org/manual/5.5/manual.html#2.4
