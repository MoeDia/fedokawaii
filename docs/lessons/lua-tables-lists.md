---
id: lua-tables-lists
title: Lua tables as lists
part: 2
minutes: 25
needs: [lua-strings]
standard: 2
software: lua 5.5
---
## remember
```quiz
q: Which sign joins two strings in Lua?
a: Two dots, ..
q: What does string.format("%d items", 3) give?
a: 3 items
```

## example
A list of three books, and what you can do with it:

```lua
local books = { "Dune", "Emma", "Ulysses" }
print(books[1])
print(#books)
table.insert(books, "Hamlet")
for i, title in ipairs(books) do
  print(i, title)
end
```
```output
Dune
3
1	Dune
2	Emma
3	Ulysses
4	Hamlet
```

## idea
A table is Lua's one container. Curly braces make it. As a list it counts from 1, not from 0. books[1] is the first item.

```term Lua table
Lua's one container, made with curly braces; it holds a list, a map, or both
```

A hash before a table gives how many items it holds. table.insert adds an item at the end. ipairs walks the list in order and stops at the first nil.

```term ipairs
a loop helper that walks a table's items 1, 2, 3 in order and stops at the first nil
```

Passing a table around does not copy it. Two names can point to one table. A change through one shows in the other.

Keep a list free of holes. A nil in the middle makes the hash unsure where the list ends.

## exercise
Warm-up: Predict first. What is books[0] in the example? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/lua and press [[Enter]]. Type nvim warm.lua and press [[Enter]]. Type ggdG to empty the file, then press i. Type these lines:

```lua
local a = { "x", "y" }
local b = a
table.insert(b, "z")
print(#a, a[0])
```

Press [[Esc]], type :wq and press [[Enter]]. Type lua warm.lua and press [[Enter]]. Why is a changed?

Real: Type nvim list.lua and press [[Enter]], then i. Make local shelf = { "Dune", "Emma" }. Add "Ulysses" with table.insert. Walk it with ipairs and print each position, a space and the title with string.format("%d %s", i, title). Save with [[Esc]], :wq, [[Enter]]. Type lua list.lua and press [[Enter]].

Stretch: Remove the last item with table.remove(shelf) and print #shelf. Then call table.remove(shelf, 1). What is left, and what did it return? Put these lines after the walk in list.lua, so the check still passes.

```hint
ipairs gives two things each turn: the position and the item. Name both in the for line: for i, title in ipairs(shelf) do.
```
```hint
table.remove(shelf) takes the last item out and returns it. table.remove(shelf, 1) takes the first, and the rest move down by one.
```

## check
```check
run: lua list.lua
in: lua
expect: 1 Dune
expect: 2 Emma
expect: 3 Ulysses
```

## answer
Two items, one added, then a walk.

```file list.lua
local shelf = { "Dune", "Emma" }
table.insert(shelf, "Ulysses")
for i, title in ipairs(shelf) do
  print(string.format("%d %s", i, title))
end
```

## behind
A table keeps its list items in numbered slots. A name holds only a link to the table, so a copy of the name is a copy of the link.

```picture
<svg viewBox="0 0 520 136" role="img" aria-label="names a and b both point to one table of three slots">
<g data-step="1"><text class="ink" x="8" y="32">a</text><text class="ink" x="8" y="104">b</text><path class="line" d="M32 28H216M32 100H216"/></g>
<g data-step="2"><path class="line" d="M216 14H408V114H216ZM264 14V114M312 14V114M360 14V114"/><text class="ink" x="232" y="70">x</text><text class="ink" x="280" y="70">y</text><text class="ink" x="328" y="70">z</text></g>
</svg>
```

Ask whether two names are one table:

```peek
lua -e 'local a = {} local b = a print(a == b, tostring(a) == tostring(b))'
```

## mistakes
- Counting from 0: the first item is books[1]; books[0] is nil.
- Copying with b = a: both names are one table; change one and the other changes.
- Leaving a nil in a list: # and ipairs may stop early.

## quiz
```quiz
q: What is the first index of a Lua list?
a: 1
q: Which call adds an item at the end?
a: table.insert(list, item)
q: What does ipairs give on each turn?
a: The position and the item
```

## next
Next: tables as maps, with names for keys.

## checked
- Lua 5.5 Reference Manual §3.4.7 The Length Operator, 5.5.1: https://www.lua.org/manual/5.5/manual.html#3.4.7
- Lua 5.5 Reference Manual table.insert, 5.5.1: https://www.lua.org/manual/5.5/manual.html#pdf-table.insert
- Lua 5.5 Reference Manual ipairs, 5.5.1: https://www.lua.org/manual/5.5/manual.html#pdf-ipairs
