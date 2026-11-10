#!/usr/bin/env bash
# tools/regress/lessons-text-geometry.sh — never again (r28 s45c: the pixel audit; "never truncate").
# The lessons' window is measured to the pixel by learn-grid.sh; this holds their words: every
# lesson of docs/lessons as `kawa-learn --text ID --cols N` lays it out (a text console, the
# page's own layout), at 48, 60, 80, 88 and 120 columns —
#   · no line past the page's columns (N, the page's measure of 88 at most), the heading too:
#     wrapped at a word, its "— day N of M" kept whole on the last line
#   · no "…", no line ending in a space
#   bash tools/regress/lessons-text-geometry.sh
# Exit 0 held · 1 broken (said)
set -u
repo=$(cd "$(dirname "$0")/../.." && pwd)
home=$(mktemp -d /dev/shm/regress-lessons.XXXXXX)
trap 'rm -rf "$home"' EXIT
HOME=$home KAWA_TOOLKIT=$repo python3 -B - "$repo" <<'PYEOF'
import importlib.machinery, importlib.util, os, re, subprocess, sys
repo = sys.argv[1]
sys.dont_write_bytecode = True
loader = importlib.machinery.SourceFileLoader("kawa_learn", repo + "/bin/kawa-learn")
kl = importlib.util.module_from_spec(importlib.util.spec_from_loader("kawa_learn", loader))
loader.exec_module(kl)
ids = sorted(f[:-3] for f in os.listdir(repo + "/docs/lessons") if f.endswith(".md"))
bad = 0
def no(m):
    global bad
    print("lessons-text-geometry: " + m, file=sys.stderr); bad = 1
for n in (48, 60, 80, 88, 120):
    lim = min(n, kl.MEASURE)
    for i in ids:
        got = subprocess.run([sys.executable, "-B", repo + "/bin/kawa-learn", "--text", i, "--cols", str(n)],
                             capture_output=True, text=True, stdin=subprocess.DEVNULL, timeout=30)
        if got.returncode:
            no(f"{i} at {n}: exit {got.returncode} {got.stderr.strip()[:120]}"); continue
        lines = got.stdout.split("\n")
        head = lines[:lines.index("")] if "" in lines else lines[:1]
        if not re.search(r"— day \d+ of \d+$", head[-1]):
            no(f"{i} at {n}: the heading's place split: {head!r}")
        for k, l in enumerate(lines, 1):
            if kl.cols(l) > lim: no(f"{i} at {n}, line {k}: {kl.cols(l)} columns, past {lim}")
            if "…" in l: no(f"{i} at {n}, line {k}: a \"…\"")
            if l != l.rstrip(): no(f"{i} at {n}, line {k}: ends in a space")
if bad: sys.exit(1)
print(f"lessons-text-geometry: held — {len(ids)} lessons at 48 to 120 columns, nothing past the page's, the heading's place whole, no …")
PYEOF
