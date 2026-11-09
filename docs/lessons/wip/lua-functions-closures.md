---
id: lua-functions-closures
title: Lua functions and closures
part: 2
minutes: 25
needs: [lua-tables-maps]
standard: 2
software: lua 5.4
---
## remember
```quiz
q: What does assigning nil to a table key do?
a: It removes the key
q: Which loop helper walks every key and value of a table?
a: pairs
```

## example
A function is a value. One returns two things, and one remembers a count:

```lua
local function area(w, h)
  return w * h, w + h
end
local a, sum = area(3, 4)
print(a, sum)
local function counter()
  local n = 0
  return function()
    n = n + 1
    return n
  end
end
local next_id = counter()
print(next_id(), next_id(), next_id())
```
```output
12	7
1	2	3
```

## idea
function makes a function. It can sit in a local name, in a table, or be passed along like any value. return hands values back, and it may hand back several at once.

```term Lua function
a named piece of work; it takes values in and may hand values back
```

A function inside another function can use the outer one's local names. When the outer one ends, the inner one keeps them alive. That pair is a closure.

```term Lua closure
a function together with the outer local names it uses; they stay alive as long as it does
```

Each call of counter() makes a new n. So two counters count apart.

Write local function name, not a bare function name. A bare one is global, as lesson one warned.

## exercise
Warm-up: Predict first. Two counters are made from counter(). Does the second start at 1? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/lua and press [[Enter]]. Type nvim warm.lua and press [[Enter]]. Type ggdG to empty the file, then press i. Type the counter from the example, then these lines:

```lua
local a = counter()
local b = counter()
print(a(), a(), b())
```

Press [[Esc]], type :wq and press [[Enter]]. Type lua warm.lua and press [[Enter]]. Compare with your prediction.

Real: Type nvim greet.lua and press [[Enter]], then i. Write local function greet(name) that returns "hello, " .. name. Print greet("Dia"). Then write local function double(n) that returns n * 2 and print double(21). Save with [[Esc]], :wq, [[Enter]]. Type lua greet.lua and press [[Enter]].

Stretch: Write local function adder(k) that returns a function adding k to its argument. Make local plus5 = adder(5) and print plus5(10). Which name does the inner function keep?

```hint
adder returns a function: return function(x) return x + k end. The k comes from adder's own argument.
```
```hint
The inner function keeps k. adder is finished, yet plus5 still sees k as 5, because the closure holds it.
```

## check
```check
run: lua greet.lua
in: lua
expect: hello, Dia
expect: 42
```

## answer
Two small functions, each called once.

```file greet.lua
local function greet(name)
  return "hello, " .. name
end
local function double(n)
  return n * 2
end
print(greet("Dia"))
print(double(21))
```

## behind
A closure is the function plus a small box for each outer name it uses. The box outlives the call that made it.

```picture
<svg viewBox="0 0 520 112" role="img" aria-label="a function holding a box that contains n equal to 3">
<g data-step="1"><rect class="line" x="24" y="14" width="200" height="84" rx="2" fill="none"/><text class="ink" x="40" y="40">function()</text></g>
<g data-step="2"><rect class="mark" x="40" y="54" width="88" height="32" rx="2"/><text class="ink" x="56" y="76">n = 3</text><text class="soft" x="264" y="76">kept after counter() ended</text></g>
</svg>
```

Call a function that is stored in a table:

```peek
lua -e 'local t = { hi = function() return "hi" end } print(t.hi())'
```

## mistakes
- Forgetting return: the function hands back nothing, and the caller sees nil.
- Leaving out local before function: the name becomes global.
- Expecting two counters to share a count: each call of counter() makes its own n.

## quiz
```quiz
q: Can a function return two values?
a: Yes, return a, b
q: What is a closure?
a: A function together with the outer local names it uses
q: What does a function without return give?
a: nil
```

## next
Next: modules, a file that hands back a table.

## checked
- Lua 5.4 Reference Manual §3.4.11 Function Definitions, 5.4.8: https://www.lua.org/manual/5.4/manual.html#3.4.11
- Lua 5.4 Reference Manual §3.3.4 Control Structures (return), 5.4.8: https://www.lua.org/manual/5.4/manual.html#3.3.4
- Programming in Lua §6.1 Closures, 1st: https://www.lua.org/pil/6.1.html
