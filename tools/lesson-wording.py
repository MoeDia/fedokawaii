#!/usr/bin/env python3
"""tools/lesson-wording.py — the lessons' wording rules (S62, docs/research/learning-wording.md) that
lib/lessons.py does not already hold. lib/lessons.py holds: 25 words a sentence, the words per section,
reading a third of the minutes, no ellipsis, the worked example before the idea, the quizzes, the keycaps, term boxes.

  lesson-wording.py [DIR]   fails (exit 1) with one line per fault, LESSON: RULE: what

W1 an abbreviation is defined in a ```term box, in its lesson or one before it in the course,
   unless everyone knows it or it is text the screen shows (KNOWN)
W2 "for example" or "such as", never e.g., i.e. or etc.
W3 "to", never "in order to"
W4 a paragraph is 150 words at most
W5 no double negative ("not un...")"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "lib"))
import lessons  # noqa: E402

PROSE = ("example", "idea", "exercise", "behind", "mistakes")
PARAGRAPH = 150
# W1's exceptions. Everyone knows these (digital.gov: "If everyone knows an abbreviation, use it
# without explanation"), or they are words the screen shows or the learner types, not abbreviations.
KNOWN = {
    "PC", "USB", "GB", "MB", "KB", "OK", "ID",
    "INSERT", "NORMAL", "VISUAL", "WARN", "FAIL", "HEALTHY", "WORKS", "WITH", "WARNINGS", "BROKEN",
    "VERDICT", "BOOT", "AUD", "HELLO", "FROM", "CALL", "TEXT", "MOON", "ASOBI", "README", "HEAD", "GET",
    "LS", "FAILED", "NAME", "FILE", "INDENT", "DOJO", "HISTFILE", "ADM",   # (a man page's placeholders, variables, a terminal's name)
}
# … and, in a lesson of that software, its language's own words (PostgreSQL 18, appendix C: SQL Key Words,
# https://www.postgresql.org/docs/18/sql-keywords-appendix.html, read 24 Nov 2026; the last line EXPLAIN's option and what psql answers)
LANGUAGE = {"postgresql": set("""
    ALWAYS ANALYZE AND AS ASC BETWEEN BY CASCADE CHECK COPY CREATE CROSS DEFAULT DELETE DESC DROP EXISTS FIRST
    GENERATED GROUP IDENTITY IF INDEX INTO IS JOIN KEY LAST LEFT NOT NULLS OFF OFFSET ON OR ORDER PRIMARY RETURNING
    SCHEMA SET TABLE UNIQUE UPDATE VALUES
    COSTS DETAIL ERROR NOTICE""".split())}
ABBR = re.compile(r"\b[A-Z][A-Z0-9]*[A-Z](?:-[0-9]+)?\b")
RULES = [
    ("W2", re.compile(r"\b(?:e\.g\.|i\.e\.|etc\.)", re.I), 'write "for example" or "such as"'),
    ("W3", re.compile(r"\bin order to\b", re.I), 'write "to"'),
    ("W5", re.compile(r"\bnot\s+un(?:able|clear|common|like|likely|usual|known|important|necessary|safe|true)\b",
                      re.I), "say it positively"),
]


def paragraphs(path):
    """the prose paragraphs of each prose section, code fences out: (section, text)"""
    out, key, fence, para = [], None, False, []
    for row in open(path, encoding="utf-8").read().split("\n") + [""]:
        if row.startswith("```"):
            fence = not fence
            row = ""
        if fence:
            continue
        m = re.fullmatch(r"## (\w+)", row)
        if m or not row.strip():
            if para and key in PROSE:
                out.append((key, " ".join(para)))
            para = []
            key = m[1] if m else key
            continue
        para.append(row)
    return out


def bare(text):
    """the text without keycaps, `code` and <Keys>"""
    return re.sub(r"<[^>\s]+>", "", re.sub(r"`[^`]*`", "", lessons.KEYCAP.sub("", text)))


def check(folder):
    course = lessons.load(folder)
    order = [i for d in course["days"] for i in lessons.ids(d)]
    order += sorted(set(course["lessons"]) - set(order))
    names = {}
    for f in os.listdir(folder):
        if f.endswith(".md"):
            front = open(os.path.join(folder, f), encoding="utf-8").read().split("\n---\n")[0]
            m = re.search(r"^id: (\S+)$", front, re.M)
            if m:
                names[m[1]] = f
    faults, defined = [], set()
    for lid in order:
        terms = course["lessons"][lid].get("terms", {})
        defined |= set(terms)
        name, said = names.get(lid, lid), set()
        own = LANGUAGE.get(course["lessons"][lid].get("software", "").partition(" ")[0], set())
        for key, text in paragraphs(os.path.join(folder, name)):
            words = len(text.split())
            if words > PARAGRAPH:
                faults.append(f"{name}: W4: ## {key}: a paragraph of {words} words, {PARAGRAPH} at most: "
                              f"{' '.join(text.split()[:6])}")
            plain = bare(text)
            for rule, rx, fix in RULES:
                m = rx.search(plain)
                if m:
                    faults.append(f"{name}: {rule}: ## {key}: {m[0]}: {fix}")
            for m in ABBR.finditer(plain):
                ab = m[0]
                if ab in KNOWN or ab.split("-")[0] in KNOWN or ab in defined or ab in said or ab in own:
                    continue
                faults.append(f"{name}: W1: ## {key}: {ab} is not defined: a ```term {ab} box here")
                said.add(ab)
    return faults


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "docs/lessons")
    try:
        faults = check(folder)
    except lessons.Fault as e:
        print(e)
        return 1
    for row in faults:
        print(row)
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main())
