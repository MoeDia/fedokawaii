#!/usr/bin/env python3
"""tools/boot-messages.py — the boot's and the session's messages against docs/known-messages.md:
every error or warning is either fixed (gone) or a row there with its cause and a source.

  python3 -I tools/boot-messages.py [--doc FILE] LOG...      exit 0 all known, 1 unknown lines, 2 misuse

LOG: what a machine said at warning level and above, in either form a VM test collects:
`journalctl -b 0 -p warning` (short format) and `dmesg --level=emerg,alert,crit,err,warn`.
The journal holds every line whether the boot screen shows it or not (quiet, loglevel, Plymouth),
so one check covers both: a line hidden from the screen passes only with its row, like any other.

A row of the doc's table allows the line in its first `backtick` cell: the exact text, `…` stands
for any run of characters. A row needs all four cells filled (the line, cause, source, why), and a
row whose last cell starts "Not harmless" allows nothing (real errors are never filtered).
"""
import re
import sys
from pathlib import Path

DOC = Path(__file__).resolve().parent.parent / "docs" / "known-messages.md"
# journal: "Nov 10 02:39:12 host ident[pid]: text"; dmesg: "[   44.303639] text"
JOURNAL = re.compile(r"^[A-Z][a-z]{2} [ \d]\d \d\d:\d\d:\d\d \S+ (?P<ident>[^:\[]+(?:\[\d+\])?): (?P<text>.*)$")
DMESG = re.compile(r"^\[\s*\d+\.\d+\] (?P<text>.*)$")
NOISE = re.compile(r"^(-- No entries --|<no matches>|-- Boot [0-9a-f]+ --|\s*)$")


def rules(doc):
    """(pattern, row text) per allowing row; a SystemExit(2) on a row without its evidence."""
    out = []
    for n, line in enumerate(doc.read_text(encoding="utf-8").splitlines(), 1):
        if not line.startswith("| `"):
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) < 4 or not all(cells[:4]):
            print(f"{doc}:{n}: a row needs the line, its cause, a source and why: {line}", file=sys.stderr)
            sys.exit(2)
        if cells[-1].startswith("Not harmless"):
            continue
        exact = re.match(r"`([^`]+)`", cells[0]).group(1)
        rx = ".*".join(re.escape(p) for p in exact.split("…"))
        out.append((re.compile(rx), exact))
    return out


def text_of(line):
    m = JOURNAL.match(line)
    if m:
        ident = re.sub(r"\[\d+\]$", "", m["ident"])
        return m["text"] if ident == "kernel" else f"{ident}: {m['text']}"
    m = DMESG.match(line)
    return m["text"] if m else line


def main(argv):
    doc, logs = DOC, []
    it = iter(argv)
    for a in it:
        if a == "--doc":
            doc = Path(next(it, ""))
        elif a.startswith("-"):
            print(__doc__.split("\n\n")[1], file=sys.stderr)
            return 2
        else:
            logs.append(Path(a))
    if not logs or not doc.is_file() or not all(p.is_file() for p in logs):
        print(__doc__.split("\n\n")[1], file=sys.stderr)
        return 2
    allow = rules(doc)
    unknown, seen = [], set()
    for p in logs:
        for line in p.read_text(encoding="utf-8", errors="replace").splitlines():
            if NOISE.match(line):
                continue
            t = text_of(line)
            if any(rx.fullmatch(t) for rx, _ in allow) or t in seen:
                continue
            seen.add(t)
            unknown.append(t)
    for t in unknown:
        print(f"unknown: {t}")
    print(f"{len(unknown)} unknown line{'s' * (len(unknown) != 1)}, {len(allow)} known in {doc.name}")
    return 1 if unknown else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
