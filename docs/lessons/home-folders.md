---
id: home-folders
title: Your home, kept in order
part: 1
minutes: 13
needs: [power-and-session]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which two rows of the power menu keep your windows?
a: lock and sleep
```

## example
Everything you keep lives in one folder, your home. Make two folders in it and look.

```bash
mkdir -p ~/demo/books ~/demo/notes
ls ~/demo
```
```output
books
notes
```

## idea
On Linux every file sits in one tree that starts at a single slash. Your home is the one branch where you may change things.

```term home folder
your own folder, written ~ for short, where everything you keep goes
```
```term path
the folder names on the way to a file or folder, joined by /, such as dojo/py
```

Outside your home you can read most things and change almost nothing. There are no drive letters: a USB stick is one more folder in the tree.

## exercise
Warm-up: Predict first. You type pwd right after opening a terminal. What do you expect to see?

Real: Press [[Super+Return]]. Type pwd and press [[Enter]]. Type ls and press [[Enter]]. Type cd notes and press [[Enter]], then pwd again. Type cd ~ and press [[Enter]] to come back.

Stretch: Write the path of a file called tenancy.pdf inside notes, once with the full address and once starting with ~. Which of the two still works after you move to another folder, and why?

```hint
A new terminal opens in your home.
```
```hint
Warm-up: /home/dia. Stretch: /home/dia/notes/tenancy.pdf, and ~/notes/tenancy.pdf.
```

## check
```check
ask: What does the character ~ stand for in a path?
answer: your home folder
proof: grep -q 'home folder' docs/fedokawaii-guide.md
```

## behind
The tree starts at the top, called root. Below it, one folder holds the system's settings, one the programs, and one the homes of every user. Your home is kept apart so an update can replace programs and never touch your files.

```picture
<svg viewBox="0 0 440 90" role="img" aria-label="root holds etc, usr and home; home holds you">
<g data-step="1"><rect class="line" x="8" y="30" width="60" height="30" rx="2"/><text class="ink" x="38" y="50" text-anchor="middle">/</text></g>
<g data-step="2"><rect class="line" x="130" y="6" width="90" height="26" rx="2"/><text class="ink" x="175" y="24" text-anchor="middle">etc, usr</text></g>
<g data-step="3"><rect class="line" x="130" y="56" width="90" height="26" rx="2"/><text class="ink" x="175" y="74" text-anchor="middle">home</text></g>
<g data-step="4"><rect class="mark" x="280" y="56" width="90" height="26" rx="2"/><text class="mark" x="325" y="74" text-anchor="middle">you</text></g>
</svg>
```

Peek: the top of the tree.

```peek
ls /
```

## mistakes
- Looking for a C: drive: there is one tree.
- Typing a path with a backslash: Linux uses a slash.
- Mixing Notes and notes: names are case-sensitive.

## quiz
```quiz
q: What does pwd print?
a: the folder you are in
q: What does ~ stand for?
a: your home folder
q: How does a USB stick appear?
a: as a folder in the tree
```

## next
Next: debugging, everything so far, on one program.

## checked
- The fedokawaii Guide §10.1, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
