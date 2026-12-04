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
a: the owner, when it goes away
q: What turns a site's name into an IP address?
a: DNS
```

## example
A unit file says what a service runs. systemd reads this one and finds no fault in it:

```file hi.service
[Unit]
Description=Say hi on port 8765

[Service]
ExecStart=/usr/bin/python3 -m http.server 8765 --bind 127.0.0.1 --directory %h/dojo/harmony

[Install]
WantedBy=default.target
```
```bash
systemd-analyze verify ./hi.service && echo valid
```
```output
valid
```

## idea
So far your programs ran, printed and ended. A service stays up and answers others.

```term service
a program that keeps running in the background and waits for requests
```

```term systemd unit
a small text file that tells systemd what to run, when, and what to do if it dies
```

```term socket
an address, or a file, where a program listens and others connect
```

```term client
a program that connects to a service and asks it something
```

systemd starts a service and keeps what it prints in the journal. With Restart=on-failure in its unit, systemd starts it again when it dies. %h stands for your home.

The service listens on a socket. Here that is 127.0.0.1 and port 8765. HTTP is only text over it. curl, Firefox and a Python script are all clients. An HTMX button is one more: its hx-get is a request like any other.

PostgreSQL is a service too. Memory belongs to one program; a table belongs to the database, and each client borrows rows by asking.

Many clients come at once. http.server starts a thread for each. Other services, dwl among them, have one thread and one loop: take what happens next, deal with it quickly, wait again. Async code works that way, and so does a page's JavaScript since day 100.

```term thread
one line of work inside a process; threads of one process run side by side and share its memory
```

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/harmony and press [[Enter]]. Type curl -s -o /dev/null -w "%{http_code}\n" https://www.kernel.org/ and press [[Enter]]. curl is the client here: -o throws the page away, -w prints one fact about the answer. Which fact is 200?

Real: Write the unit. Type nvim hi.service and press [[Enter]]. Type the example's file, save and quit. Type systemd-analyze verify ./hi.service and press [[Enter]]: no words, so no fault. Now run the same server as a service for a moment. systemd-run makes a unit from one command:

```bash
systemd-run --user --unit=hi python3 -m http.server 8765 --bind 127.0.0.1 --directory ~/dojo/harmony
```

Type curl -sI http://127.0.0.1:8765/ and press [[Enter]]: the answer's headers. Its first line is the status. Type systemctl --user status hi and press [[Enter]]: active (running), its process, and what it printed. Press q if a pager holds it.

Type systemctl --user stop hi and press [[Enter]]. Then the curl line again, and echo $? and [[Enter]]. Predict what is left.

Stretch: Think it through. An editor takes one key, waits for a slow disk, and meanwhile answers nothing. With one thread and one loop, what must it never do? What would a second thread change, and what new trouble does it bring?

```hint
The status code is the number that starts an answer. After stop, nobody listens at the port.
```
```hint
The warm-up: 200 is the status code. Real: HTTP/1.0 200 OK; after stop curl prints nothing and leaves 7, could not connect. The stretch: one loop must never wait for one thing alone. A second thread can wait for the disk while the first takes keys; but both share memory, and two that change one value at once can break it.
```

## check
```check
run: systemd-analyze verify ./hi.service && grep -c '^ExecStart=.*--bind 127.0.0.1' hi.service && grep -c '^WantedBy=default.target' hi.service
in: harmony
expect: 1
expect: 1
```

## answer
A unit file is a few lines of text.

```file hi.service
[Unit]
Description=Say hi on port 8765

[Service]
ExecStart=/usr/bin/python3 -m http.server 8765 --bind 127.0.0.1 --directory %h/dojo/harmony

[Install]
WantedBy=default.target
```

## behind
Your desktop is such a service. dwl is the compositor: each window is a client of dwl, over a socket of its own, a file in a private folder.

```term compositor
the program that takes every window's picture and puts them together into the one you see
```

foot draws its window into memory that dwl can read too. Over the socket it says: a new frame is ready, and this part changed. dwl puts every window's picture into one, at its place and in order, with the graphics card's help. The screen shows it at its next turn. Nothing new, nothing drawn.

The unit you wrote would run at each login from ~/.config/systemd/user, after systemctl --user enable hi. journalctl --user -u hi shows its journal.

```picture
<svg viewBox="0 0 440 128" role="img" aria-label="two windows, foot and Firefox, each draw a picture in memory and tell dwl over a socket; dwl puts the pictures together; the screen shows the result">
<g data-step="1"><rect class="line" x="8" y="10" width="100" height="36" rx="4"/><text class="ink" x="58" y="33" text-anchor="middle">foot</text><rect class="line" x="8" y="82" width="100" height="36" rx="4"/><text class="ink" x="58" y="105" text-anchor="middle">Firefox</text></g>
<g data-step="2"><path class="line" d="M108 28H196M190 23L196 28L190 33M108 100H196M190 95L196 100L190 105"/><text class="ink" x="152" y="20" text-anchor="middle">picture</text><text class="ink" x="152" y="92" text-anchor="middle">picture</text><rect class="mark" x="196" y="10" width="90" height="108" rx="4"/><text class="mark" x="241" y="69" text-anchor="middle">dwl</text></g>
<g data-step="3"><path class="line" d="M286 64H344M338 59L344 64L338 69"/><rect class="line" x="344" y="46" width="88" height="36" rx="4"/><text class="ink" x="388" y="69" text-anchor="middle">screen</text></g>
</svg>
```

Peek at dwl's socket: the s at the start of the line says socket.

```peek
\ls -l "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY"
```

## mistakes
- Binding to 0.0.0.0 when 127.0.0.1 is enough: the service then listens to the whole network.
- A server without --directory: it hands out the folder it started in, here your whole home.
- Forgetting to stop a test service: the port is taken next time, Address already in use.

## quiz
```quiz
q: What tells systemd what to run?
a: a unit file
q: What do you call a program that asks a service something?
a: a client
q: Which program puts all the windows' pictures together on your desktop?
a: dwl
```

## next
Next: which language for which job, from your own PC.

## checked
- systemd, systemd.service(5) (ExecStart, Restart), 262: https://www.freedesktop.org/software/systemd/man/262/systemd.service.html
- systemd, systemd.unit(5) (specifiers, user units), 262: https://www.freedesktop.org/software/systemd/man/262/systemd.unit.html
- systemd, systemd-run(1), 262: https://www.freedesktop.org/software/systemd/man/262/systemd-run.html
- The Python Standard Library (http.server, ThreadingHTTPServer), 3.15: https://docs.python.org/3.15/library/http.server.html
- curl man page (-I, -w, exit code 7), 8.21: https://curl.se/docs/manpage.html
- PostgreSQL 18, architectural fundamentals, 18: https://www.postgresql.org/docs/18/tutorial-arch.html
- Linux man-pages, pthreads(7), 6.19: https://man7.org/linux/man-pages/man7/pthreads.7.html
- The Wayland protocol (wl_shm, wl_surface attach, damage, commit), 1.26: https://gitlab.freedesktop.org/wayland/wayland/-/blob/1.26.0/protocol/wayland.xml
- wayland.freedesktop.org, the architecture of Wayland, 2026-11: https://wayland.freedesktop.org/architecture.html
- dwl 0.9, dwl.c (wl_display_run, the event loop), v0.9: https://codeberg.org/dwl/dwl/raw/tag/v0.9/dwl.c
