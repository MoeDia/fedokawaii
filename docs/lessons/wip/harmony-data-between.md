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
Programs hand each other bytes, and nothing else. Text is a deal about which numbers mean which letters.

```term byte
8 bits, one small number from 0 to 255; memory is a row of them
```

Here c, a and f are one byte each: 63, 61, 66. The é takes two: c3 a9. That deal is UTF-8. Read by another deal, the same two bytes show as Ã©.

```term UTF-8
the usual way to store text as bytes on Linux: ASCII's numbers kept, one to four bytes a character
```

So bytes and letters are counted apart. wc -c counts bytes, wc -m letters.

On one PC the bytes travel three ways. A pipe: one program's output is the next one's input, and the kernel carries it. A file: one program writes, another reads later. An exit code: one number, saying if it worked.

```term exit code
the number a command ends with: 0 when it worked, 1 to 255 when it did not
```

JSON is the shape many programs share for data that has parts.

```term JSON
text with a fixed shape for data: braces for things, brackets for lists, quotes around words
```

A program writes {"name":"mochi","age":3}. Another, in any language, reads it and takes out name. Bash is the glue: it starts the programs, joins them with pipes and reads the exit codes.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/harmony and press [[Enter]]. Predict both counts. Type printf 'café\n' | wc -c and press [[Enter]], then the same with wc -m. é is printf's way to write é, by its number.

Real: One program writes, two read. Type echo '{"name":"mochi","age":3}' > pet.json and press [[Enter]]. Type jq -r .name pet.json and press [[Enter]]: mochi. Type nvim age.py and press [[Enter]], then write:

```python
import json

with open("pet.json") as f:
    print(json.load(f)["age"])
```

Save and quit. Type python3 age.py and press [[Enter]]: 3. Now exit codes. Type jq .age pet.json and press [[Enter]], then echo $? and [[Enter]]: 3, then 0. Type echo '{"name"' | jq . and press [[Enter]], then echo $? and [[Enter]]. What number does jq leave when the shape is broken?

Stretch: Read Behind the scenes first. Then explain it back in nvim ~/notes/explain-harmony-data-between.md, and press i. In your own words: what happens from the moment you open a website to the moment you see it? Save, then read the second hint.

```hint
The newline counts too, in both counts. echo and jq never meet: what lies between them?
```
```hint
The warm-up: 6 bytes, 5 letters. jq leaves 5 for broken JSON; echo $? tells the last program's code.

Your words should say: DNS turns the name into an IP address; TCP opens a connection to port 443 there; TLS proves the server's name and locks the bytes; HTTP asks with GET, and the answer is a status code and the page; the browser asks again for each file the page names.
```

## check
```check
run: jq -r .name pet.json && python3 age.py
in: harmony
expect: mochi
expect: 3
```

## answer
Bytes are the only thing programs hand each other; the meaning is a deal both sides keep.

```file pet.json
{"name":"mochi","age":3}
```
```file age.py
import json

with open("pet.json") as f:
    print(json.load(f)["age"])
```

## behind
Between two PCs the bytes cross a network. This is what happens when you open a website.

Your browser has a name, and asks DNS for its address. It opens a TCP connection to port 443 there. Then TLS: the server proves its name, and both agree on a secret key. Inside, HTTP: a GET, and the answer, 200 and the page. HTTP inside TLS is HTTPS.

```term IP address
the number of one machine on a network, such as 192.168.1.20
```
```term DNS
the internet's phone book: it answers a name, such as kernel.org, with IP addresses
```
```term TCP
a connection between two programs that keeps the bytes in order and sends lost ones again
```
```term UDP
single packets with no connection: a lost one stays lost, and the order may change
```
```term TLS
the lock on a connection: the server proves its name, and nobody on the way can read the bytes
```
```term HTTPS
HTTP inside TLS: the page comes from the site it names, and nobody on the way reads or changes it
```

A DNS question is small, so it usually goes by UDP: one packet there, one back.

```picture
<svg viewBox="0 0 440 180" role="img" aria-label="opening a website: the browser asks DNS for the address, opens a TCP connection, TLS locks it, then HTTP asks for the page and gets it">
<g data-step="1"><rect class="line" x="8" y="8" width="90" height="164" rx="4"/><text class="ink" x="53" y="94" text-anchor="middle">browser</text><rect class="line" x="342" y="8" width="90" height="28" rx="4"/><text class="ink" x="387" y="27" text-anchor="middle">DNS</text><path class="line" d="M98 22H342M336 17L342 22L336 27"/><text class="ink" x="220" y="15" text-anchor="middle">the name</text></g>
<g data-step="2"><rect class="line" x="342" y="52" width="90" height="120" rx="4"/><text class="ink" x="387" y="116" text-anchor="middle">server</text><path class="line" d="M98 70H342M336 65L342 70L336 75"/><text class="ink" x="220" y="62" text-anchor="middle">TCP, port 443</text></g>
<g data-step="3"><path class="line" d="M98 104H342M104 99L98 104L104 109M336 99L342 104L336 109"/><text class="ink" x="220" y="96" text-anchor="middle">TLS: a name, a key</text></g>
<g data-step="4"><path class="mark" d="M98 134H342M336 129L342 134L336 139M98 160H342M104 155L98 160L104 165"/><text class="ink" x="220" y="126" text-anchor="middle">HTTP: GET</text><text class="ink" x="220" y="153" text-anchor="middle">200, the page</text></g>
</svg>
```

Peek at one website being opened: the address, then TCP, TLS and HTTP in order.

```peek
getent hosts www.kernel.org && curl -sv -o /dev/null https://www.kernel.org/ 2>&1 | grep -E 'Trying|SSL connection|^> GET|^< HTTP'
```

## mistakes
- Counting letters with wc -c: it counts bytes, and é is two.
- Ignoring the exit code: a tool can print something and still have failed.
- Taking $? for the whole pipe: it is only the last program's code; the others are in `${PIPESTATUS[@]}`.
- Thinking the lock by an address says the site is honest: TLS only proves whose site it is.

## quiz
```quiz
q: How many bytes is é in UTF-8?
a: two
q: Which of TCP and UDP sends lost bytes again?
a: TCP
q: What turns a site's name into an IP address?
a: DNS
```

## next
Next: the C ABI, how one language calls another's functions.

## checked
- RFC 3629, UTF-8, 2003: https://www.rfc-editor.org/rfc/rfc3629.txt
- RFC 8259, JSON, 2017: https://www.rfc-editor.org/rfc/rfc8259.txt
- Bash Reference Manual, printf \u, PIPESTATUS, 5.3: https://www.gnu.org/software/bash/manual/bash.html
- wc(1), coreutils, 9.11: https://man7.org/linux/man-pages/man1/wc.1.html
- jq manual, invoking jq and --exit-status, 1.8: https://jqlang.org/manual/v1.8/
- MDN, How browsers work (navigation), 2026-11: https://developer.mozilla.org/en-US/docs/Web/Performance/Guides/How_browsers_work
- RFC 9293, TCP, 2022: https://www.rfc-editor.org/rfc/rfc9293.txt
- RFC 768, UDP, 1980: https://www.rfc-editor.org/rfc/rfc768.txt
- RFC 1035, DNS (4.2.1 UDP usage), 1987: https://www.rfc-editor.org/rfc/rfc1035.txt
- RFC 9110, HTTP Semantics (4.2.2 https, port 443), 2022: https://www.rfc-editor.org/rfc/rfc9110.txt
- RFC 9846, TLS 1.3, 2026: https://www.rfc-editor.org/rfc/rfc9846.txt
