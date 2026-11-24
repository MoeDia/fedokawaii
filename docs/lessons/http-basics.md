---
id: http-basics
title: HTTP, how a browser and a server talk
part: 2
minutes: 14
needs: [json-and-csv]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Which function turns JSON text back into a Python value?
a: json.loads
```

## example
A tiny server in your program, and a client asking it for a file. The thread line lets the server run beside the rest of the program:

```file hello.txt
hello from the server
```
```python
import http.server
import threading
import urllib.request

server = http.server.HTTPServer(("127.0.0.1", 0), http.server.SimpleHTTPRequestHandler)
threading.Thread(target=server.serve_forever, daemon=True).start()
reply = urllib.request.urlopen(f"http://127.0.0.1:{server.server_port}/hello.txt")
print(reply.status, reply.headers["Content-Type"])
print(reply.read().decode(), end="")
```
```output
200 text/plain
hello from the server
```

## idea
Every page you open is a short talk in plain text. The browser asks for a path. The server answers.

```term HTTP
the plain text a browser and a server send each other: a question, then an answer
```
```term server
a program that waits for questions and answers each one
```
```term status code
the number that starts an answer: 200 means here it is, 404 means no such file
```

The answer has three parts: the status code, a few header lines such as Content-Type, and the body, the file itself. In the example, 127.0.0.1 is your own PC and port 0 lets the system pick a free door.

## exercise
Warm-up: Predict first. If you ask the example's server for /nothing.txt, which status code comes back? The second hint tells.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/py and press [[Enter]]. Type nvim hello.txt and press [[Enter]], then i. Type hello from the server and press [[Esc]], then type :wq and press [[Enter]]. Type nvim http1.py and press [[Enter]], then i. Type the example's eight code lines. Press [[Esc]], type :wq and press [[Enter]]. Type python3 http1.py and press [[Enter]]. The server logs a line of its own, GET /hello.txt, and then your two lines come.

Stretch: Change hello.txt in the reply line to nothing.txt and run again. Python stops with an error. Which number in its last line is the status code? Put hello.txt back. Now explain it in your own words: type nvim ~/notes/explain-http.md and press [[Enter]], then i. Write what the browser sends, what the answer holds, and what 404 means. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
The server looks for the file in the folder you started it in. A file that is not there is the classic 404.
```
```hint
The warm-up answer is 404. The last line reads urllib.error.HTTPError: HTTP Error 404: File not found. The 404 is the status code, and the rest is its short name. Your note says: the browser asks for a path, GET /hello.txt; the answer holds a status code, headers and the body; 404 means that path is not there.
```

## check
```check
run: python3 http1.py
in: py
expect: 200 text/plain
expect: hello from the server
```

## answer
The page and the program from the exercise.

```file hello.txt
hello from the server
```
```file http1.py
import http.server
import threading
import urllib.request

server = http.server.HTTPServer(("127.0.0.1", 0), http.server.SimpleHTTPRequestHandler)
threading.Thread(target=server.serve_forever, daemon=True).start()
reply = urllib.request.urlopen(f"http://127.0.0.1:{server.server_port}/hello.txt")
print(reply.status, reply.headers["Content-Type"])
print(reply.read().decode(), end="")
```

## behind
Under the library, the client opens a connection and sends text like GET /hello.txt HTTP/1.1, a few headers, and an empty line. The server answers HTTP/1.0 200 OK, its headers, an empty line, and the file. A browser does exactly this for the page and again for each picture and style file it names.

```picture
<svg viewBox="0 0 440 100" role="img" aria-label="the client sends GET /hello.txt, the server answers 200 and the file">
<g data-step="1"><rect class="line" x="8" y="30" width="96" height="40" rx="2"/><text class="ink" x="56" y="55" text-anchor="middle">client</text><rect class="line" x="336" y="30" width="96" height="40" rx="2"/><text class="ink" x="384" y="55" text-anchor="middle">server</text></g>
<g data-step="2"><path class="line" d="M104 42 H336" fill="none"/><text class="mark" x="220" y="36" text-anchor="middle">GET /hello.txt</text></g>
<g data-step="3"><path class="line" d="M336 62 H104" fill="none"/><text class="mark" x="220" y="82" text-anchor="middle">200 + the file</text></g>
</svg>
```

Peek at the same talk with the plain tools of a shell: a server for the folder you are in, a client to ask it.

```peek
python3 -m http.server 8765 --bind 127.0.0.1 >/dev/null 2>&1 & sleep 1; curl -si http://127.0.0.1:8765/ | head -n 3; kill $!
```

## mistakes
- Putting the server on a fixed port that something else already uses: the error says address in use.
- Forgetting that a server runs on until you stop it. Here daemon=True ends it with the program.
- Calling 404 an error in your code: it is an honest answer: that path is not there.

## quiz
```quiz
q: Which status code means here it is?
a: 200
q: Which status code means no such file?
a: 404
q: What is 127.0.0.1: your own PC, or a far server?
a: your own PC
```

## next
Next: handling errors, so a script stops with a message, not a traceback.

## checked
- The Python Standard Library (http.server), 3.15: https://docs.python.org/3.15/library/http.server.html
- MDN Web Docs, An overview of HTTP, 2026: https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/Overview
- RFC 9110, HTTP Semantics (IETF, 2022): https://www.rfc-editor.org/rfc/rfc9110
