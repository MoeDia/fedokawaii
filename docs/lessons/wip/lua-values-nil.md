---
id: lua-values-nil
title: Lua values, local, and nil
part: 2
minutes: 25
needs: [bash-pipes-redirects]
standard: 2
software: lua 5.4
---
## remember
```quiz
q: In a bash script, how do you make a variable hold a word?
a: name=word, with no spaces around the equals sign
q: What does a script's exit code 0 mean?
a: It worked
```

## example
Lua is the language Neovim is written in. A name, three values, and a name with nothing:

```lua
local name = "Dia"
local lives = 3
local boss
print(type(name))
print(type(lives))
print(boss)
print(type(boss))
if 0 then print("0 counts as true") end
if nil then print("yes") else print("nil counts as false") end
```
```output
string
number
nil
nil
0 counts as true
nil counts as false
```

## idea
local makes a name that lives in this file only. Always write local; a name without it is global, and every file can reach it.

```term local
makes a name that is private to its block or file; without it, the name is global
```

A value has a type, and type() tells it. The names are string, number, boolean, nil, table and function.

```term nil
the value that means nothing here; a name that was never given a value holds nil
```

Only two values count as false: nil and false. Everything else counts as true, even 0 and the empty string. Python and bash differ here.

A name is not tied to one type. After local x = 3 you may write x = "three". Lua does not stop you; you stop yourself.

## exercise
Warm-up: Predict first. Which of 0, "", nil and false count as false in an if? Press [[Super+Return]]: a terminal opens. Type mkdir -p ~/dojo/lua and press [[Enter]]. Type cd ~/dojo/lua and press [[Enter]]. Type nvim warm.lua and press [[Enter]]. Press i, then type these lines:

```lua
local items = { 0, "", nil, false }
for i = 1, 4 do
  if items[i] then print(i, "true") else print(i, "false") end
end
```

Press [[Esc]], type :wq and press [[Enter]]. Type lua warm.lua and press [[Enter]]. Compare with your prediction.

Real: Type nvim vals.lua and press [[Enter]], then i. Make local name = "Dia" and local lives = 3. Print name. Print type(lives). Make local boss with no value and print type(boss). Save: [[Esc]], :wq, [[Enter]]. Type lua vals.lua and press [[Enter]]. You see three lines.

Stretch: Add if boss then print("a boss waits") else print("no boss") end. Predict, run, then change the first line of that to local boss = false. Does the output change? Explain why.

```hint
nil and false are the only two false values. A boss that was never made, and a boss made as false, both take the else branch.
```
```hint
In warm.lua the list has a nil in the middle. items[3] is nil, so line 3 prints false. Count what you see: 0 and "" print true.
```

## check
```check
run: lua vals.lua
in: lua
expect: Dia
expect: number
expect: nil
```

## answer
Three values, and a name that was never given one.

```file vals.lua
local name = "Dia"
local lives = 3
print(name)
print(type(lives))
local boss
print(type(boss))
```

## behind
A Lua value carries its own type. The name is only a label stuck on it, so the label can move to a value of another type.

```picture
<svg viewBox="0 0 520 112" role="img" aria-label="the name lives is a label on a number; later moved to a string">
<g data-step="1"><text class="ink" x="8" y="32">lives</text><path class="line" d="M64 28H200"/><rect class="mark" x="200" y="14" width="64" height="28" rx="2"/><text class="ink" x="216" y="33">3</text></g>
<g data-step="2"><text class="ink" x="8" y="88">lives</text><path class="line" d="M64 84H200"/><rect class="mark" x="200" y="70" width="88" height="28" rx="2"/><text class="ink" x="212" y="89">"three"</text></g>
</svg>
```

Ask Lua for the type of each value on one line:

```peek
lua -e 'print(type(1), type("a"), type(nil), type(print))'
```

## mistakes
- Forgetting local: the name becomes global, and another file can overwrite it.
- Thinking 0 is false, as in bash: in Lua only nil and false are.
- Reading a name nobody gave a value: you get nil, not an error.

## quiz
```quiz
q: Which two values count as false in Lua?
a: nil and false
q: What does local do?
a: It keeps the name private to its file or block
q: What does type(nil) give?
a: nil
```

## next
Next: strings, the text values, and joining them.

## checked
- Lua 5.4 Reference Manual §2.1 Values and Types, 5.4.8: https://www.lua.org/manual/5.4/manual.html#2.1
- Lua 5.4 Reference Manual §3.3.4 Control Structures, 5.4.8: https://www.lua.org/manual/5.4/manual.html#3.3.4
- Programming in Lua ch. 1 Getting Started, 4th: https://www.lua.org/pil/
