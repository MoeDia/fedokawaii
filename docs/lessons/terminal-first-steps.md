---
id: terminal-first-steps
title: The terminal opens
part: 1
minutes: 13
needs: [calculator-downloads]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which folder holds what you download?
a: ~/downloads
```

## example
Three commands: where am I, what is here, go there.

```keys
Super+Return      a terminal opens; the prompt says ~, your home
pwd  Enter        /home/ and your name: the folder you are in
ls  Enter         your folders, among them books, captures, dojo, downloads, notes
cd dojo  Enter    the prompt now says dojo
ls  Enter         py, your Python practice
cd  Enter         the prompt says ~ again
```
```output
pwd named the folder, ls listed it, cd moved, and the prompt followed
```

## idea
A terminal is the window. Inside it runs the shell, which reads what you type.

```term terminal
a window where you type orders for the computer, one line at a time
```

```term shell
the program in the terminal that reads each command and runs it; here bash
```

```term command
one line for the shell: a program's name first, then the words it is given
```

```term prompt
the text the shell prints when it is ready for the next command
```

The prompt is one line: the folder you are in, then the $ where you type. [[Enter]] sends the line. The program runs, prints its answer, and the prompt comes back.

```term home
your own folder, /home/ and your name, written ~ for short
```

pwd prints the folder you are in. ls lists what it holds, folders first. cd and a folder's name moves you into it; cd alone takes you home. Big and small letters differ: LS is not ls.

Two keys save typing. [[Up]] brings back the command before. [[Tab]] finishes a name you started.

## exercise
Warm-up: Press [[Super+Return]]. Type pwd and press [[Enter]]. Type ls and press [[Enter]]. Read which folders your home holds.

Real: Type cd dojo and press [[Enter]], then cd py and [[Enter]]. Type pwd and press [[Enter]]: your home, then /dojo/py. Press [[Up]]: cd py comes back, as the history here skips a bare pwd. Clear the line with [[Ctrl+U]]. Type cd and press [[Enter]]. Now type cd dow, press [[Tab]], and see the name finished. Press [[Enter]] and run ls.

Stretch: Predict first. Type sleep 30 and press [[Enter]]. Will the prompt come back before 30 seconds? Wait five, then press [[Ctrl+C]]. Then type exit and press [[Enter]]:  what happens to the window? Press [[Super+Return]] for a new one. Now explain it in your own words: type nvim ~/notes/explain-terminal.md and press [[Enter]], then i. Write what the terminal, the shell and the prompt each do. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
The prompt shows where you are before you type pwd: it names the folder too.
```
```hint
sleep waits 30 s, so the prompt stays away; [[Ctrl+C]] stops it and the prompt is back. exit ends the shell, and the window closes with it. Your note says: the terminal is the window; the shell, bash, reads each line and runs it; the prompt shows it is ready; a command is a program's name and its words.
```

## check
```check
ask: Which command prints the folder you are in?
answer: pwd
proof: cd / && [[ $(pwd) == / ]]
```

## behind
The terminal here is foot. It draws the letters and passes your keys on. The shell, bash, waits for a whole line. On [[Enter]] it finds a program by the command's first word and starts it. What the program prints goes back to foot, which draws it. Some commands run inside bash itself, as builtins. pwd is one. cd must run inside too, as it changes where bash is.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="your keys go to foot, foot hands the line to bash, bash starts ls, and what ls prints comes back to foot">
<g data-step="1"><rect class="line" x="8" y="44" width="90" height="32" rx="2"/><text class="ink" x="53" y="65" text-anchor="middle">foot</text><text class="soft" x="53" y="100" text-anchor="middle">your keys</text></g>
<g data-step="2"><line class="line" x1="98" y1="60" x2="150" y2="60"/><rect class="line" x="150" y="44" width="90" height="32" rx="2"/><text class="ink" x="195" y="65" text-anchor="middle">bash</text><text class="soft" x="195" y="100" text-anchor="middle">ls, Enter</text></g>
<g data-step="3"><line class="line" x1="240" y1="60" x2="292" y2="60"/><rect class="mark" x="292" y="44" width="100" height="32" rx="2"/><text class="mark" x="342" y="65" text-anchor="middle">ls runs</text><path class="line" d="M342 44 V20 H53 V44" fill="none"/><text class="soft" x="198" y="14" text-anchor="middle">what it prints</text></g>
</svg>
```

Peek at which is a builtin and which a program of its own:

```peek
type pwd sleep
```

## mistakes
- Typing the $ a book puts before a command: type only what follows it.
- Pressing [[Ctrl+C]] to copy: in the terminal it stops the program; copy with [[Ctrl+Shift+C]].
- Typing LS or Cd: big and small letters differ, and the shell says command not found.

## quiz
```quiz
q: Which command lists what a folder holds?
a: ls
q: What does cd with nothing after it do?
a: goes home
q: Which key brings back the command before?
a: Up
```

## next
Next: paths, the full names of places, such as /home/you/dojo/py.

## checked
- The fedokawaii Guide §11.1 to §11.3, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- fedokawaii's dwl config (Super+Return, footclient), 1: https://github.com/MoeDia/fedokawaii/blob/main/src/dwl/config.h
- Bash Reference Manual, Bourne shell builtins, 5.3: https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html
