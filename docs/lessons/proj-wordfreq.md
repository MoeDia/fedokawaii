---
id: proj-wordfreq
title: Week 4 project: the word counter
part: 2
minutes: 20
needs: [lua-modules-require]
standard: 2
software: lua 5.5
---
## remember
```quiz
q: What does a Lua module end with?
a: return M
q: What does t[k] give when the key k is not in the table t?
a: nil
```

## example
A string method finds each word, and a table counts them by name:

```lua
local counts = {}
for w in ("the cat the hat"):gmatch("%a+") do
  counts[w] = (counts[w] or 0) + 1
end
print(counts.the, counts.cat, counts.dog)
```
```output
2	1	nil
```

## idea
Today there is nothing new. You build one small program from the week: a string, a table used as a map, a function, and a module.

The program counts how often each word occurs in a sentence and prints the words, the most frequent first.

Build it in three pieces and run after each one.

1. The module words.lua: a function M.count(text) that returns a table of word to number. Words are lower case, so The and the count together.
2. The sorting: collect the names into a list, then table.sort them by count, and by name when the counts are equal.
3. The main file main.lua: require the module, count one sentence, print one line for each word.

## exercise
Warm-up: Predict first. What does ("The the"):lower():gmatch("%a+") give if you count each word it finds? Then press [[Super+Return]], type cd ~/dojo/lua and press [[Enter]]. Type lua -e 'local n = 0 for w in ("The the"):lower():gmatch("%a+") do n = n + 1 end print(n)' and press [[Enter]].

Real: Type nvim words.lua and press [[Enter]], then i. Write local M = {}. Then write function M.count(text) and local counts = {} inside it. Add the loop for w in text:lower():gmatch("%a+") do, with counts[w] = (counts[w] or 0) + 1 inside and end after it. Finish with return counts, end, and return M at the bottom. Save with [[Esc]], :wq, [[Enter]].

Piece 2 and 3: Type nvim main.lua and press [[Enter]], then i. Write local words = require("words"), then local counts = words.count("the cat and the hat and the bat"). Make a list: local names = {} and for name in pairs(counts) do names[#names + 1] = name end. Sort it with table.sort(names, function(a, b) ... end). Inside, if counts[a] ~= counts[b] then return counts[a] > counts[b] end, and then return a < b. Last, print each one: for _, name in ipairs(names) do print(name, counts[name]) end. Save, then type lua main.lua and press [[Enter]].

Stretch: Predict first. Change the sentence to end with The. How does the first line change? Run it to see.

```hint
words.lua returns M, and main.lua reaches the function as words.count. pairs gives the names in no fixed order, which is why the sort comes after.
```
```hint
The sorted lines are: the 3, and 2, then bat, cat, hat with 1 each. With The added, the becomes 4, because lower() makes The into the.
```

## check
```check
run: lua main.lua
in: lua
expect: the	3
expect: and	2
expect: bat	1
expect: cat	1
expect: hat	1
```

## answer
Two files: the module counts, the main file sorts and prints.

```file words.lua
local M = {}
function M.count(text)
  local counts = {}
  for w in text:lower():gmatch("%a+") do
    counts[w] = (counts[w] or 0) + 1
  end
  return counts
end
return M
```

```file main.lua
local words = require("words")
local counts = words.count("the cat and the hat and the bat")
local names = {}
for name in pairs(counts) do
  names[#names + 1] = name
end
table.sort(names, function(a, b)
  if counts[a] ~= counts[b] then
    return counts[a] > counts[b]
  end
  return a < b
end)
for _, name in ipairs(names) do
  print(name, counts[name])
end
```

## behind
Four ideas from the week work together. A string method cuts the text into words. A table keyed by word is a map, and a missing key gives nil, so or 0 starts each count. A function passed to table.sort says which of two names comes first. The module keeps counting apart from printing, so another file can count a different text with the same function.

```picture
<svg viewBox="0 0 472 100" role="img" aria-label="text goes into words.count, the table goes to sort, then print">
<g data-step="1"><rect class="line" x="8" y="30" width="136" height="40" rx="2"/><text class="ink" x="76" y="55" text-anchor="middle">words.count</text></g>
<g data-step="2"><path class="line" d="M144 50 H176" fill="none"/><rect class="line" x="176" y="30" width="136" height="40" rx="2"/><text class="ink" x="244" y="55" text-anchor="middle">table.sort</text></g>
<g data-step="3"><path class="line" d="M312 50 H344" fill="none"/><rect class="mark" x="344" y="30" width="120" height="40" rx="2"/><text class="mark" x="404" y="55" text-anchor="middle">print</text></g>
</svg>
```

Count the words of another sentence without editing a file:

```peek
cd ~/dojo/lua && lua -e 'local c = require("words").count("a b a") print(c.a, c.b)'
```

## mistakes
- Sorting the map itself: table.sort works on a list with the numbers 1, 2, 3, not on a table keyed by words.
- Forgetting lower(): The and the are then two different words.
- Writing counts[w] + 1 with no or 0: the first time the word is nil, and nil plus 1 is an error.

## quiz
```quiz
q: Which string method gives each word in turn?
a: gmatch
q: What does counts[w] or 0 give for a word not yet counted?
a: 0
q: What does the function given to table.sort return?
a: true when the first comes before the second
```

## next
Next: errors, and how pcall catches them.

## checked
- Lua 5.5 Reference Manual §6.4 Modules (require), 5.5.1: https://www.lua.org/manual/5.5/manual.html#6.4
- Lua 5.5 Reference Manual §6.4 string.gmatch, §6.6 table.sort, 5.5.1: https://www.lua.org/manual/5.5/manual.html#pdf-string.gmatch
