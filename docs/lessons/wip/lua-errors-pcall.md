---
id: lua-errors-pcall
title: Lua errors and pcall
part: 2
minutes: 25
needs: [lua-modules-require]
standard: 2
software: lua 5.4
---
## remember
```quiz
q: What does require give back the second time?
a: The same table
q: What does a Lua module return?
a: A table
```

## example
error stops the program unless pcall stands around it. pcall hands back true or false, then the result or the message:

```lua
local function half(n)
  if n % 2 ~= 0 then
    error("odd number", 0)
  end
  return n // 2
end
print(pcall(half, 8))
print(pcall(half, 7))
local ok, e = pcall(error, { code = 404 })
print(ok, e.code)
print(assert(1 + 1 == 2, "never shown"))
```
```output
true	4
false	odd number
false	404
true	never shown
```

## idea
error(message) raises an error: the function stops, and so does every caller, up to the nearest pcall. A string message gets the file and line put in front of it; the second argument 0 leaves the message as you wrote it.

```term Lua error
a value raised with error; it stops the running code until a pcall catches it
```

pcall(f, arguments) runs f. If all goes well it returns true and the results. If f raises an error it returns false and the error value. The program goes on.

```term pcall
runs a function and catches its error, returning false and the error value
```

The error value may be a string or any value, a table too. A table can carry a code and a message together.

assert(condition, message) is a short form: if the condition is false or nil, it raises an error with the message. Otherwise it returns its arguments.

When a script ends with an uncaught error, lua prints the message and exits with a failure.

## exercise
Warm-up: Predict first. print(pcall(error, "boom")): what are the two values? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/lua and press [[Enter]]. Type nvim warm.lua and press [[Enter]]. Type ggdG to empty the file, then press i. Type print(pcall(error, "boom")). Press [[Esc]], type :wq and press [[Enter]]. Type lua warm.lua and press [[Enter]]. Compare with your prediction.

Real: Type nvim safe.lua and press [[Enter]], then i. Write local function check(n) that raises error("too small", 0) when n is below 10 and otherwise returns n. Then print(pcall(check, 50)) and print(pcall(check, 3)). Save with [[Esc]], :wq, [[Enter]]. Type lua safe.lua and press [[Enter]].

Stretch: Change the second call so check raises error({ code = 7 }) and print the code from the pcall result. What does the first value say?

```hint
local function check(n) if n < 10 then error("too small", 0) end return n end. Then print(pcall(check, 50)) and print(pcall(check, 3)).
```
```hint
The first value is false: the call failed. The second value is what error was given, so for a table you print e.code.
```

## check
```check
run: lua safe.lua
in: lua
expect: true	50
expect: false	too small
```

## answer
One function that may fail, called twice under pcall.

```file safe.lua
local function check(n)
  if n < 10 then
    error("too small", 0)
  end
  return n
end
print(pcall(check, 50))
print(pcall(check, 3))
```

## behind
Without the 0, error("too small") reads safe.lua:3: too small, because Lua adds where the error was raised. A table is never changed.

```picture
<svg viewBox="0 0 520 112" role="img" aria-label="pcall stands between the caller and a function that raises an error">
<g data-step="1"><rect class="line" x="24" y="14" width="200" height="84" rx="2" fill="none"/><text class="ink" x="40" y="40">pcall(f)</text></g>
<g data-step="2"><rect class="mark" x="40" y="54" width="120" height="32" rx="2"/><text class="ink" x="56" y="76">error(...)</text><text class="soft" x="264" y="76">stops here, the caller goes on</text></g>
</svg>
```

Catch a failing call:

```peek
lua -e 'print(pcall(function() local x = nil; return x.y end))'
```

## mistakes
- Calling pcall(half(7)) instead of pcall(half, 7): the call happens before pcall, outside its protection.
- Ignoring the first value: false means the second one is a message, not a result.
- Using error where nil would do: a missing key is not an error, so return nil and let the caller decide.

## quiz
```quiz
q: What does pcall return when the function fails?
a: false and the error value
q: Can the error value be a table?
a: Yes
q: How do you pass arguments through pcall?
a: After the function: pcall(f, a, b)
```

## next
Next: iterators, and a first look at metatables.

## checked
- Lua 5.4 Reference Manual §2.3 Error Handling, 5.4.8: https://www.lua.org/manual/5.4/manual.html#2.3
- Lua 5.4 Reference Manual §6.1 (assert, error, pcall), 5.4.8: https://www.lua.org/manual/5.4/manual.html#6.1
- Programming in Lua §8.4 Error Handling and Exceptions, 1st: https://www.lua.org/pil/8.4.html
