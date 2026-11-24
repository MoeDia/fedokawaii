---
id: security-basics-1
title: Secrets stay out of the code
part: 2
minutes: 15
needs: [deployment-basics]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which command gives a script its execute permission?
a: chmod +x
```

## example
A program that asks the environment for its key and prints only the length. Run once with the key in front of the command, once without: env -u NAME runs the command with NAME removed.

```file key.py
import os

key = os.environ.get("DOJO_KEY")
if key is None:
    print("no key")
else:
    print("key of", len(key), "characters")
```
```bash
DOJO_KEY=abc123 python3 key.py
env -u DOJO_KEY python3 key.py
```
```output
key of 6 characters
no key
```

## idea
```term secret
a key, a token or a password: whoever has it can act as you
```

Code gets copied, committed, pushed and shared. A secret written into the code travels everywhere the code goes. Once it is pushed, treat it as stolen: a new commit that deletes it does not delete it from the history. Make a new key and retire the old one.

So the code holds only a name, and the value comes from outside.

```term environment variable
a name and a value that a program receives from whoever starts it; env lists them
```

NAME=value in front of a command gives that one command the variable. In Python, os.environ.get("NAME") reads it, and gives None when it is missing.

Never print a secret either. Output ends up in logs, screenshots and bug reports. Print what proves it arrived, such as its length.

## exercise
Warm-up: Predict first. You type DOJO_KEY=abc123 env, then env alone. Which of the two lists DOJO_KEY? Press [[Super+Return]]: a terminal opens. Type DOJO_KEY=abc123 env | grep DOJO and press [[Enter]]: DOJO_KEY=abc123. Type env | grep DOJO and press [[Enter]]: nothing.

Real: Type mkdir -p ~/dojo/sec and press [[Enter]], then cd ~/dojo/sec and [[Enter]]. Type nvim key.py and press [[Enter]], then i. Type import os and press [[Enter]] twice. Type key = os.environ.get("DOJO_KEY") and press [[Enter]]. Type if key is None: and press [[Enter]]: nvim indents. Type print("no key") and press [[Enter]], then [[Backspace]] until the cursor is under the i of if. Type else: and press [[Enter]]. Type print("key of", len(key), "characters"). Press [[Esc]], type :wq and press [[Enter]]. Type python3 key.py and press [[Enter]]: no key. Type DOJO_KEY=abc123 python3 key.py and press [[Enter]]: key of 6 characters. The value never appeared on the screen, only in the line you typed.

Stretch: Find the leak. The code holds no secret and prints none. Yet the line you typed lands in a file on your disk as soon as it has run. Which file? Type echo $HISTFILE and press [[Enter]]: bash names it. Type grep DOJO $HISTFILE and press [[Enter]]: your lines are there, abc123 included.

```hint
In the warm-up, NAME=value belongs to one command only. In the stretch, ask what bash keeps of every line you type.
```
```hint
The warm-up: only the first; the variable lives for that one command. The stretch: bash writes every line to its history file, here ~/.local/state/bash/history. A line that starts with a space is not kept: the desktop's HISTCONTROL includes ignoreboth. Tomorrow the key moves into a file only you can read, typed in nvim.
```

## check
```check
run: DOJO_KEY=abc123 python3 key.py
in: sec
expect: key of 6 characters
```

## answer
The value came from outside and only its length was printed.

```file key.py
import os

key = os.environ.get("DOJO_KEY")
if key is None:
    print("no key")
else:
    print("key of", len(key), "characters")
```

## behind
```term process
a program while it runs; one program started twice is two processes
```

Every process carries its own list of environment variables. When bash starts a program, it hands over a copy of its list. NAME=value in front of a command adds to that copy only, so bash itself never keeps it. export NAME=value adds it to bash's own list: from then on, every program it starts gets it. A program can change its copy, never its parent's.

```picture
<svg viewBox="0 0 400 104" role="img" aria-label="bash hands a copy of its variables to python3; DOJO_KEY is added to the copy only, and bash's own list stays without it">
<g data-step="1"><text class="ink" x="8" y="20">bash</text><text class="soft" x="8" y="44">HOME PATH</text></g>
<g data-step="2"><path class="mark" d="M96 38 H136"/><text class="ink" x="144" y="20">python3 key.py</text><text class="soft" x="144" y="44">HOME PATH</text><text class="mark" x="248" y="44">DOJO_KEY</text></g>
<g data-step="3"><text class="soft" x="8" y="76">bash still has no DOJO_KEY</text><text class="soft" x="8" y="100">the child gets a copy, the parent keeps its own</text></g>
</svg>
```

Peek: the child sets X to child; the parent still says parent.

```peek
X=parent; bash -c 'X=child; echo "child: $X"'; echo "parent: $X"
```

## mistakes
- A key written in the code "for now": it goes with the next commit and the next push.
- print(key) while debugging: the secret lands on the screen and in every log.

## quiz
```quiz
q: What does os.environ.get("NAME") give when NAME is not set?
a: None
q: Which Python function gives the number of characters in key, safe to print?
a: len
q: A key was pushed and then deleted in the next commit. Is it still secret?
a: no
```

## next
Next: a file only you can read, for the keys you keep.

## checked
- The Python Standard Library (os.environ), 3.15: https://docs.python.org/3.15/library/os.html#os.environ
- The Python Standard Library (dict.get), 3.15: https://docs.python.org/3.15/builtins/stdtypes.html#dict.get
- GitHub Docs (removing sensitive data from a repository), living: https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository
- GNU Bash manual (environment; HISTCONTROL; HISTFILE), 5.3: https://www.gnu.org/software/bash/manual/bash.html#Environment
- GNU coreutils manual (env invocation), 9.12: https://www.gnu.org/software/coreutils/manual/html_node/env-invocation.html
