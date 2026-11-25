#!/usr/bin/env python3
"""tools/lessons-insert-day.py AFTER_DAY LESSON_ID — a day of Part 2 alone (LESSON_ID) goes in after day AFTER_DAY.
Every later day moves up by one: days.tsv, the syllabus's day column and comments, and each "day N" / "days N to M"
in docs/lessons/*.md (a reference to a day after AFTER_DAY gets its new number). Run from the repo root, then
python3 -B -I -c 'import sys;sys.path.insert(0,"lib");import lessons;lessons.load("docs/lessons")'."""
import glob
import re
import sys

after, new = int(sys.argv[1]), sys.argv[2]
def move(n):
    return n + 1 if n > after else n


def renumber(text):
    text = re.sub(r"\b([Dd]ays? )(\d+) to (\d+)\b", lambda m: f"{m[1]}{move(int(m[2]))} to {move(int(m[3]))}", text)
    return re.sub(r"\b([Dd]ay )(\d+)\b", lambda m: m[1] + str(move(int(m[2]))), text)


for path in glob.glob("docs/lessons/*.md"):
    old = open(path, encoding="utf-8").read()
    if (t := renumber(old)) != old:
        open(path, "w", encoding="utf-8").write(t)

rows, out = open("docs/lessons/days.tsv", encoding="utf-8").read().split("\n"), []
for row in rows:
    c = row.split("\t")
    if row.startswith("#") or len(c) != 3:
        out.append(row)
        continue
    out.append("\t".join([str(move(int(c[0])))] + c[1:]))
    if int(c[0]) == after:
        out.append("\t".join([str(after + 1), "-", new]))
open("docs/lessons/days.tsv", "w", encoding="utf-8").write("\n".join(out))

out = []
for row in open("docs/lessons/syllabus.tsv", encoding="utf-8").read().split("\n"):
    c = row.split("\t")
    if row.startswith("#"):
        out.append(renumber(row))
        continue
    if len(c) > 1 and c[0].isdigit():
        was = int(c[0])
        c[0] = str(move(was))
        out.append("\t".join(c))
        if was == after:
            out.append("\t".join([str(after + 1), "-", new, "the week's ideas in one small thing"]))
        continue
    out.append(row)
open("docs/lessons/syllabus.tsv", "w", encoding="utf-8").write("\n".join(out))
