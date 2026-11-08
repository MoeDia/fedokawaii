---
id: nvim-daily-keys
title: The daily keys, Space and a letter
part: 2
minutes: 20
needs: [nvim-use-cases]
software: nvim 0.12
---
## idea
Every daily job has one key after Space, and the letter names the topic: f find, g git, c code, r run, t test, d debug, w window, b buffer. Press Space and wait: a panel lists what can follow, so you never memorise a list.

Code: Space c r renames a name everywhere, Space c a offers a fix, Space c d shows the problem on this line, Space c s lists this file's symbols, Space c u shows what uses the name under the cursor. Git: Space g s lists changed files, Space g l the history, Space g g opens lazygit to commit. Tests: Space t t runs the tests of the project. Windows: Space w v splits to the right, Space w s below, Space w d closes one, and Ctrl+H J K L moves between them.

Two things work without a key. Completion appears as you type. Undo survives closing the file, and Space f u lists every moment you can go back to.

## exercise
In ~/dojo/nv write undo.txt with the line one. Save with Ctrl+S, leave with :q. Open it again, add a second line two, save, leave. Open it a third time and press u: the line two goes, even though you closed the file. Save and leave.

## check
```check
run: cat undo.txt
in: nv
expect: one
```

## answer
Undo history is kept in a file, so u works after a restart.

```do
printf 'one\n' > undo.txt
```
