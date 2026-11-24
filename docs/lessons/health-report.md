---
id: health-report
title: Read the health report
part: 1
minutes: 13
needs: [updates]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Where does an update try the new packages first?
a: in a copy of the system
```

## example
The report written, then opened at its top. Its first lines, for example:

```keys
Super+Return                     a terminal opens
fedokawaii report                your password, then a few minutes of checks
nvim ~/fedokawaii-report.txt     the report opens at its first line
```
```output
fedokawaii health report — 2026-11-08 21:10:04 +04 — fedokawaii — for dia
made by fedokawaii-report in 118 s: 706 checks in tables, and the logs

VERDICT: WORKS, WITH WARNINGS — 2 warnings
```

## idea
When something feels wrong, one file says more than any log: the health report.

```term health report
~/fedokawaii-report.txt: about 700 checks of the whole machine, area by area, with a verdict on top
```

```term check ID
a check's short name, an area and a number, such as BOOT-44: the area says where to look
```

It checks the install, the start, the session, the hardware, the desktop, and every program it ships, run once.

Read it from the top, in three steps:

1. The verdict: HEALTHY; WORKS, WITH WARNINGS; or BROKEN, with how many of each.
2. The findings, area by area, after a table of timings: in each area the FAIL lines, then the WARN lines, each with its check ID.
3. Under each finding, a line starting with →: what to do, such as run: fedokawaii repair.

FAIL means something does not work. WARN means it works, but not as it should.

The command asks your password because the journal, the system's log, is root's. Nothing is changed: it only reads. The file is yours, and it is safe to send with a question.

## exercise
Warm-up: Predict first. A report has 0 failures and 3 warnings. Which of the three verdicts is on its top line?

Real: Press [[Super+Return]]: a terminal opens. Type fedokawaii report and press [[Enter]]. Type your password and press [[Enter]]; nothing shows as you type. Wait a few minutes until the prompt comes back. Type nvim ~/fedokawaii-report.txt and press [[Enter]]. Type gg: the cursor goes to the top. Read the VERDICT line. Type /findings by area and press [[Enter]]: the findings start there. Type /^  WARN, with two spaces after the ^, and press [[Enter]]: the cursor jumps to the first WARN finding below, with a check ID. Note the ID, and its area, the word before the dash. Read the → line under it. Type :q and press [[Enter]]: you are back at the prompt, and the file is as it was. If nvim says Pattern not found, there is no warning at all.

Stretch: Choose and say why. Two findings: FAIL AUD-02, and WARN BOOT-44 with → run: fedokawaii repair (fstab), then restart. Which do you deal with first? And which part of each line tells you where in the system to look?

```hint
The verdict counts failures first. Then look at what FAIL and WARN mean in the idea.
```
```hint
The warm-up is WORKS, WITH WARNINGS. In the stretch, the FAIL comes first: something does not work. The area, AUD for sound or BOOT, says where to look; the → line says what to do.
```

## check
```check
ask: Which command writes the health report?
answer: fedokawaii report
proof: grep -q 'fedokawaii report' docs/fedokawaii-guide.md
```

## behind
Each check is a small command with a result it expects. Like any command, it ends with an exit code: 0 is ok, anything else is a FAIL or a WARN. The report runs the checks side by side, so 700 of them take minutes, not hours. At the very end it adds a summary, one line a check, so two reports can be compared line by line.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="a check runs a command; exit 0 is written as ok, any other exit as FAIL or WARN with its ID, then all lines are counted into the verdict">
<g data-step="1"><rect class="line" x="8" y="40" width="104" height="32" rx="2"/><text class="ink" x="60" y="61" text-anchor="middle">BOOT-44</text><text class="soft" x="8" y="28">one check</text></g>
<g data-step="2"><path class="line" d="M112 56 H140 V32 H160"/><path class="line" d="M140 56 V80 H160"/><text class="ink" x="168" y="36">exit 0: ok</text><text class="mark" x="168" y="84">exit 1: WARN</text></g>
<g data-step="3"><path class="mark" d="M276 32 H296 V56 H308"/><path class="mark" d="M276 80 H296 V56"/><text class="ink" x="316" y="61">VERDICT</text></g>
</svg>
```

Peek: the verdict, and the first findings of the last report.

```peek
grep -m 1 '^VERDICT' ~/fedokawaii-report.txt; sed -n '/^── findings/,$p' ~/fedokawaii-report.txt | grep -m 3 -E '^  (FAIL|WARN) '
```

## mistakes
- Starting in the logs at the bottom: the verdict, then the findings, come first.
- Treating a WARN like a FAIL: it works; fix it, but after the failures.
- Sending the journal instead of the report: the report already holds the parts that matter.

## quiz
```quiz
q: In which file is the health report written?
a: ~/fedokawaii-report.txt
q: Which of FAIL and WARN means something does not work?
a: FAIL
q: In the check ID BOOT-44, which part names the area?
a: BOOT
```

## next
Next: when a notice asks, how to answer the desktop when it needs you.

## checked
- The fedokawaii Guide (the health report), 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- fedokawaii-report --help, 1: https://github.com/MoeDia/fedokawaii/blob/main/configs/setup/fedokawaii-report
