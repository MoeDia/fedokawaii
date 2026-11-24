---
id: tab-history-ctrl-r
title: Let the keys remember for you
part: 1
minutes: 13
needs: [help-man-tldr]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which command shows a short page of common examples?
a: tldr
```

## example

Tab asks bash for the names that start the same way. compgen lists them the same way, so you can see what Tab chooses from:

```bash
mkdir -p tab-demo && cd tab-demo
touch packing.txt packed.sh
compgen -f pack
compgen -f packi
```
```output
packed.sh
packing.txt
packing.txt
```

## idea
Tab finishes a name as far as it can. One match: the whole name appears. Several matches: a menu lists them under the line at the first Tab, and a second Tab puts its first choice on the line.

[[Up]] and [[Down]] walk through the commands you ran before. [[Ctrl+R]] searches them: a list of earlier commands opens under the line. Type a few letters, and the list narrows to the commands that match. [[Enter]] puts the marked one on the line, and Enter again runs it. [[Esc]] gives up.

```term tab
Tab: finish the name, or list the choices when there are several
```
```term search
Ctrl+R: search your past commands as you type
```
```term cancel
Ctrl+C: stop the line you are typing, without running it
```

## exercise
Warm-up: Predict first. Type ls ~/dojo/ and press [[Tab]] once. Which names show, and why is the list longer than one?

Real: Type cd ~/dojo/sh and press [[Enter]]. Type ls packi and press [[Tab]]: what does the prompt show? Press [[Enter]]. Press [[Up]] once: which command comes back? Press [[Ctrl+R]] and type grep: which earlier command is marked? Press [[Esc]].

Stretch: Predict, then try. Press [[Ctrl+R]] and type wc. Which command is marked? Then press [[Esc]]: what is left on the line?

```hint
Tab on the unique start packi finishes the name to packing.txt. In ~/dojo/ several names are listed, so Tab lists them at the first press.
```
```hint
The stretch needs an earlier wc command. If none shows, type wc -l packing.txt and press [[Enter]] first, then try again. Esc leaves the line empty.
```

## check
```check
ask: You type nvim packi and press Tab, and the prompt fills in the rest. What name does it fill in, in ~/dojo/sh?
answer: packing.txt
proof: t=$(mktemp -d) && cd "$t" && touch packing.txt && [[ $(compgen -f pack) == packing.txt ]]; r=$?; rm -r "$t"; exit $r
```

## behind
Bash keeps every command you run in the history, in order, and the keys walk through it. Tab asks bash for the names in the folder that start with what you typed: when only one matches, it fills it in. [[Ctrl+R]] is a search, so it finds a command by any part of it, not only by its start.

```picture
<svg viewBox="0 0 440 90" role="img" aria-label="pack, then Tab, becomes packing.txt when only one name starts with pack">
<g data-step="1"><rect class="line" x="8" y="26" width="104" height="32" rx="2"/><text class="ink" x="60" y="47" text-anchor="middle">pack</text></g>
<g data-step="2"><path class="line" d="M112 42 H152" fill="none"/><text class="mark" x="132" y="36" text-anchor="middle">Tab</text></g>
<g data-step="3"><rect class="mark" x="152" y="26" width="200" height="32" rx="2"/><text class="mark" x="252" y="47" text-anchor="middle">packing.txt</text></g>
</svg>
```

Peek at the names that start with packi.

```peek
compgen -f packi
```

The history is kept between sessions in the file ~/.local/state/bash/history: a command you run today can come back next week.

## mistakes
- Typing a whole name when a Tab would finish it. A wrong name gives No such file or directory, and Tab would not make that mistake.
- Pressing [[Enter]] twice on a [[Ctrl+R]] match you have not read: the second press runs it.
- Pressing [[Tab]] again while the menu shows: that puts its first choice on the line, so read the list first.

## quiz
```quiz
q: Which key finishes a name as far as it can?
a: Tab
q: Which key starts a search through your past commands?
a: Ctrl+R
q: Which file keeps the history between sessions?
a: ~/.local/state/bash/history
```

## next
Next: bash pipes and redirects, which join commands and send their answers to files.

## checked
- Bash Reference Manual, programmable completion and readline, 5.3: https://www.gnu.org/software/bash/manual/html_node/Programmable-Completion.html
- Bash Reference Manual, command history, 5.3: https://www.gnu.org/software/bash/manual/html_node/Bash-History-Facilities.html
- GNU Readline Library, searching and completion, 8.3: https://tiswww.cwru.edu/php/chet/readline/rluserman.html
- The fedokawaii Guide §11.8 (Ctrl+R is fzf's list, Tab is ble.sh's menu), 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- Where this desktop keeps it (HISTFILE in fedokawaii-home.sh), 1: https://github.com/MoeDia/fedokawaii/blob/main/configs/setup/fedokawaii-home.sh
