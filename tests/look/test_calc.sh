#!/usr/bin/env bash
# tests/look/test_calc.sh — the calculator (kawa-panel's Calc) and the launcher's sums, driven with a stand-in ui; kawa-calc
# --answer with the real qalc: a word alone or a qalc command is never sent.
. "$(dirname "$0")/../lib/harness.sh"
. "$(dirname "$0")/lib.sh"
need qalc python3

setup() {
  look
  argv wl-copy 'cat >"$FAKE_TMP/clip"'
  stub wl-paste '[ "$1" = --list-types ] && [ -e "$FAKE_TMP/clip" ] && echo "text/plain;charset=utf-8"'
}
setup
case_ "a percentage in words: \"15% of 2400\" is qalc's 15% * 2400 (qalc alone: rem(15, 1 B))"
eq "$(kawa-calc --answer '15% of 2400')" 360; eq "$(kawa-calc --answer '120 * 15% of 10')" 180
rc 1 kawa-calc --answer hello
case_ "every figure, never qalc's power of ten: 2^64 as it is"
eq "$(kawa-calc --answer '2^64')" 18446744073709551616
# the launcher (kawa-panel's): its Panel driven with a stand-in ui that notes what it is asked
lp() {
  local G=$TMP/gi; mkdir -p "$G/gi/repository"
  echo 'def require_version(*a): pass' >"$G/gi/__init__.py"
  printf '%s\n' 'class _Any:' '    def __init__(self, *a, **k): pass' '    def __call__(self, *a, **k): return _Any()' \
    '    def __getattr__(self, n): return _Any()' 'Gtk = Gdk = Gio = GioUnix = GLib = GLibUnix = GtkLayerShell = Pango = PangoCairo = _Any()' >"$G/gi/repository/__init__.py"
  python3 -I -B - "$REPO/bin/kawa-panel" "$G" "$1" <<'PY'
import importlib.machinery, importlib.util, sys
sys.dont_write_bytecode = True; sys.path.insert(0, sys.argv[2])
l = importlib.machinery.SourceFileLoader("kp", sys.argv[1]); kp = importlib.util.module_from_spec(importlib.util.spec_from_loader("kp", l)); l.exec_module(kp)
class UI:
    def __init__(self): self.calls, self.t, self.at, self.cid = [], 100.0, None, None
    def clicked(self): return None
    def click(self): return None
    def push(self, *a): pass
    def trim(self, size): return 0, size[1], size[0]
    def now(self): return self.t
    def redraw(self, *items): pass
    def show(self): self.calls.append("show")
    def hide(self): self.calls.append("hide")
    def light(self, mode, on): pass
    def run(self, argv, done): pass
    def launch(self, argv): self.calls.append("launch " + " ".join(argv))
    def later(self, ms, fn): pass
    def calc(self, m): self.calls.append(f"calc {m.query}")
    def copy_answer(self, text): self.calls.append(f"copy {text}")
    def copy_answer_of(self, m, q): self.calls.append(f"copy-of {q}")
    def copy_quiet(self, text): self.calls.append(f"quiet {text}")
    def calc_now_(self, m, q): self.calls.append(f"now {q}")
    def start(self, app): self.calls.append(f"start {app.id}")
    def command(self, text): self.calls.append(f"command {text}")
apps = [kp.App("firefox.desktop", "Firefox", "Web browser", ["internet"], None, None),
        kp.App("kawa-calc.desktop", "Calculator", "Sums and conversions", ["math"], "calc", None)]
u = UI(); p = kp.Panel(u)
def typed(text):
    for c in text: p.typed("space" if c == " " else c, c)
if sys.argv[3].startswith("#calc"):
    p.request("calc", kp.Calc(), None)
else:
    p.request("launcher", kp.Launcher(apps), None)
exec(sys.argv[3])
PY
}
case_ "A to Z, always: no most-used-first (no count is kept); equal matches in name order"
eq "$(lp 'print([a.name for a in p.menu.found] if hasattr(p, "menu") else [a.name for a in p.states["menu"].found])')" "['Calculator', 'Firefox']" "no query: A to Z"
# the calculator (kawa-panel's Calc): a panel as the launcher, its own keys
pc() { lp "#calc
def typed(text):
    for c in text: p.key('space' if c == ' ' else c, c)
def ans(q, a):
    m = p.state; m.calc = (q, a); m.pending = None; p.answered(m)
$1"; }
case_ "kawa-calc: the panel's calculator, asked as the launcher is; nothing of a terminal left in it"
stub kawa-menu 'echo "kawa-menu $*" >>"$FAKE_TMP/menu"'; rc 0 kawa-calc; eq "$(cat "$TMP/menu")" "kawa-menu --calc"
has "$(cat "$REPO/bin/kawa-menu")" 'ask "toggle calc"'; has "$(cat "$REPO/configs/home/.local/share/applications/kawa-calc.desktop")" "Exec=@HOME@/.local/bin/kawa-calc"
lacks "$(cat "$REPO/bin/kawa-calc")" "stty"; lacks "$(cat "$REPO/configs/home/.local/share/applications/kawa-calc.desktop")" "kawa-term"
case_ "a sum typed: asked of qalc as it is typed, the line and the answer in their marks, the size never moves"
eq "$(pc 'typed("5 ft to cm"); print([c for c in u.calls if c.startswith("calc")][-1]); s0 = p.size; ans("5 ft to cm", "152.4 cm")
print([m[5] for m in p.marks if m[0] == "answer"], [m[5] for m in p.marks if m[0] == "field"], p.size == s0)')" \
  "$(printf '%s\n' 'calc 5 ft to cm' "['152.4 cm'] ['5 ft to cm'] True")"
case_ "the field mark is the seven fields mark_ draws (an eighth stopped the panel's draw: no frame, no field, found on the 11 Dec sheets)"
eq "$(pc 'typed("5 ft"); print([len(m) for m in p.marks if m[0] == "field"])')" "[7]"
case_ "an answer's figures: all of them while the row holds them (2^64's twenty), past that the power of ten, a unit kept, never a number cut; the panel's qalc asked for every figure"
eq "$(pc 'for a in ("18446744073709551616", "152.4 cm", "AED 440.70", "0xFF", "2/3", "1000000000000000000000000000000000 g", "-2037035976334486086268445688409378161051468393665936250636140449354381299763336706183397376", "0.00000000003333333333"): print(kp.figures(a))')" \
  "$(printf '%s\n' 18446744073709551616 '152.4 cm' 'AED 440.70' 0xFF 2/3 '1E33 g' -2.037035976E90 3.333333333E-11)"
has "$(cat "$REPO/bin/kawa-panel")" '"-s", "exp off"]'
case_ "B4 G1-02/G3-01: a sum qalc cannot work out is no answer — it says the sum again (\"1 / 0\" for 1/0, \"2x\" in its italic marks): the launcher shows no row, the calculator \"none\" in faint, Enter copies nothing; kawa-calc --answer exits 1"
eq "$(pc 'for q, a in (("1/0", "1 / 0"), ("2x", "2\x1b[3mx\x1b[23m"), ("0/0", "0 / 0"), ("2+2", "4"), ("5 ft to cm", "152.4 cm"), ("log(0)", "-infinity")): print(kp.no_answer(q, a))')" \
  "$(printf '%s\n' True True True False False False)"
eq "$(pc 'typed("1/0"); m = p.state; m.none = "1/0"; m.pending = None; p.answered(m); print([m[5:] for m in p.marks if m[0] == "answer"]); p.key("Return"); print([c for c in u.calls if c.startswith("quiet")], kp.Calc.done[:1])')" \
  "$(printf '%s\n' "[('', None, True)]" "[] []")"
eq "$(pc 'typed("1/"); m = p.state; m.none = "1/0"; p.answered(m); print([m[7] for m in p.marks if m[0] == "answer"])')" "[False]" "none only for what is typed now"
has "$(sed -n '/    def calc_line(stream, res):/,/    def calc_end/p' "$REPO/bin/kawa-panel")" 'not no_answer(e, a)' "the panel's qalc: the same test"
rc 1 kawa-calc --answer 1/0; rc 1 kawa-calc --answer 2x; eq "$(kawa-calc --answer 6*7)" 42
case_ "opens clean: no cursor on a row, what it can do in faint until there is a sum; the heading the calculator's icon (§13: no kanji)"
eq "$(pc 'print(p.focus, [h[:2] for h in p.heads], [m[4] for m in p.marks if m[0] == "hint"][:2], [m[3] for m in p.marks if m[0] == "hint"][:2])')" "None [('calc', 'calculator')] ['15% of 2400', '120 usd to aed'] ['equals', 'convert']"
case_ "Enter: the answer copied without a notice (the panel says it), kept below, the line clean, the panel still there"
eq "$(pc 'typed("6*7"); ans("6*7", "42"); p.key("Return"); print(u.calls[-1], p.visible, repr(p.state.query), [(i.name, i.value) for i in p.items], [m[5:] for m in p.marks if m[0] == "answer"], p.focus)')" \
  "quiet 42 True '' [('6*7', '42')] [('42', '42', False)] None"
case_ "Enter before its answer came: asked at once, done when it comes — never the earlier answer"
eq "$(pc 'typed("5 ft"); ans("5 ft", "1.524 m"); u.calc = lambda m: setattr(m, "pending", m.query); typed(" to cm"); p.key("Return"); print(u.calls[-1]); ans("5 ft to cm", "152.4 cm"); print(u.calls[-1], [(i.name, i.value) for i in p.items][0])')" \
  "$(printf '%s\n' 'now 5 ft to cm' "quiet 152.4 cm ('5 ft to cm', '152.4 cm')")"
case_ "the session's sums: the newest first, Down goes to them, Enter copies one and comes back to the line; Up on the line takes the last back; a new panel keeps them, its line clean"
eq "$(pc 'kp.Calc.done = []; typed("1+1"); ans("1+1", "2"); p.key("Return"); typed("2+2"); ans("2+2", "4"); p.key("Return")
print([i.name for i in p.items]); p.key("Down"); print(p.focus); p.key("Return"); print(u.calls[-1], p.focus, p.state.copied); p.key("Down"); p.key("Down"); print(p.focus); p.key("Up"); p.key("Up"); print(p.focus)
p.key("Up"); print(p.state.query); p.key("Escape"); print(p.visible); p.request("calc", kp.Calc(), None); print(repr(p.state.query), [i.name for i in p.items], p.visible)')" \
  "$(printf '%s\n' "['2+2', '1+1']" d0 'quiet 4 None 4' d1 None 2+2 False "'' ['2+2', '1+1'] True")"
case_ "Backspace and Ctrl+U on the line; Ctrl+Q closes it and opens qalc's own prompt in a window of its own; the same sum twice kept once"
eq "$(pc 'typed("2*30"); p.key("BackSpace"); print(p.state.query); p.key("u"); print(repr(p.state.query)); p.key("q"); print(p.visible, u.calls[-1][:44])')" \
  "$(printf '%s\n' '2*3' "''" 'False launch setsid -f -- kawa-term --float --once')"
eq "$(pc 'kp.Calc.done = []; typed("1+1"); ans("1+1", "2"); p.key("Return"); typed("1+1"); ans("1+1", "2"); p.key("Return"); print(len(kp.Calc.done))')" 1
case_ "the launcher: a sum typed is worked out as it is typed (ui.calc, each letter); its answer, once come, the first row — Enter copies it (the notice says so, with it)"
eq "$(lp 'typed("15% of 2400"); print([c for c in u.calls if c.startswith("calc")][-1]); m = p.state; m.calc = (m.query, "360"); p.answered(m)
print(p.items[0].key, p.items[0].name, p.items[0].value, p.focus); p.key("Return"); print(u.calls[-1], p.visible)')" \
  "$(printf '%s\n' 'calc 15% of 2400' 'calc 360 copy calc' 'copy 360 False')"
eq "$(lp 'typed("2+2"); m = p.state; m.calc = ("2+", "3"); p.answered(m); print([i.key for i in p.items])')" "[]" "an answer to what was typed before: not shown"
case_ "bug 6 (the answer's row flickered as each key was typed): while the new text's answer is worked out (asked: calc_ask marks it pending) the last answer stays in its row, the list never jumps; it changes in place when the new one comes, and goes at once when the text is no sum"
eq "$(lp 'typed("12*3"); m = p.state; m.calc = ("12*3", "36"); p.answered(m)
u.calc = lambda m: setattr(m, "pending", m.query)    # (as calc_ask: a sum asked is pending)
typed("4"); print(p.items[0].key, p.items[0].name, p.focus)
m.calc = ("12*34", "408"); m.pending = None; p.answered(m); print(p.items[0].key, p.items[0].name, p.focus)
u.calc = lambda m: setattr(m, "pending", None)       # (no sum: nothing asked)
typed(" apples"); print([i.key for i in p.items if i.key == "calc"])')" \
  "$(printf '%s\n' 'calc 36 calc' 'calc 408 calc' '[]')"
has "$(sed -n '/    def calc_ask(m):/,/qc\["next"\] = (m, q)/p' "$REPO/bin/kawa-panel")" "m.pending = q" "calc_ask marks what it asks"
has "$(sed -n '/    def calc_line(stream, res):/,/    def calc_end/p' "$REPO/bin/kawa-panel")" "elif m.pending == q:" "an answer that is none: the last one goes"
case_ "bug 6, the rest (seen frame by frame 1 Nov: typing \"5 ft to cm\" the row ran through 1524 kg*m, 5 B*t*ft, …s*c — a half-typed word is another unit to qalc): a sum is asked once the typing settles (SETTLE ms without a key), never mid-word; Enter while the row still shows an earlier text's answer copies THIS text's, once it comes — never the earlier one"
eq "$(lp 'typed("5 ft"); m = p.state; m.calc = ("5 ft", "1.524 m"); p.answered(m)
u.calc = lambda m: setattr(m, "pending", m.query)
typed(" to cm"); print(p.items[0].name); p.key("Return"); print(u.calls[-1], p.visible)')" \
  "$(printf '%s\n' '1.524 m' 'copy-of 5 ft to cm False')"
eq "$(lp 'typed("5 ft"); m = p.state; m.calc = ("5 ft", "1.524 m"); m.pending = None; p.answered(m); p.key("Return"); print(u.calls[-1])')" "copy 1.524 m" "its own answer shown: copied as it is"
src=$(sed -n '/    def calc_ask(m):/,/    def calc_start():/p' "$REPO/bin/kawa-panel")
has "$src" 'qc["settle"] = GLib.timeout_add(SETTLE, settled, m, q)' "asked when the typing settles"
has "$(sed -n '/^    SETTLE = /p' "$REPO/bin/kawa-panel")" "SETTLE = 250"
has "$(sed -n '/    def calc_line(stream, res):/,/    def calc_end/p' "$REPO/bin/kawa-panel")" 'panel.ui.copy_answer(figures(money(a)))' "Enter's answer copied when it comes"
setup; argv notify-send; rm -f "$TMP/clip"
src=$(sed -n '/        def copy_answer(self, text):/,/^$/p' "$REPO/bin/kawa-panel" | python3 -c 'import sys, re; t = sys.stdin.read(); print(re.search(r"\"bash\", \"-c\", (.*?), \"_\", text\]", t, re.S).group(1))')
script=$(python3 -c 'import ast, sys; print("".join(ast.literal_eval("(" + sys.argv[1] + ")")))' "$src")
bash -c "$script" _ 360; eq "$(cat "$TMP/clip" 2>/dev/null)" 360 "the answer on the clipboard"; called notify-send "copied 360"
case_ "the launcher: an entry picked (a click or Enter) starts it; text that finds nothing runs as a command"
eq "$(lp 'typed("fire"); print([i.name for i in p.items]); p.key("Return"); print(u.calls[-1], p.visible)')" "$(printf '%s\n' "['firefox']" 'start firefox.desktop False')"
eq "$(lp 'typed("math"); print([i.name for i in p.items])')" "['calculator']" "found by its keywords (the family's rows: names in small letters)"
eq "$(lp 'typed("htop -d 5"); print([i.key for i in p.items]); p.key("Return"); print(u.calls[-1], p.visible)')" "$(printf '%s\n' '[]' 'command htop -d 5 False')"
lacks "$(cat "$REPO/bin/kawa-menu")" "fuzzel" "kawa-menu --launcher asks the panel, nothing else"
has "$(cat "$REPO/bin/kawa-menu")" "toggle launcher"
case_ "B4 G1-01: the launcher hangs by its top, so the line you type on never moves as the list shrinks: its window anchored when what is open is the launcher (an open launcher is mode \"menu\", what \"launcher\": the anchor read the mode and never held)"
eq "$(lp 'print(p.mode, p.what)')" "menu launcher"
src=$(sed -n '/    def make_window():/,/        area.set_size_request/p' "$REPO/bin/kawa-panel")
has "$src" 'if panel.what == "launcher":'; lacks "$src" 'panel.mode == "launcher"'
eq "$(lp 'print(len(p.items), p.size[1] == kp.launch_h(len(p.items)), kp.launch_h(kp.LAUNCH_ROWS))')" "2 True 237" "hung where its eight rows are centred: the frame 237 tall (the well you type in 32 and its 12 of air, S249; 16 of pad, S252), its window the frame (S232: nothing round it), y 422 to 659 on 1080, as dwl centres it, the odd row under it"
has "$src" 'full = launch_h(LAUNCH_ROWS)  '; lacks "$src" 'SHADOW'; has "$src" '(mon.get_geometry().height - full + 1) // 2'
case_ "misuse is 2"
rc 2 kawa-calc --frob
case_ "without qalc: said, exit 1"
hide qalc; out=$(kawa-calc --answer 1+1 2>&1); eq "$?" 1; has "$out" "qalc is missing"

done_
