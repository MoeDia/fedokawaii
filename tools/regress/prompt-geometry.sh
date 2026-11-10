#!/usr/bin/env bash
# tools/regress/prompt-geometry.sh — never again (r28 s45c: the pixel audit; "1 px off"): the
# prompt rendered headless (tools/kit.sh --play, the real GPU, both themes) in a git folder with
# changes, after a command that failed in 3 s or more, and measured against docs/design-system.md
# §7 (the prompt) to the pixel —
#   · the seal, every paper, the rule between two segments (S87.4) and the slip exactly the cell's 20 rows, all on one line
#   · the seal five cells (its carved edges, the head's three); each paper starting on the 8 px
#     grid from the seal: the branch, the code (the lacquer, its own block), the time; the slip's
#     end on the grid, its eased corners the same top and bottom
#   · the head centred in the seal within half a pixel across, one pixel down (dark's blood drips
#     to the 19th row, light's points of light are its own)
#   · the words of the time centred on the row (as much air over their capitals as under)
#   · then a space, the › (two cells, centred on the row) and a space before what is typed
#   bash tools/regress/prompt-geometry.sh [KIT OPTION…]   (--repo-art: the repository's prompt and foot.ini)
# Exit 0 held · 1 broken (said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-prompt.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
src=$HOME/.bashrc.d/fedokawaii.sh ini=$HOME/.config/foot/foot.ini
if [[ " $* " == *" --repo-art "* ]]; then
  src=$here/../../configs/home/.bashrc.d/fedokawaii.sh ini=$here/../../configs/home/.config/foot/foot.ini
fi
cat >"$out/play.sh" <<'PLAY'
cp "$INI" "$HOME/.config/foot/foot.ini"
mkdir -p "$HOME/.bashrc.d" "$HOME/dojo/fedokawaii" "$HOME/.local/share" && cp "$SRC" "$HOME/.bashrc.d/"
ln -s "$REAL/.local/share/blesh" "$HOME/.local/share/blesh"
cd "$HOME/dojo/fedokawaii" && git init -q -b main . && touch a
# (ble.sh's caches built first, as the installer's blesh_warm and a login's first terminal do)
printf '%s\n' "source $HOME/.local/share/blesh/ble.sh --attach=none --norc" 'exit 0' >"$HOME/warm.rc"
TERM=foot python3 -I -c 'import pty, sys; pty.spawn(["bash", "--rcfile", sys.argv[1], "-i"])' "$HOME/warm.rc" </dev/null >/dev/null 2>&1
foot --working-directory="$HOME/dojo/fedokawaii" bash -i >/dev/null 2>&1 &
nap 4
wtype -s 1000 -d 60 -- "sleep 3.2; (exit 2)"; key Return; nap 6
shot prompt
PLAY
sed -i "1i REAL=$HOME SRC=$src INI=$ini" "$out/play.sh"
fail=0
for th in dark light; do
  bash "$here/../kit.sh" --theme "$th" "$@" --play "$out/play.sh" --out "$out/$th" --time 90 play >"$out/kit-$th.log" 2>&1 \
    || { echo "prompt-geometry: the kit failed: $(tail -n 2 "$out/kit-$th.log")" >&2; exit 2; }
  [[ -s $out/$th/prompt.png ]] || { echo "prompt-geometry: $th — no shot" >&2; exit 2; }
  python3 -I - "$out/$th/prompt.png" "$th" "$ini" <<'PYEOF' || fail=1
import re, sys
from PIL import Image
shot, th, ini = sys.argv[1:4]
sec = re.search(r"^\[colors-%s\]\n(.*?)(?=^\[|\Z)" % th, open(ini).read(), re.S | re.M).group(1)
col = {int(k): tuple(bytes.fromhex(v)) for k, v in re.findall(r"^(\d+)=([0-9a-f]{6})", sec, re.M)}
F, R, L = col[27], col[28], col[31]; T = F    # (S87.4: one paper, the rule between its segments)
im = Image.open(shot).convert("RGB"); px = im.load(); W, H = im.size
bad = []
def no(what): bad.append(f"{th}: {what}")
# the line after the failure: the second seal from the top (a lacquer run in the first 60 columns)
tops = [y for y in range(41, H) if any(px[x, y] == L for x in range(8, 60)) and not any(px[x, y - 1] == L for x in range(8, 60))]
if len(tops) < 2: print(f"prompt-geometry: {th} — {len(tops)} prompt lines, want 2", file=sys.stderr); sys.exit(1)
y0 = tops[1]; mid = y0 + 10
xs = [x for x in range(W) if px[x, mid] == L]; x0 = xs[0]
bg = px[x0 - 2, mid]
def span(c, xa, xb):
    s = [x for x in range(xa, xb) if any(px[x, y] == c for y in range(y0, y0 + 20))]
    return (s[0], s[-1]) if s else None
def rows(c, xa, xb):
    r = [y for y in range(y0 - 3, y0 + 23) if any(px[x, y] == c for x in range(xa, xb))]
    return (r[0] - y0, r[-1] - y0) if r else None
