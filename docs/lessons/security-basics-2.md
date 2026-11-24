---
id: security-basics-2
title: Keys need permissions
part: 2
minutes: 15
needs: [security-basics-1]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which Python call reads the variable DOJO_KEY, giving None when it is missing?
a: os.environ.get("DOJO_KEY")
```

## example
A file with a made-up key: new, everyone may read it; after chmod 600, only you. stat -c %A shows the same as letters.

```bash
printf 'export DOJO_KEY=abc123\n' > secrets.sh
stat -c %a secrets.sh
chmod 600 secrets.sh
stat -c %a secrets.sh
stat -c %A secrets.sh
```
```output
644
600
-rw-------
```

## idea
Every file belongs to one user, its owner, and to one group.

```term permission bits
three digits for owner, group and everyone else; each digit adds read 4, write 2, execute 1
```

So 6 is read and write, 4 is read only, 0 is nothing. 644 means: you read and write, the others read. A new file is 644 here: its bits let everyone read it. Only your home folder keeps the others out: its last digit is 0.

stat -c %A FILE prints them as letters: -rw-r--r-- is 644. The first character is the kind: - a file, d a folder. Then three letters for each digit: r read, w write, x execute, a dash where a right is missing. stat -c %a FILE prints the digits.

```term chmod
changes a file's permission bits: chmod 600 FILE, or chmod +x FILE for run
```

A file that holds a key should be 600: read and write for you, nothing for anyone else. So the desktop keeps its API keys in ~/.config/fedokawaii/secrets.sh, mode 600. export NAME=value puts the variable in bash's own list, so every program it starts gets it. To load such a file, bash runs it in itself: . FILE, a dot and a space. Every new terminal loads the desktop's file for you, and refuses if it is not 600. Practice with made-up values only, never a real key.

## exercise
Warm-up: Predict first. A folder you make now: which three digits does it get? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/sec and press [[Enter]]. Type mkdir new and press [[Enter]], then stat -c %a new and [[Enter]]. Then type rmdir new and press [[Enter]].

Real: Type nvim secrets.sh and press [[Enter]], then i. Type export DOJO_KEY=abc123. Press [[Esc]], type :wq and press [[Enter]]. Type stat -c %A secrets.sh and press [[Enter]]: -rw-r--r--. Type chmod 600 secrets.sh and press [[Enter]]. Type stat -c %A secrets.sh and press [[Enter]]: -rw-------. Type stat -c %a secrets.sh and press [[Enter]]: 600. Now use it. Type python3 key.py and press [[Enter]]: no key. Type . ./secrets.sh and press [[Enter]]: nothing shows. Type python3 key.py and press [[Enter]]: key of 6 characters. The key came from a file only you can read, and no command line held it.

Stretch: Find the hole. Your secrets.sh is 600, but its folder is drwxrwxrwx: everyone may write in it. Can another user read the key? Can they make your next . ./secrets.sh run their commands? How? Now explain it in your own words. Type nvim ~/notes/explain-secrets.md and press [[Enter]], then i. Write where a key belongs, where it never goes, and what guards it. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
In the warm-up, a folder needs x to be entered; the same rule as for files takes write away from the others. In the stretch, a file's bits guard what is in it; the folder's bits guard which names it holds.
```
```hint
The warm-up: 755, rwx for you, r-x for group and others. The stretch: they cannot read it, the file says 600. But writing in the folder lets them delete secrets.sh and put their own file there under the same name; your next . ./secrets.sh runs whatever they wrote. chmod 700 on the folder closes it. Your explanation says: never in the code, a commit, a print or a typed line; a file of its own, mode 600; . FILE loads it into bash, and programs get a copy; a pushed key is replaced; the folder's bits count too.
```

## check
```check
run: stat -c %a secrets.sh
in: sec
expect: 600
```

## answer
Owner read and write, nobody else anything.

```do
printf 'export DOJO_KEY=abc123\n' > secrets.sh
chmod 600 secrets.sh
```

## behind
```term umask
the permission bits taken away from every new file and folder; each process has its own
```

A program asks for a new file with 666, read and write for all. The kernel first clears the bits named by your umask. Here it is 022: it clears write for group and others, so 644. A umask of 077 clears everything for them, so 600. A new folder starts from 777 and gets 755. chmod changes the bits later; only the owner, or root, may.

```picture
<svg viewBox="0 0 400 104" role="img" aria-label="666 asked for, the umask 022 removes write for group and others, the file gets 644; chmod 600 then removes read for them too">
<g data-step="1"><text class="soft" x="8" y="20">asked for</text><text class="ink" x="128" y="20">rw- rw- rw-  666</text></g>
<g data-step="2"><text class="soft" x="8" y="48">umask 022</text><text class="ink" x="128" y="48">rw- r-- r--  644</text></g>
<g data-step="3"><text class="soft" x="8" y="76">chmod 600</text><text class="mark" x="128" y="76">rw- --- ---  600</text><text class="soft" x="8" y="100">owner, group, everyone else</text></g>
</svg>
```

Peek: a stricter umask for one shell; its new file starts at 600.

```peek
cd "$(mktemp -d)" && umask 077 && touch t && stat -c %a t
```

## mistakes
- A real key written first and chmod 600 after: for that moment it was readable. Type umask 077 first in that terminal; the file is 600 from the start.
- secrets.sh committed into a repository: 600 means nothing once it is pushed.
- bash secrets.sh: a child bash runs the exports and they vanish with it. Only . ./secrets.sh keeps them.

## quiz
```quiz
q: Which permission bits make a file readable and writable by you alone?
a: 600
q: Which command prints a file's permission bits as digits?
a: stat -c %a
q: What does stat -c %A show for a file with 644?
a: -rw-r--r--
```

## next
Next: reading the official documentation, and finding an answer in it fast.

## checked
- GNU coreutils manual (file permissions; numeric modes), 9.12: https://www.gnu.org/software/coreutils/manual/html_node/Numeric-Modes.html
- GNU coreutils manual (stat invocation), 9.12: https://www.gnu.org/software/coreutils/manual/html_node/stat-invocation.html
- GNU coreutils manual (chmod invocation), 9.12: https://www.gnu.org/software/coreutils/manual/html_node/chmod-invocation.html
- Linux man-pages (umask(2)), 6.19: https://man7.org/linux/man-pages/man2/umask.2.html
- Linux man-pages (unlink(2), EACCES: a folder without write), 6.19: https://man7.org/linux/man-pages/man2/unlink.2.html
- GNU Bash manual (the . builtin), 5.3: https://www.gnu.org/software/bash/manual/bash.html#index-_002e
