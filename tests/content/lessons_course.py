"""tests/content/lessons_course.py FOLDER SYLLABUS REPO — holds every lesson in FOLDER to its day.

Prints one line a finding, "ok ..." or "FAIL ...". The order is the SYLLABUS's (DAY, PART-1-ID,
PART-2-ID; "-" for Part 1 once it is done); a lesson not written yet is "pending" (said, not a failure). Held: every lesson reads and
sits in its syllabus day and part; what it needs is taught before it (or in Part 1 of its day); a day
with both lessons is 25 to 30 minutes; Part 2's runs replayed in day order from an empty dojo each fail
before their own steps and pass after; every ask's proof passes from REPO's root, and its answer is
accepted as itself; a standard-2 lesson's example (sb04) runs and prints its ```output exactly: its
```python fences joined run by python3 (in a fresh PostgreSQL in the dojo's image when they import psycopg), its
```bash fences by bash, its ```sql by psql in a fresh PostgreSQL (dojo-standin/sql), its ```html as w3m shows it
(dojo-standin/page; with a script, once headless Firefox has run it: dojo-standin/browse), its ```c built with
gcc -std=c23 -Wall -Wextra -Werror under AddressSanitizer and run (dojo-standin/c), in an empty folder
holding the example's ```file NAME fences; a Part 1 example of
```keys (a key pressed, what appears) is held by the lesson's ask proof instead, a Part 2 one always runs.
"""
import os
import re
import shutil
import subprocess
import sys
import tempfile

folder, syllabus, repo = sys.argv[1:4]
sys.path.insert(0, os.path.join(repo, "lib"))
import lessons as L  # noqa: E402

days = []
for row in open(syllabus, encoding="utf-8").read().split("\n"):
    if row and not row.startswith("#"):
        c = row.split("\t")
        days.append((int(c[0]), c[1], c[2]))

course = {}
for entry in sorted(os.listdir(folder)):
    if entry.endswith(".md"):
        path = os.path.join(folder, entry)
        try:
            course[entry[:-3]] = L.parse(open(path, encoding="utf-8").read(), path)
        except L.Fault as e:
            print(f"FAIL unreadable: {e}")
syllabus_ids = {i for _, a, b in days for i in (a, b)}
for lid in sorted(course.keys() - syllabus_ids):
    print(f"FAIL {lid} is in no syllabus day")

LUA_BIN = os.environ.get("LESSONS_LUA_BIN", "")  # (Lua 5.5 and Neovim: found before the sandbox narrows PATH)
RUNS = {"python": ["python3", "-I", "-B", "-"], "bash": ["bash", "-s"],
        "rust": ["bash", "-c", "cat > main.rs && rustc -o main main.rs && ./main"],
        "sql": ["bash", os.path.join(os.path.dirname(os.path.abspath(__file__)), "dojo-standin", "sql")],
        "html": ["bash", os.path.join(os.path.dirname(os.path.abspath(__file__)), "dojo-standin", "page")],
        "c": ["bash", os.path.join(os.path.dirname(os.path.abspath(__file__)), "dojo-standin", "c")],
        "lua": ["lua", "-"]}
# an html example with a script runs in a browser, served with its ```file NAME fences (dojo-standin/browse)
BROWSE = ["bash", os.path.join(os.path.dirname(os.path.abspath(__file__)), "dojo-standin", "browse")]
# SQL runs in the dojo's own image, a fresh PostgreSQL each time (stateless: a lesson's file makes what
# it reads); its checks call dojo db and dojo run, which the stand-in answers the same way
if LUA_BIN:
    os.environ["PATH"] = LUA_BIN + ":" + os.environ["PATH"]
HAVE_LUA = bool(shutil.which("lua") and shutil.which("nvim"))
# Textual (day 94, 95): its site folder comes from the test's shell (LESSONS_TEXTUAL_PATH, found before python3 -I
# hides the user site); it goes on PYTHONPATH, which only a run without -I reads
HAVE_TEXTUAL = bool(os.environ.get("LESSONS_TEXTUAL_PATH"))
if HAVE_TEXTUAL:
    os.environ["PYTHONPATH"] = os.environ["LESSONS_TEXTUAL_PATH"]
os.environ["PATH"] = os.path.join(os.path.dirname(os.path.abspath(__file__)), "dojo-standin") + ":" + os.environ["PATH"]


