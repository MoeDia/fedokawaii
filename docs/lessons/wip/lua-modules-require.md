---
id: lua-modules-require
title: Lua modules and require
part: 2
minutes: 25
needs: [lua-functions-closures]
standard: 2
software: lua 5.4
---
## remember
```quiz
q: What does a function without return give?
a: nil
q: Why write local function and not a bare function?
a: A bare one is global
```

## example
A module is a file that returns a table. Here its body sits in package.preload so the example stands alone; require runs it once and keeps the answer:

```lua
package.preload["shapes"] = function()
  print("loading shapes")
  local M = {}
  function M.area(w, h)
    return w * h
  end
  return M
end
local a = require("shapes")
local b = require("shapes")
print(a.area(3, 4))
print(a == b)
```
```output
loading shapes
12
true
```

## idea
Put related functions in one file, make a local table M, hang the functions on it and end the file with return M. That file is a module.

```term Lua module
a file that builds a table of functions and returns it
```

require("shapes") looks for shapes.lua in the folder you ran lua from. The first time, it runs the file and keeps what it returned. The second time, it hands back the same table without running the file again. That is why the example prints loading only once, and why a and b are the same table.

```term require
the call that loads a Lua module once and returns its table
```

Keep the helpers local inside the file. Only what you put on M can be reached from outside.

## exercise
Warm-up: Predict first. A file has print("hi") at the top and ends with return {}. Two files each call require on it. How many times does hi print? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/lua and press [[Enter]]. Type nvim warm.lua and press [[Enter]]. Type ggdG to empty the file, then press i. Type package.preload.x = function() print("hi") return {} end, then require("x") and require("x") on two more lines. Press [[Esc]], type :wq and press [[Enter]]. Type lua warm.lua and press [[Enter]]. Compare with your prediction.

Real: Type nvim mathx.lua and press [[Enter]], then i. Write local M = {}, then function M.double(n) returning n * 2, then return M. Save with [[Esc]], :wq, [[Enter]]. Type nvim main.lua and press [[Enter]], then i. Write local mathx = require("mathx") and print(mathx.double(21)). Save, then type lua main.lua and press [[Enter]].

Stretch: Add a local function secret() to mathx.lua that returns 1, but do not put it on M. In main.lua, try print(mathx.secret). What does it print?

```hint
mathx.lua is the module: local M = {}, function M.double(n) return n * 2 end, return M. main.lua only requires it and calls mathx.double.
```
```hint
mathx.secret is nil. A local function is not on M, so nothing outside the file can reach it.
```

## check
```check
run: lua main.lua
in: lua
expect: 42
```

## answer
Two files: the module returns its table, the main file requires it.

```file mathx.lua
local M = {}
function M.double(n)
  return n * 2
end
return M
```

```file main.lua
local mathx = require("mathx")
print(mathx.double(21))
```

## behind
require keeps what each module returned in the table package.loaded, keyed by name. The second require finds the name there and returns it at once.

```picture
<svg viewBox="0 0 520 112" role="img" aria-label="require checks package.loaded, then runs the file once">
<g data-step="1"><rect class="line" x="24" y="14" width="200" height="84" rx="2" fill="none"/><text class="ink" x="40" y="40">package.loaded</text></g>
<g data-step="2"><rect class="mark" x="40" y="54" width="120" height="32" rx="2"/><text class="ink" x="56" y="76">shapes = M</text><text class="soft" x="264" y="76">found, so the file is not run again</text></g>
</svg>
```

See what is loaded:

```peek
lua -e 'print(type(package.loaded), package.loaded.string == string)'
```

## mistakes
- Forgetting return M at the end: require gives back true, not your table.
- Writing require("mathx.lua"): the name has no extension.
- Running lua from another folder: require looks in the folder you are in, and does not find the file.

## quiz
```quiz
q: What does a Lua module return?
a: A table
q: What happens at the second require of the same name?
a: It returns the same table without running the file again
q: What does the file end with?
a: return M
```

## next
Next: errors, and how pcall catches them.

## checked
- Lua 5.4 Reference Manual §6.3 Modules (require, package.loaded, package.preload), 5.4.8: https://www.lua.org/manual/5.4/manual.html#6.3
- Programming in Lua §8.1 The require Function, 1st: https://www.lua.org/pil/8.1.html
