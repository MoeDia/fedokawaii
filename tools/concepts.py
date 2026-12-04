#!/usr/bin/env python3
"""tools/concepts.py — S19.1-S19.11: for each concept the course must teach, the lessons that box it as a term
(```term NAME) and the cards that ask it; a concept no lesson boxes is named, and the exit status is 1.
  python3 tools/concepts.py [LESSONS_FOLDER]"""
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(REPO, "lib"))
import lessons  # noqa: E402
import review   # noqa: E402

# concept: pattern for the boxed term's name (case-insensitive, whole word)
WANTED = {
    "lifetimes": r"lifetimes?",
    "static against dynamic types": r"(static|dynamic)(ally)? typ\w*",
    "threads or asyncio": r"threads?|asyncio|async",
    "recursion": r"recursi\w+",
    "mutable and immutable": r"(im)?mutable",
    "stack and queue": r"stack|queue",
    "big-O": r"big-?o|complexity",
    "rebase": r"rebase",
    "hashing against encryption": r"hash\w*|encrypt\w*",
    "least privilege": r"least privilege",
}


def main(folder):
    course = lessons.load(folder)
    deck = review.cards(course)
    missing = []
    for name, pat in WANTED.items():
        rx = re.compile(rf"^(?:{pat})$", re.I)
        hit = []
        for lid, le in course["lessons"].items():
            for n, term in enumerate(le.get("terms", {}), 1):
                if rx.match(term):
                    hit.append((lid, term, f"{lid}#t{n}"))
        if not hit:
            missing.append(name)
            print(f"MISSING  {name}")
            continue
        for lid, term, card in hit:
            print(f"{name}\t{lid}\t{term}\t{card}\t{deck[card][1][:50]}")
    print(f"{len(WANTED) - len(missing)} of {len(WANTED)} concepts have a boxed term; missing: {', '.join(missing) or 'none'}")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(REPO, "docs/lessons")))
