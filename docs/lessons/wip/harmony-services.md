---
id: harmony-services
title: Harmony, programs as services
part: 3
minutes: 15
needs: [harmony-memory]
standard: 2
software: postgresql 18
---
## remember
```quiz
q: Who frees memory in Rust?
a: The owner, when it leaves scope
q: How does Python know an object can go?
a: Its count reaches zero
```

## example
Run a tiny web server as a service, ask it from another program, then stop it.

```file hi.service
[Unit]
Description=Say hi on port 8099

[Service]
ExecStart=/usr/bin/python3 -m http.server 8099 --bind 127.0.0.1
```

The unit file tells systemd what to run. Before starting anything, ask systemd to read it:

```bash
systemd-analyze verify ./hi.service && echo valid
```

No complaint, so the file is a unit systemd can start:

```output
valid
```

## idea
So far programs ran, printed and ended. A service is a program that stays up and answers others.

```term service
a program that keeps running in the background and waits for requests
```

```term unit
a small text file that tells systemd what to run, when, and what to do if it dies
```

```term socket
an address (here 127.0.0.1 and a port) where a program listens and others connect
```

```term client
a program that connects to a service and asks it something
```

Three layers, each a program from the last lessons:

systemd starts the service, restarts it if it dies, and keeps its output in the journal. You tell it with a unit file, a few lines: what to run (ExecStart) and under what name.

The service listens on a socket. HTTP is only text over that socket: a request line, a few headers, a body, and the answer in the same shape. curl, a browser, and a Python script are all clients of it, and the service cannot tell which.

PostgreSQL is a service whose job is shared memory. Many programs write and read the same tables at once, and it keeps them from stepping on each other. Memory from last lesson belonged to one program; here it belongs to the database, and each client borrows it by asking.

An HTMX page is one more client. A button with hx-get asks the service for a piece of HTML and the browser puts it in place. No new idea: a request, an answer, text.

## exercise
Warm-up: Run the example. Why does curl print 200 and not the page?

Real: Write a unit file. Type cat > hi.service, paste the lines below, press [[Ctrl+D]], then systemd-analyze verify ./hi.service. Nothing printed means the file is valid.

Stretch: Start the same server with systemd-run, then curl -sI http://127.0.0.1:8099/ and read the first line of the answer. Stop the unit when you are done.

```hint
curl -w "%{http_code}" prints the status; -o /dev/null throws the body away.
```
```hint
The first line of an HTTP answer is the version, the status number and its name.
```

## check
```check
run: systemd-analyze verify ./hi.service && echo valid
in: harmony
expect: valid
```

## answer
A unit file is a few lines of text.

```file hi.service
[Unit]
Description=Say hi on port 8099

[Service]
ExecStart=/usr/bin/python3 -m http.server 8099 --bind 127.0.0.1
```

## behind
The same unit placed in ~/.config/systemd/user/ runs at login with systemctl --user enable --now hi.service. The journal keeps what it printed: journalctl --user -u hi.

PostgreSQL 18 is in Fedora (dnf info postgresql-server shows 18.6). It was not installed here, so the commands of the SQL lessons are the place to see it work. What matters for this lesson: psql, a Python script and a web page are all clients of one server and see the same rows.

The HTMX line, as it would sit in a page:

```html
<button hx-get="/count" hx-target="#n">refresh</button>
<span id="n"></span>
```

/count answers with plain text such as 3; HTMX puts it in #n. The service decides what the page shows; the page only asks.

```picture
<svg viewBox="0 0 520 150" role="img" aria-label="systemd starts a service; curl, a script and an HTMX page are clients; the service uses PostgreSQL">
<g data-step="1"><rect class="line" x="190" y="10" width="140" height="34" rx="4"/><text class="ink" x="260" y="32" text-anchor="middle">systemd</text><path class="line" d="M260 44 V62"/></g>
<g data-step="2"><rect class="mark" x="190" y="62" width="140" height="34" rx="4"/><text class="mark" x="260" y="84" text-anchor="middle">service</text></g>
<g data-step="3"><rect class="line" x="20" y="110" width="110" height="32" rx="4"/><text class="ink" x="75" y="130" text-anchor="middle">curl</text><rect class="line" x="150" y="110" width="110" height="32" rx="4"/><text class="ink" x="205" y="130" text-anchor="middle">script</text><rect class="line" x="280" y="110" width="110" height="32" rx="4"/><text class="ink" x="335" y="130" text-anchor="middle">HTMX page</text><path class="line" d="M75 110 L220 96 M205 110 L245 96 M335 110 L290 96"/></g>
</svg>
```

Peek at who is listening:

```peek
ss -ltn | sed -n 1p
```

The header row of the listening sockets table: State, Recv-Q, Send-Q, Local Address:Port, Peer Address:Port.

## mistakes
- Binding to 0.0.0.0 when 127.0.0.1 is enough: the service is then open to the whole network.
- Writing a relative path in ExecStart: systemd needs the full path.
- Forgetting to stop a test service, then the port is taken next time.

## quiz
```quiz
q: What tells systemd what to run?
a: A unit file
q: What is a client?
a: A program that asks a service
q: What does an HTMX button fetch?
a: A piece of HTML from the service
```

## next
Next: which language for which job, from your own PC.

## checked
- systemd.service(5) (systemd-run --user and curl reproduced on this PC), 259: https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html
- PostgreSQL docs (dnf info postgresql-server says 18.6, not installed), 18: https://www.postgresql.org/docs/18/index.html
- HTMX hx-get, 2: https://htmx.org/attributes/hx-get/
