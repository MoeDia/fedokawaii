---
id: least-privilege
title: Only the access the job needs
part: 2
minutes: 15
needs: [security-basics-2]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which mode keeps a key file readable by you alone?
a: 600
```

## example
A file nobody should change is made read-only. Then a careless write is refused, and the data stays whole.

```bash
printf 'paid\n' > ledger.txt
chmod 444 ledger.txt
stat -c %a ledger.txt
echo oops >> ledger.txt 2>/dev/null || echo refused
cat ledger.txt
```
```output
444
refused
paid
```

## idea
The ledger is for reading. Taking away the write bit costs nothing, and a slip, a bug or a stranger's program can no longer spoil it.

```term least privilege
give a person or program only the access its job needs, and nothing more
```
```term read-only
a file with no write bit: it can be read, and nothing can change it
```

Ask of every program and every key: what does the job need? A report only reads, so it gets read access. A backup copies, so it never needs to delete. A command that needs the administrator once uses sudo once, not a shell that stays administrator.

The gain is smaller damage. A mistake or a break-in can only do what the access allows. A program that cannot write cannot ruin the file.

## exercise
Warm-up: Predict first. A file has mode 444. You type echo x >> that file. Does the line get added, or refused?

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/sec and press [[Enter]]. Type printf 'paid\n' > ledger.txt and press [[Enter]]. Type chmod 444 ledger.txt and press [[Enter]]. Type stat -c %A ledger.txt and press [[Enter]]: -r--r--r--. Type echo oops >> ledger.txt and press [[Enter]]: Permission denied. Type cat ledger.txt and press [[Enter]]: paid, as before. Type chmod 644 ledger.txt and press [[Enter]], then echo more >> ledger.txt and [[Enter]]. Type cat ledger.txt and press [[Enter]]: two lines.

Stretch: Choose and say why. A script only counts the lines of a log. Which mode does the log need for it: read, write or both? Then: a nightly job needs to run one command as the administrator. Why is sudo for that one command safer than a root shell?

```hint
In the warm-up, 4 is the read bit and nothing else is set.
```
```hint
The warm-up: refused. The stretch: read only, the script counts and never changes. One sudo command gives the administrator's access for that command; a root shell keeps it for every mistyped line after.
```

## check
```check
run: cat ledger.txt
in: sec
expect: paid
expect: more
```

## answer
The ledger took the two lines once the write bit was back.

```do
printf 'paid\n' > ledger.txt
chmod 444 ledger.txt
chmod 644 ledger.txt
echo more >> ledger.txt
```

## behind
The kernel checks the bits on every open. It asks who is acting and what the bits give that person. A program started by you can do exactly what you can do. So a risky program is better run with less, such as a copy it cannot harm.

```picture
<svg viewBox="0 0 400 104" role="img" aria-label="a program with read access only opens the ledger; its write is refused">
<g data-step="1"><rect class="line" x="8" y="24" width="110" height="48" rx="2"/><text class="ink" x="20" y="52">report</text><rect class="line" x="280" y="24" width="110" height="48" rx="2"/><text class="ink" x="292" y="52">ledger.txt</text></g>
<g data-step="2"><path class="ink" d="M118 38 H280"/><text class="soft" x="170" y="32">read: allowed</text></g>
<g data-step="3"><path class="mark" d="M118 62 H250 M250 52 L262 72 M262 52 L250 72"/><text class="mark" x="150" y="92">write: refused</text></g>
</svg>
```

Peek: who you are decides what the bits mean for you.

```peek
id -un
```

It prints your user name; the bits are read against it.

## mistakes
- Making a file read-only, then wondering why your own edit is refused: chmod u+w first.
- Using a root shell for one job: every later mistake runs as the administrator.
- Giving a key more rights than the job needs: a leak then costs more.

## quiz
```quiz
q: Which bit does a read-only file lack?
a: write
q: Which mode is read-only for everyone?
a: 444
q: A job needs the administrator once. One sudo command or a root shell?
a: sudo
```

## next
Next: the week's project, where its ideas meet in one small thing.

## checked
- GNU Coreutils manual (chmod invocation), 9.12: https://www.gnu.org/software/coreutils/manual/html_node/chmod-invocation.html
- GNU Coreutils manual (stat invocation, %a and %A), 9.12: https://www.gnu.org/software/coreutils/manual/html_node/stat-invocation.html
