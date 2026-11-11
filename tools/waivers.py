#!/usr/bin/env python3
"""tools/waivers.py — the static checks' report: the Fedora tools they used, and every warning
waived, each with its reason (r28-s60c).

    python3 -I -B tools/waivers.py [REPO]

  · the tools: shellcheck and systemd-analyze, their version and the Fedora package they came
    from (rpm -qf); a tool missing is a failure, never a skip (both are installed by setup:
    ShellCheck in lib/manifest.sh, systemd-analyze with systemd)
  · ShellCheck's notes waived for the whole repository (.shellcheckrc): each with the comment
    above it as its reason
  · every `# shellcheck disable=` in the tree (not .git, .claude), with its reason: the comment after the codes
    on the same line, or (for a code .shellcheckrc already waives) that file's reason
  · the set -e waivers (tests/static/sete.waive): how many, read and judged in r28-s60b3
Exit: 0 every tool here and every waiver has a reason · 1 one is missing (each said) · 2 misuse.
"""
import os
import re
import shutil
import subprocess
import sys

TOOLS = (("shellcheck", "--version"), ("systemd-analyze", "--version"))
SKIP = {".git", ".claude", "__pycache__", ".ruff_cache"}
INLINE = re.compile(r"#\s*shellcheck\s+disable=([A-Z0-9,]+)\s*(.*)$")


def first_line(cmd):
    try:
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=30).stdout
    except OSError:
        return ""
    lines = [ln.strip() for ln in out.splitlines() if ln.strip()]
    return lines[0] if lines else ""


def tool_rows(bad):
    rows = []
    for name, flag in TOOLS:
        path = shutil.which(name)
        if not path:
            bad.append(f"{name} is not installed (it is required here: never skipped)")
            continue
        ver = first_line([path, flag])
        if name == "shellcheck":
            ver = first_line(["sh", "-c", f'"{path}" --version | sed -n "s/^version: //p"'])
        pkg = first_line(["rpm", "-qf", os.path.realpath(path)]) or "(no rpm owns it)"
        rows.append(f"  {name:<16} {ver:<28} {pkg}")
    return rows


def global_waivers(repo, bad):
    rc, reason, codes = os.path.join(repo, ".shellcheckrc"), [], {}
    with open(rc, encoding="utf-8") as fh:
        for ln in fh:
            ln = ln.rstrip("\n")
            if ln.startswith("#"):
                text = ln.lstrip("#").strip()
                if not reason and re.match(r"SC\d", text) is None and not text.startswith("SC"):
                    continue                            # the file's header
                reason.append(text)
            elif ln.startswith("disable="):
                why = " ".join(reason).strip()
                for c in ln.split("=", 1)[1].split(","):
                    codes[c.strip()] = re.sub(r"^SC\d+(,\s*SC\d+)*\s*—\s*", "", why)
                    if not why:
                        bad.append(f".shellcheckrc: {c.strip()} waived with no reason above it")
                reason = []
            else:
                reason = []
    return codes


def inline_waivers(repo, glob, bad):
    files = []   # (the toolkit as installed has no .git: the tree itself, as it ships)
    for top, dirs, names in os.walk(repo):
        dirs[:] = sorted(d for d in dirs if d not in SKIP)
        files += [os.path.relpath(os.path.join(top, n), repo) for n in sorted(names)]
    rows = []
    for f in files:
        p = os.path.join(repo, f)
        if not os.path.isfile(p) or os.path.islink(p) or os.path.getsize(p) > 2_000_000:
            continue
        try:
            with open(p, encoding="utf-8") as fh:
                lines = fh.readlines()
        except (UnicodeDecodeError, OSError):
            continue
        for n, ln in enumerate(lines, 1):
            m = INLINE.search(ln)
            if not m or not ln.lstrip().startswith("#"):
                continue                                # (a mention inside code or prose)
            codes, why = m.group(1).split(","), m.group(2).strip().lstrip("#—-").strip()
            for c in codes:
                r = why or (f"(.shellcheckrc) {glob[c]}" if c in glob else "")
                if not r:
                    bad.append(f"{f}:{n}: {c} waived with no reason on its line")
                rows.append((c, f"{f}:{n}", r))
    return rows


def main():
    if len(sys.argv) > 2 or (len(sys.argv) == 2 and sys.argv[1].startswith("-")):
        print(__doc__.split("\n\n")[1].strip(), file=sys.stderr)
        return 2
    repo = os.path.abspath(sys.argv[1] if len(sys.argv) == 2 else
                           os.path.join(os.path.dirname(__file__), ".."))
    bad = []
    print("the Fedora tools the static checks used")
    print("\n".join(tool_rows(bad)))
    glob = global_waivers(repo, bad)
    print(f"\nShellCheck notes waived for every script (.shellcheckrc): {len(glob)}")
    for c, why in glob.items():
        print(f"  {c:<7} {why}")
    rows = inline_waivers(repo, glob, bad)
    print(f"\nShellCheck notes waived in place: {len(rows)}")
    for c, where, why in sorted(rows):
        print(f"  {c:<7} {where:<44} {why}")
    sete = os.path.join(repo, "tests/static/sete.waive")
    with open(sete, encoding="utf-8") as fh:
        n = sum(len(m.group(2).split()) for m in map(re.compile(r"^(one|guarded): (.*)").match, fh) if m)
    print(f"\nset -e waivers (SC2310/SC2311, tests/static/sete.waive, each judged in r28-s60b3): {n} functions")
    for b in bad:
        print(f"✘ {b}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
