---
id: repair-and-verify
title: verify looks, repair mends
part: 1
minutes: 13
needs: [books-and-notes]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which folder holds your books?
a: ~/books
```

## example
verify only looks, and prints one line for each thing it checked. The last line says how it went.

```keys
Super+Return     a terminal opens
fedokawaii verify   every check, then a verdict
```
```output
system
  ✔ fedokawaii.conf: every value valid
  ! this Fedora is older: fedokawaii is made for Fedora 45 — the update button moves it up
  ✔ SELinux enforcing
✔ verified — 283 checks passed, 1 warning(s)
```

## idea
The system has a list of what it should look like. verify compares the machine with the list. It changes nothing.

```term verify
compares the machine with the list of what it should be; it only looks
```
```term repair
runs verify, puts right what it found, then runs verify again
```

```term control
the system's own screen: fedokawaii typed in a terminal, five tabs of rows
```

A tick means the check passed. A cross means it failed, and repair fixes most of them. An exclamation mark is worth knowing but never a failure. Repair changes the system, so it asks for your password. Your own work in dwl's folder is set aside, never lost.

## exercise
Warm-up: Predict first. verify ends with 2 failed. Which command do you run next, and does verify itself change anything?

Real: Press [[Super+Return]]: a terminal opens. Type fedokawaii and press [[Enter]]: the control opens. Press [[Down]] once, to verify, and read the mark at the right: passed, or how many to fix. Press [[Enter]] and type your password: it runs in the same window. Read the last line. Press any key to come back, then [[Esc]]. Type cat /var/lib/fedokawaii/last-verify and press [[Enter]]. Four numbers: when, passed, failed, warnings.

Stretch: Say the last number is 1. Is that a problem? Find the line that starts with an exclamation mark, and decide whether to act. Do not run repair unless a cross is there.

```hint
Read the three marks again: which one is never a failure?
```
```hint
Warm-up: repair; verify changes nothing. Stretch: no, a warning is only worth knowing. Run repair only for a cross.
```

## check
```check
ask: Which command puts right what verify found?
answer: fedokawaii repair
proof: grep -q '`fedokawaii repair` fixes most' docs/fedokawaii-guide.md
```

## behind
Every check is a small command called a probe, and a check fails if its probe fails. So a broken tool can never give a false pass. The result is kept in one line, last-verify, which the control reads to show passed or how many to fix. Repair knows which fix belongs to which failed check, and it runs verify again to prove it worked.

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="verify looks; repair mends then looks again">
<g data-step="1"><rect class="line" x="8" y="20" width="120" height="36" rx="2"/><text class="ink" x="68" y="43" text-anchor="middle">verify: look</text></g>
<g data-step="2"><rect class="mark" x="160" y="20" width="120" height="36" rx="2"/><text class="mark" x="220" y="43" text-anchor="middle">repair: mend</text></g>
<g data-step="3"><rect class="line" x="312" y="20" width="120" height="36" rx="2"/><text class="ink" x="372" y="43" text-anchor="middle">verify: again</text></g>
</svg>
```

Peek: the last verify, as the control reads it.

```peek
cat /var/lib/fedokawaii/last-verify
```

## mistakes
- Running repair when verify shows only exclamation marks: nothing needs mending.
- Reading a pass as proof the desktop is perfect: it only means the list is met.
- Closing the repair window at once: it runs as a job and finishes anyway.

## quiz
```quiz
q: Which command only looks and changes nothing?
a: fedokawaii verify
q: Which mark is never a failure?
a: !
q: Which file keeps the last result?
a: /var/lib/fedokawaii/last-verify
```

## next
Next: the inventory, every program on the desktop in one table.

## checked
- The fedokawaii Guide §35, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