def example(path, lid, part):
    """runs a standard-2 lesson's example: (ok, why)"""
    text = open(path, encoding="utf-8").read()
    # (whole fences first: a "## " inside one is its text, a README's heading, never the next section)
    section = re.search(r"^## example\n((?:^```.*?^```\n|(?!^## )[^\n]*\n)*)", text, re.M | re.S)
    fences = re.findall(r"^```(\S*) ?([^\n]*)\n(.*?)^```$", section[1], re.M | re.S) if section else []
    found = [(info, body) for info, _, body in fences]
    code = [(info, body) for info, body in found if info in RUNS]
    want = "".join(body for info, body in found if info == "output")
    kinds = {info for info, _ in code}
    if not code:
        return (part == 1 and any(info == "keys" for info, _ in found), "no ```python, ```bash, ```rust, ```sql, ```html or ```c to run")
    if len(kinds) > 1:
        return False, "one language an example"
    kind, source = kinds.pop(), "".join(b for _, b in code)
    run = RUNS[kind]
    if re.search(r"^(from|import) textual\b", source, re.M):  # (a Textual example needs its site folder: no -I)
        run = ["python3", "-B", "-"]
    if lid.startswith("lua-nvim-") or lid == "lua-project-plugin":  # (Neovim's own Lua: print goes to stderr)
        run = ["bash", "-c", "cat > ex.lua && nvim --clean -l ex.lua 2>&1"]
    if kind in ("python", "bash") and any(re.search(r"^(import psycopg|from fastapi)\b", body, re.M)
                                          for info, _, body in fences if info in ("python", "file")):
        run = RUNS["sql"] + RUNS[kind]  # needs the box: its PostgreSQL, FastAPI and uvicorn
    if kind == "html" and "<script" in source:
        run = BROWSE
    with tempfile.TemporaryDirectory(prefix="example-") as where:
        for info, name, body in fences:
            if info == "file" and re.fullmatch(r"[\w-]+\.\w+", name):
                open(os.path.join(where, name), "w", encoding="utf-8").write(body)
        # (a guard against one that hangs; uvx fetches its tool into the throw-away home first: pytest 19.4 s on the PC alone)
        most = 180 if re.search(r"\buvx?\b", source) else 30
        try:
            p = subprocess.run(run, input=source, cwd=where,
                               capture_output=True, text=True, timeout=most)
        except subprocess.TimeoutExpired:
            return False, f"ran over {most} s"
    if p.stdout != want or p.returncode:
        return False, f"printed {p.stdout[-120:]!r} (exit {p.returncode}), its output says {want[-120:]!r}"
    return True, ""


taught, dojo = set(), tempfile.mkdtemp(prefix="dojo-")
os.environ["DOJO_ROOT"] = dojo  # the box mounts all of ~/dojo: day 80's app in sql serves ../site
pending = []
for day, one, two in days:
    for lid, part in ((one, 1), (two, 2)):
        if lid == "-":  # Part 1 done: the day is Part 2 alone
            continue
        r = course.get(lid)
        if not r:
            pending.append(lid)
            continue
        if r["part"] != part and not (part == 2 and r["part"] == 3):
            print(f"FAIL day {day}: {lid} is part {r['part']}, in part {part}'s place")
        for need in r["needs"]:
            if need not in taught and not (part == 2 and need == one):
                print(f"FAIL day {day}: {lid} needs {need}, not taught before it")
        taught.add(lid)
        if lid.startswith("lua-") and not HAVE_LUA:
            print(f"ok day {day} {lid}: skipped, no lua or nvim here")
            continue
        if lid.startswith("textual-") and not HAVE_TEXTUAL:
            print(f"ok day {day} {lid}: skipped, no textual here")
            continue
        if r["standard"] == 2:
            good, why = example(os.path.join(folder, lid + ".md"), lid, part)
            print(f"{'ok' if good else 'FAIL'} day {day} {lid}: example prints its output" + (f": {why}" if why else ""))
        c = r["check"]
        if c["kind"] == "ask":
            if not L.same_answer(c["answer"], c["answer"]):
                print(f"FAIL day {day}: {lid}: its answer is not accepted as itself")
            p = subprocess.run(["bash", "-c", c["proof"]], cwd=repo, stdin=subprocess.DEVNULL,
                               capture_output=True, text=True)
            print(f"{'ok' if p.returncode == 0 else 'FAIL'} day {day} {lid}: ask proof exit {p.returncode}"
                  + ("" if p.returncode == 0 else f" {p.stderr.strip()[-200:]}"))
            continue
        os.makedirs(os.path.join(dojo, c["in"]), exist_ok=True)
        before = L.run_check(c, dojo)["passed"]
        for s in r["steps"]:
            if "file" in s:
                target = os.path.join(dojo, c["in"], s["file"])
                os.makedirs(os.path.dirname(target), exist_ok=True)
                open(target, "w", encoding="utf-8").write(s["text"])
            else:
                subprocess.run(["bash", "-c", s["do"]], cwd=os.path.join(dojo, c["in"]),
                               stdin=subprocess.DEVNULL, capture_output=True)
        after = L.run_check(c, dojo)
        good = not before and after["passed"]
        why = "" if good else f" before={before} after={after['passed']} out={after['out'][-120:]!r} err={after['err'][-120:]!r}"
        print(f"{'ok' if good else 'FAIL'} day {day} {lid}: run fails before, passes after{why}")
    if one in course and two in course:
        m = course[one]["minutes"] + course[two]["minutes"]
        if not L.DAY_MINUTES[0] <= m <= L.DAY_MINUTES[1]:
            print(f"FAIL day {day}: {m} minutes, a day is {L.DAY_MINUTES[0]} to {L.DAY_MINUTES[1]}")
        else:
            print(f"ok day {day}: paired {one} + {two}, {m} minutes")
print(f"pending {len(pending)}: {' '.join(pending)}")
