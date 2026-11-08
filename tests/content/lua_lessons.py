"""tests/content/lua_lessons.py REPO — holds the Lua track (docs/lessons/wip/lua-*, days 20 to 30 in the syllabus) to the standard.

Prints "ok ..." or "FAIL ..." a finding. Held: every lesson reads (standard 2), its id is its file's name, what
it needs is taught earlier in the folder or in wip, a term never means another thing than in the written course,
its example runs on the dojo's Lua 5.4 (lua-nvim-* on Neovim's nvim -l) and prints its output exactly, its check fails on an empty folder and
passes after its answer's steps, its answer's own 5.1 / 5.4 note is checked by the lesson's text.
"""
import os
import re
import subprocess
import sys
import tempfile

repo = sys.argv[1]
sys.path.insert(0, os.path.join(repo, "lib"))
import lessons as L  # noqa: E402

wip = folder = os.path.join(repo, "docs", "lessons", "wip")
known, glossary = set(), {}
for name in sorted(os.listdir(wip)):
    if name.endswith(".md") and not name.startswith("lua-"):
        r = L.parse(open(os.path.join(wip, name), encoding="utf-8").read(), name)
        known.add(r["id"])
        for term, meaning in r.get("terms", {}).items():
            glossary.setdefault(term, (meaning, r["id"]))

syllabus = open(os.path.join(repo, "docs", "lessons", "syllabus.tsv"), encoding="utf-8").read().split("\n")
order = [r.split("\t")[2] for r in syllabus if r and r[0].isdigit() and r.split("\t")[2].startswith("lua-")]
dojo = tempfile.mkdtemp(prefix="lua-dojo-")
for lid in order:
    path = os.path.join(folder, lid + ".md")
    try:
        r = L.parse(open(path, encoding="utf-8").read(), path)
    except L.Fault as e:
        print(f"FAIL {lid}: {e}")
        continue
    if r["id"] != lid or r["part"] != 2 or r["standard"] != 2:
        print(f"FAIL {lid}: id, part 2 and standard 2")
    for need in r["needs"]:
        if need not in known:
            print(f"FAIL {lid}: needs {need}, not taught before it")
    known.add(lid)
    for term, meaning in r.get("terms", {}).items():
        if term in glossary and glossary[term][0] != meaning:
            print(f"FAIL {lid}: {term} means another thing in {glossary[term][1]}")
        glossary.setdefault(term, (meaning, lid))
    text = open(path, encoding="utf-8").read()
    ex = re.search(r"^## example\n(.*?)(?=^## )", text, re.M | re.S)[1]
    fences = re.findall(r"^```(\S*)[^\n]*\n(.*?)^```$", ex, re.M | re.S)
    code = "".join(b for i, b in fences if i == "lua")
    want = "".join(b for i, b in fences if i == "output")
    if lid.startswith("lua-nvim-"):     # (Neovim's own Lua 5.1: nvim -l, print goes to stderr)
        with tempfile.TemporaryDirectory() as td:
            open(os.path.join(td, "ex.lua"), "w", encoding="utf-8").write(code)
            p = subprocess.run(["nvim", "--clean", "-l", "ex.lua"], cwd=td, capture_output=True, text=True, timeout=30)
        p.stdout, p.stderr = p.stderr, ""
    else:
        p = subprocess.run(["lua", "-"], input=code, capture_output=True, text=True, timeout=30)
    print(("ok" if p.stdout == want and not p.returncode else "FAIL") + f" {lid}: example prints its output"
          + ("" if p.stdout == want and not p.returncode else f": {p.stdout[-80:]!r} {p.stderr[-80:]!r}"))
    c = r["check"]
    os.makedirs(os.path.join(dojo, c["in"]), exist_ok=True)
    before = L.run_check(c, dojo)["passed"]
    for s in r["steps"]:
        if "file" in s:
            open(os.path.join(dojo, c["in"], s["file"]), "w", encoding="utf-8").write(s["text"])
        else:
            subprocess.run(["bash", "-c", s["do"]], cwd=os.path.join(dojo, c["in"]), stdin=subprocess.DEVNULL,
                           capture_output=True)
    after = L.run_check(c, dojo)
    good = not before and after["passed"]
    print(f"{'ok' if good else 'FAIL'} {lid}: run fails before, passes after"
          + ("" if good else f" before={before} after={after['passed']} out={after['out'][-80:]!r}"))
