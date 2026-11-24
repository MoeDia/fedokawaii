---
id: lua-tables-maps
title: Lua tables as maps
part: 2
minutes: 25
needs: [lua-tables-lists]
standard: 2
software: lua 5.5
---
## remember
```quiz
q: What is the first index of a Lua list?
a: 1
q: What does table.insert(list, item) do?
a: It adds the item at the end of the list
```

## example
The same table, now with names for keys:

```lua
local player = { name = "Dia", lives = 3 }
player.lives = player.lives - 1
player.level = 7
print(player.name, player.lives)
player.level = nil
for key, value in pairs({ a = 1 }) do
  print(key, value)
end
print(player.level)
local game = { hero = { name = "Dia" } }
print(game.hero.name)
```
```output
Dia	2
a	1
nil
Dia
```

## idea
A table can hold a map: a key points to a value. player.name is the same as player["name"]. The dot is the short way, when the key is a plain word.

```term key
the name a value is stored under in a table, such as name in player.name
```

Assigning to a new key adds it. Assigning nil removes it. Reading a key that is not there gives nil, not an error.

pairs walks every key and value. The order is not promised. Never rely on it.

```term pairs
a loop helper that walks every key and value of a table, in no promised order
```

A value can be a table. Then dots chain: game.hero.name. Chain through a missing key and Lua stops with an error, since nil has no keys.

## exercise
Warm-up: Predict first. What does player.age print when player has no age? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/lua and press [[Enter]]. Type nvim warm.lua and press [[Enter]]. Type ggdG to empty the file, then press i. Type these lines:

```lua
local player = { name = "Dia" }
print(player.age)
print(player.pet.name)
```

Press [[Esc]], type :wq and press [[Enter]]. Type lua warm.lua and press [[Enter]]. Read the error and say which line it names.

Real: Type nvim stock.lua and press [[Enter]], then i. Make local stock = { apples = 3, pears = 5 }. Add plums = 2. Remove pears by setting it to nil. Print stock.apples and stock.plums on two lines, and print stock.pears too. Save with [[Esc]], :wq, [[Enter]]. Type lua stock.lua and press [[Enter]].

Stretch: Count the keys left. The hash does not work for maps. Write a loop with pairs and a counter, then print it. Then explain it back: type nvim ~/notes/explain-lua-maps.md and press [[Enter]], then i. In your own words: how is a map different from a list? Save with [[Esc]] and :wq, then read the second hint.

```hint
Removing a key is an assignment: stock.pears = nil. Reading it afterwards gives nil, and print shows nil.
```
```hint
Make local n = 0 before the loop. Inside for key in pairs(stock) do, write n = n + 1. After the loop, print(n); it shows 2. Your note should say: a key points to a value; player.name is player["name"]; assigning nil removes a key; a missing key gives nil; pairs has no promised order, and the hash counts only list slots.
```

## check
```check
run: lua stock.lua
in: lua
expect: 3
expect: 2
expect: nil
```

## answer
Add one key, remove one, read all three.

```file stock.lua
local stock = { apples = 3, pears = 5 }
stock.plums = 2
stock.pears = nil
print(stock.apples)
print(stock.plums)
print(stock.pears)
```

## behind
A map stores each key with its value in a hash: a number worked out from the key tells Lua where to look. That is why a lookup is fast, and why the order is not kept.

```picture
<svg viewBox="0 0 520 112" role="img" aria-label="keys name and lives each point to a value in a table">
<g data-step="1"><path class="line" d="M24 14H280V98H24ZM24 56H280M152 14V98"/><text class="ink" x="40" y="40">name</text><text class="ink" x="168" y="40">"Dia"</text></g>
<g data-step="2"><text class="ink" x="40" y="82">lives</text><text class="ink" x="168" y="82">2</text></g>
</svg>
```

Print the keys of a small table. Run it a few times: the order may change.

```peek
lua -e 'for k in pairs({x=1,y=2,z=3}) do io.write(k, " ") end print()'
```

## mistakes
- Using the hash on a map: it counts list slots only, so a map of names gives 0.
- Chaining through a missing key: player.pet.name stops with an error.
- Trusting the order of pairs: it can differ from run to run.

## quiz
```quiz
q: What does assigning nil to a key do?
a: It removes the key
q: What does a missing key give?
a: nil
q: Is player.name the same as player["name"]?
a: Yes
```

## next
Next: functions, which are values too, and closures.

## checked
- Lua 5.5 Reference Manual §3.4.9 Table Constructors, 5.5.1: https://www.lua.org/manual/5.5/manual.html#3.4.9
- Lua 5.5 Reference Manual pairs, 5.5.1: https://www.lua.org/manual/5.5/manual.html#pdf-pairs
- Lua 5.5 Reference Manual §3.2 Variables, 5.5.1: https://www.lua.org/manual/5.5/manual.html#3.2
