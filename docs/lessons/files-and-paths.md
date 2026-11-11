---
id: files-and-paths
title: Paths name places
part: 1
minutes: 13
needs: [terminal-first-steps]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which command takes you into a folder?
a: cd
```

## example
One folder, named three ways, and a step back up.

```keys
Super+Return            a terminal opens in ~, your home
pwd  Enter              /home/ and your name: the full name of where you are
cd /home  Enter         a name that starts with /: from the very top
ls  Enter               a folder for each user: yours, and asobi's
cd ~/dojo/py  Enter     your home, dojo, then py: three in one step
cd ..  Enter            one folder up: pwd now ends in /dojo
```
```output
pwd printed a path, cd followed paths down and up, and the prompt kept up
```

## idea
Every file and folder on the computer hangs in one tree. Its top is a folder named only /.

```term path
the folder names on the way to a file or folder, joined by /, such as dojo/py
```

```term absolute path
a path that starts with /, at the top; it names the same place from anywhere
```

```term working folder
the folder the shell is in; pwd prints it, and a path without a / in front starts there
```

```term relative path
a path that starts in the working folder, so it has no / in front: dojo/py
```

So /home/you/dojo/py is absolute: it works wherever you are. dojo/py is relative: it works only from your home. One thing differs here: cd remembers the folders you visit, so cd dojo/py may jump there from anywhere. ls has no memory: ls dojo/py works only from your home.

Three short names help. ~ is your home: bash turns it into /home/ and your name first, so ~/dojo/py is absolute too. .. is the folder above the one you are in. . is the folder you are in.

## exercise
Warm-up: Predict first. You type cd /usr/share and press [[Enter]], then cd .. and [[Enter]]. What will pwd print? Press [[Super+Return]] and try it.

Real: Type cd and press [[Enter]], to start at home. Type cd dojo/py and press [[Enter]]: a relative path. Type pwd and press [[Enter]], and read the absolute path it prints. Now type cd ../../notes and press [[Enter]]: up two folders, then into notes. Type pwd and press [[Enter]] again. Last, type cd /home/ and the first letter of your name, then press [[Tab]]: the rest is finished for you. Press [[Enter]].

Stretch: Predict, then try. Type cd / and press [[Enter]], then cd .. and [[Enter]]. The top has no folder above it: where are you now? Type pwd and press [[Enter]] to see.

```hint
Each .. takes away the last folder of the path: /usr/share becomes /usr.
```
```hint
pwd prints /usr in the warm-up. In the stretch, cd .. at / stays at /: the top is its own folder above.
```

## check
```check
ask: You are in ~/dojo/py. Which command takes you up two folders and into notes?
answer: cd ../../notes
proof: t=$(mktemp -d) && mkdir -p "$t/dojo/py" "$t/notes" && cd "$t/dojo/py" && cd ../../notes && [[ $PWD == "$t/notes" ]]; r=$?; rm -r "$t"; exit $r
```

## behind
Linux reads a path one name at a time. An absolute path starts at /, a relative one in the working folder. At each / it steps into the next folder, and .. steps back out. Every folder holds a .. of its own, and the top's .. is the top itself.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="the tree from /: home, then your folder, then dojo, then py; cd .. climbs one step back">
<g data-step="1"><rect class="line" x="8" y="44" width="56" height="32" rx="2"/><text class="ink" x="36" y="65" text-anchor="middle">/</text></g>
<g data-step="2"><line class="line" x1="64" y1="60" x2="84" y2="60"/><rect class="line" x="84" y="44" width="68" height="32" rx="2"/><text class="ink" x="118" y="65" text-anchor="middle">home</text><line class="line" x1="152" y1="60" x2="172" y2="60"/><rect class="line" x="172" y="44" width="68" height="32" rx="2"/><text class="ink" x="206" y="65" text-anchor="middle">you</text></g>
<g data-step="3"><line class="line" x1="240" y1="60" x2="260" y2="60"/><rect class="line" x="260" y="44" width="60" height="32" rx="2"/><text class="ink" x="290" y="65" text-anchor="middle">dojo</text><line class="line" x1="320" y1="60" x2="340" y2="60"/><rect class="mark" x="340" y="44" width="52" height="32" rx="2"/><text class="mark" x="366" y="65" text-anchor="middle">py</text></g>
<g data-step="4"><path class="line" d="M366 82 V100 H290 V82" fill="none"/><text class="soft" x="328" y="114" text-anchor="middle">cd ..</text></g>
</svg>
```

Peek at every step of your dojo's path, from the top down:

```peek
namei ~/dojo/py
```

## mistakes
- Typing ls dojo/py from inside ~/dojo: a relative path starts where you are, and there is no dojo in dojo.
- Typing cd.. with no space: bash looks for a program named cd.. and finds none.
- Mixing up / and ~: / is the top of the whole tree, ~ is only your home.

## quiz
```quiz
q: Which kind of path starts with /?
a: absolute
q: Which two characters name the folder above?
a: ..
q: Which character is short for your home?
a: ~
```

## next
Next: copy, move and remove files, each named by a path.

## checked
- The fedokawaii Guide §11.4, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- Bash Reference Manual, Bourne shell builtins (cd), 5.3: https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html
- Bash Reference Manual, tilde expansion, 5.3: https://www.gnu.org/software/bash/manual/html_node/Tilde-Expansion.html
- util-linux namei(1), 2.42: https://man7.org/linux/man-pages/man1/namei.1.html
