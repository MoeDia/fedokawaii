---
id: copy-move-remove
title: Copy, move, remove
part: 1
minutes: 14
needs: [files-and-paths]
standard: 2
software: bash 5.3
---
## remember
```quiz
q: Which two characters name the folder above?
a: ..
```

## example
A trip plan made, copied, renamed and put away.

```keys
Super+Return                    a terminal opens in ~, your home
mkdir -p ~/dojo/trips  Enter    a new folder, and dojo too if it was missing
cd ~/dojo/trips  Enter          the prompt names trips
echo Kyoto > plan.txt  Enter    a file, plan.txt, holding the word Kyoto
cp plan.txt plan-2.txt  Enter   a second file, the same word inside
mv plan-2.txt draft.txt  Enter  the copy has a new name: draft.txt
gio trash draft.txt  Enter      draft.txt goes to the trash
ls  Enter                       plan.txt alone again
```
```output
cp made a copy, mv gave it a new name, gio trash put it away, and ls showed what was left
```

## idea
Three commands change files. cp and mv take two paths: first the file you have, then where it goes. rm takes one.

```term redirect
the > sign: what a command prints goes into the file on its right, replacing what it held
```

So echo Kyoto > plan.txt makes plan.txt hold Kyoto. cat prints what a file holds.

```term copy
a second file with the same contents; the first stays as it was
```

cp plan.txt plan-2.txt copies. mv moves: mv draft.txt .. puts the file one folder up. Moved within the same folder, it only gets a new name: that is how you rename.

```term trash
a folder of deleted files that can still come back; gio trash --list shows what it holds
```

rm removes a file for good, at once. Nothing asks if you are sure, and a terminal has no trash of its own. gio trash moves a file to the desktop's trash, so it can come back.

Careful with one more thing: cp and mv replace a file of the same name without asking. Add -i, and they ask first.

## exercise
Warm-up: Press [[Super+Return]]. Type mkdir -p ~/dojo/trips and press [[Enter]], then cd ~/dojo/trips and [[Enter]]. Type echo Kyoto > plan.txt and press [[Enter]]. Predict first: what will cat plan.txt print? Type it and press [[Enter]].

Real: Type mkdir -p japan and press [[Enter]]. Type mv plan.txt japan and press [[Enter]]: the file moves into the folder. Type cp japan/plan.txt japan/osaka.txt and press [[Enter]]. Type ls japan and press [[Enter]]: two files. Now type rm japan/osaka.txt and press [[Enter]]. Type ls japan and [[Enter]] once more: osaka.txt is gone, with no trash to bring it back.

Stretch: Predict, then try. Type echo Nara > note.txt and press [[Enter]]. Then type cp -i note.txt japan/plan.txt and press [[Enter]]. What does cp ask? Type n and press [[Enter]]. Does japan/plan.txt still say Kyoto? Now explain it in your own words: type nvim ~/notes/explain-files.md and press [[Enter]], then i. Write when you use cp, mv, rm and gio trash. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
mv with a folder as its last path puts the file inside that folder, under the same name.
```
```hint
The warm-up prints Kyoto. In the stretch, cp asks overwrite 'japan/plan.txt'?, and n keeps Kyoto: cat japan/plan.txt shows it. Your note says: cp copies and keeps the first; mv moves or renames; rm removes for good; gio trash can be undone; -i asks before replacing.
```

## check
```check
ask: After the Real step, which file does ls japan list?
answer: plan.txt
proof: t=$(mktemp -d) && cd "$t" && echo Kyoto > plan.txt && mkdir -p japan && mv plan.txt japan && cp japan/plan.txt japan/osaka.txt && rm japan/osaka.txt && [[ $(command ls japan) == plan.txt ]]; r=$?; rm -r "$t"; exit $r
```

## behind
A folder is a list of names, and each name points at a file's contents on the disk. mv within one disk only writes the name into another list: the contents never move, so even a huge film moves at once. cp reads every byte and writes a second copy. rm takes the name out of its list, and the space is then free for new files.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="mv moves only the name; cp writes a second copy of the contents">
<g data-step="1"><rect class="line" x="8" y="20" width="104" height="32" rx="2"/><text class="soft" x="60" y="41" text-anchor="middle">plan-2.txt</text><line class="line" x1="112" y1="36" x2="148" y2="36"/><rect class="mark" x="148" y="20" width="104" height="32" rx="2"/><text class="mark" x="200" y="41" text-anchor="middle">draft.txt</text><text class="soft" x="324" y="41" text-anchor="middle">mv: a new name</text></g>
<g data-step="2"><rect class="line" x="8" y="68" width="104" height="32" rx="2"/><text class="ink" x="60" y="89" text-anchor="middle">Kyoto</text><line class="line" x1="112" y1="84" x2="148" y2="84"/><rect class="mark" x="148" y="68" width="104" height="32" rx="2"/><text class="mark" x="200" y="89" text-anchor="middle">Kyoto</text><text class="soft" x="324" y="89" text-anchor="middle">cp: a new copy</text></g>
</svg>
```

Peek at a file's number on the disk, before and after a rename: the name changes, the number stays.

```peek
cd ~/dojo/trips/japan; stat -c '%i %n' plan.txt; mv plan.txt trip.txt; stat -c '%i %n' trip.txt; mv trip.txt plan.txt
```

## mistakes
- rm on the wrong name: it is gone at once; use gio trash when in doubt.
- cp onto a name that exists: the old file is replaced without a word, unless you add -i.
- rm on a folder: it refuses; rm -r removes a folder and all it holds, so read the name twice.

## quiz
```quiz
q: Which command renames a file?
a: mv
q: Which command sends a file to the trash?
a: gio trash
q: Which option makes cp ask before it replaces a file?
a: -i
```

## next
Next: every command answers with an exit code, and the prompt shows it when one fails.

## checked
- The fedokawaii Guide §11.5, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- GNU coreutils manual, cp, mv and rm invocation, 9.11: https://www.gnu.org/software/coreutils/manual/html_node/Basic-operations.html
- GIO gio(1), 2.90: https://gitlab.gnome.org/GNOME/glib/-/blob/main/docs/reference/gio/gio.rst
