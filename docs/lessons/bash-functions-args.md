---
id: bash-functions-args
title: A function in a script, with arguments
part: 2
minutes: 13
needs: [bash-pipes-redirects]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which sign sends a command's answer into a file, replacing what was there?
a: >
```

## example
A shell function is a name for a few commands. Its arguments arrive as $1 and $2:

```bash
say() {
  echo "$1 is $2"
}
say passport packed
say umbrella missing
```
```output
passport is packed
umbrella is missing
```

## idea
Write the name, round brackets, then the commands between curly braces. Call it by its name, like any command, and put the arguments after it.

```term shell function
a name for some commands inside a script; run it by writing its name
```
```term $1
inside a shell function, the first argument it was called with; $2 is the second
```

Each call gives $1 and $2 new values. The values vanish when the function ends. $# holds how many arguments came. An argument you leave out is not an error: its $ name is just empty.

## exercise
Warm-up: Predict first. With the example's say, what does say charger print, when the second argument is missing? Write your guess down; the second hint tells.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/sh and press [[Enter]]. Type nvim funcs.sh and press [[Enter]], then i. Write the shebang, #!/usr/bin/env bash, and press [[Enter]]. Write the function: line() { echo "$1: $2"; } and press [[Enter]]. Then call it twice: line passport yes, [[Enter]], and line charger no, [[Enter]]. Press [[Esc]], type :wq and press [[Enter]]. Type chmod +x funcs.sh and press [[Enter]], then ./funcs.sh and [[Enter]]. Two lines?

Stretch: Add a third call, line umbrella, with no second argument. Predict the line it prints, then run the script. What did $2 hold?

```hint
$2 is the second argument. With none given, it holds nothing at all.
```
```hint
say charger prints "charger is " with nothing after it. In funcs.sh, line umbrella prints "umbrella: " and nothing follows the colon, because $2 is empty.
```

## check
```check
run: ./funcs.sh
in: sh
expect: passport: yes
expect: charger: no
```

## answer
The script from the exercise, with the function and two calls.

```file funcs.sh
#!/usr/bin/env bash
line() { echo "$1: $2"; }
line passport yes
line charger no
```
```do
chmod +x funcs.sh
```

## behind
When bash reads the function it only remembers it. Nothing runs yet. A call sets $1, $2 and $# for the function, runs its commands, and then puts the script's own values back.

```picture
<svg viewBox="0 0 400 100" role="img" aria-label="line passport yes: passport goes to $1 and yes goes to $2">
<g data-step="1"><text class="ink" x="8" y="28">line</text><rect class="line" x="48" y="10" width="80" height="26" rx="2"/><text class="ink" x="88" y="28" text-anchor="middle">passport</text><rect class="line" x="140" y="10" width="40" height="26" rx="2"/><text class="ink" x="160" y="28" text-anchor="middle">yes</text></g>
<g data-step="2"><line class="mark" x1="88" y1="36" x2="88" y2="64"/><line class="mark" x1="160" y1="36" x2="200" y2="64"/></g>
<g data-step="3"><rect class="mark" x="48" y="64" width="80" height="26" rx="2"/><text class="mark" x="88" y="82" text-anchor="middle">$1</text><rect class="mark" x="160" y="64" width="80" height="26" rx="2"/><text class="mark" x="200" y="82" text-anchor="middle">$2</text></g>
</svg>
```

Peek at the count: $# is how many arguments came.

```peek
bash -c 'f() { echo "$# arguments, the first is $1"; }; f a b c'
```

## mistakes
- Calling the function above its definition: bash has not read it yet.
- Writing line("passport", "yes") with brackets and commas: bash arguments are plain words.
- Forgetting the quotes in "$1": a value with a space becomes two arguments.

## quiz
```quiz
q: Which name holds a function's first argument?
a: $1
q: Which name holds how many arguments came?
a: $#
q: An argument is left out. Is it an error, yes or no?
a: no
```

## next
Next: finding tools, fd, ripgrep and fzf, then a small script of your own that uses them.

## checked
- Bash Reference Manual, shell functions, 5.3: https://www.gnu.org/software/bash/manual/html_node/Shell-Functions.html
- Bash Reference Manual, positional parameters, 5.3: https://www.gnu.org/software/bash/manual/html_node/Positional-Parameters.html
