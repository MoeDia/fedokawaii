#!/usr/bin/env python3
"""tools/lesson-versions.py — every lesson names the software it teaches and its version
(front matter "software: NAME VERSION", table docs/lessons/software.tsv).

  lesson-versions.py [DIR ...]        fails when a lesson has no version line, an unknown name, or a
                                      version older than the one installed here (exit 1)
  lesson-versions.py --bump [DIR]     the update's step: a lesson whose version is older than the one
                                      installed gets that version in its line (printed, one per lesson)
  lesson-versions.py --upstream [DIR] also asks each upstream page (network) and writes the lessons
                                      behind it to ~/.local/state/fedokawaii/learn/behind.tsv
                                      (the monthly timer runs this; kawa-learn marks them)
No DIR: the shipped lessons (docs/lessons) and those not in days yet (its wip folder, when there is one)."""
import os
import re
import subprocess
import sys
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def table():
    rows = {}
    for row in open(os.path.join(ROOT, "docs/lessons/software.tsv"), encoding="utf-8"):
        if row.startswith("#") or not row.strip():
            continue
        name, probe, page, regex = row.rstrip("\n").split("\t")
        rows[name] = (probe, page, regex)
    return rows


def key(version):
    return [int(p) if p.isdecimal() else p for p in re.split(r"[.-]", version)]


def front(path):
    lines = open(path, encoding="utf-8").read().split("\n")
    out = {}
    for row in lines[1:]:
        if row == "---":
            break
        k, _, v = row.partition(": ")
        out[k] = v.strip()
    return out


def installed(probe):
    if probe == "-":
        return None
    got = subprocess.run(["bash", "-c", probe], capture_output=True, text=True).stdout.strip()
    return got or None


def latest(page, regex):
    if page == "-":
        return None
    req = urllib.request.Request(page, headers={"User-Agent": "fedokawaii-lesson-versions"})
    text = urllib.request.urlopen(req, timeout=30).read().decode("utf-8", "replace")
    found = [m for m in re.findall(regex, text)]
    found = [f if isinstance(f, str) else next(x for x in f if x) for f in found]
    return max(found, key=key) if found else None


def main(argv):
    upstream, bump = "--upstream" in argv, "--bump" in argv
    args = [a for a in argv if not a.startswith("--")]
    shipped = os.path.join(ROOT, "docs/lessons")
    folders = args or [d for d in (shipped, os.path.join(shipped, "wip")) if os.path.isdir(d)]
    soft, bad, behind, seen, first = table(), [], [], {}, {}
    for folder, fn in [(d, f) for d in folders for f in sorted(os.listdir(d))]:
        if not fn.endswith(".md"):
            continue
        said = front(os.path.join(folder, fn)).get("software", "")
        if not said:
            bad.append(f"{fn}: no version line (software: NAME VERSION)")
            continue
        name, _, version = said.partition(" ")
        if name not in soft:
            bad.append(f"{fn}: {name} is not in docs/lessons/software.tsv")
            continue
        probe, page, regex = soft[name]
        if name not in seen:
            first[name] = fn
            seen[name] = (installed(probe), None)
            if upstream:
                try:
                    seen[name] = (seen[name][0], latest(page, regex))
                except OSError as e:
                    print(f"upstream {name}: {e}", file=sys.stderr)
        here, newest = seen[name]
        if upstream and fn == first[name]:
            print(f"{name}: lessons {version}, installed {here or '-'}, upstream {newest or '-'}")
        if here and bump and key(version) < key(here):
            path = os.path.join(folder, fn)
            text = open(path, encoding="utf-8").read()
            old = f"\nsoftware: {name} {version}\n"
            open(path, "w", encoding="utf-8").write(text.replace(old, f"\nsoftware: {name} {here}\n", 1))
            print(f"{fn}: {name} {version} -> {here}")
            version = here
        if here and key(version) < key(here):
            bad.append(f"{fn}: teaches {name} {version}, {here} is installed")
        if newest and key(version) < key(newest):
            behind.append(f"{fn[:-3]}\t{name}\t{version}\t{newest}")
    for row in bad:
        print(row)
    if upstream:
        state = os.path.expanduser("~/.local/state/fedokawaii/learn")
        os.makedirs(state, exist_ok=True)
        with open(os.path.join(state, "behind.tsv"), "w", encoding="utf-8") as f:
            f.write("".join(row + "\n" for row in behind))
        print(f"{len(behind)} lessons behind upstream")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