# the papers along the middle row, in order
order, rules, brk, x = [], [], False, x0
while x < W and px[x, mid] != bg:
    c = px[x, mid]
    if c == R and order and order[-1][0] == F: rules.append(x); brk = True
    if c in (F, L) and (not order or order[-1][0] != c or brk): order.append([c, x, x]); brk = False
    if order and c == order[-1][0]: order[-1][2] = x
    x += 1
end = x - 1
seq = ["lacquer" if c == L else "paper" for c, _, _ in order]
names = {F: "paper", L: "lacquer"}
if seq != ["lacquer", "paper", "paper", "lacquer", "paper"]: no(f"blocks {seq}, want seal, folder, branch, code, time")
else:
    seal, fold, br, code, tm = order
    # the rule: one between the folder and the branch (none at the lacquer), the cell's 20 rows, centred in its cell
    if not rules or not all(fold[2] < r < br[1] for r in rules) or rules[-1] - rules[0] + 1 != len(rules):
        no(f"the rule's columns {rules}, want one stroke between the folder (to x {fold[2]}) and the branch (from x {br[1]})")
    else:
        cell = x0 + (rules[0] - x0) // 8 * 8
        # (the paper right of the stroke is the rule's cell: the branch's block starts at its end)
        if any(px[x, mid] != F for x in range(rules[-1] + 1, cell + 8)): no(f"the rule's cell not paper right of its stroke (x {rules[-1] + 1}–{cell + 7})")
        br[1] = cell + 8
        la, ra = rules[0] - cell, cell + 7 - rules[-1]
        if abs(la - ra) > 1: no(f"the rule {la} px from its cell's left, {ra} from its right")
        rr = [y for y in range(y0 - 3, y0 + 23) if px[rules[0], y] == R]
        if (rr[0] - y0, rr[-1] - y0) != (0, 19): no(f"the rule's rows {rr[0] - y0}–{rr[-1] - y0}, want 0–19: the cell's 20")
    for c, a, b in order:
        if rows(c, a + 2, b - 2) != (0, 19): no(f"the {names[c]}'s rows {rows(c, a + 2, b - 2)}, want (0, 19): the cell's 20")
    if fold[1] - x0 not in (38, 39, 40): no(f"the seal {fold[1] - x0} px wide, want 40 (five cells, its carving into the folder)")
    for what, a in (("branch", br[1]), ("code", code[1]), ("time", tm[1]), ("slip's end", end + 1)):
        if (a - x0) % 8: no(f"the {what} at x {a}, {(a - x0) % 8} px off the cell grid from the seal (x {x0})")
    # the slip's eased corners: the same top and bottom
    cut = [end - max(x for x in range(tm[1], end + 1) if px[x, y0 + i] == T) for i in range(3)]
    cutb = [end - max(x for x in range(tm[1], end + 1) if px[x, y0 + 19 - i] == T) for i in range(3)]
    if cut != cutb: no(f"the slip's corners {cut} at the top, {cutb} at the bottom")
    # the head in the seal (its carved edge columns left out)
    ink = [(x, y) for x in range(x0 + 2, x0 + 38) for y in range(y0, y0 + 20) if px[x, y] not in (L, bg, F)]
    if not ink: no("no head in the seal")
    else:
        # (by its body: the columns with 4 px of ink or more — light's points of light stand apart)
        body = [x for x in {x for x, _ in ink} if sum(1 for i, _ in ink if i == x) >= 4]
        cx = (min(body) + max(body)) / 2 - (x0 + 19.5)
        if abs(cx) > 0.5: no(f"the head {cx:+} px off the seal's middle")
        top, bot = min(y for _, y in ink) - y0, 19 - (max(y for _, y in ink) - y0)
        if top < 1 or bot < 1: no(f"the head touches the seal's edge ({top} px over it, {bot} under)")
    # the time's words: as much air over their capitals as under
    w = [y for x in range(tm[1] + 8, tm[2] - 8) for y in range(y0, y0 + 20) if px[x, y] != T]
    if not w or min(w) - y0 != 19 - (max(w) - y0): no(f"the time's words rows {min(w) - y0 if w else '-'}–{max(w) - y0 if w else '-'}, not centred on 0–19")
    # a space, the › (two cells), a space, then what was typed
    mk = [(x, y) for x in range(end + 1, end + 33) for y in range(y0, y0 + 20) if px[x, y] != bg]
    if not mk: no("no › after the slip")
    else:
        a, b = min(x for x, _ in mk), max(x for x, _ in mk)
        if not (end + 9 <= a and b <= end + 24): no(f"the › ink x {a}–{b}, want inside its two cells {end + 9}–{end + 24}")
        t, u = min(y for _, y in mk) - y0, 19 - (max(y for _, y in mk) - y0)
        if t != u: no(f"the › {t} px under the top, {u} over the bottom")
    typed = [x for x in range(end + 25, end + 60) if any(px[x, y] != bg for y in range(y0, y0 + 20))]
    if typed and typed[0] < end + 33: no(f"typed words from x {typed[0]}, want a space after the ›: x {end + 33} on")
for b in bad: print("prompt-geometry:", b, file=sys.stderr)
sys.exit(1 if bad else 0)
PYEOF
done
((fail)) && exit 1
echo "prompt-geometry: held — seal, papers and slip on the cell grid, 20 rows each, the head centred in its seal, the time's words and the › centred, a space either side of the ›, both moods"
