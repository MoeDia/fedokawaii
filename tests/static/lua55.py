#!/usr/bin/env python3
"""tests/static/lua55.py FILE... — the two Lua 5.5 breaks no linter catches (luacheck stops at 5.4,
https://github.com/lunarmodules/luacheck, read 11 Nov 2026): Lua 5.5 Reference Manual §8,
https://www.lua.org/manual/5.5/manual.html#8 (read 11 Nov 2026):
  · `global` is a reserved word: a name, a field (t.global, {global = 1}) or a parameter called so
    no longer parses
  · the control variable of a `for` is read only: assigning it inside the loop no longer compiles
Prints FILE:LINE: what, one per finding; exits 1 when any.
Comments and strings (long forms too) are skipped by a small tokenizer; a `local NAME` in the
loop body shadows the control variable from there on."""
import re
import sys

TOKEN = re.compile(r"""
    (?P<comment>--\[(?P<ceq>=*)\[.*?\](?P=ceq)\]|--[^\n]*)
  | (?P<long>\[(?P<leq>=*)\[.*?\](?P=leq)\])
  | (?P<str>"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*')
  | (?P<name>[A-Za-z_][A-Za-z0-9_]*)
  | (?P<op>==|~=|<=|>=|::|\.\.\.|\.\.|[=.,:;(){}\[\]])
  | (?P<nl>\n)
  | (?P<other>.)
""", re.S | re.X)

OPEN = {"function", "if", "do", "repeat"}
CLOSE = {"end", "until"}


def tokens(src):
    line = 1
    for m in TOKEN.finditer(src):
        kind = next(k for k in ("comment", "long", "str", "name", "op", "nl", "other")
                    if m.group(k) is not None)
        text = m.group(0)
        if kind == "name" or kind == "op":
            yield line, kind, text
        line += text.count("\n")


def check(path):
    src = open(path, encoding="utf-8").read()
    toks = list(tokens(src))
    found = []
    blocks = []          # one per open block: name -> True (its read-only for-variable) or False (a local)
    pending = None       # a `for`'s variable names, waiting for its `do`
    collecting = False
    for i, (line, kind, text) in enumerate(toks):
        prev = toks[i - 1][2] if i else ""
        nxt = toks[i + 1][2] if i + 1 < len(toks) else ""
        if kind == "name" and text == "global":
            found.append((line, "`global` is a reserved word in Lua 5.5"))
            continue
        if kind == "name" and text == "for" and prev not in (".", ":"):
            pending, collecting = [], True
            continue
        if collecting:
            if kind == "name" and text != "in":
                pending.append(text)
                continue
            if text == ",":
                continue
            collecting = False
        if kind != "name" or prev in (".", ":"):
            continue
        if text in OPEN:
            guard = dict.fromkeys(pending, True) if text == "do" and pending is not None else {}
            if text == "do":
                pending = None
            blocks.append(guard)
        elif text in CLOSE and blocks:
            blocks.pop()
        elif prev == "local":
            if blocks:
                blocks[-1][text] = False
        elif nxt == "=" and next((b[text] for b in reversed(blocks) if text in b), False):
            # a table field `{ i = 1 }` is not an assignment: its nearest unclosed bracket is a {
            # and the token before is { , or ;
            depth, j = 0, i - 1
            while j >= 0 and not (toks[j][2] in ("{", "(") and depth == 0):
                if toks[j][2] in ("}", ")"):
                    depth += 1
                elif toks[j][2] in ("{", "("):
                    depth -= 1
                j -= 1
            if j >= 0 and toks[j][2] == "{" and prev in ("{", ",", ";"):
                continue
            found.append((line, f"assigns the for-variable `{text}`: read only in Lua 5.5"))
    return [f"{path}:{n}: {w}" for n, w in found]


def main(paths):
    out = []
    for p in paths:
        out += check(p)
    if out:
        print("\n".join(out))
    return 1 if out else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
