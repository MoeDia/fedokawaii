---
id: local-model
title: A helper that lives on this PC
part: 1
minutes: 13
needs: [home-folders]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which folder is written ~?
a: your home folder
```

## example
An update can make a program refuse one of your config files. Then a small model on your own graphics card suggests the smallest fix.

```keys
fedokawaii update       the update runs; a refusal is sent to the fixer
```
```output
foot refused its foot.ini
fixed foot.ini in 1 try, 6 s: the old key renamed
```

## idea
The model has no tools. Text goes in, one answer comes out, and a program of ours reads it. Only exact edits on that program's config files are allowed.

```term local model
an open-weight AI that runs on this PC's own card, with no cloud and no keys
```
```term guard rail
a rule checked before an edit is tried, that the model cannot change
```

It gets two tries. If neither passes the program's own check, the update waits and tells you. Nothing is guessed silently.

## exercise
Warm-up: Predict first. The model proposes a command to delete a folder. What happens?

Real: Press [[Super+Return]]. Type sed -n 2,5p /usr/local/lib/fedokawaii/configs/setup/kawa-fixer and press [[Enter]]: the fixer's own words. Find the two things it does without, and when it is loaded.

Stretch: Say why it matters that the checks the fix must pass are out of the model's reach. Now explain it in your own words: type nvim ~/notes/explain-fixer.md and press [[Enter]], then i. Write how the fixer works, from a refusal to a kept fix. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
The model can only propose exact edits to config files, never commands.
```
```hint
Warm-up: refused by the guard rails. Real: no cloud, no keys; loaded only during a run. Stretch: otherwise it could pass its own test by changing the test. Your note holds: it runs on this PC, with no cloud and no keys; it has no tools, only exact edits to config files; the guard rails check each edit; two tries, then the package waits.
```

## check
```check
ask: How many tries does the fixer get before the package waits?
answer: two
proof: grep -q 'Two tries' configs/setup/kawa-fixer
```

## behind
The update copies the system, applies the edit there, and runs the program's own check on the copy. Only an edit that passes is kept, and it is recorded so a later run can put it back. The model is loaded only during a run, so it takes no memory the rest of the time.

```picture
<svg viewBox="0 0 456 90" role="img" aria-label="failure goes to model, edit goes to guard rails, copy, program check">
<g data-step="1"><rect class="line" x="8" y="14" width="90" height="30" rx="2"/><text class="ink" x="53" y="34" text-anchor="middle">refusal</text></g>
<g data-step="2"><path class="line" d="M98 29 H130"/><rect class="line" x="130" y="14" width="90" height="30" rx="2"/><text class="ink" x="175" y="34" text-anchor="middle">model</text></g>
<g data-step="3"><path class="line" d="M220 29 H252"/><rect class="line" x="252" y="14" width="104" height="30" rx="2"/><text class="ink" x="304" y="34" text-anchor="middle">guard rails</text></g>
<g data-step="4"><path class="line" d="M356 29 H388"/><rect class="mark" x="388" y="14" width="60" height="30" rx="2"/><text class="mark" x="418" y="34" text-anchor="middle">check</text></g>
</svg>
```

Peek: how many lines the fixer is.

```peek
wc -l /usr/local/lib/fedokawaii/configs/setup/kawa-fixer
```

## mistakes
- Thinking it uses the internet: it runs on this PC.
- Thinking it can run commands: it has no tools.
- Expecting it to fix everything: a failed case is held and told.

## quiz
```quiz
q: Where does the model run?
a: on this PC's own graphics card
q: What can it change?
a: exact edits to config files
q: What happens after two failed tries?
a: the package waits
```

## next
Next: git, why keep the history at all.

## checked
- The fedokawaii update design, §4.5 (kawa-fixer header), 1: https://github.com/MoeDia/fedokawaii/blob/main/configs/setup/kawa-fixer
