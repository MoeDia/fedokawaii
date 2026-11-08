---
id: harmony-data-between
title: Harmony, data between programs
part: 3
minutes: 15
needs: [harmony-same-program]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which call does every language make to print a line?
a: write
q: Which number is the standard output?
a: 1
```

## example
Show the bytes behind one word with an accent:

```bash
printf 'café' | od -An -tx1
```

od prints each byte as two hex digits:

```output
 63 61 66 c3 a9
```

## idea
Programs share nothing but bytes. A byte is a number from 0 to 255. Text is a deal about which numbers mean which letters.

Here c, a and f are one byte each: 63, 61, 66. The é takes two: c3 a9. That deal is UTF-8: plain letters use one byte, the rest use two to four.

```term byte
one number from 0 to 255, the smallest piece a file or a pipe carries
```

```term UTF-8
the deal that turns letters into bytes: one byte for plain letters, two to four for the rest
```

```term JSON
text with a fixed shape for data: braces for things, brackets for lists, quotes around words
```

```term exit code
the number a program leaves when it ends: 0 means it worked, anything else means it did not
```

So a program counts bytes or counts letters, and they differ. wc -c counts bytes, wc -m counts letters: for café, 6 and 5 (the newline counts too).

Between programs the bytes travel three ways.

A pipe: the output of one program is the input of the next. The kernel carries it.

A file: one program writes, another reads later.

An exit code: one number, saying whether it worked.

JSON is the shared shape for data that has parts. A program writes {"name":"mochi","age":3}; another, in any language, reads it and takes out name. Bash is the glue: it starts the programs, joins them with pipes and reads the exit codes.

## exercise
Warm-up: Press [[Super+Return]], then type mkdir -p ~/dojo/harmony and press [[Enter]], and cd ~/dojo/harmony. Type printf 'café\n' | wc -c and press [[Enter]]: 6. Then printf 'café\n' | wc -m: 5.

Real: Pass data through a pipe. Type echo '{"name":"mochi","age":3}' | jq -r .name and press [[Enter]]: mochi. The echo is one program, jq another, and the only thing between them is bytes. Then read an exit code: type ls /nonexistent and press [[Enter]], then echo $? and press [[Enter]]: 2. Run echo hi and echo $? again: 0.

Stretch: Write the JSON to a file and read it with two languages. Type echo '{"name":"mochi","age":3}' > pet.json, then jq .age pet.json, then python3 -c 'import json; print(json.load(open("pet.json"))["age"])'. Both print 3. Which program wrote the file, and which two read it?

```hint
The file is the meeting point: echo wrote it, jq and python3 only read.
```
```hint
Break the JSON on purpose, remove the last brace, and see jq leave exit code 5 with echo $?.
```

## check
```check
run: printf 'café' | wc -c
in: harmony
expect: 5
```

## answer
Bytes are the only thing programs hand each other; the meaning is a deal both sides keep.

```file pet.json
{"name":"mochi","age":3}
```

## behind
A pipe has no idea of text, JSON or letters: it carries bytes and the two ends must agree. When they do not, you see the strange characters called mojibake: UTF-8 bytes read as another deal. Exit codes are the other half of the contract: Bash's && and if read them, so a pipe of tools becomes a program.

```picture
<svg viewBox="0 0 520 150" role="img" aria-label="program A sends bytes through a pipe to program B, and B leaves an exit code that Bash reads">
<g data-step="1"><rect class="line" x="20" y="20" width="100" height="32" rx="4"/><text class="ink" x="70" y="41" text-anchor="middle">echo</text></g>
<g data-step="2"><path class="line" d="M120 36 H260"/><text class="mark" x="190" y="28" text-anchor="middle">bytes</text><rect class="line" x="260" y="20" width="100" height="32" rx="4"/><text class="ink" x="310" y="41" text-anchor="middle">jq</text></g>
<g data-step="3"><path class="line" d="M360 36 H400"/><rect class="mark" x="400" y="20" width="100" height="32" rx="4"/><text class="mark" x="450" y="41" text-anchor="middle">exit 0</text><rect class="line" x="20" y="96" width="480" height="32" rx="4"/><text class="ink" x="260" y="117" text-anchor="middle">Bash joins them and reads the exit code</text></g>
</svg>
```

Peek at the bytes of a newline:

```peek
echo hi | od -An -c
```

Three bytes: h, i and the newline \n that echo adds.

## mistakes
- Counting letters with wc -c: it counts bytes, and é is two.
- Ignoring the exit code: a tool can print something and still have failed.
- Reading the last command in a pipe as the whole answer: $? is only the last program's code; the others are in ${PIPESTATUS[@]}.

## quiz
```quiz
q: How many bytes is é in UTF-8?
a: Two
q: What does exit code 0 mean?
a: The program worked
q: What carries the output of echo into jq?
a: A pipe: bytes through the kernel
```

## next
Next: the C ABI, how one language calls another's functions.

## checked
- UTF-8 RFC, 3629: https://www.rfc-editor.org/rfc/rfc3629
- JSON RFC, 8259: https://www.rfc-editor.org/rfc/rfc8259
- wc(1), coreutils: https://man7.org/linux/man-pages/man1/wc.1.html
- jq, 1.8.1: https://jqlang.org/manual/
