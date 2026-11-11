#!/usr/bin/env python3
"""tests/static/unused.py — S59.1 (r28-s59b): every file in the repository is used by something. A file
counts as used when another file (outside .claude) names its basename, or its stem (over five letters,
as an import or a call does); when it sits in a tree theme.sh installs whole (configs/home, configs/system),
is a test area's test_*.sh (tests/run.sh) or a lesson (docs/lessons); or when tests/static/unused.waive
lists it (a glob) with the file that reads it by a folder or by discovery. Round machinery (.claude, tools/run,
claude-loop.sh, start.sh, r27/r28 names) is left to T62, which removes it.

    python3 -B -I tests/static/unused.py [ROOT]

The files: git ls-files when ROOT is a checkout, else every file under ROOT (a copy without .git).
Exit: 0 all used · 1 a file nothing uses, or a waiver that matches no file or whose reader is gone · 2 misuse.
"""
import fnmatch
import os
import re
import subprocess
import sys

ROUND = re.compile(r"^\.claude/|^tools/run/|^tools/(claude-loop|start)\.sh$|(^|/)r2[78][-_.]|-r2[78]\b|round2[78]")
WHOLE = ("configs/home/", "configs/system/", "docs/lessons/")
TEST = re.compile(r"^tests/[^/]+/test_[^/]*\.sh$")
SKIP = {".git", "__pycache__", ".ruff_cache"}


def tracked(root):
    try:
        out = subprocess.run(["git", "-C", root, "ls-files", "-z"], capture_output=True, check=True).stdout
        if out:
            return [f for f in out.decode().split("\0") if f]
    except (OSError, subprocess.CalledProcessError):
        pass
    found, rules = [], []   # rules: (the .gitignore's folder, pattern, folders only)
    for d, dirs, names in os.walk(root):
        rel = os.path.relpath(d, root)
        rel = "" if rel == "." else rel + "/"
        if ".gitignore" in names:
            with open(os.path.join(d, ".gitignore"), encoding="utf-8", errors="replace") as h:
                for pat in h.read().splitlines():
                    pat = pat.strip()
                    if pat and not pat.startswith(("#", "!")):
                        rules.append((rel, pat.rstrip("/").lstrip("/"), pat.endswith("/")))
        dirs[:] = [x for x in dirs if x not in SKIP and not ignored(rules, rel + x, True)]
        found += [rel + n for n in names if not ignored(rules, rel + n, False)]
    return sorted(found)


def ignored(rules, path, isdir):
    """A copy without .git (tests/run.sh's) still leaves out what the tree's .gitignore files leave out."""
    for base, pat, dironly in rules:
        if (dironly and not isdir) or not path.startswith(base):
            continue
        sub = path[len(base):]
        if fnmatch.fnmatchcase(sub, pat) or ("/" not in pat and fnmatch.fnmatchcase(os.path.basename(sub), pat)):
            return True
    return False


def main(argv):
    if len(argv) > 2 or (len(argv) == 2 and not os.path.isdir(argv[1])):
        print("usage: unused.py [ROOT]", file=sys.stderr)
        return 2
    root = argv[1] if len(argv) == 2 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
    files = [f for f in tracked(root) if os.path.isfile(os.path.join(root, f))]
    texts = {}
    for f in files:
        if f.startswith(".claude/"):
            continue
        try:
            with open(os.path.join(root, f), "rb") as h:
                b = h.read()
        except OSError:
            continue
        if b"\0" not in b[:4096]:
            texts[f] = b.decode("utf-8", "replace")
    corpus = "\n".join(texts.values())
    waive, bad = [], 0
    try:
        with open(os.path.join(root, "tests/static/unused.waive"), encoding="utf-8") as h:
            for n, line in enumerate(h, 1):
                if not line.strip() or line.startswith("#"):
                    continue
                parts = line.rstrip("\n").split("\t")
                if len(parts) != 3 or not all(p.strip() for p in parts):
                    print(f"unused.waive:{n}: not GLOB<TAB>READER<TAB>why")
                    bad += 1
                    continue
                waive.append((n, *parts))
    except OSError:
        pass
    hit = set()
    for n, glob, reader, _ in waive:
        if reader not in files:
            print(f"unused.waive:{n}: its reader {reader} is gone")
            bad += 1
        if not any(fnmatch.fnmatchcase(f, glob) for f in files):
            print(f"unused.waive:{n}: {glob} matches no file (drop the line)")
            bad += 1
    for f in files:
        if ROUND.search(f) or f.startswith(WHOLE) or TEST.match(f):
            continue
        if any(fnmatch.fnmatchcase(f, w[1]) for w in waive):
            continue
        base = os.path.basename(f)
        stem = os.path.splitext(base)[0]
        own = texts.get(f, "")
        if corpus.count(base) > own.count(base):
            continue
        if len(stem) > 5 and corpus.count(stem) > own.count(stem):
            continue
        hit.add(f)
    for f in sorted(hit):
        print(f"unused: {f}: no build, test, doc or lesson names it (delete it, name it where it is used, or waive it)")
    return 1 if hit or bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
