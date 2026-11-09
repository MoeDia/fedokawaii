---
id: lua-strings
title: Lua strings and string.format
part: 2
minutes: 25
needs: [lua-values-nil]
standard: 2
software: lua 5.4
---
## remember
```quiz
q: Which two values count as false in Lua?
a: nil and false
q: What does local do?
a: It keeps the name private to its file or block
```

## example
Join text, measure it, and fill a template:

```lua
local name = "Dia"
local greeting = "hello, " .. name
print(greeting)
print(#greeting)
print(string.format("%s has %d lives", name, 3))
print(string.format("%.1f", 2 / 3))
print(10 / 2, 10 // 3)
```
```output
hello, Dia
10
Dia has 3 lives
0.7
5.0	3
```

## idea
Two dots join strings. A hash before a string gives its length in bytes. A string never changes: joining makes a new one.

string.format fills placeholders in a template. A placeholder is a percent sign and a letter. %s is for text and %d for a whole number. %.1f is a decimal with one digit after the point.

```term placeholder
a spot in a template, such as %s, where string.format puts the next value
```

Lua 5.4 keeps two kinds of number. A whole number is an integer. The slash always gives a float, so 10 / 2 is 5.0. Two slashes divide and round down, so 10 // 3 is 3.

```term integer
a whole number, written without quotes or a point, such as 7
```
```term float
a number with a decimal point, such as 3.5
```

5.1 / 5.4: Neovim's Lua has one number type and no two slashes. There, 10 / 2 prints 5.

## exercise
Warm-up: Predict first. What does print(#"Dia") show? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/lua and press [[Enter]]. Type nvim warm.lua and press [[Enter]]. Type ggdG to empty the file, then press i. Type these lines:

```lua
print(#"Dia")
print("a" .. 1 .. 2)
print(7 // 2, 7 / 2)
```

Press [[Esc]], type :wq and press [[Enter]]. Type lua warm.lua and press [[Enter]]. Compare each line with your prediction.

Real: Type nvim card.lua and press [[Enter]], then i. Make local book = "Dune" and local pages = 412. Print one line with string.format that reads Dune has 412 pages, using %s and %d. Print the length of book. Save with [[Esc]], :wq, [[Enter]]. Type lua card.lua and press [[Enter]].

Stretch: Print string.format("%d", 2.5) and read the error. Then print string.format("%d", 2.0). Why does one work and one not?

```hint
Both lines of the Real step need a template with placeholders first, then the values after the comma, in the same order.
```
```hint
2.0 is a float that holds a whole value, so %d accepts it. 2.5 has a fraction, so Lua stops: number has no integer representation.
```

## check
```check
run: lua card.lua
in: lua
expect: Dune has 412 pages
expect: 4
```

## answer
One template, two placeholders, then the length.

```file card.lua
local book = "Dune"
local pages = 412
print(string.format("%s has %d pages", book, pages))
print(#book)
```

## behind
A string is a row of bytes. The hash counts bytes, so a letter that takes two bytes counts twice.

```picture
<svg viewBox="0 0 520 112" role="img" aria-label="the string Dia as three byte cells, and the letter e with acute as two cells">
<g data-step="1"><text class="ink" x="8" y="32">Dia</text><path class="line" d="M72 14H168V42H72ZM104 14V42M136 14V42"/><text class="soft" x="200" y="32">3 bytes</text></g>
<g data-step="2"><text class="ink" x="8" y="88">é</text><path class="line" d="M72 70H136V98H72ZM104 70V98"/><text class="soft" x="200" y="88">2 bytes</text></g>
</svg>
```

Count the bytes of a word with an accent:

```peek
lua -e 'print(#"cafe", #"café")'
```

## mistakes
- Using a plus to join text: Lua adds numbers; the joining sign is two dots.
- A placeholder and its value in a different order: the first placeholder takes the first value.
- Expecting 10 / 2 to print 5: in Lua 5.4 it prints 5.0.

## quiz
```quiz
q: Which sign joins two strings?
a: Two dots, ..
q: What does #"Lua" give?
a: 3
q: What does 7 // 2 give in Lua 5.4?
a: 3
```

## next
Next: tables as lists, Lua's one structure for many things.

## checked
- Lua 5.4 Reference Manual §3.4.6 Concatenation, 5.4.8: https://www.lua.org/manual/5.4/manual.html#3.4.6
- Lua 5.4 Reference Manual string.format, 5.4.8: https://www.lua.org/manual/5.4/manual.html#pdf-string.format
- Lua 5.4 Reference Manual §3.4.1 Arithmetic Operators, 5.4.8: https://www.lua.org/manual/5.4/manual.html#3.4.1
