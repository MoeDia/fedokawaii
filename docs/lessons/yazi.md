---
id: yazi
title: yazi moves between your files
part: 1
minutes: 13
needs: [zoxide-eza-bat]
standard: 2
software: fedokawaii r28
---
## remember
```quiz
q: Which command lists the folders zoxide knows, in fzf?
a: cdi
```

## example
Make a folder in yazi with a, then go in and out with l and h. The / at the end of a name makes a folder, not a file.

```keys
Super+E          yazi opens in your home folder
a                a box called new file asks for a name
practice/        typed, then Enter: the folder appears
l                you go into the folder: it is empty
h                you go back to the parent folder
q                yazi closes
```
```output
before   dojo  notes  books
a        new file: practice/
Enter    dojo  notes  books  practice
l        practice (empty)
```

## idea
yazi shows three columns: the parent folder, this folder, and a preview of the file under the cursor.

```term hovered
the file or folder the cursor is on; keys act on it when nothing is selected
```
```term selected
the files you marked with Space; keys act on all of them together
```

Move with j and k, go in with l, go out with h. Press a to make a file, or a folder with a / at the end. Press y to copy, p to paste, r to rename. d sends a file to the trash, and g then t opens the trash to bring it back. D deletes for good. Press ~ for the whole list of keys.

## exercise
Warm-up: Predict first. You press y on a file, go into another folder and press p. Is the first file still in its place?

Real: Press [[Super+E]]: yazi opens. Press j until you stand on dojo, then l to go in. Press a, type practice/ and press [[Enter]]. Press j to stand on it, then l. Press h, then h again to go home. Press . to put the hidden files away, and . again to bring them back. Stand on .bashrc and press y. Go back into dojo, then practice, and press p. Press r, type bashrc.txt and press [[Enter]]. Press d, then y to send it to the trash.

Stretch: Bring bashrc.txt back from the trash. Which keys do you press? Then press q.

```hint
The trash is a place with its own key after g. Once you stand on the file, a menu offers to restore it.
```
```hint
Warm-up: yes, copy leaves the first file. Stretch: g then t opens the trash, stand on bashrc.txt, press O, choose Restore selected files.
```

## check
```check
ask: Which key sends a file to the trash in yazi?
answer: d
proof: grep -q 'press \*\*d\*\*. yazi asks \*trash 1 file' docs/fedokawaii-guide.md
```

## behind
yazi is a program that draws in the terminal, and it does not hold your files hostage. A file it trashes goes to the same trash as every other program, so the trash key shows it all. The preview is made while you stand on the file, and only for the one file you hover.

```picture
<svg viewBox="0 0 440 100" role="img" aria-label="three columns: parent folder, this folder, preview of the file under the cursor">
<g data-step="1"><rect class="line" x="8" y="12" width="110" height="76" rx="2"/><text class="soft" x="63" y="54" text-anchor="middle">parent</text></g>
<g data-step="2"><rect class="mark" x="130" y="12" width="150" height="76" rx="2"/><text class="mark" x="205" y="54" text-anchor="middle">this folder</text></g>
<g data-step="3"><rect class="line" x="292" y="12" width="140" height="76" rx="2"/><text class="ink" x="362" y="54" text-anchor="middle">preview</text></g>
</svg>
```

Peek: the trash folder yazi uses is a plain folder you can list.

```peek
ls ~/.local/share/Trash/files | sed -n 1,5p
```

## mistakes
- Pressing D (with Shift) when you meant d: it deletes past the trash. yazi asks first: answer n.
- Forgetting the / when you make a folder: you get an empty file.
- Pressing q and expecting to stay: q closes yazi.

## quiz
```quiz
q: Which key moves into a folder?
a: l
q: Which key renames a file?
a: r
q: Which two keys open the trash?
a: g t
```

## next
Next: snapshots, the system's way back, and the functions that move a job into one name.

## checked
- yazi, 26.9: https://yazi-rs.github.io/docs/quick-start
- yazi default keymap, 26.9: https://yazi-rs.github.io/docs/configuration/keymap
