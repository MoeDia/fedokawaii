#!/usr/bin/env python3
"""tests/static/atomicwrite.py — plain writes into a file that must survive (S60.2).

A progress, save, state or config file written in place is left half-written (or empty) when
the writer dies, the disk fills or the power goes mid-write; the next start reads garbage. The
rule: write a temp file in the same directory, then mv/os.replace it over the old one. This
reader lists every write that may break that rule, one "FILE<TAB>WHAT" a line:
  shell   `> TARGET` (not >>, not an fd, not /dev/null) whose TARGET names a lasting place
          (STATE, CONF, PROG, SAVE, XDG_STATE/CONFIG/DATA_HOME, .config, .local/state|share)
          and is not itself a temp file (.$$ / .tmp / .new / tmp) moved by an mv soon after;
          `: >X` (an empty marker: there is nothing to lose half of) is fine
  python  open(X, "w"/"wb") and .write_text(…) where X is not a temp name (tmp/.new/.tmp/lock)
  lua     io.open(X, "w") where X is not a temp name
WHAT is the write with its line number left out, so a waiver survives edits around it.
Usage: atomicwrite.py FILE…
"""
import re
import sys

LASTING = re.compile(r"STATE|CONF|PROG|SAVE|XDG_(STATE|CONFIG|DATA)_HOME|\.config/|\.local/(state|share)/", re.I)
TEMPNAME = re.compile(r"\$\$|\.tmp|\.new|\btmp\b|\$tmp|\$\{tmp|lock", re.I)
# a > redirection: not >>, not >&, not N>, not inside [[ ]] comparison (a crude but enough guard)
SH_REDIR = re.compile(r"(?<![>&0-9<])>(?![>&|=])\s*(\"[^\"]*\"|'[^']*'|[^\s;&|)]+)")
PY_OPEN = re.compile(r"""open\(\s*([^,]+?)\s*,\s*["'](?:w|wb|w\+)["']""")
PY_WT = re.compile(r"""([\w.\[\]"'()]+)\.write_text\(\s*([^,)]*)""")
LUA_OPEN = re.compile(r"""io\.open\(\s*(.+?)\s*,\s*["']w[b+]?["']\s*\)""")


def kind(path, first):
    if path.endswith(".lua"):
        return "lua"
    if path.endswith(".py") or "python" in first:
        return "python"
    if path.endswith(".sh") or re.search(r"\b(ba)?sh\b", first):
        return "shell"
    return None


def shell(lines):
    for i, line in enumerate(lines):
        code = line.split(" #", 1)[0]
        if code.lstrip().startswith("#"):
            continue
        for m in SH_REDIR.finditer(code):
            target = m.group(1)
            if target in ("/dev/null", "/dev/stderr", "/dev/stdout") or target.startswith("/dev/") \
                    or target.startswith("/proc/") or target.startswith("/sys/"):
                continue
            if not LASTING.search(target):
                continue
            before = code[:m.start()].rstrip()
            if re.search(r"(^|[;&|(]\s*|\s):$", before) or before.endswith("&& :") or before == ":":
                continue                                    # : >X — an empty marker
            if before.endswith("[[") or re.search(r"\[\[[^\]]*$", before):
                continue                                    # a comparison inside [[ ]]
            if TEMPNAME.search(target) and any("mv " in x or "mv\t" in x for x in lines[i:i + 4]):
                continue
            yield i + 1, code.strip()


def python(lines):
    for i, line in enumerate(lines):
        code = line.split("  #", 1)[0]
        for m in PY_OPEN.finditer(code):
            if not TEMPNAME.search(m.group(1)) and "devnull" not in m.group(1):
                yield i + 1, code.strip()
        for m in PY_WT.finditer(code):
            if not TEMPNAME.search(m.group(0)):
                yield i + 1, code.strip()


def lua(lines):
    for i, line in enumerate(lines):
        code = line.split("--", 1)[0]
        for m in LUA_OPEN.finditer(code):
            if not TEMPNAME.search(m.group(1)):
                yield i + 1, code.strip()


def main(paths):
    for p in paths:
        try:
            with open(p, encoding="utf-8") as f:
                lines = f.read().splitlines()
        except (UnicodeDecodeError, IsADirectoryError):
            continue
        k = kind(p, lines[0] if lines else "")
        if k is None:
            continue
        seen = set()
        for _n, what in {"shell": shell, "python": python, "lua": lua}[k](lines):
            if what not in seen:
                seen.add(what)
                print(f"{p}\t{what}")


if __name__ == "__main__":
    main(sys.argv[1:])
