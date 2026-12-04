---
id: deployment-basics
title: A program that runs from anywhere
part: 2
minutes: 15
needs: [tests-pytest]
standard: 2
software: python 3.15
---
## remember
```quiz
q: pytest says no tests ran in a folder holding check.py. Which start of the name would it read?
a: test_
```

## example
A two-line Python file, run by its own name. The first try fails: bash says Permission denied, and the echo after || runs. chmod +x fixes it.

```file hello.py
#!/usr/bin/env python3
print("hello from anywhere")
```
```bash
./hello.py || echo "no permission yet"
chmod +x hello.py
./hello.py
```
```output
no permission yet
hello from anywhere
```

## idea
Up to now you started Python yourself: python3 hello.py, in the folder of the file.

```term deploy
to put a program where it runs for real: another folder, another computer, a timer at night
```

Out there nobody types python3 in front of it. The file must say itself how it runs. Three things make that work.

First, the shebang.

```term shebang
the first line, #!/usr/bin/env bash: it names the program that runs the file
```

For Python it reads #!/usr/bin/env python3. env looks python3 up in PATH and starts it.

```term PATH
the list of folders the shell searches, in order, for a command typed by its name
```

Second, the execute permission.

```term execute permission
the mark that lets a file run as a program; chmod +x sets it
```

Without it, ./hello.py stops with Permission denied, as in the example.

Third, nothing may depend on the folder you stand in. A relative path starts in the working folder, and a timer or a server starts your program in another one. Build paths from Path.home() instead, as on day 46.

## exercise
Warm-up: Predict first. Which file starts when a shebang says /usr/bin/env python3? Press [[Super+Return]]: a terminal opens. Type command -v python3 and press [[Enter]]: the first python3 in PATH. Type echo $PATH and press [[Enter]]: the folders, split by colons.

Real: Type mkdir -p ~/dojo/deploy and press [[Enter]], then cd ~/dojo/deploy and [[Enter]]. Type nvim hello.py and press [[Enter]], then i. Type #!/usr/bin/env python3 and press [[Enter]]. Type print("hello from anywhere"). Press [[Esc]], type :wq and press [[Enter]]. Type ./hello.py and press [[Enter]]: Permission denied. Type stat -c %A hello.py and press [[Enter]]: it prints -rw-r--r--, no x. Type chmod +x hello.py and press [[Enter]], then stat -c %A hello.py again: it prints -rwxr-xr-x. Type ./hello.py and press [[Enter]]: hello from anywhere. Type cd / and press [[Enter]], then ~/dojo/deploy/hello.py and [[Enter]]: the same line, from the top folder.

Stretch: Find the gap. notes.py prints Path("notes.txt").read_text(), and notes.txt sits next to it in ~/dojo/deploy. There, ./notes.py works. A timer starts it at night in your home folder: FileNotFoundError. Why? Write the path that works from anywhere. Now explain it in your own words. Type nvim ~/notes/explain-deploy.md and press [[Enter]], then i. Write what a program needs to run from any folder, and what each part does. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
In the warm-up, env does what the shell does when you type a name. In the stretch, ask in which folder a relative path starts.
```
```hint
The warm-up: /usr/bin/python3. The stretch: notes.txt is looked for in the working folder, your home, where it is not. Path.home() / "dojo" / "deploy" / "notes.txt" names it from anywhere. Your explanation says: the shebang names the program that runs the file; env looks it up in PATH; chmod +x lets the file run; paths start from Path.home(), not from the working folder.
```

## check
```check
run: ./hello.py
in: deploy
expect: hello from anywhere
```

## answer
With the shebang and the execute bit the system itself starts Python.

```file hello.py
#!/usr/bin/env python3
print("hello from anywhere")
```

```do
chmod +x hello.py
```

## behind
When you run ./hello.py, the kernel reads the file's first two bytes. #! marks a script: the kernel runs the program named on that line instead, and hands it the file's path. So ./hello.py becomes /usr/bin/env python3 ./hello.py. env finds /usr/bin/python3 in PATH, and Python reads the file. To Python, the first line is only a comment.

```term kernel
the core of the system: it runs programs and keeps the files; programs ask it for things
```

```picture
<svg viewBox="0 0 400 104" role="img" aria-label="the kernel turns ./hello.py into /usr/bin/env python3 ./hello.py, and env into /usr/bin/python3 ./hello.py">
<g data-step="1"><text class="ink" x="8" y="20">./hello.py</text></g>
<g data-step="2"><text class="soft" x="8" y="48">kernel reads #!</text><text class="ink" x="136" y="48">/usr/bin/env python3 ./hello.py</text></g>
<g data-step="3"><text class="soft" x="8" y="76">env finds it in PATH</text><text class="mark" x="176" y="76">/usr/bin/python3 ./hello.py</text><text class="soft" x="8" y="100">the file's path is the last word</text></g>
</svg>
```

Peek: a script whose shebang names echo. echo prints exactly what the kernel hands it.

```peek
cd "$(mktemp -d)" && printf '#!/usr/bin/echo\n' > show && chmod +x show && ./show one two
```

## mistakes
- Forgetting chmod +x: bash answers Permission denied.
- Anything before #!, even an empty line: the two bytes must come first, or bash reads the file as its own script.
- Opening a file by a relative path: the program finds it only in the folder you tried it in.

## quiz
```quiz
q: Which command gives hello.py its execute permission?
a: chmod +x hello.py
q: Which first line makes a Python file start as ./hello.py?
a: #!/usr/bin/env python3
q: What does bash say for a file that has no execute permission?
a: Permission denied
```

## next
Next: security, the basics: where a secret belongs, and where it never goes.

## checked
- Linux man-pages (execve(2), interpreter scripts), 6.19: https://man7.org/linux/man-pages/man2/execve.2.html
- GNU coreutils manual (env invocation), 9.12: https://www.gnu.org/software/coreutils/manual/html_node/env-invocation.html
- GNU coreutils manual (chmod invocation), 9.12: https://www.gnu.org/software/coreutils/manual/html_node/chmod-invocation.html
- The Python Standard Library (pathlib, Path.home), 3.15: https://docs.python.org/3.15/library/pathlib.html#pathlib.Path.home
