#!/usr/bin/env python3
"""learn_figs.py REPO FIGURES COLSxROWS CELLWxCELLH — every chapter of the handbook laid out in one run of kawa-learn's
own code, as a window of that size and cell would: each picture the guide names gets its rows, fits the view, and
its sixel is made. Prints what is wrong, then "figures N" (the sixels it would draw). Exit 1 when something is."""
import importlib.machinery
import importlib.util
import os
import sys
import types

repo, figs, size, cell = sys.argv[1:5]
os.environ.update(KAWA_TOOLKIT=repo, KAWA_FIGURES=figs)
sys.dont_write_bytecode = True
loader = importlib.machinery.SourceFileLoader("kawa_learn", os.path.join(repo, "bin/kawa-learn"))
spec = importlib.util.spec_from_loader("kawa_learn", loader)
k = importlib.util.module_from_spec(spec)
loader.exec_module(k)
cols, rows = map(int, size.split("x"))
cw, ch = map(int, cell.split("x"))
app = object.__new__(k.App)
app.term = types.SimpleNamespace(cell=(cw, ch), rows=rows, cols=cols)
app.figs = {}
view = app.body_height()
bad = n = 0
for c in k.read_guide():
    page = k.Page(c["text"], {}, c["name"])
    page.figure = app.figure
    lines = page.layout(cols - 8)
    seen = set()
    for ln in lines:
        f = ln.fig
        if not f or f[1] != 0:
            continue
        name = f[0]
        seen.add(name)
        shape = app.figs.get(name)
        if not shape:
            print(f"{c['name']}: {name}: no picture (caption only)")
            bad = 1
        elif shape[0] > view:
            print(f"{c['name']}: {name}: {shape[0]} rows, the view has {view}")
            bad = 1
        elif not app.figure_sixel(name).startswith("\x1bP"):
            print(f"{c['name']}: {name}: no sixel made")
            bad = 1
        else:
            n += 1
print(f"figures {n}")
sys.exit(bad)
