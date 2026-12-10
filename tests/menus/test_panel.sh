#!/usr/bin/env bash
# tests/menus/test_panel.sh — kawa-panel, quick settings (a plain menu), the sound panel and the
# brightness slider on screen. Its window needs a screen, so what is tested is everything but
# the drawing (which the real one is measured for in the kit: placement 8 px under the bar
# and from the edge, the 8 × 24 grid of docs/design-system.md §3): the layout (quick settings in
# the family, v9-spec 4: two pages of rows 24 apart in groups 8 further — the two levels as pips,
# the switches, the way to the rest —, the frame's box, which is the window: S232, the windows' frame, nothing round it), each
# row's sign, name and state for each state line, the keys
# (the arrows walk the rows, ← → set a meter, Tab goes round) and the mouse, what each choice
# runs (a switch in place, an opener closes the panel and goes), the meters (quick settings',
# the sound panel's and the slider's segments: the level a click, a drag or the wheel means,
# one level at a time), opening and closing (its key, Esc, a click outside — and the click on
# the bar's cat that made that click outside), the bar's cat lit while open, the theme's
# colours, the pid file and its key, and the one light (§5): the pointer moves the cursor in
# every panel and menu (look(): what each item is drawn with — the pointer adds nothing of its
# own — and only the items that changed redrawn). Then the two other panels (--sound,
# --brightness): their layouts, what each choice runs, one panel at a time, each its own marker
# and poke on every way in and out, the pointer's enter and leave, and every open starting
# afresh (no cursor, nothing hot, no drag remembered). The menus' own grid (a heading's air,
# rows, keys, the calendar's days), their whole-cell width and the chosen one's dot. The module
# is loaded with a stand-in for gi (it is imported only to draw).
. "$(dirname "$0")/../lib/harness.sh"
command -v python3 >/dev/null || { echo "test_panel: skipped — needs python3"; exit 0; }
sandbox
config .config/fedokawaii

P=$TMP/panel; mkdir -p "$P/gi/repository"
cat >"$P/gi/__init__.py" <<'EOF'
def require_version(*a): pass
EOF
cat >"$P/gi/repository/__init__.py" <<'EOF'
class _Any:
    def __init__(self, *a, **k): pass
    def __call__(self, *a, **k): return _Any()
    def __getattr__(self, n): return _Any()
Gtk = Gdk = Gio = GLib = GLibUnix = GtkLayerShell = Pango = PangoCairo = _Any()
EOF
# py CODE — CODE run with kp (the module) and a fresh panel `p` on a stand-in ui `u`
# (u.calls: what it was asked; u.t: the clock), its output printed
py() {
  python3 -I - "$REPO/bin/kawa-panel" "$P" "$1" <<'EOF'
import importlib.machinery, importlib.util, json, sys
sys.dont_write_bytecode = True
sys.path.insert(0, sys.argv[2])
loader = importlib.machinery.SourceFileLoader("kawa_panel", sys.argv[1])
spec = importlib.util.spec_from_loader("kawa_panel", loader)
kp = importlib.util.module_from_spec(spec); loader.exec_module(kp)
class UI:
    def __init__(self): self.calls, self.t, self.pending, self.drawn, self.at, self.cid = [], 100.0, [], [], None, None; self.pushed = []; self.timers = []
    def clicked(self): return self.at
    def click(self): return self.cid             # the bar's last press, fresh (its id), or None
    def push(self, name, line): self.pushed.append((name, line))
    def now(self): return self.t
    def redraw(self, *items): self.calls.append("redraw"); self.drawn.append([i.key for i in items] or "all")
    def show(self): self.calls.append("show")
    def hide(self): self.calls.append("hide")
    def light(self, mode, on): self.calls.append(f"light {mode} {'on' if on else 'off'}")
    def run(self, argv, done): self.calls.append("run " + " ".join(argv)); self.pending.append(done)
    def launch(self, argv): self.calls.append("launch " + " ".join(argv))
    def later(self, ms, fn): self.calls.append(f"later {ms}"); self.timers.append(fn)
    def answer(self, out="", rc=0):            # the oldest run comes back
        self.pending.pop(0)(rc, out)
STATE = ("theme\tdark\nbrightness\t70%\nnight\ton\nvrr\tfull screen\nwallpaper\tmishima-mist\nsound\t62%\n"
         "nettype\twifi\nnetwork\tHome Net 5G\nbluetooth\ton\ndevices\tnone\ndrives\tKINGSTON 58G\n"
         "backup\t3 days ago\ndnd\toff\n")
BT_OFF = STATE.replace("bluetooth\ton", "bluetooth\toff")                       # (the adapter switched off)
NO_BT = STATE.replace("bluetooth\ton\n", "").replace("devices\tnone\n", "")     # (no adapter)
u = UI(); p = kp.Panel(u)
# (the owner's machine: an MSI board's ALC1220 behind the Ryzen's HD audio controller, an RX
# 9060 XT's HDMI to an LG ULTRAGEAR — kawa-quick --state sound's lines as it prints them)
RYZEN = "Ryzen HD Audio Controller"
SOUND = ("sound\t62%\nmuted\toff\nmic\ton\n"
         f"output\t62\t1\t{RYZEN} Analog Stereo\tLine Out\tALC1220 Analog\t{RYZEN}\tAnalog Stereo\talsa\n"
         "output\t73\t0\tNavi 48 HDMI/DP Audio Controller Digital Stereo (HDMI)\tHDMI / DisplayPort\tLG ULTRAGEAR\t"
         "Navi 48 HDMI/DP Audio Controller\tDigital Stereo (HDMI)\talsa\n"
         f"input\t67\t1\t{RYZEN} Analog Stereo\tRear Microphone\tALC1220 Analog\t{RYZEN}\tAnalog Stereo\talsa\n"
         f"input\t90\t0\t{RYZEN} Analog Stereo\tFront Microphone\tALC1220 Analog\t{RYZEN}\tAnalog Stereo\talsa\n")
def fresh(state=STATE):                        # (a panel as it starts: quick settings' first page)
    global u, p
    kp.MORE[0] = False; u = UI(); p = kp.Panel(u); p.refresh(); u.answer(state); u.calls.clear()
def opened(mode, state):                       # the panel open in mode, its state read
    fresh(); p.request(mode); u.answer(state); u.calls.clear(); u.drawn.clear()
def paged(state=STATE):                        # quick settings open on its second page (its row "more" done), its state read
    opened("quick", state); p.activate("more"); u.calls.clear(); u.drawn.clear()
def row(key, state=STATE):                     # a row of quick settings, on the page that holds it (None: on neither)
    fresh(state)
    if p.item(key) is None: paged(state)
    return p.item(key)
def mid(key):                                  # the middle of an item's place
    it = p.item(key); return it.x + it.w // 2, it.y + it.h // 2
def seg(key, j):                               # (the sound panel's, the slider's) the middle column of a meter's j-th pip (0: the first)
    it = p.item(key)                           # (an instrument: on its meter's row)
    return p.slider_x(it) + j * kp.PIP_PITCH + 1, it.y + kp.ROW + 8 if it.big else it.y + it.h // 2
def pip(key, k):                               # (quick settings') the point on a level's k-th pip of twelve (0: the first), its middle column: the level there (k + 1) * 100 // 12
    it = p.item(key); return p.slider_x(it) + k * kp.PIP_PITCH + 1, it.y + it.h // 2
def air(key):                                  # a point in the air under an item: between two rows, two groups, or in the pad
    it = p.item(key); return it.x + it.w // 2, it.y + it.h + 1
exec(sys.argv[3])
EOF
}

# ── the layout ─────────────────────────────────────────────────────────────────────────
# (quick settings in the family, v9-spec 4: a first page — the two levels, the network and the switches, the way
# to the rest — and a second: what the first no longer lists. BT_OFF: the adapter off; NO_BT: no adapter)
P1_ALL="brightness sound network bluetooth night dnd more"
P1_NO_BT="brightness sound network night dnd more"
P2_ALL="more theme saver wallpaper devices drives backup screenoff"
P2_NO_DEV="more theme saver wallpaper drives backup screenoff"
case_ "the items, in order: the two levels (brightness, sound), then the network, bluetooth with an adapter, the night light and quiet, then the way to the rest (more) — three groups, a row a thing"
eq "$(py 'fresh(); print(" ".join(i.key for i in p.items))')" "$P1_ALL"
eq "$(py 'fresh(NO_BT); print(" ".join(i.key for i in p.items))')" "$P1_NO_BT" "no adapter: no bluetooth row"
eq "$(py 'fresh(NO_BT + "devices\tnone\n"); print(" ".join(i.key for i in p.items))')" "$P1_NO_BT" "no adapter, a stray devices line: it draws nothing"
eq "$(py 'fresh(BT_OFF); print(" ".join(i.key for i in p.items))')" "$P1_ALL" "an adapter that is off: its row stays, to switch it on"
eq "$(py 'fresh(); print("".join(i.kind[0] for i in p.items))')" "mmrrrrr" "two levels, five rows"
eq "$(py 'fresh(NO_BT); print("".join(i.kind[0] for i in p.items))')" "mmrrrr" "two levels, four rows"
eq "$(py 'fresh(); print([i.row for i in p.items] == list(range(len(p.items))))')" True "a row a thing: the arrows walk the numbers"
eq "$(py 'print(*[[[r[0] for r in g] for g in kp.quick_groups(kp.parse_state(st))] for st in (STATE, NO_BT)])')" \
  "[['brightness', 'sound'], ['network', 'bluetooth', 'night', 'dnd'], ['more']] [['brightness', 'sound'], ['network', 'night', 'dnd'], ['more']]" "quick_groups: the three groups, each row (key, kind, sign, name, the rest)"
eq "$(py 'print({len(r) for st in (STATE, NO_BT) for g in kp.quick_groups(kp.parse_state(st)) + kp.more_groups(kp.parse_state(st)) for r in g})')" "{5}"
eq "$(py 'fresh(""); i = p.item("network"); print(len(p.items), i.name, i.glyph, i.value, i.absent, repr(p.item("brightness").value), p.size)')" "6 network sign_globe_bar offline True '' (256, 199)" \
  "a state with nothing in it (kawa-quick failed at the first read): the rows as they would be, no adapter, offline"
eq "$(py 'u = UI(); p = kp.Panel(u); print(len(p.items), p.size, p.item("night").seal, [p.item(k).on for k in ("night", "network", "dnd")])')" "6 (256, 199) False [False, False, False]" \
  "before any read: the same rows, nothing on, drawn at once; the read redraws them"
eq "$(py 'fresh(); p.request(); u.drawn.clear(); u.answer(STATE); print(u.drawn, p.item("night").on)')" "['all'] True"
case_ "the second page (more): the way back first, then what the first no longer lists, in quick_rows' sections — screen (theme, screensaver, wallpaper), connect (devices while bluetooth is on, drives, backup), power (screen off); share sound and the lights once kawa-quick reports them"
eq "$(py 'paged(); print(" ".join(i.key for i in p.items))')" "$P2_ALL"
eq "$(py 'paged(BT_OFF); print(" ".join(i.key for i in p.items))')" "$P2_NO_DEV" "bluetooth off: no devices row"
eq "$(py 'paged(NO_BT); print(" ".join(i.key for i in p.items))')" "$P2_NO_DEV" "no adapter: none either"
eq "$(py 'paged(STATE + "rgb\ton\nsharesound\toff\n"); print(" ".join(i.key for i in p.items))')" "more theme saver wallpaper sharesound devices drives backup rgb screenoff" "share sound a group of its own after the screen's, the lights the first of the power group"
eq "$(py 'print([[r[0] for r in g] for g in kp.more_groups(kp.parse_state(STATE))])')" "[['more'], ['theme', 'saver', 'wallpaper'], ['devices', 'drives', 'backup'], ['screenoff']]" "more_groups: a section whose rows are all on the first page or have keys of their own (capture) is no group"
eq "$(py 'paged(); print({i.kind for i in p.items}, [i.row for i in p.items] == list(range(len(p.items))), p.items[0].name, p.items[0].glyph)')" "{'row'} True back sign_undo_bar" "rows all; the first the way back, under the same key"
case_ "more turns the page and back in the same panel (no close, no new window): the cursor gone, the whole panel drawn again; a state read keeps the page; every open starts on the first"
eq "$(py 'opened("quick", STATE); p.focus = "more"; p.key("Return"); print(kp.MORE[0], p.items[0].name, p.focus, p.visible, u.calls, u.drawn)')" "True back None True ['redraw'] ['all']"
eq "$(py 'paged(); p.focus = "more"; p.key("Return"); print(kp.MORE[0], " ".join(i.key for i in p.items), p.size, p.focus, p.visible, u.calls)')" "False $P1_ALL (256, 223) None True ['redraw']" "back: the first page as it was"
eq "$(py 'paged(); p.refresh(); u.answer(BT_OFF); print(kp.MORE[0], " ".join(i.key for i in p.items))')" "True $P2_NO_DEV" "a state read on the second page: still the second, its rows as the machine says"
eq "$(py 'paged(); p.activate("saver"); u.answer(); u.answer(STATE + "saver\t15 min\n"); print(kp.MORE[0], p.item("saver").seal)')" "True True" "a switch done there: the page stays"
eq "$(py 'paged(); p.key("Escape"); u.t += 1; p.request(); print(kp.MORE[0], p.items[0].key, p.size)')" "False brightness (256, 223)" "closed on the second page, opened again: the first"
eq "$(py 'paged(); p.request("sound"); u.t += 1; p.request(); print(kp.MORE[0], p.items[0].key)')" "False brightness" "another panel between: the same"
eq "$(py 'opened("quick", STATE); p.press(*mid("more")); print(kp.MORE[0], p.hot, p.focus)')" "True backup backup" "a click on it: the page turns under the pointer — what stands there now is hot, the cursor on it"
case_ "quick_rows (it feeds the second page): the rows after the levels in their sections, each section (its label, its rows), each row (key, picture, name, value, on, seal, keys) — screen five, connect five (three without an adapter, four with it off), capture three, power two; sound and the lights once kawa-quick reports them"
eq "$(py 'out = []
for st in (STATE, STATE.replace("bluetooth\ton","bluetooth\toff"), STATE.replace("bluetooth\ton\n","").replace("devices\tnone\n","")):
    g = kp.quick_rows(kp.parse_state(st)); out.append(([len(x) for _, x in g], {len(r) for _, x in g for r in x}))
print(out)')" "[([5, 5, 3, 2], {7}), ([5, 4, 3, 2], {7}), ([5, 3, 3, 2], {7})]"
eq "$(py 'g = kp.quick_rows(kp.parse_state(STATE)); print([l for l, _ in g], [[r[0] for r in x] for _, x in g])')" \
  "['screen', 'connect', 'capture', 'power'] [['theme', 'night', 'dnd', 'saver', 'wallpaper'], ['network', 'bluetooth', 'devices', 'drives', 'backup'], ['screenshot', 'record', 'ocr'], ['screenoff', 'power']]"
case_ "parse_state and percent: KEY<TAB>VALUE a line, a line without a tab skipped, a value keeps its own tabs, the last of a key stands; 70% is 70, anything else (no DDC/CI, muted, no output) is no level"
eq "$(py 'print(kp.parse_state("theme\tdark\nnoise\nwallpaper\ta b\tc\nnight\toff\nnight\ton\n\n"))')" "{'theme': 'dark', 'wallpaper': 'a b\tc', 'night': 'on'}"
eq "$(py 'print([kp.percent(v) for v in ("70%", "100%", "0%", "no DDC/CI", "muted", "no output", "", "7x%", "%")])')" "[70, 100, 0, None, None, None, None, None, None]"
case_ "S60.4: a number is ASCII digits (str.isdigit takes \"²\", int() refuses it: on the FIFO that ended its reader)"
eq "$(py 'print([kp.digits(v) for v in ("50", "0050", "", "²", "٣", "5²")], kp.percent("²%"), kp.percent("٣%"))')" "[True, True, False, False, False, False] None None"
eq "$(py 'print([kp.menu_request(t) for t in ("x\n²\nrow\n", "x\n2\n--width\n²\n")])')" "[None, None]"
eq "$(py 'print(kp.parse_sound("output\t²\t1\ta\tb\tc\td\te\tf\nsound\t40%\n")["outputs"])')" "[]"
case_ "no function lost (S167.4): every row quick_rows knows is on the first page, on the second, or is one of the four with a key of its own — screenshot, record, read text, power (Print, Super+Shift+R, Super+Shift+X, Super+Shift+E, in keybinds.txt); the second page holds exactly the rest, in quick_rows' order; only more is on both"
eq "$(py 'out = []
for st in (STATE, BT_OFF, NO_BT, STATE + "rgb\ton\nsharesound\toff\nrecord\ton\n"):
    rows = [r[0] for _, g in kp.quick_rows(kp.parse_state(st)) for r in g]
    fresh(st); a = [i.key for i in p.items]; paged(st); b = [i.key for i in p.items]
    own = [k for k in rows if k not in a + b]
    out.append((own == ["screenshot", "record", "ocr", "power"], sorted(set(a) & set(b)), b[1:] == [k for k in rows if k not in a + own], sorted(set(a) - set(rows)), sorted(set(b) - set(rows))))
print(len(out), all(o == out[0] for o in out), out[0])')" "4 True (True, ['more'], True, ['brightness', 'more', 'sound'], ['more'])"
eq "$(py 'print(*[r[6] for _, g in kp.quick_rows(kp.parse_state(STATE)) for r in g if r[0] in ("screenshot", "record", "ocr", "power")])')" "Print Super+Shift+R Super+Shift+X Super+Shift+E"
for k in Print Super+Shift+R Super+Shift+X Super+Shift+E Super+Shift+W Super+W; do   # (the theme's and the wallpaper's too: rows of the second page)
  grep -q "^$k " "$REPO/configs/home/.config/fedokawaii/keybinds.txt" && _ok || _no "$k is no key of keybinds.txt"
done
eq "$(py 'print(*sorted({r[6] for _, g in kp.quick_rows(kp.parse_state(STATE)) for r in g if len(r[6]) > 1}))')" "Print Super+Shift+E Super+Shift+R Super+Shift+W Super+Shift+X Super+W" "(every chord quick_rows names: looked up above)"
case_ "the grid (v9-spec 4, S171): every row 214 × 21 from x 21 (its band: to the box's width less 21), 24 apart, a group 8 further; 20 px of paper inside the hairline above the first row and under the last, as at its sides (the windows' frame, S232: no rods, no mount); no heading, no label, no rule — the pointer on x 29, a sign on x 45, the label from x 61, the controls' end on x 215"
eq "$(py 'fresh(); print(" ".join(f"{i.key}:{i.x},{i.y},{i.w},{i.h}" for i in p.items))')" \
  "brightness:21,21,214,21 sound:21,45,214,21 network:21,77,214,21 bluetooth:21,101,214,21 night:21,125,214,21 dnd:21,149,214,21 more:21,181,214,21"
eq "$(py 'fresh(NO_BT); print(" ".join(f"{i.key}:{i.x},{i.y},{i.w},{i.h}" for i in p.items))')" \
  "brightness:21,21,214,21 sound:21,45,214,21 network:21,77,214,21 night:21,101,214,21 dnd:21,125,214,21 more:21,157,214,21" "no adapter: the rows under it a row up"
eq "$(py 'paged(); print(" ".join(f"{i.key}:{i.x},{i.y},{i.w},{i.h}" for i in p.items))')" \
  "more:21,21,214,21 theme:21,53,214,21 saver:21,77,214,21 wallpaper:21,101,214,21 devices:21,133,214,21 drives:21,157,214,21 backup:21,181,214,21 screenoff:21,213,214,21" "the second page: the same grid"
eq "$(py 'paged(NO_BT); print(" ".join(f"{i.key}:{i.y}" for i in p.items))')" "more:21 theme:53 saver:77 wallpaper:101 drives:133 backup:157 screenoff:189"
eq "$(py 'paged(STATE + "rgb\ton\nsharesound\toff\n"); print(" ".join(f"{i.key}:{i.y}" for i in p.items))')" "more:21 theme:53 saver:77 wallpaper:101 sharesound:133 devices:165 drives:189 backup:213 rgb:245 screenoff:269" "five groups"
eq "$(py 'fresh(); a = {(i.x, i.w, i.h, i.fam) for i in p.items}; paged(); print(a, {(i.x, i.w, i.h, i.fam) for i in p.items})')" "{(21, 214, 21, True)} {(21, 214, 21, True)}" "every row alike but its y, the levels too"
eq "$(py 'fresh(); ys = [i.y for i in p.items]; a = [b - a for a, b in zip(ys, ys[1:])]; paged(); ys = [i.y for i in p.items]; print(a, [b - a for a, b in zip(ys, ys[1:])])')" "[24, 32, 24, 24, 24, 32] [32, 24, 24, 32, 24, 24, 32]" "a row 24; a group starts 8 further down"
eq "$(py 'print(kp.FAM_W, kp.FAM_X, kp.FAM_PAD, kp.FAM_H, kp.FAM_GROUP, kp.FAM_BAND_W, kp.FAM_X + kp.FAM_BAND_W == kp.FAM_W - 21, kp.FAM_POINTER, kp.FAM_SIGN, kp.FAM_LABEL, kp.FAM_END, kp.FAM_W - kp.FAM_END)')" "256 21 20 21 8 214 True 29 45 61 215 41" \
  "the box 256; the band from x 21, 214 wide: 20 beyond the hairline either side; 20 of pad; a row 21 tall; groups 8 apart; the pointer 8, the sign 24, the label 40 in the band, the controls' end 20 before its right end"
eq "$(py 'print((kp.FAM_H - 9) // 2, kp.FAM_H - 9 - (kp.FAM_H - 9) // 2, kp.ROW - kp.FAM_H)')" "6 6 3" "a row: 6 px, the 9 px label, 6 px; 3 px of air to the next"
eq "$(py 'fresh(); a = (p.head, p.heads, p.rules, p.nones, p.marks, p.view); paged(); print(*a, a == (p.head, p.heads, p.rules, p.nones, p.marks, p.view))')" "(21, 21) [] [] [] [] None True" "no heading, no label, no rule: nothing is drawn but the items"
case_ "one pixel, one item: no two places overlap — a click means one thing — and each lies inside the box: 21 px from its left, its right and its foot (the hairline and 20 of paper), on both pages, with and without the adapter"
eq "$(py 'out = []
for st in (STATE, BT_OFF, NO_BT):
    for page in (fresh, paged):
        page(st); its = sorted(p.items, key=lambda i: i.y); w, h = p.size
        out.append((all(a.y + a.h <= b.y for a, b in zip(its, its[1:])), min(i.x for i in p.items), w - max(i.x + i.w for i in p.items), h - max(i.y + i.h for i in p.items)))
print(set(out), len(out))')" "{(True, 21, 21, 21)} 6"
case_ "the size: the family's box, 256 wide, as tall as its rows — the hairline and 20 of paper above and under (21 each, S232: the windows' frame, no rods), a row every 24 (the last 21), 8 more between two groups: the first page 21 + 7 × 24 + 2 × 8 − 3 + 21 = 223 (199 without an adapter), the second 21 + 8 × 24 + 3 × 8 − 3 + 21 = 255 (231 without the devices row)"
eq "$(py 'fresh(); print(*p.size)')" "256 223"
eq "$(py 'fresh(BT_OFF); print(*p.size)')" "256 223"
eq "$(py 'fresh(NO_BT); print(*p.size)')" "256 199"
eq "$(py 'paged(); print(*p.size)')" "256 255"
eq "$(py 'paged(BT_OFF); print(*p.size)')" "256 231"
eq "$(py 'paged(NO_BT); print(*p.size)')" "256 231"
eq "$(py 'out = []
for st in (STATE, BT_OFF, NO_BT, STATE + "rgb\ton\nsharesound\toff\n"):
    for page, groups in ((fresh, kp.quick_groups), (paged, kp.more_groups)):
        page(st); g = groups(kp.parse_state(st)); n = sum(len(x) for x in g)
        out.append(n == len(p.items) and p.size == (kp.FAM_W, kp.FAM_TOP + n * kp.ROW + (len(g) - 1) * kp.FAM_GROUP - (kp.ROW - kp.FAM_H) + kp.FAM_FOOT))
print(out)')" "[True, True, True, True, True, True, True, True]" "the height is the sum of its parts and nothing else: the pad, a row each, the groups' air, the pad"
eq "$(py 'print(kp.INNER, kp.INNER // kp.CELL, kp.INNER % kp.CELL, kp.INNER + 2 * (kp.PAD_X + kp.BORDER), kp.BORDER, kp.HAIR, kp.PAD_X, kp.PAD_Y)')" "376 47 0 434 1 1 28 20" "the sound panel's: 47 whole cells of content, 2 × 28 of pad at the sides (20 of paper past a row's band of 8), 20 above and under, 2 × 1 of hairline"
eq "$(py 'out = []
fresh(); out.append(p.size[0])
opened("sound", SOUND); out.append(p.size[0])
fresh(); p.request("launcher", kp.Launcher([]), None); out.append(p.size[0])
print(out)')" "[256, 434, 256]" "quick settings and the launcher the family's width; the sound panel 434"
case_ "the window is the frame's box and nothing round it (S232: the windows' frame — no shadow column, no rows under it, no air before it) — and never trimmed to its ink"
eq "$(py 'fresh(); print(*p.win, p.dy, p.win == p.size, p.size)')" "256 223 0 True (256, 223)"
eq "$(py 'fresh(); print(p.win == p.size, p.rules); paged(); print(p.win == p.size, p.rules); opened("sound", SOUND); print(p.win == p.size, p.rules); opened("brightness", "brightness\t70%\n"); print(p.win == p.size, p.rules)')" "$(printf 'True []\nTrue []\nTrue []\nTrue []')"
eq "$(py 'print(hasattr(kp, "SHADOW_R"), hasattr(kp, "SHADOW_B"), hasattr(kp, "MOUNT_T"), hasattr(kp, "ROD_W"), hasattr(kp, "KANAGU"), hasattr(kp.Panel(UI()), "ox"), hasattr(kp.Panel(UI()), "rods"))')" "False False False False False False False" "nothing of the old floating frame is left: no shadow, mount, rods or brass in the module, no air (ox, oy) in the panel"
case_ "an open panel follows its rows: a state read that takes a row away (the adapter gone: no bluetooth row; on the second page, bluetooth off: no devices row) gives it the smaller box and window — the drawing resizes its window to match; the page turned: that page's"
eq "$(py 'fresh(); p.request(); print(p.size, p.win); u.answer(NO_BT); print(p.size, p.win)')" \
  "$(printf '%s\n' "(256, 223) (256, 223)" "(256, 199) (256, 199)")"
eq "$(py 'paged(); print(p.size, p.win); p.refresh(); u.answer(BT_OFF); print(p.size, p.win); p.activate("more"); print(p.size, p.win)')" \
  "$(printf '%s\n' "(256, 255) (256, 255)" "(256, 231) (256, 231)" "(256, 223) (256, 223)")"
case_ "notices are as wide as the sound panel: one column under the bar's right end (mako's width= is the sound panel's 434)"
has "$(cat "$REPO/configs/home/.config/mako/config")" "width=$(py 'opened("sound", SOUND); print(p.size[0])')"
case_ "the levels (v9-spec 4): a sign, its name, twelve pips 3 × 9, 5 apart — their run from x 157, its last pip's ink on the controls' end (x 215) —, no picture, no number; muted: its pips in the muted ink, the level kept; no level: its words alone"
eq "$(py 'fresh(); print(" ".join(f"{i.key}:{i.glyph}:{i.name}:{i.value}:{i.muted}:{i.big}:{i.icon}:{p.slider_x(i)}" for i in p.items if i.kind == "meter"))')" \
  "brightness:sign_brightness_bar:brightness:70%:False:False:None:157 sound:sign_sound_bar:sound:62%:False:False:None:157"
eq "$(py 'fresh(); print(kp.PIPS, kp.PIP_W, kp.PIP_H, kp.PIP_PITCH, [p.slider_x(i) + (kp.PIPS - 1) * kp.PIP_PITCH + kp.PIP_W == kp.FAM_END for i in p.items if i.kind == "meter"])')" "12 3 9 5 [True, True]" "the last pip's ink ends on the controls' end"
eq "$(py 'fresh(); print(max(kp.FAM_LABEL + kp.px_of(i.name) for i in p.items if i.kind == "meter") + kp.CELL <= 157 - kp.PIP_PITCH)')" True "the longest name (brightness), a cell of air and the pips' own air before them: clear of the run"
eq "$(py 'fresh(STATE + "muted\ton\n"); print(p.item("sound").value, p.item("sound").muted, p.item("brightness").muted)')" "62% True False" "muted, as kawa-quick --state says it: its level kept; the brightness does not follow"
eq "$(py 'fresh(STATE + "muted\ton\n"); p.set_level("sound", 40); print(p.states["quick"]["muted"], p.item("sound").muted)')" "off False" "a level set unmutes here too"
eq "$(py 'fresh(STATE.replace("70%", "no DDC/CI").replace("62%", "no output")); print(p.item("brightness").value, "|", p.item("sound").value, "|", [kp.percent(i.value) for i in p.items if i.kind == "meter"])')" "no DDC/CI | no output | [None, None]" "no level: the words"
case_ "the instruments' pictures (the sound panel's and the brightness slider's: §4, S87): the fūrin's arcs grow with the sound, faint while muted; the lantern unlit at 0, its flame lit at any level, a halo past 70; both still (S225.18: no flicker, no sway, nothing redrawn on a clock); both 24 × 24; the meter's forty segments from under the name's first letter to the row's right inset"
eq "$(py 'out = []
for v in (0, 1, 33, 34, 66, 67, 100):
    px = kp.furin_px(v); out.append(sum(1 for q in px if q[2] == "muted") // 2)
print(*out)')" "0 6 6 14 14 24 24" "its sound arcs (both sides' pixels, a side counted) grow with the level: none, one, two, three"
eq "$(py 'sw = lambda v, m=False: sorted({q[0] for q in kp.furin_px(v, m) if q[1] == 21})
print(sw(0), sw(50), sw(100), sw(100, True))')" "[10, 11, 12, 13] [10, 11, 12, 13] [10, 11, 12, 13] [10, 11, 12, 13]" "its strip hangs straight down from the lip at every level, muted too"
eq "$(py 'g = lambda v: next(k[1] for x, y, k, _ in kp.lantern_px(v) if (x, y) == (8, 12))
flame = lambda v: sum(1 for x, y, k, _ in kp.lantern_px(v) if y in (11, 12, 13) and k == ("glow", 1))
halo = lambda v: sum(1 for q in kp.lantern_px(v) if q[2] == "flame")
print(g(0), g(30) < g(60) < g(100), flame(0), flame(1), halo(70), halo(100) > 0)')" "0.0 True 0 3 0 True" "the lantern: unlit at 0, its flame lit at any level, a halo only past 70"
eq "$(py 'import inspect; print(list(inspect.signature(kp.lantern_px).parameters), list(inspect.signature(kp.furin_px).parameters), hasattr(kp, "PIC_MS"), hasattr(kp, "FLICKER"))')" "['level'] ['level', 'muted'] False False" "still: a picture is the level's (and mute's) alone — no clock, no pose, nothing to pose them with"
eq "$(grep -c 'timeout_add(PIC\|posed' "$REPO/bin/kawa-panel")" 0 "no timer redraws a picture while the panel is idle"
eq "$(py 'print({(x, y) for x, y, *_ in kp.lantern_px(100) + kp.furin_px(100, False)} <= {(x, y) for x in range(24) for y in range(24)}, kp.LEVEL_PIC)')" "True 24" "both pictures 24 × 24"
eq "$(py 'out = []
for mode, st in (("sound", SOUND), ("brightness", "brightness\t70%\n")):
    opened(mode, st); m = p.item(mode); out.append((m.icon, m.big, p.slider_x(m) + (kp.BIG_SEGS - 1) * kp.CELL + kp.SEG_W == m.x + m.w - kp.RIGHT_IN, p.slider_x(m) == m.x + kp.WORD_X))
print(out)')" "[('@furin', True, True, True), ('@lantern', True, True, True)]" "the last segment's ink on the right inset, the first under the words"
eq "$(py 'opened("sound", SOUND.replace("62%", "no output")); a = (p.item("sound").icon, p.item("sound").value); opened("brightness", "brightness\tno DDC/CI\n"); print(*a, "|", p.item("brightness").icon, p.item("brightness").value)')" "@furin no output | @lantern no DDC/CI" "no level: the words, the picture at rest"
case_ "the one face (art/face.txt, Sumi Face at its 12 px): FACE is the characters it draws and the space; NARROW the advances that are not a column's 8, as SumiFace.ttf has them (fontTools); every sign of the bar's set is in the font and in SIGNS; what the face lacks is set in a span of Sumi UI at its own 14 px, an icon of Sumi Icons in one of its, the face's own as they are"
eq "$(py 'import logging, os; logging.disable(logging.WARNING)
from fontTools.ttLib import TTFont
repo = os.path.dirname(os.path.dirname(sys.argv[1]))
font = TTFont(repo + "/configs/home/.local/share/fonts/SumiFace.ttf"); cmap = font.getBestCmap(); upem = font["head"].unitsPerEm
drawn = {l[1] for l in open(repo + "/art/face.txt", encoding="utf-8") if l.startswith("@") and len(l.rstrip("\n")) == 2}
adv = {c: font["hmtx"][cmap[ord(c)]][0] * kp.LINE / upem for c in kp.FACE if ord(c) in cmap}
print(kp.FACE == drawn | {" "}, len(drawn), sorted(c for c in kp.FACE if ord(c) not in cmap), kp.NARROW == {c: a for c, a in adv.items() if a != kp.COL}, {adv[c] for c in kp.FACE - set(kp.NARROW)} == {kp.COL}, "".join(sorted(kp.NARROW)), [kp.NARROW[c] for c in sorted(kp.NARROW)])
ic = kp.icons(); signs = [n for n in ic if n.startswith("sign_") and n.endswith("_bar")]
print(len(signs) > 20, sorted(n for n in signs if ord(ic[n]) not in cmap or ord(ic[n]) not in kp.SIGNS), font["name"].getDebugName(1))')" \
  "$(printf '%s\n' "True 83 [] True True !\"'(),.:° [2, 4, 2, 4, 4, 3, 2, 2, 5]" "True [] Sumi Face")" "83 characters and the space, every one in the font; the nine narrow ones their own width and 1; the letters, the digits and the space a column"
eq "$(py 'print(ascii(kp.face_runs("dwl · foot")), "|", kp.face_runs("a<b & c"), "|", ascii(kp.face_runs("\U000fe053 x \U000fef05")), "|", ascii(kp.face_runs("写真")), "|", repr(kp.face_runs("")))')" \
  "'dwl <span font_desc=\"Sumi UI, Noto Kufi Arabic 14px\">\\xb7</span> foot' | a&lt;b &amp; c | '<span font_desc=\"Sumi Icons 14px\">\\U000fe053</span> x \\U000fef05' | '<span font_desc=\"Sumi UI, Noto Kufi Arabic 14px\">\\u5199\\u771f</span>' | ''" \
  "a middle dot, a kanji: Sumi UI's; markup's own signs escaped; an icon (private use, not a sign of the face): Sumi Icons'; a sign of the face as it is"
has "$(cat "$REPO/bin/kawa-panel")" 'font = Pango.FontDescription.from_string("Sumi Face")'; has "$(cat "$REPO/bin/kawa-panel")" 'font.set_absolute_size(LINE * Pango.SCALE)'
has "$(cat "$REPO/bin/kawa-panel")" 'if all(c in FACE or ord(c) in SIGNS for c in s):'; has "$(cat "$REPO/bin/kawa-panel")" 'lay.set_markup(face_runs(s), -1)'
case_ "the grid's own constants (the sound panel's, the slider's and the menus'; the family's are above)"
eq "$(py 'print(kp.CELL, kp.ROW, kp.COL, kp.LINE, kp.UI_COL, kp.UI_LINE, kp.HEAD_H, kp.SECTION, kp.KEY_H, kp.METER_GAP, kp.GAP, kp.BIG_H, kp.BIG_SEGS, kp.PIC_W, kp.WORD_X, kp.BAND_OUT, kp.RIGHT_IN, hasattr(kp, "SEAL_W"), hasattr(kp, "GROUP"))')" "8 24 8 12 7 14 32 24 24 0 8 48 40 32 50 8 8 False False" "a cell 8, a row 24; the face's column 8 and its em 12, Sumi UI's 7 and 14 (what the face lacks); a heading 32, 24 of air above one that is not first, keys 24, rows touching; an instrument two rows, forty segments; the cursor's band 8 px past the row either side, a row's right inset a cell"
eq "$(py 'print(kp.SWITCH_W, kp.SWITCH_H, kp.KNOB, kp.FAM_END - kp.SWITCH_W)')" "18 9 5 197" "a switch: 18 × 9 from x 197, its knob 5 × 5"

# ── the rows' signs and words ───────────────────────────────────────────────────────────
t() { py "i = row('$2'${1:+, $1}); print(i.glyph, '|', i.name, '|', i.value, '|', i.seal, '|', i.accel, '|', 'lit' if i.on else 'quiet')"; }
case_ "each row: its sign, its name, how it stands — a switch's state its seal (True on, False off; None: no switch, its words say it) and a word only where it says more; its own letter, pressed on its page; the theme is a mood, never on"
eq "$(t '' theme)" "sign_theme_bar | theme | dark | None |  | quiet"
eq "$(t 'STATE.replace("theme\tdark","theme\tlight")' theme)" "sign_theme_bar | theme | light | None |  | quiet" "light: its word"
eq "$(t '' night)" "sign_night_bar | night light |  | True | n | lit"
eq "$(t 'STATE.replace("night\ton","night\toff")' night)" "sign_night_bar | night light |  | False | n | quiet"
eq "$(t 'STATE.replace("night\ton","night\t3500K")' night)" "sign_night_bar | night light |  | True | n | lit" "on at a warmth: the switch alone (its warmth is the wheel's)"
eq "$(t '' saver)" "sign_saver_bar | screensaver |  | False | s | quiet" "(no saver line: off)"
eq "$(t 'STATE + "saver\t15 min\n"' saver)" "sign_saver_bar | screensaver | 15 min | True | s | lit"
eq "$(t 'STATE + "saver\toff\n"' saver)" "sign_saver_bar | screensaver |  | False | s | quiet"
case_ "the network row follows the kind of link: wi-fi (its own sign, its name wi-fi) with the network's name, else network (the globe) — wired, or offline in the faint ink; it opens the network's menu"
n() { py "i = row('network'${1:+, $1}); print(i.glyph, '|', i.name, '|', i.value, '|', i.absent, '|', repr(i.accel))"; }
eq "$(n)" "sign_wifi_bar | wi-fi | Home Net 5G | False | ''"
eq "$(n 'STATE.replace("nettype\twifi","nettype\tethernet").replace("Home Net 5G","wired")')" "sign_globe_bar | network | wired | False | ''"
eq "$(n 'STATE.replace("nettype\twifi","nettype\toffline").replace("Home Net 5G","offline")')" "sign_globe_bar | network | offline | True | ''"
eq "$(py 'print(row("network").seal is not None)')" True "wi-fi is a switch (v9-spec 4), the network's name ending 8 px left of it"
case_ "bluetooth, quiet (do not disturb), devices, drives, backup: bluetooth and quiet switches with their signs; the others their words"
eq "$(t '' bluetooth)" "sign_bluetooth_bar | bluetooth |  | True | b | lit"
eq "$(t 'BT_OFF' bluetooth)" "sign_bluetooth_bar | bluetooth |  | False | b | quiet"
eq "$(t '' devices)" "sign_devices_bar | devices | none | None | v | quiet"
eq "$(t 'STATE.replace("devices\tnone","devices\tWH-1000XM5")' devices)" "sign_devices_bar | devices | WH-1000XM5 | None | v | quiet"
eq "$(t '' drives)" "sign_drives_bar | drives | KINGSTON 58G | None | r | quiet"
eq "$(t 'STATE.replace("KINGSTON 58G","none")' drives)" "sign_drives_bar | drives | none | None | r | quiet"
eq "$(t '' backup)" "sign_backup_bar | backup | 3 days ago | None | u | quiet"
eq "$(t 'STATE.replace("3 days ago","never")' backup)" "sign_backup_bar | backup | never | None | u | quiet"
eq "$(t 'STATE.replace("backup\t3 days ago\n","")' backup)" "sign_backup_bar | backup | not set up | None | u | quiet" "(no backup line: not set up)"
eq "$(t '' dnd)" "sign_quiet_bar | quiet |  | False | d | quiet"
eq "$(t 'STATE.replace("dnd\toff","dnd\ton")' dnd)" "sign_quiet_bar | quiet |  | True | d | lit"
eq "$(t '' wallpaper)" "sign_wallpaper_bar | wallpaper | mishima-mist | None |  | quiet"
eq "$(t '' screenoff)" "sign_screenoff_bar | screen off |  | None | o | quiet"
eq "$(t '' more)" " | more |  | None |  | quiet"
eq "$(py 'fresh(); a = p.item("more").more; paged(); print(a, p.item("more").more, [i.key for i in p.items if i.more])')" "True False []" "more: the way on (its small arrow); back: its sign"
case_ "a state that is nothing there says so in the faint ink (§5: absent) — the row's flag, on either page; a level never"
eq "$(py 'out = []
for st, k in ((STATE, "devices"), (STATE.replace("KINGSTON 58G","none"), "drives"), (STATE.replace("3 days ago","never"), "backup"), (STATE.replace("Home Net 5G", "offline"), "network"), (STATE, "drives"), (STATE, "backup"), (STATE, "network"), (STATE.replace("70%", "none"), "brightness")):
    out.append(row(k, st).absent)
print(*out)')" "True True True True False False False False"
has "$(cat "$REPO/bin/kawa-panel")" 'ink = lk["label"] if focused else "faint" if it.absent and it.kind != "meter" else "text"'
case_ "a menu with no rows (a dialog, a password's field): its words start where its keys and field do; with rows, or a failure's mark, on the name column"
eq "$(py 'print([q[0] for q in kp.layout_menu(kp.Menu(["note\tthe disk is nearly full", "key\t\tgo on", "key\t\tnot now"])).marks])')" "['lead']"
eq "$(py 'print([q[0] for q in kp.layout_menu(kp.Menu([], title="report.pdf · password", prompt="")).marks][:1])')" "['lead']"
eq "$(py 'print([q[0] for q in kp.layout_menu(kp.Menu([], title="!\twrong password", prompt="")).marks][:1])')" "['note']" "(a wrong password: its mark in the icon column)"
eq "$(py 'print([q[0] for q in kp.layout_menu(kp.Menu(["note\tpick one", "row\tI\tfive"])).marks])')" "['note']"
case_ "a row's own letter does it from anywhere on its page (the owner, 18:49): all different over both pages, none the cursor's h j k l; the rows without one: the network, more and back, and the two with a chord of their own (theme, wallpaper)"
RGB_SHARE='STATE + "rgb\ton\nsharesound\toff\n"'
eq "$(py "fresh($RGB_SHARE); ks = [i.accel for i in p.items if i.accel]; a = [i.key for i in p.items if i.kind == 'row' and not i.accel]; paged($RGB_SHARE); ks += [i.accel for i in p.items if i.accel]; print(sorted(ks), len(ks) == len(set(ks)), set(ks) & set('hjkl'), a, [i.key for i in p.items if not i.accel])")" "['a', 'b', 'd', 'g', 'n', 'o', 'r', 's', 'u', 'v'] True set() ['network', 'more'] ['more', 'theme', 'wallpaper']"
eq "$(py "fresh($RGB_SHARE); print(sorted(i.accel for i in p.items if i.accel))")" "['b', 'd', 'n']" "the first page's"
eq "$(py "fresh($RGB_SHARE); seen = []; p.activate = seen.append; p.key('g'); p.key('n'); p.key('b'); p.key('s'); print(seen)")" "['night', 'bluetooth']" "a letter of the other page's rows: nothing"
eq "$(py "paged($RGB_SHARE); seen = []; p.activate = seen.append; p.key('g'); p.key('n'); p.key('s'); p.key('a'); print(seen)")" "['rgb', 'saver', 'sharesound']"
eq "$(py "fresh(); seen = []; p.activate = seen.append; p.key('j'); p.key('l'); print(seen)")" "[]" "(h j k l still move the cursor)"
eq "$(py "fresh($RGB_SHARE); seen = []; p.activate = seen.append; p.key('n', '', True); p.key('b', '', True); print(seen)")" "[]" "with Ctrl, Alt or Super held: no row's key"
case_ "share sound: its own group and row on the second page once kawa-quick reports it, its own menu; its switch on while it shares, what it shares as the value"
eq "$(t 'STATE + "sharesound\toff\n"' sharesound)" "sign_share_bar | share sound |  | False | a | quiet"
eq "$(t 'STATE + "sharesound\tdesktop\n"' sharesound)" "sign_share_bar | share sound | desktop | True | a | lit"
eq "$(py 'print(row("sharesound"))')" "None" "not reported: no row"
eq "$(py 'g = kp.quick_rows(kp.parse_state(STATE + "sharesound\toff\n")); print([l for l, _ in g])')" "['screen', 'sound', 'connect', 'capture', 'power']"
eq "$(py 'paged(STATE + "sharesound\toff\n"); p.press(*mid("sharesound")); print(u.calls[-1], p.visible)')" "launch kawa-quick --do sharesound False"
case_ "held down by the pointer: no band, the ink goes strong, until let go; only that row redrawn"
eq "$(py 'i = kp.Item("k", "row", 0, 0, 10, 10, 0, name="x"); print(kp.look(i, True, False)["fill"], kp.look(i, True, False, True)["fill"], kp.look(i, False, False, True)["fill"])')" "None None None"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); p.press(*mid("night")); a = p.pressed; u.drawn.clear(); p.release(*mid("night")); print(a, p.pressed, u.drawn[0])')" "night None ['night']"
case_ "the lights (the case's fans, the cooler, the keyboard): a switch, its row once kawa-quick reports them, on the second page in the power group, done in place"
eq "$(t 'STATE + "rgb\ton\n"' rgb)" "sign_lights_bar | lights |  | True | g | lit"
eq "$(t 'STATE + "rgb\toff\n"' rgb)" "sign_lights_bar | lights |  | False | g | quiet"
eq "$(py 'print(row("rgb"))')" None "not reported: no row"
eq "$(py 'g = dict(kp.quick_rows(kp.parse_state(STATE + "rgb\ton\n"))); print([r[0] for r in g["power"]], [r[0] for r in kp.more_groups(kp.parse_state(STATE + "rgb\ton\n"))[-1]])')" "['rgb', 'screenoff', 'power'] ['rgb', 'screenoff']"
eq "$(py 'paged(STATE + "rgb\ton\n"); p.press(*mid("rgb")); print([c for c in u.calls if c != "redraw"], p.visible, kp.MORE[0])')" "['run kawa-quick --do rgb'] True True"
case_ "no day or weather line: the bar's own, right above the panel"
eq "$(py 'fresh(); print(hasattr(kp, "date_line"), [i.key for i in p.items if i.key in ("date", "day", "weather")])')" "False []" "no day or weather line: the bar shows them, right above"
case_ "every sign a row can wear is one of icons.sh's, a sign of the face's own (0xFEF00–0xFEFFF: drawn in the face at its size, no span of another), and no two rows of a page wear the same"
PICS=$REPO/configs/home/.config/fedokawaii/panel-art.txt
eq "$(py 'ic = kp.icons(); S = [STATE, NO_BT, BT_OFF, STATE.replace("nettype\twifi", "nettype\tethernet"), STATE.replace("nettype\twifi", "nettype\toffline"), STATE.replace("dnd\toff", "dnd\ton") + "muted\ton\n", STATE + "rgb\ton\nsharesound\toff\n"]
names = set()
for st in S:
    for page in (fresh, paged):
        page(st); names |= {i.glyph for i in p.items if i.glyph}
print(sorted(names), sorted(n for n in names if n not in ic or len(ic[n]) != 1 or ord(ic[n]) not in kp.SIGNS), kp.SIGNS)')" \
  "['sign_backup_bar', 'sign_bluetooth_bar', 'sign_brightness_bar', 'sign_devices_bar', 'sign_drives_bar', 'sign_globe_bar', 'sign_lights_bar', 'sign_night_bar', 'sign_quiet_bar', 'sign_saver_bar', 'sign_screenoff_bar', 'sign_share_bar', 'sign_sound_bar', 'sign_theme_bar', 'sign_undo_bar', 'sign_wallpaper_bar', 'sign_wifi_bar'] [] range(1044224, 1044480)"
eq "$(py 'out = []
for st in (STATE, NO_BT):
    fresh(st); signs = [i.glyph for i in p.items if i.glyph]; a = (len(signs), len(set(signs)), [i.key for i in p.items if not i.glyph]); paged(st); b = [i.glyph for i in p.items]; out.append(a + (len(b), len(set(b)), all(b)))
print(out)')" "[(6, 6, ['more'], 8, 8, True), (5, 5, ['more'], 7, 7, True)]" "the first page: every row its own sign but the way on; the second: every row its own"
eq "$(py 'ic = kp.icons(); print(kp.face_runs(ic["sign_wifi_bar"] + " wi-fi") == ic["sign_wifi_bar"] + " wi-fi", all(c in kp.FACE or ord(c) in kp.SIGNS for c in ic["sign_night_bar"] + "night light"))')" "True True" "a sign and its label: the face's own, set as they are"
case_ "every picture the sound panel's rows and headings wear is drawn in panel-art.txt (its level's by code: furin_px)"
eq "$(py 'pics = kp.read_pics("'"$PICS"'"); names = {kp.device_pic(*a) for a in (("out", "x · bluetooth"), ("out", "x · HDMI"), ("out", "analog"), ("in", "rear mic"), ("in", "Yeti"))}
for st in (SOUND, SOUND.replace("muted\toff", "muted\ton").replace("mic\ton", "mic\tmuted"), "sound\tno output\nmuted\toff\nmic\tnone\n"):
    lay = kp.layout_sound(kp.parse_sound(st)); names |= {i.glyph for i in lay.items if i.glyph} | {h[0] for h in lay.heads}
print(len(names) >= 10, sorted(n for n in names if n[1:] not in pics))')" "True []"
case_ "the pictures (panel-art.txt): a row's at most 16 × 16, a seal tile's 40 × 40, a key's at most 12 × 12 in its cap; every row of a picture one width; only the file's inks; the twelve months, the five seals, all there"
eq "$(python3 -I -B - "$PICS" <<'PY'
import re, sys
bad, names = [], {}
cur = None
for line in open(sys.argv[1], encoding="utf-8"):
    line = line.rstrip("\n")
    if line.startswith("@"):
        cur = line[1:].split()[0]
        if cur in names: bad.append(("twice", cur))
        names[cur] = []
    elif not line.strip():
        cur = None
    elif cur is not None:
        names[cur].append(line)
for n, rows in names.items():
    if len({len(r) for r in rows}) != 1: bad.append(("widths", n, sorted({len(r) for r in rows})))
    if set("".join(rows)) - set(".#%+=-*^~oxatmrv"): bad.append(("ink", n))
    w, h = len(rows[0]), len(rows)
    if n.startswith("t-"): limit = (40, 40)
    elif n.startswith("key-"): limit = (12, 12)
    else: limit = (16, 16)
    if w > limit[0] or h > limit[1]: bad.append(("size", n, w, h))
want = [f"month-{m:02d}" for m in range(1, 13)] + ["t-lock", "t-sleep", "t-logout", "t-restart", "t-off", "key-super", "key-shift"]
print(bad, [n for n in want if n not in names])
PY
)" "[] []"
eq "$(py 'pics = kp.read_pics("'"$PICS"'"); print(kp.pic_ink(pics["moon"]), kp.pic_ink(["..", ".#", ".."]), kp.pic_ink(None), kp.pic_ink(["..."]), "seal-on" in pics)')" "(1, 1, 15, 14) (1, 1, 1, 1) None None False" "a picture is centred by its ink (its inked box: x, y, w, h); no hanko seal left (S232: one switch)"
eq "$(py 'print(kp.read_pics("/nonexistent"))')" "{}" "no file: no pictures, and no crash"
for n in $(sed -n 's/^.*[" ]\(@[a-z][a-z0-9-]*\)[" \t].*$/\1/p' "$REPO/bin/kawa-power" "$REPO/bin/kawa-timer" "$REPO/bin/kawa-downloads" | sort -u); do
  grep -q "^${n}\$" "$PICS" && _ok || _no "$n is drawn by nothing"
done
case_ "a state's words fit: the second page's at most 12 columns of the face (96 px), cut at a word, never with an ellipsis; the network's name whole in its row, cut as it is drawn to what its row leaves; every label clear of its control"
eq "$(py 'long = "a drive with a name much too long to sit beside its own row name"
v = row("drives", STATE.replace("KINGSTON 58G", long)).value
print(repr(v), kp.px_of(v) <= 12 * kp.COL, "…" in v)')" "'a drive with' True False" "a name too long: what fits of it, at a word"
eq "$(py 'long = "x" * 20 + " " + "y" * 20 + " " + "z" * 20; out = []
for key, line in (("devices", "devices\t"), ("drives", "drives\t"), ("wallpaper", "wallpaper\t"), ("backup", "backup\t")):
    v = row(key, "".join(l + "\n" for l in STATE.splitlines() if not l.startswith(line)) + line + long + "\n").value
    out.append((key, kp.px_of(v) <= 12 * kp.COL, "…" in v, v == "x" * 12))
print(out)')" "[('devices', True, False, True), ('drives', True, False, True), ('wallpaper', True, False, True), ('backup', True, False, True)]" \
  "every state with a name in it: one word too long loses its last letters"
eq "$(py 'v = row("drives", STATE.replace("KINGSTON 58G", "写真" * 10)).value; print(kp.px_of(v) <= 12 * kp.COL, kp.px_of(v), len(v), "…" in v)')" "True 84 6 False" "wide letters (Sumi UI's) count two of its columns: 14 px each"
eq "$(py 'long = "a network with a name much too long for its row"; print(row("network", STATE.replace("Home Net 5G", long)).value == long)')" True "the network's name: whole in the row"
has "$(cat "$REPO/bin/kawa-panel")" 'width=right - FAM_LABEL - px_of(it.name) - CELL)' "… drawn in what the row leaves: from a cell after its label to its control (a switch: 8 px left of it), cut at a word"
eq "$(py 'out = []
for st in (STATE, STATE + "rgb\ton\nsharesound\toff\n"):
    for page in (fresh, paged):
        page(st); out += [kp.FAM_LABEL + kp.px_of(i.name) + kp.CELL <= (kp.FAM_END - kp.SWITCH_W if i.seal is not None else kp.FAM_END) for i in p.items if i.kind == "row"]
fresh(); names = [i.name for i in p.items]; paged(); names += [i.name for i in p.items]
print(set(out), max(names, key=kp.px_of), kp.px_of(max(names, key=kp.px_of)))')" "{True} night light 88" "the label from x 61, a cell of air: before its switch (from x 197), or the controls' end"
eq "$(py 'raw = {r[0]: r[3] for _, g in kp.quick_rows(kp.parse_state(STATE)) for r in g}; paged(); print(all(i.value == raw[i.key] for i in p.items if i.key != "more"), len(p.items) - 1)')" "True 7" "the usual states are shown whole, as the machine says them"
case_ "the icons by name, from icons.sh (none hard-coded): the launcher's and the level display's own, all there"
eq "$(py 'i = kp.icons(); need = ["kakejiku_small", "calc", "window"] + [f"bri_{n}" for n in range(5)] + [f"vol_{n}" for n in range(5)] + ["vol_mute"]; print(len(i) > 40, sorted(k for k in need if k not in i))')" "True []"

# ── opening and closing ───────────────────────────────────────────────────────────────
case_ "its key opens it: it shows, the bar's cat lights, the state is read"
eq "$(py 'fresh(); p.request(); print(", ".join(u.calls))')" "show, light quick on, run kawa-quick --state"
case_ "its key again closes it, the cat dark again"
eq "$(py 'fresh(); p.request(); u.calls.clear(); u.t += 0.6; p.request(); print(", ".join(u.calls), p.visible)')" "hide, light quick off False"
case_ "its key pressed fast (every 30 ms; dwl repeats no held key that opens it): every press counts — open after an odd number, closed after an even one"
eq "$(py 'fresh(); out = []
for i in range(7): p.request(); out.append(p.visible); u.t += 0.03
print(out)')" "[True, False, True, False, True, False, True]"
lacks "$(cat "$REPO/bin/kawa-panel")" "REPEAT"
case_ "a click is never a held key: clicks 120 ms apart each open or close it"
eq "$(py 'fresh(); out = []
for i in range(6): u.cid = f"c{i}"; p.request(); out.append(p.visible); u.t += 0.12
print(out)')" "[True, False, True, False, True, False]"
case_ "another menu's key or the launcher (close): closed as chosen — its key then opens it at once"
eq "$(py 'fresh(); p.request(); u.calls.clear(); p.close("chosen"); u.t += 0.1; p.request(); print(p.visible)')" True
has "$(cat "$REPO/bin/kawa-panel")" 'elif f == ["close"]:'
case_ "its signals through GLibUnix.signal_add (GLib.unix_signal_add is deprecated: a warning in kawa-panel.log at every start)"
lacks "$(cat "$REPO/bin/kawa-panel")" "GLib.unix_signal_add"; has "$(cat "$REPO/bin/kawa-panel")" 'gi.require_version("GLibUnix", "2.0")'
eq "$(grep -c 'GLibUnix.signal_add(GLib.PRIORITY_DEFAULT, ' "$REPO/bin/kawa-panel")" 1
case_ "the bar's cat: lit by a marker of its own (a dropdown's is kawa-drop.open), poked with SIGRTMIN+15"
eq "$(py 'import os; print(os.path.basename(kp.MARK))')" kawa-panel.open
eq "$(py 'print(kp.POKE["quick"], kp.poke_sigs("quick"), kp.poke_sigs("menu kawa-quick"))')" "15 [15] [12]" "the cat's alone: the mode tile (+12) is lit by its own dropdown, do not disturb's"
case_ "its help says what it is and names its meters; the code treats neither level apart from the other"
lacks "$(cat "$REPO/bin/kawa-panel")" 'it.key != "sound"'
has "$(python3 -I "$REPO/bin/kawa-panel" --help)" "Quick settings is a menu with presence" "its help says what it is"
has "$(python3 -I "$REPO/bin/kawa-panel" --help)" "brightness and sound" "…and names its meters"
case_ "Esc closes it"
eq "$(py 'fresh(); p.request(); u.calls.clear(); p.key("Escape"); print(", ".join(u.calls))')" "hide, light quick off"
case_ "a click outside closes it; when that click was on its own button, the request it makes is that close"
eq "$(py 'fresh(); u.cid = "c1"; p.request(); u.cid = "c2"; p.close("lost"); u.t += 0.01; p.request(); print(p.visible, p.lost)')" "False None"
eq "$(py 'fresh(); u.cid = "c1"; p.request(); u.cid = "c2"; p.close("lost"); p.request(); u.t += 0.1; u.cid = "c3"; p.request(); print(p.visible)')" True \
  "the next click opens it, however soon (no time window)"
eq "$(py 'fresh(); u.cid = "c1"; p.request(); p.close("lost"); u.t += 0.1; u.cid = "c4"; p.request(); print(p.visible)')" True \
  "closed by a click elsewhere (not on the bar: no new press): its button opens it at once"
eq "$(py 'fresh(); p.request(); p.close("lost"); u.t += 0.1; p.request(); print(p.visible)')" True "… and its key"
eq "$(py 'fresh(); u.cid = "c1"; p.request(); u.cid = "c2"; p.close("lost"); p.request("sound"); print(p.mode, p.visible)')" "sound True" \
  "the click outside was on another panel's button: that one opens"
eq "$(py 'fresh(); p.request(); p.close("chosen"); u.t += 0.1; p.request(); print(p.visible)')" True "closed otherwise: its key opens it at once"
case_ "a fast clicker: 40 clicks on a button, in every order the compositor can give them (the click outside reaching the panel before or after the click's own request, or none: not open yet) — open after an odd count, closed after an even one; lit exactly while on screen"
for what in quick sound menu launcher; do
  eq "$(py 'import random
WHAT = "'"$what"'"
random.seed(7); bad = []
for run in range(25):
    fresh(); lit = set()
    u.light = lambda w, on: lit.add(w) if on else lit.discard(w)
    replies = []
    for i in range(40):
        u.cid = f"r{run}c{i}"; u.t += random.choice((0.03, 0.08, 0.12, 0.2))
        if p.visible and random.random() < 0.6:
            p.close("lost")                       # (dwl took the keyboard: the press on the bar)
        if WHAT == "menu":
            p.request("menu kawa-calendar", kp.Menu(["a", "b"], drop=True), lambda rc, t: replies.append(rc))
        elif WHAT == "launcher":                  # (the scroll, Super+Space: kawa-menu --launcher, "toggle launcher")
            p.request("launcher", kp.Launcher([]), None)
        else:
            p.request(WHAT)
        on = {p.what} if p.visible else set()
        if lit != on: bad.append((run, i, sorted(lit), p.visible))
    if p.visible != (40 % 2 == 1): bad.append((run, "end", p.visible))
print(bad or "ok")')" ok "$what"
done
case_ "the launcher (the scroll, Super+Space): in the middle of the screen, its own marker and poke; its key again closes it; pressed fast, every press counts"
eq "$(py 'fresh(); p.request("launcher", kp.Launcher([]), None); print(p.visible, p.what, p.mode, p.place, ", ".join(u.calls[:2]))')" \
  "True launcher menu ('centre', 0, None) show, light launcher on"
eq "$(py 'fresh(); out = []
for i in range(7): p.request("launcher", kp.Launcher([]), None); out.append(p.visible); u.t += 0.03
print(out)')" "[True, False, True, False, True, False, True]"
eq "$(py 'import os; print(os.path.basename(kp.MARKS["launcher"]), kp.POKE["launcher"])')" "kawa-launcher.open 20" "lit by its marker, the scroll's module poked with SIGRTMIN+20"
eq "$(py 'fresh(); p.request("launcher", kp.Launcher([]), None); print(p.heads, p.size, p.win, p.rules)')" "[] (256, 93) (256, 93) []" "no heading; in the family (v9-spec 4): as tall as what it finds, one row at least: 21 + the search inset (21) and its rule (1) + 8 + a row (21) + 21 = 93, the window the box"
eq "$(py 'fresh(); u.cid = "c1"; p.request("launcher", kp.Launcher([]), None); u.cid = "c2"; p.close("lost"); u.t += 0.01; p.request("launcher", kp.Launcher([]), None); print(p.visible)')" False \
  "the scroll clicked while it is open: that click closed it — its own call does not reopen it"
eq "$(py 'fresh(); u.cid = "c1"; p.request("launcher", kp.Launcher([]), None); u.cid = "c2"; p.close("lost"); p.request("launcher", kp.Launcher([]), None); u.t += 0.1; u.cid = "c3"; p.request("launcher", kp.Launcher([]), None); print(p.visible)')" True \
  "the next click opens it, however soon"
eq "$(py 'fresh(); p.request(); p.request("launcher", kp.Launcher([]), None); print(p.what, "light quick off" in u.calls)')" "launcher True" "over quick settings: they close, it opens"
eq "$(py 'fresh(); p.request("launcher", kp.Launcher([]), None); r = []; p.request("menu kawa-calendar", kp.Menu(["a"], drop=True), lambda rc, t: r.append(rc)); print(p.what, "light launcher off" in u.calls, r)')" \
  "menu kawa-calendar True []" "a dropdown asked for while it is open: the dropdown in its place, the scroll dark"
case_ "a menu opens keyboard-first: the cursor on its first choice (or --select's); the pointer moves that one cursor, it stays where the pointer left it"
eq "$(py 'fresh(); p.request("menu x", kp.Menu(["a", "b", "c"]), lambda rc, t: 0); print(p.focus)')" 0
eq "$(py 'fresh(); p.request("menu x", kp.Menu(["a", "b", "c"], select=2), lambda rc, t: 0); print(p.focus)')" 2
eq "$(py 'fresh(); p.request("menu x", kp.Menu(["a", "b", "c"]), lambda rc, t: 0); it = p.item("2"); p.enter(it.x + 2, it.y + 2); a = p.focus; p.leave(); print(a, p.focus, p.hot)')" "2 2 None"
eq "$(py 'fresh(); r = []; p.request("menu x", kp.Menu(["a", "b"]), lambda rc, t: r.append(t)); p.key("Return"); print(r)')" "['a']" "Enter at once takes the first"
case_ "--stay (the calendar's months): a key answers and the menu stays; the next page in place (no close, no new window); a click meanwhile is done on it; nothing asked: closed after a second"
eq "$(py 'fresh(); r = []; M = lambda: kp.Menu(["cell\t1", "key\t<\tprevious", "key\t>\tnext"], drop=True, index=True, stay=True, select=2)
p.request("menu kawa-calendar", M(), lambda rc, t: r.append(t)); u.calls.clear()
p.activate("2"); p.activate("2"); print(r, p.visible, p.queued)
p.request("menu kawa-calendar", M(), lambda rc, t: r.append(t)); print(r, p.visible, p.focus, "show" in u.calls, "hide" in u.calls)
p.request("menu kawa-calendar", M(), lambda rc, t: r.append(t)); p.activate("1"); u.timers[-1](); print(p.visible)')" "$(printf '%s\n' "['2'] True ['2']" "['2', '2'] True 2 False False" False)"
eq "$(py 'fresh(); r = []; p.request("menu kawa-calendar", kp.Menu(["a", "key\t<\tprevious"], index=True, stay=True), lambda rc, t: r.append(t)); p.activate("0"); print(r, p.visible)')" "['0'] False" "a choice (not a key): chosen and closed"
eq "$(py 'fresh(); n = []; u.cid = "c1"; p.request("menu kawa-calendar", kp.Menu(["a"], drop=True), lambda rc, t: n.append(("1st", rc)))
u.cid = "c2"; p.request("menu kawa-calendar", kp.Menu(["a"], drop=True), lambda rc, t: n.append(("2nd", rc))); print(n, p.visible)')" \
  "[('2nd', 1), ('1st', 1)] False" "a menu's button again: both callers dismissed at once, the menu gone"
eq "$(py 'fresh(); n = []; p.request("menu kawa-calendar", kp.Menu(["a"], drop=True), lambda rc, t: n.append(rc))
p.request("menu kawa-weather", kp.Menu(["b"], drop=True), lambda rc, t: n.append(rc)); print(n, p.what, p.visible)')" \
  "[1] menu kawa-weather True" "another script's menu takes its place"
case_ "a meter dragged: every step pushed to the bar's module at once (volume, brightness), before its level is sent"
eq "$(py 'opened("quick", STATE); u.pushed.clear(); p.set_level("sound", 40); p.set_level("sound", 45); p.set_level("brightness", 30); print(u.pushed)')" \
  "[('volume', 'volume 40 0'), ('volume', 'volume 45 0'), ('brightness', '30')]"
case_ "the push itself: a line into each live module's link (kawa-bar.NAME.PID → its fifo), none waiting"
R4=$TMP/push; mkdir -p "$R4"; mkfifo "$R4/kawa-bar.wake.$$"; ln -s "kawa-bar.wake.$$" "$R4/kawa-bar.volume.$$"; exec 6<>"$R4/kawa-bar.wake.$$"
ln -s "kawa-bar.wake.999999999" "$R4/kawa-bar.volume.999999999"
XDG_RUNTIME_DIR=$R4 py 'kp.bar_push("volume", "volume 33 0"); kp.bar_push("brightness", "50")'
read -r -t 1 -u 6 l; eq "$l" "volume 33 0"; read -r -t 0.2 -u 6 l && _no "another line: $l" || _ok
exec 6<&-
case_ "closing what is closed does nothing"
eq "$(py 'fresh(); p.close("lost"); print(u.calls, p.lost)')" "[] None"

# ── doing ─────────────────────────────────────────────────────────────────────────────
case_ "a switch (bluetooth, night light, quiet on the first page; theme, the screensaver on the second): done in place, the panel open on its page, the state read after"
for k in bluetooth night dnd; do
  eq "$(py "opened('quick', STATE); p.activate('$k'); u.answer(); print(', '.join(u.calls), p.visible, kp.MORE[0])")" \
    "run kawa-quick --do $k, run kawa-quick --state True False" "$k"
done
for k in theme saver; do
  eq "$(py "paged(); p.activate('$k'); u.answer(); print(', '.join(u.calls), p.visible, kp.MORE[0])")" \
    "run kawa-quick --do $k, run kawa-quick --state True True" "$k"
done
case_ "Enter on a switch does the same, the cursor staying on its row; the row then shows what the machine says (quiet: on, its switch's knob right)"
for k in bluetooth night dnd; do
  eq "$(py "opened('quick', STATE); p.focus = '$k'; p.key('Return'); u.answer(); u.answer(STATE); print(', '.join(c for c in u.calls if c != 'redraw'), p.visible, p.focus)")" \
    "run kawa-quick --do $k, run kawa-quick --state True $k" "$k"
done
for k in theme saver; do
  eq "$(py "paged(); p.focus = '$k'; p.key('Return'); u.answer(); u.answer(STATE); print(', '.join(c for c in u.calls if c != 'redraw'), p.visible, p.focus)")" \
    "run kawa-quick --do $k, run kawa-quick --state True $k" "$k (the second page)"
done
eq "$(py 'opened("quick", STATE); p.focus = "dnd"; p.key("Return"); u.answer(); u.answer(STATE.replace("dnd\toff", "dnd\ton")); i = p.item("dnd"); print(i.seal, i.on, p.focus, p.visible)')" "True True dnd True"
case_ "the others (the network; on the second page devices, drives, backup, wallpaper, screen off): the panel closes, then their own menu or window"
eq "$(py "opened('quick', STATE); p.activate('network'); print(', '.join(u.calls))")" "hide, light quick off, launch kawa-quick --do network" network
for k in devices drives backup wallpaper screenoff; do
  eq "$(py "paged(); p.activate('$k'); print(', '.join(u.calls))")" \
    "hide, light quick off, launch kawa-quick --do $k" "$k"
done
case_ "Enter on one of them: the same — the panel closed, the cursor gone with it"
eq "$(py "opened('quick', STATE); p.focus = 'network'; p.key('Return'); print(', '.join(u.calls), p.visible, p.focus)")" "hide, light quick off, launch kawa-quick --do network False None" network
for k in devices drives backup wallpaper screenoff; do
  eq "$(py "paged(); p.focus = '$k'; p.key('Return'); print(', '.join(u.calls), p.visible, p.focus)")" \
    "hide, light quick off, launch kawa-quick --do $k False None" "$k"
done
case_ "Enter on the sound meter: the sound panel (outputs, inputs) in its place; on brightness: nothing more"
eq "$(py 'fresh(); p.request(); u.calls.clear(); p.focus = "sound"; p.key("Return"); print(", ".join(u.calls)); print(p.mode, p.visible, p.focus)')" \
  "$(printf '%s\n' "hide, light quick off, show, light sound on, run kawa-quick --state sound" "sound True None")"
eq "$(py 'fresh(); p.request(); u.calls.clear(); p.focus = "brightness"; p.key("Return"); print(u.calls)')" "[]"
case_ "Enter, Space and the keypad's Enter do what a click on the item does: a switch in place, an opener closes the panel and goes"
for key in Return space KP_Enter; do
  eq "$(py "fresh(); p.request(); u.answer(STATE); u.calls.clear(); p.focus = 'night'; p.key('$key'); u.answer(); print(', '.join(u.calls), p.visible)")" \
    "run kawa-quick --do night, run kawa-quick --state True" "$key on a switch"
  eq "$(py "fresh(); p.request(); u.calls.clear(); p.focus = 'network'; p.key('$key'); print(', '.join(u.calls), p.visible)")" \
    "hide, light quick off, launch kawa-quick --do network False" "$key on an opener"
done
case_ "no row is dead and none does both: the switches and the openers divide the rows of both pages between them (more turns the page), whatever the state; listed with no row: the four with keys of their own; the meters are the two METERS"
eq "$(py 'dead = []; keys = set()
for st in (STATE, BT_OFF, NO_BT, STATE + "rgb\ton\nsharesound\toff\n"):
    for page in (fresh, paged):
        page(st); rows = [i.key for i in p.items if i.kind == "row" and i.key != "more"]; keys |= set(rows)
        dead += [k for k in rows if k not in kp.SWITCHES + kp.OPENERS]
fresh(); print(dead, sorted(set(kp.SWITCHES) & set(kp.OPENERS)), sorted(set(kp.SWITCHES + kp.OPENERS) - keys), [i.key for i in p.items if i.kind == "meter"] == list(kp.METERS))')" \
  "[] [] ['ocr', 'power', 'record', 'screenshot'] True" "no row without something to do, none in both lists; the meters are METERS, in order"
case_ "what a row runs is something kawa-quick --do knows: a branch in its act() for each key the panel sends (the wheel's warmer and cooler, the meters' volume and brightness too)"
for k in $(py 'print(*kp.SWITCHES, *kp.OPENERS, *[k for pair in kp.WHEELED.values() for k in pair], "volume", "brightness")'); do
  [[ $k == rgb ]] && ! grep -q 'kawa-rgb' "$REPO/bin/kawa-quick" && continue   # (lane-hardware's: its state key and its action, on that branch)
  [[ $k == sharesound ]] && ! grep -q 'kawa-sharesound' "$REPO/bin/kawa-quick" && continue   # (lane-browser's)
  grep -qE "^[[:space:]]+([a-z|]+\|)?$k(\|[a-z|]+)?\)" "$REPO/bin/kawa-quick" && _ok || _no "kawa-quick has no branch for --do $k"
done

# ── the keys ──────────────────────────────────────────────────────────────────────────
nav() { py "fresh(); p.focus = '$1'; [p.key(k) for k in '$2'.split()]; print(p.focus)"; }
nav2() { py "paged(); p.focus = '$1'; [p.key(k) for k in '$2'.split()]; print(p.focus)"; }   # (on the second page)
case_ "arrows (and h j k l) walk the rows in their order: Down (j) to the next, Up (k) to the one before — the levels first, over the air between the groups — and the ends stay: nothing above the first, nothing under the last; on the second page the same"
eq "$(nav brightness 'Down')" sound; eq "$(nav brightness 'j')" sound "(j is Down)"; eq "$(nav sound 'Up')" brightness; eq "$(nav sound 'k')" brightness "(k is Up)"
eq "$(nav sound 'Down')" network "from the levels into the next group"; eq "$(nav network 'Up')" sound "…and back"
eq "$(nav dnd 'Down')" more "over the air between the groups"; eq "$(nav more 'Up')" dnd; eq "$(nav network 'Down')" bluetooth "bluetooth is walked with an adapter"; eq "$(nav bluetooth 'Down')" night; eq "$(nav night 'Down')" dnd
eq "$(nav brightness 'Up')" brightness "nothing above the first"; eq "$(nav more 'Down')" more "nothing under the last"
eq "$(py 'fresh(NO_BT); p.focus = "network"; p.key("Down"); a = p.focus; p.key("Up"); print(a, p.focus)')" "night network" "no adapter: the night light follows the network"
eq "$(nav2 more 'Down')" theme "the second page: from the way back into the first group"; eq "$(nav2 wallpaper 'Down')" devices; eq "$(nav2 devices 'Up')" wallpaper; eq "$(nav2 more 'Up')" more; eq "$(nav2 screenoff 'Down')" screenoff
for page in fresh paged; do
  eq "$(py "$page(); p.focus = p.items[0].key; seen = [p.focus]
for _ in range(len(p.items) - 1): p.key('Down'); seen.append(p.focus)
for _ in range(len(p.items) - 1): p.key('Up'); seen.append(p.focus)
keys = [i.key for i in p.items]; n = len(keys)
print(seen[:n] == keys, seen[n:] == keys[-2::-1], len(set(seen)))")" "True True $([[ $page == fresh ]] && echo 7 || echo 8)" "every row reached by the arrows alone: down the whole list in order, and back up ($page)"
done
case_ "← → (h l) on a row: nothing — the cursor stays, nothing is done or sent, the panel stays open (a row has no other side)"
for k in night network bluetooth more; do
  eq "$(py "fresh(); p.request(); u.calls.clear(); p.focus = '$k'; [p.key(n) for n in ('Left', 'Right', 'h', 'l')]; print(p.focus, u.calls, p.visible, kp.MORE[0])")" "$k [] True False" "$k"
done
for k in more wallpaper saver; do
  eq "$(py "paged(); p.focus = '$k'; [p.key(n) for n in ('Left', 'Right', 'h', 'l')]; print(p.focus, u.calls, p.visible, kp.MORE[0])")" "$k [] True True" "$k (the second page)"
done
case_ "← → (h l) on a meter: its level by 5 to the next multiple of 5, at once and then set (kawa-quick --do volume / brightness N) — the cursor stays on it; ↑ ↓ leave it for the next row"
eq "$(py 'fresh(); p.focus = "sound"; p.key("Right"); print(p.focus, p.state["sound"], u.calls[-1])')" "sound 65% run kawa-quick --do volume 65"
eq "$(py 'fresh(); p.focus = "sound"; p.key("l"); print(p.state["sound"], u.calls[-1])')" "65% run kawa-quick --do volume 65" "(l is Right)"
eq "$(py 'fresh(); p.focus = "brightness"; p.key("h"); print(p.focus, p.state["brightness"], u.calls[-1])')" "brightness 65% run kawa-quick --do brightness 65" "(h is Left)"
eq "$(py 'fresh(); p.focus = "sound"; p.key("Left"); print(p.state["sound"], u.calls[-1])')" "60% run kawa-quick --do volume 60" "62 left: 60, the next multiple of 5"
eq "$(py 'fresh(); p.focus = "brightness"; [p.key("Right") for _ in range(9)]; print(p.state["brightness"])')" 100% "no more than 100"
eq "$(py 'fresh(); p.focus = "sound"; [p.key("Left") for _ in range(20)]; print(p.state["sound"])')" 0% "no less than 0"
eq "$(py 'fresh(); p.focus = "sound"; p.key("Down"); print(p.focus, p.state["sound"], [c for c in u.calls if c.startswith("run")])')" "network 62% []" "↓ leaves it: the level is not touched"
eq "$(py 'fresh(); p.focus = "sound"; p.key("Up"); print(p.focus, p.state["sound"], [c for c in u.calls if c.startswith("run")])')" "brightness 62% []" "↑ too"
eq "$(py 'fresh(); p.focus = "sound"; p.step("sound", 5); p.key("Right"); print(p.state["sound"], sum(c.startswith("run kawa-quick --do volume") for c in u.calls)); u.answer(); print(u.calls[-1])')" \
  "$(printf '%s\n' '70% 1' 'run kawa-quick --do volume 70')" "keys pressed fast: one wpctl at a time, the last level asked the one that stays"
case_ "a meter without a level (no DDC/CI, no output): ← → have nothing to set — nothing is sent, the cursor stays; ↑ ↓ walk on as from any row"
eq "$(py 'fresh(STATE.replace("70%","no DDC/CI")); p.focus = "brightness"; p.key("Right"); p.key("Left"); print(p.state["brightness"], p.focus, [c for c in u.calls if c.startswith("run")])')" "no DDC/CI brightness []"
eq "$(py 'fresh(STATE.replace("70%","no DDC/CI")); p.focus = "brightness"; p.key("Down"); print(p.focus, [c for c in u.calls if c.startswith("run")])')" "sound []"
case_ "Tab and Shift+Tab: every item in turn, round — in the items' order: the levels, then the rows; on the second page the same"
eq "$(nav more 'Tab')" brightness "round: the last to the first"; eq "$(nav brightness 'ISO_Left_Tab')" more "…and back"
eq "$(nav brightness 'Tab Tab Tab')" bluetooth "the levels, then the next group"; eq "$(nav sound 'Tab')" network; eq "$(nav network 'ISO_Left_Tab')" sound; eq "$(nav dnd 'Tab')" more "across the air between"
eq "$(nav2 screenoff 'Tab')" more "the second page: round"; eq "$(nav2 more 'ISO_Left_Tab')" screenoff
eq "$(py 'fresh(); p.focus = "brightness"; seen = [p.focus]
for _ in range(len(p.items)): p.key("Tab"); seen.append(p.focus)
print(seen == [i.key for i in p.items] + ["brightness"], len(set(seen)))')" "True 7" "all seven once, in the items' order, then round to the first"
eq "$(py 'fresh(); p.focus = "brightness"; seen = [p.focus]
for _ in range(len(p.items)): p.key("ISO_Left_Tab"); seen.append(p.focus)
print(seen == [i.key for i in p.items][:1] + [i.key for i in p.items][::-1], len(set(seen)))')" "True 7" "…and Shift+Tab the whole way back"
case_ "a state read that takes the focused row away (the adapter gone: no bluetooth row; on the second page, bluetooth turned off: no devices row): the cursor goes with it; one that leaves it there keeps it"
eq "$(py 'fresh(); p.request(); p.focus = "bluetooth"; u.answer(NO_BT); print(p.focus, p.item("bluetooth"))')" "None None"
eq "$(py 'fresh(); p.request(); p.focus = "night"; u.answer(NO_BT); print(p.focus, p.item("night").y)')" "night 101" "(the rows below it move up: the cursor follows its row)"
eq "$(py 'paged(); p.focus = "devices"; p.refresh(); u.answer(BT_OFF); print(p.focus, p.item("devices"))')" "None None"
eq "$(py 'paged(); p.focus = "drives"; p.refresh(); u.answer(BT_OFF); print(p.focus, p.item("drives").y)')" "drives 133"

# ── the mouse ─────────────────────────────────────────────────────────────────────────
# (quick settings, the default state: every row x 16–238, 21 px high, 3 px of air to the next — night's y
# 124–144, its middle (127, 134); the levels' pips from x 174 (a pip 3 wide every 5) on y 26–34; the air
# between the rows and the groups, the pad and the frame at (5, 5) hold nothing)
case_ "one light: the pointer over an item moves the cursor there (it is hot and the cursor at once), and the cursor stays where the pointer left it"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); print(p.hot, p.focus)')" "night night"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); p.hover(*air("sound")); print(p.hot, p.focus)')" "None night" "over the air between two groups: nothing hot, the cursor where the pointer left it"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); p.hover(*air("night")); p.hover(245, 134); print(p.hot, p.focus)')" "None night" "over the 3 px between two rows, or right of the band's end: the same"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); p.hover(5, 5); print(p.hot, p.focus)')" "None night" "over the frame: the same"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); p.leave(); print(p.hot, p.focus)')" "None night" "the pointer gone: the cursor stays"
eq "$(py 'opened("quick", STATE); p.focus = "theme"; p.hover(*mid("night")); print(p.hot, p.focus)')" "night night" "a cursor the keys showed: the pointer takes it"
eq "$(py 'fresh(); p.hover(*mid("night")); print(p.hot, p.focus)')" "night None" "a panel not open shows no cursor"
case_ "a click does what is under the pointer, there and then"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); p.press(*mid("night")); print(p.hot, p.focus)')" "night night"
eq "$(py 'fresh(); p.press(*pip("sound", 5)); print(p.focus)')" None "a click on a level, with no cursor shown: none is shown for it"
eq "$(py 'fresh(); p.focus = "network"; p.press(*pip("sound", 5)); print(p.focus)')" sound "… but a cursor the keys showed follows the click"
eq "$(py 'fresh(); p.request(); u.calls.clear(); p.press(*mid("network")); print(", ".join(u.calls))')" "redraw, hide, light quick off, launch kawa-quick --do network"
case_ "a click anywhere on a row's place — its sign, its name, its state, its first and last pixel — does what the row does; on the pad round the rows, right of the band or in the air between the rows and the groups: nothing"
eq "$(py 'fresh(); p.request(); u.calls.clear(); it = p.item("night"); [p.press(x, y) for x, y in ((it.x, it.y), (kp.FAM_SIGN, it.y + 5), (it.x + 100, it.y + 9), (it.x + it.w - 1, it.y + it.h - 1))]; print(sum(c == "run kawa-quick --do night" for c in u.calls))')" 4
eq "$(py 'fresh(); p.request(); u.calls.clear(); [p.press(x, y) for x, y in ((5, 120), (15, 134), (239, 134), (250, 120), (100, 10), (100, 19), air("sound"), air("night"), air("dnd"), air("more"), (100, 215))]; print([c for c in u.calls if c.startswith("run") or c.startswith("launch")], p.visible, kp.MORE[0])')" "[] True False"
case_ "a click on a row does what Enter does: a switch in place, an opener closes the panel and goes; on the sound meter's icon or name the sound panel, on the brightness one nothing"
eq "$(py 'fresh(); p.request(); u.answer(STATE); u.calls.clear(); p.press(*mid("dnd")); print(", ".join(u.calls), p.visible)')" "redraw, run kawa-quick --do dnd True"
eq "$(py 'fresh(); p.request(); u.calls.clear(); p.press(*mid("network")); print(", ".join(u.calls), p.visible)')" "redraw, hide, light quick off, launch kawa-quick --do network False"
eq "$(py 'fresh(); p.request(); u.calls.clear(); it = p.item("sound"); p.press(it.x + 40, it.y + 5); print(", ".join(u.calls)); print(p.mode, p.visible)')" \
  "$(printf '%s\n' "redraw, hide, light quick off, show, light sound on, run kawa-quick --state sound" "sound True")" "(as Enter on it)"
eq "$(py 'fresh(); p.request(); u.calls.clear(); it = p.item("brightness"); p.press(it.x + 40, it.y + 5); print([c for c in u.calls if c.startswith("run") or c.startswith("launch")], p.state["brightness"], p.visible)')" "[] 70% True" "(as Enter on it: nothing)"
case_ "a click on a level's picture (S87) — the instruments', in the sound panel and the brightness slider: the sound muted and back at once, the brightness out and back to the level it had (half if never lit here); no DDC/CI: nothing; quick settings' levels have no picture: their sign is part of the name"
eq "$(py 'opened("sound", SOUND); it = p.item("sound"); p.press(it.x + 20, it.y + 20); print([c for c in u.calls if c.startswith("run")], p.item("sound").muted, p.state["muted"], p.visible)')" "['run kawa-quick --do mute'] True on True"
eq "$(py 'opened("sound", SOUND.replace("muted\toff", "muted\ton")); it = p.item("sound"); p.press(it.x + 1, it.y + it.h - 1); print(p.item("sound").muted, p.state["sound"])')" "False 62%" "(muted: back, its level kept)"
eq "$(py 'opened("brightness", "brightness\t70%\n"); it = p.item("brightness"); p.press(it.x + 20, it.y + 20); p.release(); a = p.state["brightness"]; p.press(it.x + 39, it.y + 20); print(a, p.state["brightness"])')" "0% 70%"
eq "$(py 'opened("brightness", "brightness\t0%\n"); it = p.item("brightness"); p.press(it.x + 20, it.y + 20); print(p.state["brightness"])')" "50%"
eq "$(py 'opened("brightness", "brightness\tno DDC/CI\n"); it = p.item("brightness"); p.press(it.x + 20, it.y + 20); print(p.state["brightness"], [c for c in u.calls if c.startswith("run")])')" "no DDC/CI []"
eq "$(py 'opened("quick", STATE); it = p.item("brightness"); p.press(kp.FAM_SIGN, it.y + 10); print(p.state["brightness"], [c for c in u.calls if c.startswith("run")], p.mode); it = p.item("sound"); p.press(kp.FAM_SIGN, it.y + 10); print(p.mode, p.states["quick"].get("muted"))')" \
  "$(printf '%s\n' "70% [] quick" "sound None")" "quick settings: on the brightness's sign nothing, on the sound's the sound panel — never mute"
case_ "the keys move the cursor from where the pointer left it"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); p.key("Up"); print(p.hot, p.focus)')" "night bluetooth"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); p.key("Down"); print(p.hot, p.focus)')" "night dnd"
case_ "the pointer leaving the panel: nothing hot, only that item redrawn; the cursor stays"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); u.drawn.clear(); p.leave(); print(p.hot, p.focus, u.drawn)')" "None night [['night']]"
eq "$(py 'fresh(); u.drawn.clear(); p.leave(); print(u.drawn)')" "[]" "nothing was hot: nothing redrawn"
has "$(cat "$REPO/bin/kawa-panel")" 'win.connect("leave-notify-event", on_leave)'
has "$(cat "$REPO/bin/kawa-panel")" 'Gdk.EventMask.LEAVE_NOTIFY_MASK'
case_ "opened again: nothing hot until the pointer says where it is (a new window); a state read keeps it while it is there"
eq "$(py 'fresh(); p.request(); p.hover(*mid("night")); p.close("chosen"); p.request(); print(p.hot)')" None
eq "$(py 'fresh(); p.hover(*mid("night")); p.refresh(); u.answer(STATE); print(p.hot)')" night
eq "$(py 'fresh(); p.hover(*mid("bluetooth")); a = p.hot; p.refresh(); u.answer(NO_BT); print(a, p.hot)')" "bluetooth night" "the rows reflowed (no adapter: a row fewer): where bluetooth was is now the night light"
case_ "a drag: the meter follows, the hot one does not move off it (nor the cursor)"
eq "$(py 'opened("quick", STATE); b = pip("brightness", 5); p.hover(*b); p.press(*b); p.hover(*mid("night"), dragging=True); print(p.hot, p.focus)')" "brightness brightness"
eq "$(py 'fresh(); p.press(5, 5); print(u.calls)')" "[]" "on the frame: nothing"
case_ "a click on a level: the pip under it and those before it — a twelfth each, the k-th (k + 1) · 100 // 12 %; a pip's air before the run: 0; off the pips (its sign, its name): not a level; a drag follows"
eq "$(py 'fresh(); print([ (p.press(*pip("brightness", k)), p.state["brightness"])[1] for k in range(12) ])')" "['8%', '16%', '25%', '33%', '41%', '50%', '58%', '66%', '75%', '83%', '91%', '100%']" "the first pip 8, the third 25, the sixth 50, the ninth 75, the twelfth 100"
eq "$(py 'fresh(); x, y = pip("brightness", 0); p.press(p.slider_x(p.item("brightness")) - 3, y); print(p.state["brightness"])')" 0% "a pip's air before the first: 0"
eq "$(py 'fresh(); it = p.item("brightness"); p.press(it.x + 40, it.y + 5); p.press(it.x + 100, it.y + 5); p.press(p.slider_x(it) - kp.PIP_PITCH - 1, it.y + 5); print(p.state["brightness"], [c for c in u.calls if c.startswith("run")])')" "70% []" "off the pips (its sign, its name, the air before the run's own): nothing set"
eq "$(py 'fresh(); p.press(*pip("sound", 0)); x, y = pip("sound", 5); p.hover(x, y, dragging=True); a = p.state["sound"]; p.hover(5, y + 200, dragging=True); b = p.state["sound"]; p.hover(900, y - 100, dragging=True); print(a, b, p.state["sound"])')" "50% 0% 100%" "a drag follows the pointer along the pips at any height; past either end: that end"
eq "$(py 'fresh(); p.press(*pip("sound", 0)); p.release(); p.hover(*pip("sound", 11), dragging=True); print(p.state["sound"])')" 8% "let go: no more"

case_ "the meter and the level, one rule both ways (the sound panel's and the brightness slider's: quick settings' pips at length, S229.2): a level lights its share of the pips, half up; a click means the pip under the pointer and the air after it, the smallest level that lights it; before the run 0, the last pip 100"
eq "$(py '
bad = []
for segs in (kp.SEGS, kp.BIG_SEGS):
    n = kp.pips_of(kp.run_w(segs))
    for o in range(-20, n * kp.PIP_PITCH + 40):
        v, i = kp.level_at(o, segs), o // kp.PIP_PITCH
        want = 0 if o < 0 else 100 if i >= n - 1 else None
        if want is None and not (kp.lit_of(v, segs) == i + 1 and kp.lit_of(v - 1, segs) <= i): bad.append((segs, o, v))
        if want is not None and v != want: bad.append((segs, o, v))
print(bad)')" "[]" "every pixel from 20 before the run to 40 after it: the level lights the pointer's pip and one percent less does not"
eq "$(py 'v = [kp.level_at(o) for o in range(-20, 200)]; print(all(a <= b for a, b in zip(v, v[1:])), v[0], v[-1], kp.level_at(-1), kp.level_at(0), kp.level_at(4), kp.level_at(5), kp.level_at(154), kp.level_at(155), kp.level_at(500))')" \
  "True 0 100 0 2 2 5 96 100 100" "never back; the air before it 0, the first pip 2 %, the last 100"
eq "$(py 'print([kp.lit_of(v) for v in (0, 1, 2, 4, 5, 42, 50, 98, 99, 100, 150)], kp.lit_of(None), kp.lit_of(-3), kp.run_w(), kp.run_w(40), kp.pips_of(kp.run_w()), kp.pips_of(kp.run_w(40)))')" \
  "[0, 0, 1, 1, 2, 13, 16, 31, 32, 32, 32] 0 0 158 318 32 64" "a level lights its share of the 32 pips (an instrument's 64), half up, as quick settings' 12"
eq "$(py 'print(kp.SEGS, kp.SEG_W, kp.SEG_H, kp.CELL, kp.SPAN, kp.SPAN == kp.SEGS * kp.CELL, kp.PIP_W, kp.PIP_H, kp.PIP_PITCH, hasattr(kp, "BRASS_W"), hasattr(kp, "hp_ink"))')" "20 6 10 8 160 True 3 9 5 False False" "the run: twenty cells of 8 less a cell's air, 158 px (an instrument's 318); pips 3 × 9 every 5; no brass, no fire"
eq "$(py 'print(kp.lit_of(72, 40), kp.lit_of(100, 40), kp.lit_of(1, 40), kp.level_at(0, 40), kp.level_at(5, 40), kp.level_at(314, 40), kp.level_at(315, 40), kp.level_at(-1, 40))')" \
  "46 64 1 1 3 98 100 0" "an instrument's: the same rule on 64 pips"
eq "$(py 'fresh(); out = []
for k in ("brightness", "sound"):
    m = p.item(k); x0 = p.slider_x(m); out.append((x0, [p.meter_at(m, x0 + o) for o in (-6, -5, -1, 0, 2, 4, 5, 30, 55, 59, 60, 64, 65)], p.meter_at(m, x0 - 300, held=True), p.meter_at(m, x0 + 900, held=True), p.meter_at(m, x0 + 10, y=m.y + 1) == p.meter_at(m, x0 + 10, y=m.y + m.h - 1) == 25))
print(out[0] == out[1], *out[0])')" "True 157 [None, 0, 0, 8, 8, 8, 16, 58, 100, 100, 100, 100, None] 0 100 True" "quick settings' levels (v9-spec 4): the pointer counts from a pip's pitch before the run (0) to one after it (100), a pip and the air after it one level, at any height of the row; dragged, anywhere (an end held)"
eq "$(py 'fresh(); m = p.item("sound"); x0 = p.slider_x(m); print([[p.meter_at(m, x0 + k * kp.PIP_PITCH + d) for d in range(kp.PIP_PITCH)] == [(k + 1) * 100 // kp.PIPS] * kp.PIP_PITCH for k in range(kp.PIPS)] == [True] * 12, [p.meter_at(p.item(k), pip(k, j)[0]) for k in ("brightness", "sound") for j in (0, 11)])')" "True [8, 100, 8, 100]" "every pixel of the k-th pip and its air is (k + 1) · 100 // 12 %"
eq "$(py 'print([(kp.PIPS * ((k + 1) * 100 // kp.PIPS) + 50) // 100 for k in range(kp.PIPS)] == list(range(1, 13)), [(kp.PIPS * v + 50) // 100 for v in (0, 4, 5, 50, 62, 70, 95, 96, 100)])')" "True [0, 0, 1, 6, 7, 8, 11, 12, 12]" "… and that level lights exactly that pip and those before it: a level lights its share of the twelve, half up"
has "$(cat "$REPO/bin/kawa-panel")" 'sx, lit = Panel.slider_x(it), (PIPS * pct + 50) // 100 if pct else 0' "(the drawing's own rule: the one above)"
eq "$(py 'opened("brightness", "brightness\t70%\n"); m = p.items[0]; x0 = p.slider_x(m); y = m.y + kp.ROW + 8; print(x0, [p.meter_at(m, x0 + o, y=y) for o in (-9, -8, -1, 0, 7, 8, 319, 327, 328)], p.meter_at(m, x0 - 300, held=True), p.meter_at(m, x0 + 900, held=True))')" \
  "79 [None, 0, 0, 1, 3, 3, 100, 100, None] 0 100" "the brightness alone: the same instrument"
eq "$(py 'opened("sound", SOUND); m = p.item("sound"); x0 = p.slider_x(m); y = m.y + kp.ROW + 8; print(x0, [p.meter_at(m, x0 + o, y=y) for o in (-9, -8, -1, 0, 7, 8, 319, 327, 328)], p.meter_at(m, x0 - 300, held=True), p.meter_at(m, x0 + 900, held=True))')" \
  "79 [None, 0, 0, 1, 3, 3, 100, 100, None] 0 100" "the sound panel's: the same"
eq "$(py 'opened("sound", SOUND); m = p.item("sound"); print(p.slider_x(m) + (kp.BIG_SEGS - 1) * kp.CELL + kp.SEG_W == m.x + m.w - kp.RIGHT_IN)')" True "the last segment's ink on the row's right inset"
eq "$(py 'print([callable(getattr(kp, n, None)) for n in ("lit_of", "pips_of", "level_at", "snap")], hasattr(kp, "SEGS"))')" "[True, True, True, True] True" "the meter is the whole of the slider: what it lights, what a pointer on them means"
eq "$(py 'print([kp.snap(v, d) for v, d in ((62, 5), (62, -5), (60, 5), (60, -5), (0, -5), (98, 5), (100, 5))])')" \
  "[65, 60, 65, 55, 0, 100, 100]" "keys and the wheel: to the next multiple of 5"

case_ "a drag: every motion sets the level under the pointer at once, only that meter redrawn, one set at a time, the last one sent"
eq "$(py '
fresh(); p.press(*pip("brightness", 2)); u.drawn.clear()
shown = []
for j in range(3, 12):
    p.hover(*pip("brightness", j), dragging=True); shown.append(p.state["brightness"] == f"{(j + 1) * 100 // 12}%")
print(all(shown), all(d == ["brightness"] for d in u.drawn), sum(c.startswith("run kawa-quick --do brightness") for c in u.calls))
u.answer(); print(u.calls[-1]); p.release(); u.answer(); print(u.calls[-1])')" \
  "$(printf '%s\n' 'True True 1' 'run kawa-quick --do brightness 100' 'run kawa-quick --state')"
eq "$(py 'fresh(); x, y = pip("brightness", 5); p.press(x, y); n = len(u.calls); p.hover(x, y + 1, dragging=True); p.hover(x + 1, y - 1, dragging=True); p.hover(x + 3, y, dragging=True); print(len(u.calls) - n)')" 0 "the same level again (the same pip, its air too): nothing redrawn, nothing sent"
eq "$(py 'fresh(); p.press(*pip("brightness", 5)); p.hover(0, 95, dragging=True); a = p.state["brightness"]; p.hover(600, 95, dragging=True); print(a, p.state["brightness"])')" "0% 100%" "dragged past either end: that end"

case_ "no snapping back: a state read that comes back mid-drag, or was started before the last change, leaves the meter as set"
eq "$(py '
fresh(); p.refresh()                                  # (a read already under way: the open)
p.press(*pip("brightness", 6)); v = p.state["brightness"]
u.pending.pop(0)(0, STATE)                            # (that read comes back with the old 70 %)
print(v, p.state["brightness"])')" "58% 58%"
eq "$(py '
fresh(); p.press(*pip("brightness", 6)); p.release(); p.refresh()
u.answer()                                            # (the level set: confirmed)
u.answer(STATE)                                       # (the read started before that: 70 %)
print(p.state["brightness"])')" 58% "a read started while it was being set: ignored"
eq "$(py '
fresh(); p.press(*pip("brightness", 6)); p.release(); u.answer()
u.answer(STATE.replace("70%", "58%").replace("night\ton", "night\toff"))
print(p.state["brightness"], p.state["night"], p.held("brightness"))')" "58% off False" "a read after it: taken, and the meter free again"
eq "$(py '
fresh(); p.refresh(); p.press(*pip("brightness", 6)); p.release(); p.refresh(); u.answer(STATE); u.answer(); u.answer(STATE); u.answer(STATE)
print(p.state["brightness"], p.held("brightness"))')" "70% False" "reads that started while it was set are ignored, but only those: the meter is not held for good"
eq "$(py '
fresh(); p.press(*pip("brightness", 6)); p.release(); u.answer(); u.answer(STATE)
print(p.state["brightness"])')" 70% "… so a level the machine did not take shows as it is"

case_ "the wheel and a touchpad: a step per notch; a touchpad's small scrolls summed, not a step each (on the night light's warmth)"
eq "$(py 'fresh(); W = lambda: sum(c == "run kawa-quick --do warmer" for c in u.calls); n = mid("night"); p.scroll_by(*n, -1.0); a = W(); [p.scroll_by(*n, -0.25) for _ in range(3)]; b = W(); p.scroll_by(*n, -0.25); print(a, b, W())')" "1 1 2"
eq "$(py 'fresh(); p.scroll_by(*mid("night"), 0.5); p.scroll_by(*mid("dnd"), 0.5); p.scroll_by(*mid("night"), 0.5); print([c for c in u.calls if c.startswith("run")])')" "[]" "half a step on one item does not add to the other's"
eq "$(py 'fresh(); p.scroll_by(*mid("night"), -1.0); p.scroll_by(*mid("night"), 1.0); print([c for c in u.calls if c.startswith("run")])')" "['run kawa-quick --do warmer', 'run kawa-quick --do cooler']" "up warmer, down cooler"
case_ "...and on the meters: a smooth scroll (a touchpad, GTK's wheel on Wayland) anywhere on the row steps the level, the small parts summed"
eq "$(py 'fresh(); p.scroll_by(*pip("brightness", 5), -1.0); print(p.state["brightness"])')" "75%" "a whole notch up: 70 → 75"
eq "$(py 'fresh(); p.scroll_by(*mid("brightness"), -1.0); p.scroll_by(kp.FAM_SIGN, 59, 1.0); print(p.state["brightness"], p.state["sound"])')" "75% 60%" "…also over the sign and the name, not only the pips"
eq "$(py 'fresh(); [p.scroll_by(*pip("sound", 3), 0.25) for _ in range(3)]; a = p.state["sound"]; p.scroll_by(*pip("sound", 3), 0.25); print(a, p.state["sound"])')" "62% 60%" "three quarters: nothing yet; the fourth: a step down (to the next multiple of 5)"

case_ "moving between items redraws only those that changed: the one left and the one entered (the cursor and the hot one together)"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); print(sorted({tuple(d) for d in u.drawn}))')" "[('night',)]" "the first: only it"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); u.drawn.clear(); p.hover(*mid("more")); print(sorted({tuple(d) for d in u.drawn}))')" "[('night', 'more')]"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); u.drawn.clear(); n = mid("night"); p.hover(n[0] + 1, n[1] + 1); p.hover(n[0] + 90, n[1] - 3); print(u.drawn)')" "[]" "within the same item: nothing"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); u.drawn.clear(); p.hover(*mid("dnd")); print(sorted({tuple(d) for d in u.drawn}))')" "[('night', 'dnd')]" "onto the next row: both"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); u.drawn.clear(); p.hover(*pip("sound", 5)); print(sorted({tuple(d) for d in u.drawn}))')" "[('night', 'sound')]" "onto a meter: both, never the whole panel"
eq "$(py 'opened("quick", STATE); p.hover(*pip("sound", 3)); u.drawn.clear(); p.hover(*pip("sound", 10)); print(u.drawn)')" "[]" "along the same meter: nothing (one item)"
eq "$(py 'opened("quick", STATE); p.hover(*mid("night")); u.drawn.clear(); p.hover(5, 5); print(u.drawn, p.focus)')" "[['night']] night" "onto the frame: the one left, the cursor stays"
eq "$(py 'fresh(); p.focus = "network"; u.drawn.clear(); p.key("Down"); print(u.drawn)')" "[['network', 'bluetooth']]" "the keys: the cursor's two"

case_ "the level display's icon is muted, as a notice's: a level is not the accent's one use (v9 rule 3, B4 G1-07)"
has "$(sed -n '/    def level_draw/,/return True/p' "$REPO/bin/kawa-panel")" 'glyph(cr, x0, ty, lvl["icon"], "muted")'
case_ "a family row's words are read: muted at rest, text on the band, faint only where nothing is there (S206.3b)"
has "$(cat "$REPO/bin/kawa-panel")" 'quiet if it.absent or it.value in ABSENT else "text" if focused else "muted"'
case_ "how each item is drawn (look): the cursor gives a row its edge (the band and the one pointer) and turns its name and icon vermilion, its state its own; at rest the place is bare — a thing that is on: its icon and its state strong, a value muted (faint when it says nothing is there), its name text"
lk() { py "i = kp.Item('k', '${4:-row}', 0, 0, 10, 10, 0, name='x'${1:+, $1}); l = kp.look(i, $2, $3); print(l['fill'], l['edge'], l['frame'], l['glyph'], l['label'], l['value'])"; }
eq "$(lk "on=True, value='3500K'" False False)" "None None None strong text strong" "a row that is on"
eq "$(lk "value='none', absent=True" False False)" "None None None muted text faint" "a row with nothing there"
eq "$(lk "value='KINGSTON 58G'" False False)" "None None None muted text muted" "a row with a value"
eq "$(lk "" False False)" "None None None muted text muted" "a row with none"
eq "$(lk "lit=True" False False)" "None None None strong strong muted" "the one in use (an output): its name strong too"
eq "$(lk "value='62%'" False False meter)" "None None None muted text muted" "a level at rest: nothing behind its segments"
for a in "on=True, value='x'" "value='none', absent=True" "value='x'" "lit=True"; do
  eq "$(lk "$a" False True)" "$(lk "$a" False False)" "($a) under the pointer: drawn as at rest (it has the cursor then)"
done
for k in row meter app; do
  eq "$(lk "value='x'" True False $k)" "None select_edge None text_on_select text_on_select text" "a $k, the cursor: the edge (its band and pointer), the ink vermilion"
  eq "$(lk "value='x'" True True $k)" "None select_edge None text_on_select text_on_select text" "a $k, the cursor and under the pointer: the same"
done
eq "$(lk "on=True, value='x'" True False)" "None select_edge None text_on_select text_on_select strong" "an item that is on, under the cursor: its state stays strong"
eq "$(py 'out = set()
for page in (fresh, paged):
    page(); out |= {kp.look(i, False, True) == kp.look(i, False, False) for i in p.items}
opened("sound", SOUND); out |= {kp.look(i, False, True) == kp.look(i, False, False) for i in p.items}
print(sorted(out))')" "[True]" \
  "no item is drawn differently under the pointer: no tint, no frame of its own"
eq "$(py 'i = kp.Item("k", "key", 0, 0, 10, 10, 0, name="x"); a, b = kp.look(i, False, False), kp.look(i, True, False); print(a["fill"], a["frame"], a["glyph"], "|", b["fill"], b["frame"], b["edge"], b["label"])')" "key edge text | key select_edge None text_on_select" "a key at rest on its own fill in a 1 px frame; under the cursor the tint and a frame in the seal's red"
eq "$(py 'i = kp.Item("k", "hint", 0, 0, 10, 10, -1, name="x"); a, b = kp.look(i, False, False), kp.look(i, True, False); print(a["fill"], a["glyph"], a["label"], "|", b["fill"], b["glyph"], b["label"])')" "None muted muted | None strong strong" "a footer's hint: muted, the strong ink under the pointer; never a band"
case_ "draw() takes every colour from look(): the cursor (the pointer moves it), nothing else decides"
src=$(sed -n '/    def draw(widget, cr):/,/^    def on_key/p' "$REPO/bin/kawa-panel")
has "$src" 'lk = look(it, focused, it.key == panel.hot, it.key == panel.pressed)'
lacks "$src" 'text_on_select" if on else "text'
case_ "no GTK widget with a hover look: the window holds one drawing area, painted whole; no transitions"
has "$(cat "$REPO/bin/kawa-panel")" '* { transition: none; animation: none; }'
eq "$(grep -oE 'Gtk\.(Button|EventBox|ToggleButton|Scale|Switch|Label|Box|Grid|ListBox|MenuItem|Image)\b' "$REPO/bin/kawa-panel" | sort -u)" "" "no widgets but the window and its drawing area"
has "$src" 'cr.set_operator(cairo.OPERATOR_SOURCE)'; has "$src" 'cr.set_source_rgba(*pal["ground"], see[0])'
has "$src" 'cr.paint()' "the ground painted whole, every pixel (whatever a theme gives the window underneath)"
case_ "the drawing's pixel rules (§4, S232), read from its code — the window needs a screen: the windows' frame — the hairline round the box with its four corner pixels drawn (no cut), the stair in each corner (rows of 4, 3, 2 and 1 px from 2,2, mirrored, in the stair's ink), the accent's hairline while the panel holds the keys — and no shadow, no rods, no brass; the cursor one cell beyond the content either side"
d=$(sed -n '/    def frame(cr, x, y, w, h, name, t=1, cut=False):/,/^    def on_key/p' "$REPO/bin/kawa-panel")
has "$d" 'c = t if cut else 0'
has "$d" 'box(cr, x + c, y, w - 2 * c, t, name)'; has "$d" 'box(cr, x + c, y + h - t, w - 2 * c, t, name)'
has "$d" 'box(cr, x, y + t, t, h - 2 * t, name)'; has "$d" 'box(cr, x + w - t, y + t, t, h - 2 * t, name)'
has "$d" 'window_frame(cr, W, H, "hair_focus")' "a panel holds the keys: the accent's hairline, as the focused window's"
has "$d" 'frame(cr, 0, 0, W, H, hair)' "the hairline round the whole box, its corner pixels drawn (cut is never asked for)"
lacks "$d" 'frame(cr, 0, 0, W, H, "hair", cut=True)' "no corner pixel left out (a key's cap, further up, has its own)"
lacks "$d" 'shadow' "no shadow: the window is the frame's box"
lacks "$d" 'cr.translate(panel.ox, panel.oy)' "the frame is at 0, 0: the window is its box"
lacks "$d" 'kanagu' "no brass in the corners: the stair"
lacks "$d" 'rod(cr' "no rods, no silk, no caps (a dialog's frame is the same)"
# window_frame's pixels, run: the code's own text against a recorder (the hairline's box, then the stair's 4 × 10 px, nothing else)
eq "$(py 'import re, textwrap
src = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r"^    def window_frame\(cr, W, H, hair\):\n.*?(?=^    def )", src, re.S | re.M)
rec = []
ns = {"STAIR": kp.STAIR, "box": lambda cr, x, y, w, h, name: rec.append(("box", x, y, w, h, name)),
      "frame": lambda cr, x, y, w, h, name, **k: rec.append(("frame", x, y, w, h, name, k))}
exec(textwrap.dedent(m.group(0)), ns)
W, H = 60, 40
ns["window_frame"](None, W, H, "hair")
px = set(); inks = set()
for r in rec[1:]:
    _, x, y, w, h, name = r
    inks.add(name); px |= {(x + i, y + j) for i in range(w) for j in range(h)}
want = set()
for j, n in enumerate(kp.STAIR):
    for i in range(n):
        for X, Y in ((2 + i, 2 + j), (W - 3 - i, 2 + j), (2 + i, H - 3 - j), (W - 3 - i, H - 3 - j)):
            want.add((X, Y))
print(kp.STAIR, rec[0], len(rec), inks, px == want, len(want))')" \
  "(4, 3, 2, 1) ('frame', 0, 0, 60, 40, 'hair', {}) 17 {'stair'} True 40" \
  "window_frame: the hairline round 0, 0, W × H as asked (no cut: its four corner pixels are drawn), then in each corner the stair — rows of 4, 3, 2, 1 px from 2,2 (the corner pixel and the next one stay hairline and paper), mirrored: exactly the 4 × 10 pixels, in the stair's ink, nothing else"
eq "$(py 'print(kp.STAIR, sum(kp.STAIR), kp.HAIR)')" "(4, 3, 2, 1) 10 1" "the stair as dwl's windows have it"
has "$d" 'box(cr, it.x, it.y, it.w, it.h, lk["fill"])' "the cursor: the row's place, the heading's own width"
has "$d" 'cursor(cr, it.x - BAND_OUT, it.y, it.w + 2 * BAND_OUT, it.h - (ROW - FAM_H), it.x)' "the cursor: the family's band a cell past the row either side, the pointer 8 px in it (v9-spec 4)"
has "$d" 'cursor(cr, it.x, it.y, it.w, it.h, FAM_POINTER)' "…the family's rows the same cursor"
has "$(cat "$REPO/bin/kawa-panel")" 'box(cr, px, py + j, min(j, 8 - j) + 1, 1, "select_edge")' "the pointer: 5 x 9, its tip right, on the band's middle"
has "$(cat "$REPO/bin/kawa-panel")" 'px, py = at - 2 + step, y + (h - 9) // 2' "…moved by the nudge's whole pixels, never a fraction"
lacks "$(cat "$REPO/bin/kawa-panel")" 'YUBI' "one pointer (S163.5)"
case_ "the pointer's nudge (S234.9, design-system §11): 0, 1, 2, 1 px right, held 640, 100, 360, 100 ms; a timer only while a panel is open (show starts it, hide stops it), the triangle's pixels redrawn; a row just reached shows it at rest"
eq "$(py 'print(kp.NUDGE, kp.NUDGE_PX, sum(ms for _, ms in kp.NUDGE))')" "((0, 640), (1, 100), (2, 360), (1, 100)) 2 1200" "the frames: one breath of 1.2 s, whole pixels, the far end held longest"
sh=$(sed -n '/        def show(self):/,/        def later/p' "$REPO/bin/kawa-panel"); hd=$(sed -n '/        def hide(self):/,/        def light/p' "$REPO/bin/kawa-panel")
has "$sh" 'nudge_start()' "a panel shown: the breath starts"; has "$hd" 'nudge_stop()' "put away: the timer gone (the idle desktop wakes for nothing)"
has "$(cat "$REPO/bin/kawa-panel")" 'a.queue_draw_area(*nudge["box"])' "each step redraws the triangle's own pixels, not the panel"
has "$(cat "$REPO/bin/kawa-panel")" 'step = NUDGE[nudge["at"]][0] if nudge["focus"] == panel.focus else 0' "a row just reached: the pointer at rest"
case_ "a heading's pixels: its icon (muted) in the icon column, its name (strong) from cell 3, the rule (S229.3-4: one rule, a text screen's too) — beads 3 px across every 20 px on the row's row 10, edge2 in both moods, the last one's ink ending on the content's edge (8 px before a value, muted, at its end)"
has "$d" 'row_icon(cr, x, y, ic.get(icon, icon), "muted")'
has "$d" 'w = text(cr, x + HEAD_X, ty, name, "strong")'
has "$d" 'waku(cr, sx, y + 10, right - sx)'
has "$d" 'box(cr, at + BEAD * i, y, 3, 1, "edge2")'
has "$d" 'box(cr, at + BEAD * i + 1, y - 1, 1, 3, "edge2")'
has "$d" 'at = x + n - 3 - (k - 1) * BEAD'
eq "$(py 'print(kp.BEAD, kp.BEAD == 2 * 10)')" "20 True" "a bead every 20 px: a text screen's every other column (Sumi Term's cell, 10 px)"
lacks "$(sed -n '/def waku/,/def heading/p' "$REPO/bin/kawa-panel")" 'kanagu' "no brass in a rule (the frame's corners wear the stair, S232)"
has "$d" 'right -= text(cr, right, ty, value, "muted", right=True) + GAP'
case_ "a meter's pixels (the sound panel's and the brightness slider's, the level display's, the timer's sand): quick settings' pips at length (S229.2) — lit in the words' ink (muted while muted), a faint dot at each unlit one's heart; no gold, no fire; the cursor's tint changes no ink of it; no level: the words alone, at the row's right inset"
has "$d" 'meter_px(cr, muted, sx, sy, run_w(segs), lit_of(pct, segs))'
has "$d" 'box(cr, sx + i * PIP_PITCH, sy, PIP_W, PIP_H, "muted" if muted else "text")'
has "$d" 'box(cr, sx + i * PIP_PITCH + 1, sy + 4, 1, 1, "faint")'
has "$d" 'meter_px(cr, False, x + CELL, y + (ROW - LINE) // 2, w_bar, -(-pips_of(w_bar) * left // tot))' "the timer's sand: the same pips, running out"
lacks "$(sed -n '/def meter_px/,/def segments/p' "$REPO/bin/kawa-panel")" 'kanagu' "no brass ends"
has "$d" 'segments(cr, it.muted, sx, sy, pct, BIG_SEGS)' "an instrument's forty"
has "$d" 'text(cr, right, ty, it.value, lk["value"], right=True)' "no level: the words alone, at the row's right inset"
case_ "a row's pixels (§4): its picture in the 16 px column, centred by its ink, its name from cell 4, its value right-aligned a cell in from the band's end (or in a column of its own), its marks at the right end: keycaps, a switch (S232: the family's one switch, no seal)"
has "$d" 'row_icon(cr, it.x + GLYPH_X, it.y, g, lk["glyph"])'
has "$d" 'ix, iy, iw, ih = box_'
has "$d" 'right = it.x + it.w - RIGHT_IN'
has "$d" 'caps(cr, right - w, it.y, it.keys)'
has "$d" 'right = switch(cr, right - CAP_GAP, it.y, it.seal, "muted" if focused else "faint")' "a switch against its key: every key's last cap in one column, every switch in one"
has "$d" 'right = switch(cr, right, it.y, it.seal, "muted" if focused else "faint") - 2 * CELL'
lacks "$(cat "$REPO/bin/kawa-panel")" 'seal_mark' "one switch: no hanko seal left"
has "$d" 'named(cr, it.x + NAME_X, ty, it.name, lk["label"], width=end - (it.x + NAME_X))'
case_ "the chosen dot and a calendar's today, in pixels: a lit row with no value gets a 6 px vermilion dot at its right inset, its corners left out; today a filled seal, the row's height square, its corners left out, its digit in the paper's ink"
has "$d" 'if it.lit and not it.value:'
has "$d" 'dot(cr, it.x + it.w - RIGHT_IN - DOT, it.y + (ROW - DOT) // 2, "accent")'
has "$d" 'box(cr, x + 1, y, DOT - 2, DOT, name)'; has "$d" 'box(cr, x, y + 1, DOT, DOT - 2, name)'
has "$d" 'sx = x + (w - h) // 2'
has "$d" '"today": "text_on_accent"'
case_ "a row of the family, in pixels (v9-spec 4), read from its code: under the cursor its band (the key's paper, the row's place), the one pointer 5 × 9 on x 27–31 (its tip right), its sign and label in the selected ink; else the sign muted, the label text (faint: nothing there); the sign centred on x 45 in 9 px, the label from x 61; a level's pips 3 × 9 lit (muted while muted), an empty one a dot on its middle; a switch 18 × 9 ending on x 215 — on: its 5 × 5 knob filled at the right; off: hollow at the left, faint —, the row's words ending 8 px left of it, faint; more: a small arrow"
has "$d" 'if it.fam:'; has "$d" 'return fam_row(cr, it, focused, lk)'
eq "$(py 'print([min(j, 8 - j) + 1 for j in range(9)], kp.FAM_POINTER - 2, kp.FAM_POINTER - 2 + 5 - 1)')" "[1, 2, 3, 4, 5, 4, 3, 2, 1] 27 31" "… 5 × 9, centred on x 29"
has "$d" 'ty = it.y + 6'
has "$d" 'glyph(cr, FAM_SIGN - 4, ty, sign, lk["glyph"] if focused else "muted", 9)' "the sign: its ink centred in the 9 px from x 36"
has "$d" 'text(cr, FAM_LABEL, ty, it.confirm if asking else it.name, ink, width=FAM_END - FAM_LABEL)' "its name from x 61 — at the first press of a row that asks, its question there"
eq "$(py 'i = row("night"); a, b = kp.look(i, True, False), kp.look(i, True, False, True); print(a["label"], a["glyph"], b["label"], b["glyph"])')" "text_on_select text_on_select strong strong" "the selected ink (look's); held down by the pointer: strong"
has "$d" 'box(cr, sx + i * PIP_PITCH, ty, PIP_W, PIP_H, "muted" if it.muted else "text")'
has "$d" 'box(cr, sx + i * PIP_PITCH + 1, ty + 4, 1, 1, quiet)' "an empty pip: one dot"
has "$d" 'text(cr, right, ty, it.value, quiet, right=True)' "no level: its words, at the controls' end"
has "$d" 'right, quiet = FAM_END, "muted" if focused else "faint"' "what is off or not there: faint, and muted on the band (faint there 2.8 : 1 in the light theme)"
has "$d" 'right = switch(cr, right, it.y, it.seal, quiet) - CELL' "its words end 8 px left of the switch"
sw=$(sed -n '/^    def switch(cr, right, y, on, quiet):/,/^        return sx/p' "$REPO/bin/kawa-panel")
has "$sw" 'sx, ink = right - SWITCH_W, "text" if on else quiet'; has "$sw" 'frame(cr, sx, y + 6, SWITCH_W, SWITCH_H, ink)'
has "$sw" 'box(cr, sx + SWITCH_W - 2 - KNOB, y + 8, KNOB, KNOB, ink)'; has "$sw" 'frame(cr, sx + 2, y + 8, KNOB, KNOB, ink)' "on: the knob filled at the right; off: hollow at the left — 6 rows into the band, as the family's"
has "$d" 'box(cr, right - 3, ty + 2 + j, min(j, 4 - j) + 1, 1, "muted")' "more: the small arrow, 3 × 5"
case_ "no two functions of the panel share a name in one scope (a later one shadows the earlier: the frame's hairline vanished once, r27-19k-7)"
eq "$(python3 -I -B -c 'import ast, collections, sys
t = ast.parse(open(sys.argv[1]).read())
bad = []
for scope in [t] + [n for n in ast.walk(t) if isinstance(n, (ast.FunctionDef, ast.ClassDef))]:
    c = collections.Counter(n.name for n in scope.body if isinstance(n, ast.FunctionDef))
    bad += [getattr(scope, "name", "module") + "." + k for k, v in c.items() if v > 1]
print(bad)' "$REPO/bin/kawa-panel")" "[]"
case_ "the ground as see-through as the terminal's (kawa-glass's file): on as it is made, its alpha as saved, opaque without one"
G=$HOME/.local/state/fedokawaii/foot-glass.ini; rm -f "$G"
ON=$(sed -n 's/^ON=//p' "$REPO/bin/kawa-glass")
eq "$(py 'print(kp.glass())')" "$ON" "no file yet: on, as kawa-glass ensure makes it (its ON, $ON)"
mkdir -p "${G%/*}"; printf '%s\n' '# kawa-glass' '[colors-dark]' 'alpha=1' '[colors-light]' 'alpha=1' >"$G"
eq "$(py 'print(kp.glass())')" 1.0 "off: opaque"
printf '%s\n' '[colors-dark]' 'alpha=0.92' '[colors-light]' 'alpha=0.92' >"$G"; eq "$(py 'print(kp.glass())')" 0.92 "on"
printf '%s\n' '[colors-dark]' >"$G"; eq "$(py 'print(kp.glass())')" 1.0 "a file without an alpha: opaque (as kawa-glass reads it)"
printf 'alpha=7\n' >"$G"; eq "$(py 'print(kp.glass())')" 1.0 "never more than opaque"
printf 'alpha=x\n' >"$G"; eq "$(py 'print(kp.glass())')" "$ON" "unreadable: as made"
rm -f "$G"
eq "$(grep -c 'see\[0\] = glass()' "$REPO/bin/kawa-panel")" 1 "read again as each window is made (a switch seen at the next open)"
case_ "a meter set fast: one wpctl at a time, the last level asked the one that stays"
eq "$(py 'fresh(); [p.step("sound", 5) for _ in range(4)]; print(sum(c.startswith("run kawa-quick --do volume") for c in u.calls)); u.answer(); print(u.calls[-1]); u.answer(); print(u.calls[-1])')" \
  "$(printf '%s\n' 1 'run kawa-quick --do volume 80' 'run kawa-quick --state')"
case_ "a level being set is shown as asked when the state comes back meanwhile"
eq "$(py 'fresh(); p.step("sound", 5); p.refresh(); u.pending.pop(1)(0, STATE); print(p.state["sound"])')" 65%
case_ "the wheel over a meter: ±5"
eq "$(py 'fresh(); p.wheel(*pip("brightness", 5), True); p.wheel(*pip("sound", 5), False); print(p.state["brightness"], p.state["sound"])')" "75% 60%" "(62 % down: 60, the next multiple of 5)"
eq "$(py 'fresh(); p.wheel(kp.FAM_SIGN, 36, True); p.wheel(*mid("sound"), False); print(p.state["brightness"], p.state["sound"])')" "75% 60%" "…anywhere on the meter's row, over its sign or name too"
eq "$(py 'fresh(); p.wheel(*mid("dnd"), True); p.wheel(*mid("more"), False); print(u.calls)')" "[]" "over a row that has no wheel: nothing"
eq "$(py 'fresh(); p.wheel(*mid("night"), True); p.wheel(*mid("night"), False); print(u.calls)')" "['run kawa-quick --do warmer', 'run kawa-quick --do cooler']" "… but the night light's: warmer, cooler"
eq "$(py 'fresh(); p.wheel(*air("sound"), True); p.wheel(100, 10, False); print(p.state["brightness"], p.state["sound"], u.calls)')" "70% 62% []" "over the air between the groups, or the pad: nothing"

# ── the state ─────────────────────────────────────────────────────────────────────────
case_ "one reading at a time: asked again meanwhile, read once more after"
eq "$(py 'fresh(); p.refresh(); p.refresh(); p.refresh(); print(sum(c == "run kawa-quick --state" for c in u.calls)); u.answer(STATE); print(sum(c == "run kawa-quick --state" for c in u.calls))')" "$(printf '1\n2')"
case_ "kawa-quick failing: the last state stays"
eq "$(py 'fresh(); p.refresh(); u.answer("", 1); print(p.state["night"])')" on
case_ "the colours: the theme's panel.conf, every name the drawing uses (surface: the level display's solid ground; accent_hi: the lit vermilion; hair, hair_focus, stair: the windows' frame, S232 — the hairline of a window without the keys, with them, the stair of its corners; no brass, no rods, no shadow)"
for m in dark light; do
  eq "$(py "c = kp.colours('$REPO/configs/home/.config/fedokawaii/themes/$m/panel.conf'); print(sorted(c) == sorted(['ground','surface','key','edge','edge2','lo','faint','muted','text','strong','accent','accent_text','accent_hi','accent_lo','text_on_accent','select','select_hi','select_edge','text_on_select','asagi','flame','gold','band','inset','hair','hair_focus','stair']), all(0 <= v <= 1 for t in c.values() for v in t), sorted(k for k, t in c.items() if len(t) == 4), sorted({len(t) for t in c.values()}))")" "True True [] [3]" "$m: every ink plain and opaque (the frame's three among them)"
done
for m in dark light; do   # (the same inks as dwl.colors gives the windows: hair = border, hair_focus = focus, stair = stair)
  C=$REPO/configs/home/.config/fedokawaii/themes/$m
  eq "$(sed -n 's/^\(hair\|hair_focus\|stair\)=//p' "$C/panel.conf" | paste -sd ' ')" "$(printf '%s %s %s' "$(sed -n 's/^border \(......\)ff$/\1/p' "$C/dwl.colors")" "$(sed -n 's/^focus \(......\)ff$/\1/p' "$C/dwl.colors")" "$(sed -n 's/^stair \(......\)$/\1/p' "$C/dwl.colors")")" "$m: panel.conf's hair, hair_focus and stair are dwl.colors' border, focus and stair"
done
case_ "a theme switch while it runs: kawa-theme's rename of the link over current is seen, and the new link's colours read (light after dark)"
# (watch_theme with a stand-in Gio: the folder's events as GIO gives them for a rename —
# the new link moved onto "current"; on a real screen: the panel opened after kawa-theme light
# draws the light ground — the theme's panel.conf)
mkdir -p "$HOME/.config/fedokawaii/themes"
for m in dark light; do ln -sfn "$REPO/configs/home/.config/fedokawaii/themes/$m" "$HOME/.config/fedokawaii/themes/$m"; done
ln -sfn themes/dark "$HOME/.config/fedokawaii/current"
eq "$(py '
import os
class F:
    def __init__(self, p): self.p = p
    def get_path(self): return self.p
    def get_basename(self): return os.path.basename(self.p)
class Mon:
    def connect(self, sig, fn): self.fn = fn
class Gio:
    class FileMonitorFlags: WATCH_MOVES = 1
    class File:
        @staticmethod
        def new_for_path(d):
            class D:
                def monitor_directory(self, flags, c): Gio.mon = Mon(); return Gio.mon
            return D()
seen = []
def changed(): seen.append("%02x%02x%02x" % tuple(round(v * 255) for v in kp.colours(os.path.join(kp.CURRENT, "panel.conf"))["ground"]))
kp.watch_theme(Gio, changed)
d = os.path.dirname(kp.CURRENT)
changed()
os.symlink("themes/light", d + "/current.new"); os.rename(d + "/current.new", kp.CURRENT)
Gio.mon.fn(Gio.mon, F(d + "/current.new"), F(kp.CURRENT), 0)     # (the rename)
Gio.mon.fn(Gio.mon, F(d + "/state.sh"), None, 0)                    # (something else there: nothing)
print(" ".join(seen))')" "$(for m in dark light; do sed -n 's/^ground=//p' "$REPO/configs/home/.config/fedokawaii/themes/$m/panel.conf"; done | paste -sd ' ')"
used=$(grep -oE '"(ground|key|edge|edge2|faint|muted|text|strong|accent|accent_text|select|text_on_select|select_edge|asagi|[a-z_0-9]+)"' "$REPO/bin/kawa-panel" | sort -u | tr -d '"' | tr '\n' ' ')
for n in ground key edge edge2 faint muted text strong accent accent_text select select_edge text_on_select asagi flame sand hair hair_focus stair dim; do has " $used" " $n " "$n is drawn with"; done

# ── every open afresh: nothing remembered ──────────────────────────────────────────────
case_ "a meter dragged, closed, opened again: no cursor, nothing hot, no drag — nothing highlighted"
eq "$(py 'fresh(); p.request(); b = pip("brightness", 5); p.hover(*b); p.press(*b); p.hover(*pip("brightness", 2), dragging=True); p.close("chosen"); p.request(); print(p.focus, p.hot, p.dragging, p.pointer)')" "None None None None"
eq "$(py 'fresh(); p.request(); p.focus = "brightness"; p.press(*pip("brightness", 5)); p.close("lost"); u.t += 1; p.request(); print(p.focus, p.hot, p.dragging)')" "None None None" "… also a cursor the keys had shown, and closed by a click outside"
eq "$(py 'fresh(); p.request(); p.press(*pip("brightness", 5)); p.close("chosen"); p.request(); i = p.item("brightness"); print(sorted({x for x in kp.look(i, i.key == p.focus, i.key == p.hot).values() if x}))')" \
  "['muted', 'text']" "the brightness meter drawn as at rest: no tint, its icon not lit"
eq "$(py 'fresh(); p.request(); p.press(*pip("brightness", 5)); p.close("chosen"); p.request(); n = len(u.calls); p.hover(*mid("night"), dragging=True); print([c for c in u.calls[n:] if "--do" in c], p.hot)')" "[] night" \
  "a motion with the button held after reopening: no drag carried over"
case_ "no cursor until a key asks: the first arrow, Tab or Enter puts it on the first item (the brightness meter) and does nothing else"
for k in Down Up Left Right h j k l Tab ISO_Left_Tab Return KP_Enter space; do
  eq "$(py "fresh(); p.request(); u.calls.clear(); p.key('$k'); print(p.focus, p.state['brightness'], [c for c in u.calls if c.startswith('run')])")" "brightness 70% []" "$k"
done
eq "$(py 'fresh(); p.request(); p.key("Down"); p.key("Down"); print(p.focus)')" sound "then the keys go on from there (down the list to the sound)"
eq "$(py 'fresh(); p.request(); p.key("Escape"); print(p.visible)')" False "Esc closes it, cursor or not"
eq "$(py 'fresh(); p.request(); p.key("F5"); print(p.focus)')" None "another key: nothing"
case_ "every open: the cursor gone, even when the keys showed it"
eq "$(py 'fresh(); p.request(); p.key("Down"); p.key("Down"); p.close("chosen"); p.request(); print(p.focus)')" None

# ── the pointer: in, out, over a panel that changes ────────────────────────────────────
case_ "the pointer coming in (enter-notify): what is under it hot at once — and the cursor there — before any motion, only that item redrawn"
eq "$(py 'fresh(); p.request(); u.drawn.clear(); p.enter(*mid("night")); print(p.hot, p.focus, sorted({tuple(d) for d in u.drawn}))')" "night night [('night',)]"
eq "$(py 'fresh(); p.request(); p.enter(5, 5); print(p.hot, p.focus)')" "None None" "on the frame: nothing"
eq "$(py 'fresh(); p.request(); p.press(*pip("brightness", 5)); p.enter(*mid("night")); print(p.hot)')" brightness "during a drag the hot one stays"
case_ "it opens under the pointer: the item there is hot as the window says the pointer is in"
eq "$(py 'fresh(); p.request(); p.enter(*mid("more")); print(p.hot, p.focus)')" "more more"
case_ "the pointer leaving: only a real leave clears it — not one into a child's window, not a grab's crossing"
eq "$(py 'print([kp.real_leave(m, d) for m, d in (("normal", "nonlinear"), ("normal", "ancestor"), ("ungrab", "nonlinear"), ("normal", "inferior"), ("grab", "nonlinear"), ("gtk-grab", "ancestor"), ("state-changed", "nonlinear"))])')" \
  "[True, True, True, False, False, False, False]"
has "$(cat "$REPO/bin/kawa-panel")" 'if real_leave(ev.mode.value_nick, ev.detail.value_nick):'
has "$(cat "$REPO/bin/kawa-panel")" 'win.connect("enter-notify-event", on_enter)'
has "$(cat "$REPO/bin/kawa-panel")" 'Gdk.EventMask.ENTER_NOTIFY_MASK'
case_ "a click acts on the item under the pointer — hot at once, even with no motion or enter before it"
eq "$(py 'fresh(); p.request(); u.calls.clear(); p.press(*mid("night")); print(p.hot, u.calls[-2:])')" "night ['redraw', 'run kawa-quick --do night']"
eq "$(py 'fresh(); p.request(); p.hover(*mid("night")); u.calls.clear(); p.press(*mid("dnd")); print(p.hot, u.calls[-1])')" "dnd run kawa-quick --do dnd" "a stale hot one does not matter: the click's place does"
case_ "let go: the hot one is what is under the pointer then (a drag may end anywhere)"
eq "$(py 'fresh(); p.request(); p.press(*pip("brightness", 5)); p.hover(*mid("night"), dragging=True); p.release(*mid("night")); print(p.hot, p.dragging)')" "night None"
eq "$(py 'fresh(); p.request(); p.press(*pip("brightness", 5)); p.release(600, 600); print(p.hot)')" None "let go outside: nothing"
case_ "the panel changing under a still pointer (a state read): the hot one is what is under it now"
eq "$(py 'fresh(); p.request(); p.enter(*mid("bluetooth")); a = p.hot; u.answer(NO_BT); print(a, p.hot)')" "bluetooth night" "no adapter: the bluetooth row gone, the night light stands under the pointer now"
eq "$(py 'opened("sound", SOUND); p.enter(*mid("out:73")); print(p.hot); p.refresh(); u.answer(SOUND.replace("input\t90", "output\t91\t0\tUSB DAC\t\t\t\t\t\ninput\t90")); print(p.hot)')" \
  "$(printf '%s\n' out:73 out:73)" "a device added below: the same row still under it"
eq "$(py 'opened("sound", SOUND); p.enter(*mid("out:62")); print(p.hot); p.refresh(); u.answer("\n".join(l for l in SOUND.split("\n") if not l.startswith("output\t62"))); print(p.hot)')" \
  "$(printf '%s\n' out:62 out:73)" "the row under it gone: the one that took its place"
case_ "one light in every panel and menu: the pointer moves the cursor in the sound panel, in a menu and in the launcher, as in quick settings"
eq "$(py 'opened("sound", SOUND); p.enter(*mid("out:73")); print(p.hot, p.focus)')" "out:73 out:73" "the sound panel"
eq "$(py 'fresh(); p.request("menu x", kp.Menu(["a", "b", "c"]), lambda rc, t: 0); it = p.item("2"); p.enter(it.x + 2, it.y + 2); print(p.hot, p.focus)')" "2 2" "a menu"
eq "$(py 'fresh(); p.request("launcher", kp.Launcher([]), None); print(p.hot, p.focus)')" "None None" "the launcher, no entries: nothing to take"
eq "$(py 'fresh(); p.enter(*mid("night")); print(p.hot, p.focus)')" "night None" "a panel not on screen: no cursor to move"
case_ "the pointer works whether or not the panel has the keyboard: motion, enter and clicks never ask for it"
lacks "$(sed -n '/^class Panel/,/^def mark/p' "$REPO/bin/kawa-panel")" 'has_focus'
case_ "the keyboard: the panel's own while open (exclusive: dwl treats it as a menu — a click outside takes it, closing it)"
has "$(cat "$REPO/bin/kawa-panel")" 'GtkLayerShell.set_keyboard_mode(win, GtkLayerShell.KeyboardMode.EXCLUSIVE)'
case_ "only the window on screen closes it: the one just replaced losing the keyboard a moment later does not"
has "$(cat "$REPO/bin/kawa-panel")" 'win.connect("focus-out-event", lambda w, ev: (w is view["win"] and panel.close("lost")) or False)'
has "$(cat "$REPO/bin/kawa-panel")" 'win.connect("unmap-event", lambda w, ev: (w is view["win"] and panel.close("lost")) or False)'

# ── the sound panel (--sound) ──────────────────────────────────────────────────────────
case_ "the sound panel: sound — the level, mute and the mixer, rows with their keys —, output and input — a row each under its own name and picture, the default lit —, the microphone's rows at the input's foot"
eq "$(py 'opened("sound", SOUND); print(" ".join(i.key for i in p.items)); print(p.heads)')" \
  "$(printf '%s\n' "sound mute mixer out:62 out:73 in:67 in:90 mic mictest" "[('@speaker-on', 'sound', 29, 21), ('@headphones', 'output', 29, 173), ('@mic', 'input', 29, 277)]")"
eq "$(py 'opened("sound", SOUND); print(" ".join(f"{i.key}:{i.kind}:{i.x},{i.y},{i.w},{i.h}" for i in p.items), p.size, p.win)')" \
  "sound:meter:29,53,376,48 mute:row:29,101,376,24 mixer:row:29,125,376,24 out:62:row:29,205,376,24 out:73:row:29,229,376,24 in:67:row:29,309,376,24 in:90:row:29,333,376,24 mic:row:29,357,376,24 mictest:row:29,381,376,24 (434, 426) (434, 426)" \
  "its grid: 29 px from the left edge (the hairline and 28) and 21 from the top (the hairline and 20: 20 of paper all round, S232.2), a heading (its row, 24) and 8 px of air above its first row, 24 px of air above a heading that is not first, rows 24 touching, the level two rows"
eq "$(py 'opened("sound", SOUND); print(p.item("sound").big, p.item("sound").icon, p.item("sound").fam, p.slider_x(p.item("sound")))')" "True @furin False 79" "the level an instrument (not the family's pips), the very one the brightness slider has"
eq "$(py 'opened("sound", SOUND); print(" | ".join(f"{i.glyph} {i.name} {i.lit}" for i in p.items if i.key[:3] in ("out", "in:")))')" \
  "@jack line out · analog True | @monitor LG ULTRAGEAR · HDMI False | @jack rear mic True | @jack front mic False" "each device its own picture, by what it is; the default lit (no boxes ticked)"
eq "$(py 'print([kp.device_pic(*a) for a in (("out", "line out · analog"), ("out", "LG ULTRAGEAR · HDMI"), ("out", "WH-1000XM4 · bluetooth"), ("out", "analog"), ("in", "rear mic"), ("in", "Yeti Stereo Microphone"), ("in", "line in"))])')" \
  "['@jack', '@monitor', '@headphones', '@jack', '@jack', '@input', '@jack']"
eq "$(py 'opened("sound", SOUND); print([i.lit and not i.value for i in p.items if i.key[:3] in ("out", "in:")])')" "[True, False, True, False]" "the lit rows have no value: each draws the chosen dot"
eq "$(py 'opened("sound", SOUND); print(*[f"{i.glyph} {i.name} {i.keys} {i.accel}" for i in (p.item(k) for k in ("mute", "mixer", "mic", "mictest"))], sep=" | ")')" \
  "@speaker-mute mute m m | @sliders mixer x x | @mic-mute mute microphone n n | @mic-test test microphone t t" "each what it will do, its key at the row's end"
eq "$(py 'opened("sound", SOUND.replace("muted\toff", "muted\ton").replace("mic\ton", "mic\tmuted")); print(p.item("mute").glyph, p.item("mute").name, p.item("sound").muted, p.item("sound").value, p.item("sound").icon, "|", p.item("mic").glyph, p.item("mic").name)')" \
  "@speaker-on unmute True 62% @furin | @mic unmute microphone" "muted: unmute (the level kept, its segments hollow), the microphone too"
eq "$(py 'opened("sound", "sound\tno output\nmuted\toff\nmic\tnone\n"); print(" ".join(i.key for i in p.items), p.nones, p.size)')" \
  "sound mute mixer [(29, 205), (29, 285)] (434, 330)" "no devices: each list says none; no input, no microphone to mute"
case_ "the microphone's rows: the input's foot, the last of the panel; 20 px of pad and the hairline under them; a stray line of a kawa-quick from before draws nothing"
eq "$(py 'opened("sound", SOUND); print(p.items[-1].key, p.items[-2].key, p.size[1] - (p.items[-1].y + p.items[-1].h))')" "mictest mic 21"
eq "$(py 'opened("sound", SOUND.replace("mic\ton\n", "mic\ton\ncleanmic\ton\nlevel\t50%\n")); print(" ".join(i.key for i in p.items[-3:]), p.size)')" \
  "in:90 mic mictest (434, 426)" "a stray cleanmic or level line draws nothing"
case_ "mute microphone: a click switches it (kawa-quick --do micmute), the panel stays and reads back; test microphone runs on its own, the panel stays"
eq "$(py 'opened("sound", SOUND); m = p.item("mic"); p.press(m.x + 5, m.y + 5); print(u.calls[-1]); u.answer(); print(u.calls[-1], p.visible)')" \
  "$(printf '%s\n' 'run kawa-quick --do micmute' 'run kawa-quick --state sound True')"
eq "$(py 'opened("sound", SOUND); t = p.item("mictest"); p.press(t.x + 5, t.y + 5); print(u.calls[-1], p.visible)')" "launch kawa-quick --do mictest True"
eq "$(py 'opened("sound", SOUND); p.focus = "mictest"; p.key("Return"); print(u.calls[-1], p.visible)')" "launch kawa-quick --do mictest True"
case_ "a row's own key does it, wherever the cursor is, or none: m mute, n the microphone's, t test microphone, x the mixer — what the row shows"
eq "$(py 'opened("sound", SOUND); p.key("m"); print(u.calls[-1], p.focus, p.visible)')" "run kawa-quick --do mute None True"
eq "$(py 'opened("sound", SOUND); p.key("n"); print(u.calls[-1], p.visible)')" "run kawa-quick --do micmute True"
eq "$(py 'opened("sound", SOUND); p.key("t"); print(u.calls[-1], p.visible)')" "launch kawa-quick --do mictest True"
eq "$(py 'opened("sound", SOUND); p.key("x"); print(", ".join(u.calls[-3:]), p.visible)')" "hide, light sound off, launch kawa-quick --do mixer False"
eq "$(py 'opened("sound", SOUND); p.key("j"); print(p.focus, [c for c in u.calls if c.startswith("run")])')" "sound []" "the arrows' letters stay the arrows'"
case_ "parse_sound: the levels, the devices in order, each by its short name; odd lines skipped"
eq "$(py 's = kp.parse_sound("sound\t40%\nmuted\ton\nmic\tnone\noutput\t5\t1\tA Analog Stereo\t\t\t\t\t\ninput\tx\t0\tbad\t\t\t\t\t\noutput\t6\t0\tB\n"); print(s["sound"], s["muted"], s["mic"], s["outputs"], s["inputs"])')" \
  "40% on none [('5', True, 'analog')] []"
case_ "a device's short name: the port in use, else a nick that is a name, else a card that is a product; an output adds its form"
dn() { py "print(kp.device_name($1))"; }
eq "$(dn '"output", "Ryzen HD Audio Controller Analog Stereo", "Line Out", "ALC1220 Analog", "Ryzen HD Audio Controller", "Analog Stereo", "alsa"')" "line out · analog" "the owner's speakers"
eq "$(dn '"output", "Ryzen HD Audio Controller Analog Stereo", "Headphones", "ALC1220 Analog", "Ryzen HD Audio Controller", "Analog Stereo", "alsa"')" "headphones · analog" "headphones in the front jack"
eq "$(dn '"output", "Navi 48 HDMI/DP Audio Controller Digital Stereo (HDMI)", "HDMI / DisplayPort", "LG ULTRAGEAR", "Navi 48 HDMI/DP Audio Controller", "Digital Stereo (HDMI)", "alsa"')" "LG ULTRAGEAR · HDMI" "the monitor's own name, as it is"
eq "$(dn '"output", "Navi 48 HDMI/DP Audio Controller Digital Stereo (HDMI 2)", "HDMI / DisplayPort", "HDMI 1", "Navi 48 HDMI/DP Audio Controller", "Digital Stereo (HDMI 2)", "alsa"')" "HDMI 2" "no monitor name: the form alone"
eq "$(dn '"input", "Ryzen HD Audio Controller Analog Stereo", "Rear Microphone", "ALC1220 Analog", "Ryzen HD Audio Controller", "Analog Stereo", "alsa"')" "rear mic"
eq "$(dn '"input", "Ryzen HD Audio Controller Analog Stereo", "Front Microphone", "ALC1220 Analog", "Ryzen HD Audio Controller", "Analog Stereo", "alsa"')" "front mic"
eq "$(dn '"output", "Ryzen HD Audio Controller Digital Stereo (IEC958)", "Digital Output (S/PDIF)", "ALC1220 Digital", "Ryzen HD Audio Controller", "Digital Stereo (IEC958)", "alsa"')" "S/PDIF"
eq "$(dn '"output", "Ryzen HD Audio Controller Analog Surround 5.1", "Line Out", "ALC1220 Analog", "Ryzen HD Audio Controller", "Analog Surround 5.1", "alsa"')" "line out · analog 5.1"
eq "$(dn '"input", "Yeti Stereo Microphone Analog Stereo", "Analog Input", "Yeti Stereo Microphone", "Yeti Stereo Microphone", "Analog Stereo", "alsa"')" "Yeti Stereo Microphone" "a USB microphone: its product's name"
eq "$(dn '"output", "WH-1000XM4", "", "WH-1000XM4", "WH-1000XM4", "", "bluez5"')" "WH-1000XM4 · bluetooth"
eq "$(dn '"output", "Starship/Matisse HD Audio Controller Analog Stereo", "", "", "", "", ""')" "analog" "nothing but the description: its form"
eq "$(dn '"output", "Echo-Cancel Sink", "", "", "", "", ""')" "Echo-Cancel Sink" "no form either: the description as it is"
case_ "two alike: told apart by their cards, else by number"
eq "$(py 'H = ("HDMI / DisplayPort", "HDMI 0"); print(kp.device_names([("output", "Navi 48 HDMI/DP Audio Controller Digital Stereo (HDMI)", *H, "Navi 48 HDMI/DP Audio Controller", "Digital Stereo (HDMI)", "alsa"), ("output", "Radeon High Definition Audio Controller Digital Stereo (HDMI)", *H, "Radeon High Definition Audio Controller", "Digital Stereo (HDMI)", "alsa"), ("output", "X", "", "", "", "", ""), ("output", "X", "", "", "", "", "")]))')" \
  "['HDMI · Navi 48', 'HDMI · Radeon', 'X', 'X 2']"
case_ "every short name fits its row whole (the row's 314 px — 39 columns of the face's 8 px —, from its name's cell to the chosen dot's two cells of air, the dot and the row's inset) — no …"
eq "$(py 's = kp.parse_sound(SOUND); print(max(kp.px_of(n) for _, _, n in s["outputs"] + s["inputs"]) <= kp.INNER - kp.NAME_X - kp.RIGHT_IN - 2 * kp.CELL - kp.DOT == 314)')" True
case_ "a row's look: the one in use (lit) in strong ink, the others quiet; the pointer adds nothing (it moves the cursor), the cursor turns it vermilion"
eq "$(py 'opened("sound", SOUND); a, b = p.item("out:62"), p.item("out:73"); print(*[" ".join(str(v) for v in kp.look(i, f, h).values()) for i, f, h in ((a, False, False), (b, False, False), (b, False, True), (b, True, False))], sep=" | ")')" \
  "None None None strong strong muted text | None None None muted text muted text | None None None muted text muted text | None select_edge None text_on_select text_on_select text text"
case_ "another output picked (a click or Enter): the default (kawa-quick --do output ID: wpctl set-default), the panel stays and reads again"
eq "$(py 'opened("sound", SOUND); p.press(*mid("out:73")); print(u.calls[-1]); u.answer(); print(u.calls[-1], p.visible)')" \
  "$(printf '%s\n' 'run kawa-quick --do output 73' 'run kawa-quick --state sound True')"
eq "$(py 'opened("sound", SOUND); p.press(*mid("in:90")); print(u.calls[-1])')" "run kawa-quick --do input 90" "an input"
eq "$(py 'opened("sound", SOUND); p.focus = "out:73"; p.key("Return"); print(u.calls[-1])')" "run kawa-quick --do output 73" "Enter"
eq "$(py 'opened("sound", SOUND); p.press(*mid("out:62")); p.press(*mid("in:67")); print([c for c in u.calls if c.startswith("run")])')" "[]" "the one in use: nothing to change"
case_ "mute and mute microphone: switched over, the panel stays; mixer: the panel closes, wiremix opens (kawa-quick --do mixer)"
eq "$(py 'opened("sound", SOUND); it = p.item("mute"); p.press(it.x + 43, it.y + 10); print(u.calls[-1]); u.answer(); print(u.calls[-1], p.visible)')" \
  "$(printf '%s\n' 'run kawa-quick --do mute' 'run kawa-quick --state sound True')"
eq "$(py 'opened("sound", SOUND); it = p.item("mic"); p.press(it.x + 83, it.y + 10); print(u.calls[-1], p.visible)')" "run kawa-quick --do micmute True"
eq "$(py 'opened("sound", SOUND); it = p.item("mictest"); p.press(it.x + 283, it.y + 10); print(u.calls[-1], p.visible)')" "launch kawa-quick --do mictest True" "test microphone: the right half"
eq "$(py 'opened("sound", SOUND); it = p.item("mixer"); p.press(it.x + 283, it.y + 10); print(", ".join(u.calls[-3:]), p.visible)')" "hide, light sound off, launch kawa-quick --do mixer False"
case_ "the volume: dragged, clicked, the wheel, ← →, as quick settings' (kawa-quick --do volume N), one at a time"
eq "$(py 'opened("sound", SOUND); p.press(79 + 156, 79); print(p.state["sound"], u.calls[-1])')" "50% run kawa-quick --do volume 50"
eq "$(py 'opened("sound", SOUND); p.press(79 + 4, 79); p.hover(444, 79, dragging=True); p.hover(79 + 251, 79, dragging=True); print(sum(c.startswith("run kawa-quick --do volume") for c in u.calls)); u.answer(); print(u.calls[-1])')" \
  "$(printf '%s\n' 1 'run kawa-quick --do volume 79')"
eq "$(py 'opened("sound", SOUND); p.wheel(200, 59, True); print(p.state["sound"])')" 65%
eq "$(py 'opened("sound", SOUND); p.key("Down"); p.key("Right"); print(p.focus, p.state["sound"])')" "sound 65%"
case_ "muted: a level set unmutes (kawa-quick --do volume does) — even the same level; the segments solid again at once (hollow while muted)"
eq "$(py 'opened("sound", SOUND.replace("muted\toff", "muted\ton").replace("sound\t62%", "sound\t64%")); print(p.item("sound").muted); p.press(79 + 203, 79); print(p.state["sound"], p.state["muted"], p.item("sound").muted, u.calls[-1])')" \
  "$(printf '%s\n' True '64% off False run kawa-quick --do volume 64')"
case_ "no snapping back: a read of the sound panel started before a change leaves the volume (and its unmute) as set"
eq "$(py 'opened("sound", SOUND.replace("muted\toff", "muted\ton")); p.press(282, 79); p.release(); p.refresh(); u.answer(); u.answer(SOUND.replace("muted\toff", "muted\ton")); print(p.state["sound"], p.state["muted"])')" "64% off"
case_ "a level set in one panel is every panel's: quick settings shows it too, and its older read does not undo it"
eq "$(py 'opened("sound", SOUND); p.refresh("quick"); p.press(282, 79); print(p.states["quick"]["sound"]); u.answer(STATE); print(p.states["quick"]["sound"])')" \
  "$(printf '%s\n' 64% 64%)"
eq "$(py 'opened("brightness", "brightness\t70%\n"); p.key("Right"); print(p.states["quick"]["brightness"], p.state["brightness"])')" "75% 75%"
case_ "the arrows: up and down through the rows; left and right on a row: nothing"
eq "$(py 'opened("sound", SOUND); p.focus = "sound"; [p.key(k) for k in ("Down", "Right", "Down", "Down", "Down", "Down", "Down", "Down")]; print(p.focus)')" mic
eq "$(py 'opened("sound", SOUND); p.focus = "mic"; p.key("Up"); p.key("Up"); print(p.focus)')" in:67

# ── the brightness slider (--brightness) ───────────────────────────────────────────────
case_ "the brightness slider: the instrument alone, as the sound panel has its level: that panel's width, two rows"
eq "$(py 'opened("brightness", "brightness\t70%\n"); i = p.items[0]; print([(i.key, i.kind, i.icon, i.name, i.big, i.x, i.y, i.w, i.h)], p.size, p.win, p.slider_x(i))')" \
  "[('brightness', 'meter', '@lantern', 'brightness', True, 29, 21, 376, 48)] (434, 90) (434, 90) 79"
eq "$(py 'opened("sound", SOUND); print(p.slider_x(p.item("sound")))')" 79 "the sound panel's: the same column"
case_ "its keys: ← → (h l) change it from the first press (it is all there is) — no cursor drawn for that; a click, a drag, the wheel"
eq "$(py 'opened("brightness", "brightness\t70%\n"); p.key("Right"); p.key("h"); print(p.focus, p.state["brightness"], [c for c in u.calls if c.startswith("run")][0])')" \
  "None 70% run kawa-quick --do brightness 75"
eq "$(py 'opened("brightness", "brightness\t70%\n"); p.press(79 + 156, 51); print(p.state["brightness"])')" 50%
eq "$(py 'opened("brightness", "brightness\t70%\n"); p.wheel(200, 31, False); print(p.state["brightness"])')" 65%
eq "$(py 'opened("brightness", "brightness\tno DDC/CI\n"); p.key("Right"); print(p.state["brightness"], u.calls)')" "no DDC/CI []" "no DDC/CI: the words, the keys do nothing"
eq "$(py 'opened("brightness", "brightness\t70%\n"); p.key("Tab"); print(p.focus)')" brightness "Tab shows the cursor on it"

# ── one panel at a time, each its own key, marker and poke ─────────────────────────────
case_ "each mode reads its own state (kawa-quick --state, --state sound, --state brightness)"
for m in sound brightness; do
  eq "$(py "fresh(); p.request('$m'); print(u.calls[-1])")" "run kawa-quick --state $m" "$m"
done
case_ "--sound, --brightness: open, and the same again closes it"
for m in sound brightness; do
  eq "$(py "fresh(); p.request('$m'); print(', '.join(u.calls), p.visible, p.mode); u.calls.clear(); u.t += 0.6; p.request('$m'); print(', '.join(u.calls), p.visible)")" \
    "$(printf '%s\n' "show, light $m on, run kawa-quick --state $m True $m" "hide, light $m off False")" "$m"
done
case_ "opening one closes the one open: never two (quick settings, sound, brightness, in any order)"
eq "$(py 'fresh(); p.request(); u.calls.clear(); p.request("sound"); print(", ".join(u.calls), p.mode, p.visible)')" \
  "hide, light quick off, show, light sound on, run kawa-quick --state sound sound True"
eq "$(py 'fresh(); p.request("sound"); u.calls.clear(); p.request("brightness"); print(", ".join(u.calls))')" \
  "hide, light sound off, show, light brightness on, run kawa-quick --state brightness"
eq "$(py 'fresh(); p.request("brightness"); u.calls.clear(); p.request(); print(", ".join(u.calls))')" \
  "hide, light brightness off, show, light quick on, run kawa-quick --state"
eq "$(py '
fresh(); lit = set()
u.light = lambda m, on: lit.add(m) if on else lit.discard(m)
for m in ("quick", "sound", "brightness", "sound", "quick", "brightness", "brightness", "quick"):
    u.t += 1; p.request(m); print(sorted(lit), end=" ")')" \
  "['quick'] ['sound'] ['brightness'] ['sound'] ['quick'] ['brightness'] [] ['quick'] " "one lit at most, the one open"
case_ "a click on another module while one is open: that click closed it (outside) — the other opens all the same"
eq "$(py 'fresh(); u.cid = "c1"; p.request("sound"); u.cid = "c2"; p.close("lost"); u.t += 0.1; p.request("brightness"); print(p.mode, p.visible)')" "brightness True"
eq "$(py 'fresh(); u.cid = "c1"; p.request("sound"); u.cid = "c2"; p.close("lost"); u.t += 0.1; p.request("sound"); print(p.visible)')" False "its own module's click: closed it stays"
eq "$(py 'fresh(); p.request("sound"); u.t += 0.1; p.request("brightness"); u.t += 0.1; p.request("sound"); print(p.mode, p.visible)')" "sound True" "another's key switches to it, then its own key back"
case_ "every way out takes its marker away: its key, Esc, a click outside, another menu or the launcher (close), a choice, another panel"
for m in quick sound brightness; do
  for how in 'p.request(M)' 'p.key("Escape")' 'p.close("lost")' 'p.close("chosen")' 'p.request(OTHER)'; do
    eq "$(py "M = '$m'; OTHER = 'sound' if M != 'sound' else 'quick'; fresh(); p.request(M); u.t += 1; u.calls.clear(); $how; print('light ' + M + ' off' in u.calls)")" True "$m: $how"
  done
done
eq "$(py 'fresh(); p.request("sound"); u.answer(SOUND); u.calls.clear(); p.press(*mid("mixer")); print("light sound off" in u.calls)')" True "sound: mixer"
eq "$(py 'fresh(); p.request(); u.calls.clear(); p.press(*mid("network")); print("light quick off" in u.calls)')" True "quick: an opener"
case_ "… even when taking the window away fails"
eq "$(py '
fresh(); p.request("sound"); u.calls.clear()
def bad(): raise RuntimeError("gone")
u.hide = bad
try: p.close("chosen")
except RuntimeError: pass
print(u.calls, p.visible)')" "['light sound off'] False"
case_ "the markers: each mode's file, holding the panel's pid while open, gone when closed; one left by a panel gone, cleared as it starts"
eq "$(py 'import os; print(*[os.path.basename(kp.MARKS[m]) for m in kp.MODES])')" \
  "kawa-panel.open kawa-panel-sound.open kawa-panel-brightness.open"
eq "$(py 'print(kp.POKE)')" "{'quick': 15, 'sound': 16, 'brightness': 14, 'launcher': 20}" "the cat +15 · a new +16 for the sound · the brightness module's own +14 · the scroll's +20 for the launcher"
R=$TMP/rt; mkdir -p "$R"
eq "$(XDG_RUNTIME_DIR=$R py '
import os
kp.mark("sound", True); print(sorted(os.listdir(kp.RUN)), open(kp.MARKS["sound"]).read().strip() == str(os.getpid()))
kp.mark("sound", False); kp.mark("sound", False); print(sorted(os.listdir(kp.RUN)))')" \
  "$(printf '%s\n' "['kawa-panel-sound.open'] True" "[]")" "written whole (a rename), then gone; twice gone is no error"
: >"$R/kawa-panel.open"; echo 1 >"$R/kawa-panel-brightness.open"; ln -sf /nonexistent "$R/kawa-panel-sound.open"
eq "$(XDG_RUNTIME_DIR=$R py 'print(kp.stale_marks()); import os; print(sorted(os.listdir(kp.RUN)))')" \
  "$(printf '%s\n' "['quick', 'sound', 'brightness']" "[]")" "a dangling link too"
has "$(sed -n '/    finally:/,/return 0/p' "$REPO/bin/kawa-panel")" 'panel.close("ended")' "ended (SIGTERM, SIGHUP, Ctrl+C): the open one's marker goes"
has "$(cat "$REPO/bin/kawa-panel")" 'for mode in stale_marks():' "killed or crashed: its next start clears it (and the bar's lit() checks the pid meanwhile)"
case_ "the panel never hides alive with a marker: closing always destroys its window and takes the marker"
has "$(sed -n '/        def hide(self):/,/destroy/p' "$REPO/bin/kawa-panel")" 'GLib.idle_add(w.destroy)'
eq "$(grep -c 'ui.hide()' "$REPO/bin/kawa-panel")" 1 "only close() takes the window away"
eq "$(py 'fresh(); p.request(); p.close("chosen"); print(p.visible, u.calls[-2:])')" "False ['hide', 'light quick off']"
case_ "opened by its key: every panel's right hairline 8 px from the right edge (a margin of 8: the window is the frame's box, nothing past it, S232; the bar's modules sit within a panel's width of its end); 8 px under the bar"
for m in quick sound brightness; do
  eq "$(py "fresh(); p.request('$m'); print(p.place)")" "('right', 8, None)" "$m"
done
eq "$(py 'print(kp.menu_place(True, None, 300), kp.menu_place(False, None, 300), kp.EDGE, kp.where(None, 300)[1])')" "('right', 8, None) ('centre', 0, None) 8 8" "a menu dropped from the bar by a key: as quick settings; any other in the middle"
case_ "--middle (the calendar, the timer): dropped from the bar's middle, the date's — a click or a key alike, on the clicked output; the top alone anchored (centred on it)"
eq "$(py 'print(kp.menu_place(True, None, 434, True), kp.menu_place(True, (880, 0, 1920), 434, True), kp.menu_place(True, (2900, 1920, 2560), 434, True))')" \
  "('middle', 0, None) ('middle', 0, 0) ('middle', 0, 1920)" "by a key: dwl's output; by a click: that one"
eq "$(py 'print(kp.menu_place(False, None, 434, True))')" "('centre', 0, None)" "--middle without --drop: the middle of the screen, as any menu"
f=$(sed -n '/side, margin, out_x = panel.place/,/area.set_size_request/p' "$REPO/bin/kawa-panel")
has "$f" 'if side == "middle":'; has "$f" 'GtkLayerShell.set_anchor(win, GtkLayerShell.Edge.TOP, True)'
has "$f" 'if side in ("left", "middle") and out_x is not None:' "(the clicked output)"
lacks "$(cat "$REPO/bin/kawa-panel")" "MARGIN" "no place of its own per panel"
has "$(cat "$REPO/bin/kawa-panel")" 'GtkLayerShell.set_margin(win, edge, margin)'
case_ "robust: a level set before its state line arrived (no KeyError), a mark icons.sh does not know (the window's picture, not an error), a bad fifo line (logged, the watch lives on)"
eq "$(py 'fresh(); del p.states["quick"]["sound"]; p.set_level("sound", 40); print(p.item("sound").value)')" "40%" "the level set shows what was asked"
f=$(cat "$REPO/bin/kawa-panel")
has "$f" 'ic.get(a.mark.replace("-", "_"))' "(an app's mark: looked up, never indexed)"
has "$f" 'or ic.get("gamepad" if game else "window") or ic.get("window"))'
has "$(sed -n '/    def on_fifo/,/    def fifo_line/p' "$REPO/bin/kawa-panel")" 'except Exception as e:' "(each fifo line in its own try: the callback always returns True)"
case_ "a menu from the bar's middle (B4 G2-05, B2 F29, S232): no air before its frame — the window is the frame's box, as anywhere, and its frame centred to the pixel by its left margin, (the output's width − the box's + 1) // 2 (dwl's own rounding)"
eq "$(py 'fresh(); u.at = (880, 0, 1920); p.request("menu kawa-calendar", kp.Menu(["a", "b"], drop=True, middle=True), lambda rc, t: 0); print(p.place, p.size, p.win, p.win == p.size)')" \
  "('middle', 0, 0) (218, 90) (218, 90) True"
eq "$(py 'fresh(); p.request("menu kawa-calendar", kp.Menu(["a", "b"], drop=True, middle=True), lambda rc, t: 0); print(p.place, p.win)')" "('middle', 0, None) (218, 90)" "by a key: dwl's output"
eq "$(py 'print(kp.middle_left(1920, 218), kp.middle_left(1920, 219), kp.middle_left(2560, 386))')" "851 851 1087" "the frame's middle on the output's: the clock's (923 to 996: 959.5)"
f=$(sed -n '/side, margin, out_x = panel.place/,/area.set_size_request/p' "$REPO/bin/kawa-panel")
has "$f" 'GtkLayerShell.set_anchor(win, GtkLayerShell.Edge.LEFT, True)'
has "$(sed -n '/        def redraw(self, \*items):/,/            a.queue_draw()/p' "$REPO/bin/kawa-panel")" 'hang_middle(view["win"])' "a resize (a timer started) keeps it centred"
eq "$(py 'fresh(); p.request("menu kawa-drives", kp.Menu(["a", "b"], drop=True), lambda rc, t: 0); print(p.place, p.win); p.request("menu kawa-power", kp.Menu(["a", "b"]), lambda rc, t: 0); print(p.place, p.win)')" \
  "$(printf '%s\n' "('right', 8, None) (218, 90)" "('centre', 0, None) (218, 90)")" "a dropdown from the right: the box, nothing round it, no air before; a menu in the middle of the screen the same (B4 G2-04: no air above it either, 20 px of paper above the first row and under the last)"
eq "$(py 'fresh(); p.request("menu kawa-calendar", kp.Menu(["a", "b"], drop=True, middle=True), lambda rc, t: 0); p.close("chosen"); p.request("sound"); print(p.win == p.size)')" "True" "the next panel opens as the box too"
case_ "opened by a click on the bar: centred under the pointer, on that output, kept 8 px inside its edges"
eq "$(py 'print(kp.hang(1563, 0, 1920, 434), kp.hang(1616, 0, 1920, 312), kp.hang(1900, 0, 1920, 256), kp.hang(30, 0, 1920, 256), kp.hang(960, 0, 1920, 256))')" "1346 1460 1656 8 832" \
  "the volume (the sound panel, 434 wide), the brightness (a slider 312 wide), the cat (quick settings, 256 wide: held at the right edge, 1920 − 256 − 8, its right edge on x 1912 as v9-spec 4 has it), the far left (8), the middle (960 − 128)"
eq "$(py 'print(kp.hang(1920 + 1563, 1920, 2560, 434), kp.hang(1920 + 2550, 1920, 2560, 434), kp.hang(1925, 1920, 2560, 434))')" "1346 2118 8" \
  "on a second output (its own x and width): the margin is the output's own"
eq "$(py 'print(kp.hang(100, 0, 300, 434))')" 8 "an output narrower than the panel: from its left edge"
case_ "dwl's record (X Y OUTPUT OUTPUT_X OUTPUT_WIDTH): taken only while fresh (under 1 s old), and only whole"
eq "$(py 'print(kp.bar_click("1563 15 DP-1 0 1920\n", 0.2), kp.bar_click("1563.7 15 DP-1 1920 2560", 0.0), kp.bar_click("1563 15 DP-1 0 1920", 1.5), kp.bar_click("1563 15 DP-1 0", 0.1), kp.bar_click("x 15 DP-1 0 1920", 0.1), kp.bar_click("", 0.1))')" \
  "(1563, 0, 1920) (1563, 1920, 2560) None None None None"
eq "$(py 'fresh(); u.at = (1563, 0, 1920); p.request("sound"); print(p.place); u.at = None; u.t += 1; p.request("sound"); u.t += 1; p.request("sound"); print(p.place)')" \
  "$(printf '%s\n' "('left', 1346, 0)" "('right', 8, None)")" "each open asks anew: a click's place does not stay for the key's"
eq "$(py 'fresh(); u.at = (1900, 0, 1920); p.request(); print(p.place, p.place[1] + p.size[0])')" "('left', 1656, 0) 1912" "the cat: under it, held 8 px from the right edge (1920 − 256 − 8): its right edge on x 1912"
eq "$(XDG_RUNTIME_DIR=$TMP py 'import os; print(os.path.basename(kp.POINTER), kp.FRESH, kp.EDGE)')" "dwl-pointer 1.0 8"
case_ "a state read for another panel than the open one: kept, the open one's layout untouched"
eq "$(py 'opened("sound", SOUND); n = len(p.items); p.refresh("quick"); u.answer(STATE); print(len(p.items) == n, p.mode, p.states["quick"]["night"])')" "True sound on"

# ── asking the running panel ───────────────────────────────────────────────────────────
case_ "--open, --sound and --brightness with a panel running: a request line into its fifo each, whole, in order"
R=$TMP/ask; mkdir -p "$R"; mkfifo "$R/kawa-panel.in"; exec 6<>"$R/kawa-panel.in"
python3 -I -c 'import time; time.sleep(30)' kawa-panel & pp=$! # (a process whose command line says kawa-panel)
for _ in {1..20}; do grep -qa kawa-panel "/proc/$pp/cmdline" 2>/dev/null && break; sleep 0.05; done
echo "$pp" >"$R/kawa-panel.pid"
for m in --open --sound --brightness; do rc 0 env XDG_RUNTIME_DIR="$R" PYTHONPATH="$P" python3 "$REPO/bin/kawa-panel" "$m"; done
got=""; for _ in 1 2 3; do read -r -t 2 -u 6 l && got+="$l|"; done
eq "$got" "toggle quick|toggle sound|toggle brightness|"
kill "$pp" 2>/dev/null; wait "$pp" 2>/dev/null; exec 6<&-
case_ "kawa-quick asks it with bash alone (the bar's cat, volume and brightness; Super+X, Super+A): 200 requests from 20 at once — every one arrives, whole"
mkfifo "$R/in2"; mv "$R/in2" "$R/kawa-panel.in"; exec 6<>"$R/kawa-panel.in"
python3 -I -c 'import time; time.sleep(60)' kawa-panel & pp=$!
for _ in {1..20}; do grep -qa kawa-panel "/proc/$pp/cmdline" 2>/dev/null && break; sleep 0.05; done
echo "$pp" >"$R/kawa-panel.pid"
cat <&6 >"$TMP/reqs" & cp=$!
pids=(); for _ in {1..20}; do (for j in {1..10}; do if ((j % 3)); then XDG_RUNTIME_DIR=$R kawa-quick; else XDG_RUNTIME_DIR=$R kawa-quick sound; fi; done) & pids+=($!); done
wait "${pids[@]}"; sleep 0.3; kill "$cp" 2>/dev/null; wait "$cp" 2>/dev/null
eq "$(sort "$TMP/reqs" | uniq -c | awk '{print $1, $2, $3}' | tr '\n' '|')" "140 toggle quick|60 toggle sound|"
kill "$pp" 2>/dev/null; wait "$pp" 2>/dev/null; exec 6<&-
has "$(cat "$REPO/bin/kawa-quick")" 'sound)      toggle sound ;;'
has "$(cat "$REPO/src/dwl/config.h")" 'SHCMD("kawa-quick sound")'
case_ "a menu's options: --drop, --middle, --index, --stay, --password are flags; --title, --width, --lines, --select, --prompt take a value (a number for the three counts); anything else is wrong use"
eq "$(py 'a = kp.menu_args(["--drop", "--middle", "--index", "--select", "3", "--title", "t"]); print(a["drop"], a["middle"], a["index"], a["select"], a["title"], a["stay"], a["password"])')" "True True True 3 t False False"
eq "$(py 'print(kp.menu_args([])["middle"], kp.menu_args(["--drop"])["middle"], kp.menu_args(["--middle", "--title"]), kp.menu_args(["--select", "x"]), kp.menu_args(["--bogus"]))')" "False False None None None"
case_ "a menu's request: the caller, its options, its rows (kawa-menu's file) — a wrong one is no menu"
eq "$(py 'w, m = kp.menu_request("kawa-calendar\n3\n--drop\n--title\npick one\npart\t暦\tOct\nrow\tx\ta\n")
print(w, m.drop, repr(m.title), [l[1] for l in m.lines])')" "kawa-calendar True 'pick one' ['part', 'row']"
eq "$(py 'w, m = kp.menu_request("kawa-calendar\n2\n--drop\n--middle\ncell\t1\n"); print(m.drop, m.middle)')" "True True" "--middle read"
eq "$(py 'w, m = kp.menu_request("kawa-drives\n1\n--drop\nrow\tx\ta\n"); print(m.drop, m.middle)')" "True False" "(none: not dropped from the middle)"
eq "$(py 'print([kp.menu_request(t) for t in ("", "x\n", "x\nz\n", "x\n2\n--title\n", "x\n1\n--bogus\n")])')" "[None, None, None, None, None]"
eq "$(py 'w, m = kp.menu_request("kawa-power\n0\n"); print(w, m.lines, m.drop)')" "kawa-power [] False" "no rows: an empty menu"
case_ "a dropdown lights its button: kawa-drop.open (the panel's pid, the script that asked), its module poked — and dark again as it goes"
eq "$(py 'print(kp.poke_sigs("menu kawa-calendar"), kp.poke_sigs("menu kawa-timer"), kp.poke_sigs("menu kawa-power"), kp.poke_sigs("sound"), kp.poke_sigs("menu kawa-quick"), kp.DROP_POKE["kawa-quick"])')" \
  "[19] [] None [16] [12] 12" "do not disturb's dropdown (kawa-quick dnd) pokes the mode tile: SIGRTMIN+12"
case_ "the bar told from the panel itself, no process started: SIGRTMIN+N to waybar (only once it catches it), every long-running module woken"
R3=$TMP/poke; mkdir -p "$R3"; mkfifo "$R3/kawa-bar.wake.$$"; exec 6<>"$R3/kawa-bar.wake.$$"
python3 -I -c 'import ctypes, signal, sys, time
ctypes.CDLL(None).prctl(15, b"waybar")
for n in (12, 15):
    signal.signal(signal.SIGRTMIN + n, lambda s, f: open(sys.argv[1], "a").write(f"{s - signal.SIGRTMIN}\n"))
open(sys.argv[1] + ".up", "w").close(); time.sleep(20)' "$TMP/wb.log" & wb=$!
for _ in {1..100}; do [[ -e $TMP/wb.log.up ]] && break; sleep 0.05; done
XDG_RUNTIME_DIR=$R3 py "kp._bar[0] = $wb; "'kp.poke("quick"); kp.poke("sound"); kp.poke("menu kawa-quick")'
# (a wait, not a pause: done the moment both have arrived — 5 s at most, for a loaded machine)
for _ in {1..100}; do [[ $(wc -l <"$TMP/wb.log" 2>/dev/null) -ge 2 ]] && break; sleep 0.05; done
eq "$(sort "$TMP/wb.log" | tr '\n' ' ')" "12 15 " "quick settings: +15 alone; do not disturb's dropdown: +12; the sound's +16 not caught: not sent (it would end waybar)"
kill -0 "$wb" 2>/dev/null && _ok || _no "waybar ended by a signal it does not catch"
n=0; while read -r -t 0.2 -u 6 _; do ((n++)); done; eq "$n" 3 "the wake fifo: a line each"
kill "$wb" 2>/dev/null; wait "$wb" 2>/dev/null; exec 6<&-
R2=$TMP/drop; mkdir -p "$R2"
eq "$(XDG_RUNTIME_DIR=$R2 py 'import os
kp.mark("menu kawa-weather", True); print(open(kp.DROP).read().split()[1], open(kp.DROP).read().split()[0] == str(os.getpid()))
kp.mark("menu kawa-weather", False); print(os.path.exists(kp.DROP))
kp.mark("menu kawa-quick", True); print(open(kp.DROP).read().split()[1]); kp.mark("menu kawa-quick", False)')" "$(printf 'kawa-weather True\nFalse\nkawa-quick')" "(the mode tile reads \"kawa-drop.open kawa-quick\")"
eq "$(py 'fresh(); p.request("menu kawa-calendar", kp.Menu(["a"], drop=True), lambda *a: 0); p.close("lost"); print([c for c in u.calls if c.startswith("light")])')" \
  "['light menu kawa-calendar on', 'light menu kawa-calendar off']"
eq "$(py 'fresh(); p.request("menu kawa-power", kp.Menu(["a"]), lambda *a: 0); p.close("lost"); print([c for c in u.calls if c.startswith("light")])')" "[]" \
  "a menu not dropped from the bar: no button to light"

# ── a menu's size ─────────────────────────────────────────────────────────────────────
case_ "a menu sizes to its content, in whole cells: the value 16 px after the widest detail, rows ending flush at the content's edge (the weather's week)"
eq "$(py 'i = kp.icons(); m = kp.Menu(["part\t" + i["cloud"] + "\tSharjah", "row\t☼\tMon 19\tscorching\t31°", "row\t☁\tTue 20\tmild\t24°"])
print(m.inner(), kp.columns([l[2] for l in m.lines if l[1] == "row"], kp.px_of))')" "216 (96, 205)" "the names 48 px: details at 32 + 48 + 16 = 96; scorching (72) ends at 168, + 16 + the widest value (21: two digits and the narrow °): 205; its right inset 8; whole cells: 216 wide"
eq "$(py 'print(kp.Menu(["row\tx\tlock", "row\tx\tshut down"]).inner())')" 160 "a short menu: 160 px at least (20 cells)"
eq "$(py 'print(kp.Menu(["key\tx\tprevious", "key\tx\tnext", "key\tx\ttoday"]).inner())')" "$(( ( (3 * (16 + 12 + 8 + 64) + 2 * 8 + 7) / 8) * 8 ))" "keys sharing a row: each as wide as the widest (2 cells of air, the icon 12, a gap, the name), 8 apart — 316 px, whole cells: 320"
eq "$(py 'print(kp.px_of("a—b…"), kp.px_of("写真"), kp.px_of("ab"), kp.px_of("31°"), kp.px_of("a.b"))')" "30 28 16 21 18" "a letter of the face counts 8 (its narrow signs their own: ° 5, a full stop 2); what the face lacks Sumi UI's column, 7, a wide letter (a kana, a CJK sign) 14"
case_ "a menu's width, line by line (whole cells): a heading needs 3 cells in, its name, 8 px and 4 cells of rule — and, with a value, 8 px and the value; the calendar's grid 7 days of 40 and 6 gaps of 8"
eq "$(py 'n = "abcdefghijklmnopqrst"; print(kp.Menu(["part\tI\t" + n]).inner(), kp.Menu(["part\tI\t" + n + "\tup 03h 07m"]).inner())')" "224 312" "24 + 160 + 8 + 32 = 224; with a value 8 + 80 more = 312"
eq "$(py 'print(kp.Menu(["cell\t1"]).inner(), kp.Menu(["cell\t1"] * 42).inner(), 7 * kp.CELL_W + 6 * kp.GAP, kp.CELL_W)')" "328 328 328 40"
case_ "a menu's width is always whole cells (8 px) and its rows end flush at the content's edge, the keys' last one with them"
eq "$(py 'print(all(kp.Menu(["row\tx\t" + "a" * n]).inner() % kp.CELL == 0 for n in range(1, 60)), kp.Menu(["row\tx\ta"]).inner())')" "True 160" "every width a multiple of 8, 160 at least"
eq "$(py 'lay = kp.layout_menu(kp.Menu(["part\tI\tone", "row\tx\tsome words here", "on\tx\tb", "key\t<\tprev", "key\t>\tnext"]))
print(lay.size, [(it.kind, it.x, it.w, it.x + it.w == lay.size[0] - (kp.PAD_X + kp.BORDER)) for it in lay.items])')" \
  "(218, 154) [('row', 29, 160, True), ('row', 29, 160, True), ('key', 29, 76, False), ('key', 113, 76, True)]" "rows the content's width, flush right; two keys share it (76 each, 8 apart), the last flush too"
case_ "the chosen one's dot: a lit row (an on line) with no value reserves its room — two cells of air and the 6 px dot — in the menu's width; a row with a value draws no dot and reserves nothing"
eq "$(py 'n = "abcdefghijklmnopqrst"; print(kp.Menu(["row\tx\t" + n]).inner(), kp.Menu(["on\tx\t" + n]).inner(), kp.DOT + 2 * kp.CELL)')" "200 224 22" "the name from cell 4: 32 + 160 = 192, the row's right inset: 200; with the dot 200 + 22 = 222 → 224"
eq "$(py 'n = "abcdefghijklmnopqrst"; print(kp.Menu(["row\tx\t" + n + "\tdetail"]).inner(), kp.Menu(["on\tx\t" + n + "\tdetail"]).inner())')" "264 288" "with a detail: its column 32 + 160 + 16 = 208, + 48 = 256, the inset: 264; with the dot 286 → 288"
eq "$(py 'n = "abcdefghijklmnopqrst"; print(kp.Menu(["row\tx\t" + n + "\tdetail\tvalue"]).inner(), kp.Menu(["on\tx\t" + n + "\tdetail\tvalue"]).inner())')" "320 320" "a value takes the dot's place: nothing more reserved"
eq "$(py 'print([(it.key, it.lit, it.lit and not it.value) for it in kp.layout_menu(kp.Menu(["row\tx\ta", "on\tx\tb", "on\tx\tc\td\te"])).items])')" "[('0', False, False), ('1', True, True), ('2', True, False)]" "which rows draw the dot: lit and without a value"
case_ "a menu's grid (§3): a heading is its row and 8 px of air, a row of air above one that is not first; rows 24 px, touching; keys one row high, 8 px under what is above them and 8 apart sharing a row; a row only read (info) is never an item"
eq "$(py 'lay = kp.layout_menu(kp.Menu(["part\tI\tone\tvalue", "row\tx\ta", "on\tx\tb", "part\tI\ttwo", "info\tx\tc\td", "key\t<\tprev", "key\t>\tnext", "key\t=\ttoday", "row\tx\tz"]))
print(lay.size, lay.heads); print([(it.key, it.kind, it.x, it.y, it.w, it.h) for it in lay.items]); print(lay.marks, lay.rules, lay.view)')" \
  "$(printf '%s\n' "(306, 266) [('I', 'one', 29, 21, 'value'), ('I', 'two', 29, 125)]" "[('1', 'row', 29, 53, 248, 24), ('2', 'row', 29, 77, 248, 24), ('5', 'key', 29, 189, 77, 24), ('6', 'key', 114, 189, 77, 24), ('7', 'key', 199, 189, 78, 24), ('8', 'row', 29, 221, 248, 24)]" "[('info', 29, 157, 248, 'x', 'c', 'd', '')] [] None")" \
  "248 wide (the keys': 3 × 76 + 16 = 244, whole cells) + 58 (2 × the hairline and 28 of pad); the first heading at y 21, the second 24 under row b's foot (101), its first row 32 under it; the keys 8 under the info row (232 px shared by three: 77, 77 and the last to the edge, 78); no rule between parts"
case_ "the calendar's days: 40 × 24, 8 apart, seven a row from the content's edge, a row under the weekdays for each week; today framed in vermilion (its state); its three keys the whole width (104 each) 8 under the last week"
eq "$(py 'm = kp.Menu(["part\tI\tOct 2026"] + ["cell\t%s\thead" % w for w in "Mo Tu We Th Fr Sa Su".split()] + ["cell\t%d\t%s" % (d, "today" if d == 16 else "") for d in range(1, 36)] + ["cell\t%d\tdim" % d for d in range(1, 8)] + ["key\t<\tprevious", "key\t>\tnext", "key\t=\ttoday"])
lay = kp.layout_menu(m); cells = [mk for mk in lay.marks if mk[0] == "cell"]
print(lay.size, len(cells), [(c[1], c[2]) for c in cells[:8]], sorted({c[2] for c in cells}))
print([c[3:5] for c in cells][:1], [c[1:7] for c in cells if c[6] == "today"], [(it.x, it.y, it.w, it.h) for it in lay.items])')" \
  "$(printf '%s\n' "(386, 274) 49 [(29, 53), (77, 53), (125, 53), (173, 53), (221, 53), (269, 53), (317, 53), (29, 77)] [53, 77, 101, 125, 149, 173, 197]" "[(40, 24)] [(77, 125, 40, 24, '16', 'today')] [(29, 229, 104, 24), (141, 229, 104, 24), (253, 229, 104, 24)]")"
case_ "--lines N on a list typed into (Super+/): one size whatever the sheet — how many headings fall in its first lines changes nothing: the same box, the same place, every time (§4)"
eq "$(py 'def sheet(parts):
    L = []
    for n in range(parts): L += ["part\tI\tp%d" % n] + ["info\t\tk%d\td" % i for i in range(60 // parts)]
    return kp.layout_menu(kp.Menu(L, prompt="", fuzzy=True, caps=True, lines_shown=24))
print({sheet(n).size[1] for n in (1, 2, 3, 6, 12)}, sheet(3).view[1], 24 * kp.ROW + 3 * (kp.HEAD_H + kp.SECTION))')" "{834} 744 744"
eq "$(py 'print(kp.layout_menu(kp.Menu(["part\tI\tp", "info\t\tk\td"], prompt="", fuzzy=True, caps=True, lines_shown=24)).size[1])')" 146 "a sheet shorter than that: its own size (a pad, the field, a row of air, a heading and a row, a pad)"
case_ "--lines N: N lines of choices whole, their headings above them not counted"
eq "$(py 'print(kp.layout_menu(kp.Menu(["part\t共\tshare", "row\tx\ta", "row\tx\tb", "row\tx\tc"], lines_shown=3)).view)')" None "a heading and three rows, three asked: all of it, no scrolling"
eq "$(py 'm = kp.Menu(["part\t起\tone"] + ["row\t\tk\td"] * 5 + ["part\t写\ttwo"] + ["row\t\tk\td"] * 5, lines_shown=6)
lay = kp.layout_menu(m); top, vh, full = lay.view; it = lay.items[5]
print(top + vh == it.y + it.h, full > vh)')" "True True" "the view ends under the sixth row (the second heading inside it)"
case_ "a menu with a line to type in: a space is typed too (\"750 KB\"), Enter on what no row has gives it"
eq "$(py 'fresh(); got = []
p.open_menu(kp.Menu(["row\tx\t300 KB", "row\tx\t5 MB"], prompt="under "), lambda rc, out: got.append((rc, out)))
for n, c in [("7", "7"), ("5", "5"), ("0", "0"), ("space", " "), ("K", "K"), ("B", "B"), ("Return", "")]:
    p.key(n, c)
print(got)')" "[(0, '750 KB')]"

case_ "--fuzzy (Super+/): a word finds by its letters in order too — whole beats letters, a word's start beats inside; a run strewn over the whole text finds nothing; the rows the best first, each under its part, the parts by their best row (a tie: as listed); without it, words as they are"
eq "$(py 't = "super+w  wallpaper picker (in it, r: change every 4 h)"
print(kp.found("wpa", t) > 0, kp.found("wall", t) > kp.found("wpa", t), kp.found("wall", t) > kp.found("all", t), kp.found("sgg", "super+shift+w  dark / light theme (also in quick settings)"), kp.found("zzz", t))')" \
  "True True True 0 0"
eq "$(py 'L = ["part\tI\tlaunch", "info\t\tSuper+Return\tterminal (foot)", "info\t\tSuper+W\twallpaper picker", "part\tY\tyazi\tmoving", "info\t\tW\twatch a film together (Syncplay)", "info\t\tj / k\tnext / previous file"]
for q, fz in [("wpa", True), ("watch", True), ("w", True), ("wpa", False), ("zzz", True)]:
    m = kp.Menu(L, prompt="", fuzzy=fz); m.query = q
    lines = kp.ranked(m, m.lines) if fz else None
    print(q, [f[1] for _, k, f in lines] if lines is not None else [h[1] for h in kp.layout_menu(m).heads])')" \
  "$(printf '%s\n' "wpa ['launch', 'Super+W', 'yazi', 'W']" "watch ['yazi', 'W']" "w ['yazi', 'W', 'launch', 'Super+W']" "wpa []" "zzz []")" \
  "w: the yazi row's key is w itself (the text's start) — its part goes first; wpa without --fuzzy finds nothing"
eq "$(py 'print(kp.menu_args(["--prompt", "", "--fuzzy"])["fuzzy"], kp.menu_args(["--prompt", ""])["fuzzy"])')" "True False"

case_ "a list only to read (Super+/'s rows, longer than its 24 lines): it stands on a line's top whatever moves it — no line ever cut at the top — Down / Up a line, Page Down / Up a page, End / Home its ends (the last line whole), the wheel three lines a notch; j, k and Space are the field's letters"
eq "$(py 'fresh(); L = ["part\tI\tlaunch"] + ["info\t\tSuper+%d\trow %d" % (i, i) for i in range(30)] + ["part\tY\tyazi\tmoving"] + ["info\t\tk%d\tr %d" % (i, i) for i in range(30)]
p.request("menu kawa-help", kp.Menu(L, prompt="", fuzzy=True, lines_shown=24), lambda rc, t: 0)
top, vh, full = p.view; st = p.stops(); R = kp.ROW; s = []
for k in ("Down", "Down", "Up", "Page_Down", "Page_Down", "Page_Up", "End", "Down", "Home", "Up"):
    p.key(k); s.append(p.scroll)
p.wheel(0, 0, False); w = p.scroll
print(all(x in st for x in s + [w]), s[:3] == [st[1], st[2], st[1]], 0 < s[3] - s[2] <= (vh // R - 1) * R, s[4] > s[3], 0 < s[4] - s[5] <= (vh // R - 1) * R,
      s[6] == st[-1] >= full - vh, s[7] == st[-1], s[8:] == [0, 0], w == max(y for y in st if y <= 3 * R))
p.key("j", "j"); p.key("space", " "); p.key("k", "k")
print(p.state.query == "j k", p.scroll)')" "$(printf '%s\n' "True True True True True True True True True" "True 0")"
case_ "...and at every place it stands no line is cut at either edge: the top a line's top (stops), the view drawn down to its last whole line's foot (shown), the mouse finding nothing under that"
eq "$(py 'fresh(); L = []
for n in range(6): L += ["part\tI\tpart %d\tvalue" % n] + ["info\t\tk%d.%d\trow %d" % (n, i, i) for i in range(7 + n)]
p.request("menu kawa-help", kp.Menu(L, prompt="", fuzzy=True, lines_shown=24), lambda rc, t: 0)
top, vh, full = p.view
lines = [(it.y - top, it.y + it.h - top) for it in p.items] + [(mk[2] - top, mk[2] + kp.ROW - top) for mk in p.marks if mk[0] in kp.SHOWN_KINDS] + [(hd[3] - top, hd[3] + kp.ROW - top) for hd in p.heads]
bad = []
for st in p.stops():
    p.scroll = st; sh = p.drawn_h()
    if not 0 < sh <= vh: bad.append(("shown", st, sh))
    for t, f in lines:
        if t < st < f or t < st + sh < f: bad.append((st, sh, t, f))
p.scroll = p.stops()[1]; sh = p.drawn_h()
print(bad[:3], len(p.stops()) > 5, p.at(30, top + sh + 2) is None)')" "[] True True"
case_ "...one mouse notch, one move: under Wayland a mouse's notch comes as a step and as 1.5 of smooth parts in one frame — the step counts (three lines; a meter one step), in either order; a touchpad's smooth parts summed as before"
eq "$(py 'fresh(); L = ["part\tI\tlaunch"] + ["info\t\tSuper+%d\trow %d" % (i, i) for i in range(60)]
M = lambda: p.request("menu kawa-help", kp.Menu(L, prompt="", fuzzy=True, lines_shown=24), lambda rc, t: 0)
M(); p.wheel(0, 0, False); one = p.scroll
M(); p.scroll = 0; p.scroll_event(0, 0, up=False); p.scroll_event(0, 0, dy=1.5, mouse=True); a = p.scroll
M(); p.scroll = 0; p.scroll_event(0, 0, dy=1.5, mouse=True); p.scroll_event(0, 0, up=False); b = p.scroll
M(); p.scroll = 0; p.scrolled = (None, 0.0); p.scroll_event(0, 0, dy=1.5); c = p.scroll; st = p.stops()
print(a == one == b, one == max(y for y in st if y <= 3 * kp.ROW), c == st[4])')" "True True True"
eq "$(py 'fresh(); x, y = pip("brightness", 5); p.scroll_event(x, y, up=True); p.scroll_event(x, y, dy=-1.5, mouse=True); print(p.state["brightness"])')" "75%" "a mouse notch on a meter: one step (70 → 75), not two"
eq "$(py 'fresh(); n = mid("night"); p.scroll_event(*n, up=True); p.scroll_event(*n, dy=-1.5, mouse=True); print([c for c in u.calls if c.startswith("run")])')" "['run kawa-quick --do warmer']" "…and on the night light: one warmer, not two"
case_ "...a touchpad's small scrolls summed: a line per third of a notch, never a line for each small part"
eq "$(py 'fresh(); L = ["part\tI\tlaunch"] + ["info\t\tSuper+%d\trow %d" % (i, i) for i in range(60)]
p.request("menu kawa-help", kp.Menu(L, prompt="", fuzzy=True, lines_shown=24), lambda rc, t: 0)
st = p.stops(); a = []
for _ in range(4): p.scroll_by(0, 0, 0.1); a.append(p.scroll)
print(a == [0, 0, 0, st[1]], p.scroll in st)')" "True True"

case_ "a menu's title: words alone a quiet note; MARK<tab>words a failure (a wrong password asked again: §5's failed state) — the mark in the icon column, so the width counts the words alone"
eq "$(py 'print(kp.title_parts("pick one"), kp.title_parts("X\tr.pdf · wrong password"))')" "('', 'pick one') ('X', 'r.pdf · wrong password')"
eq "$(py 'w = "a long name of a locked file, a report.pdf · wrong password"
print(kp.Menu([], prompt="P  ", title=w).inner() == kp.Menu([], prompt="P  ", title="X\t" + w).inner())')" True "(the mark takes no width: it stands in the icon column)"
case_ "a field alone (a password asked): the window ends a pad under it (20 and the hairline), as above the title — no row of air kept for rows that never come (bug 10's window: 37 px under the field, 22 above the title)"
eq "$(py 'L = kp.layout_menu(kp.Menu([], prompt="P  ", password=True, title="r.pdf · password"))
print(L.size[1] - 2 * (kp.BORDER + kp.PAD_Y) - (kp.ROW + kp.GAP) - kp.KEY_H)')" 0 "(the frame, the pads, the title's row and its air, the field: nothing else)"
eq "$(py 'L = kp.layout_menu(kp.Menu(["row\tx\ta"], prompt="P  ", title="t"))
print(L.size[1] - 2 * (kp.BORDER + kp.PAD_Y) - (kp.ROW + kp.GAP) - kp.KEY_H - kp.SECTION - kp.ROW)')" 0 "(with rows: the row of air between the field and them stays)"
case_ "a password asked with --stay (a locked PDF, an archive — bug 10): Enter answers and the window stays; the caller's next page (\"wrong password\") in its place, the field empty, no new window; keys while it waits are not taken; done closes it at once"
eq "$(py 'fresh(); got = []
M = lambda t: kp.Menu([], prompt="P  ", password=True, stay=True, title=t)
p.request("menu kawa-file", M("r.pdf · password"), lambda rc, out: got.append(out)); u.calls.clear()
for c in "nope": p.key(c, c)
p.key("Return", ""); p.key("x", "x"); p.key("Return", "")
print(got, p.visible, p.holding)
p.request("menu kawa-file", M("r.pdf · wrong password"), lambda rc, out: got.append(out))
print(p.visible, p.holding, repr(p.state.query), p.state.title, "show" in u.calls, "hide" in u.calls)
for c in "pw": p.key(c, c)
p.key("Return", ""); p.done("menu kawa-file"); print(got, p.visible, "hide" in u.calls)')" \
  "$(printf '%s\n' "['nope'] True True" "True False '' r.pdf · wrong password False False" "['nope', 'pw'] False True")"
eq "$(py 'fresh(); got = []
p.request("menu kawa-file", kp.Menu([], prompt="P  ", password=True, stay=True), lambda rc, out: got.append(out))
for c in "pw": p.key(c, c)
p.key("Return", ""); u.timers[-1](); print(got, p.visible)')" "['pw'] False" "its caller silent: closed after the second"
eq "$(py 'fresh(); p.request("menu kawa-file", kp.Menu([], prompt="P  ", password=True, stay=True), lambda rc, out: 0)
p.done("menu kawa-other"); a = p.visible; p.done("menu kawa-file"); b = p.visible
for c in "pw": p.key(c, c)
p.done("menu kawa-file"); print(a, b, p.visible)')" "True True True" "done: only its own caller's, only a held window (one still being typed in stays)"
eq "$(py 'fresh(); got = []
p.request("menu kawa-file", kp.Menu([], prompt="P  ", password=True), lambda rc, out: got.append(out))
for c in "pw": p.key(c, c)
p.key("Return", ""); print(got, p.visible)')" "['pw'] False" "(without --stay: answered and closed, as before)"

# ── a key sheet: keys as keycaps (§4) ──────────────────────────────────────────────────
case_ "a chord's caps: a chord of words in one tile (S225.15), a modifier drawn as a picture a tile of its own, a letter as the sheet has it (case matters), one word for each key's name; +, - and / keys of their own where they stand"
cp() { py "print(kp.chord_parts($1))"; }
eq "$(cp '"Super+Shift+E"')" "[('cap', '@key-super'), ('cap', '@key-shift'), ('cap', 'E')]"
eq "$(cp '"Ctrl+Alt+F2…F6"')" "[('cap', 'ctrl+alt+F2…F6')]" "a chord in one tile, as the text screens draw it (S225.15: one keycap)"
eq "$(cp '"Super+1…9"')" "[('cap', '@key-super'), ('cap', '1…9')]"
eq "$(cp '"g g / G"')" "[('cap', 'g'), ('gap',), ('cap', 'g'), ('word', '/'), ('cap', 'G')]" "two chords: a gap; a slash between: a word"
eq "$(cp '"1 to 9"')" "[('cap', '1'), ('word', 'to'), ('cap', '9')]"
eq "$(cp '"Ctrl+C / X / V"')" "[('cap', 'ctrl+C'), ('word', '/'), ('cap', 'X'), ('word', '/'), ('cap', 'V')]"
eq "$(cp '"Ctrl+- / Ctrl++"')" "[('cap', 'ctrl+-'), ('word', '/'), ('cap', 'ctrl++')]" "+ and - are keys"
eq "$(cp '"+ / - / ="')" "[('cap', '+'), ('word', '/'), ('cap', '-'), ('word', '/'), ('cap', '=')]"
eq "$(cp '"Space /"')" "[('cap', 'space'), ('gap',), ('cap', '/')]" "a slash at the end is the key itself"
eq "$(cp '"/ or ?"')" "[('cap', '/'), ('word', 'or'), ('cap', '?')]" "…at the start too"
eq "$(cp '"Up / Down"')" "[('cap', '↑'), ('word', '/'), ('cap', '↓')]"
eq "$(cp '"Return"')" "[('cap', 'enter')]"
eq "$(cp '"Left"')" "[('cap', '←')]"
eq "$(cp '"Esc / q / Super+U"')" "[('cap', 'esc'), ('word', '/'), ('cap', 'q'), ('word', '/'), ('cap', '@key-super'), ('cap', 'U')]"
eq "$(cp '"Volume · Mute · Mic"')" "[('cap', 'volume'), ('word', '·'), ('cap', 'mute'), ('word', '·'), ('cap', 'mic')]" "a keyboard's media keys are keys (S2.8)"
eq "$(cp '"Sleep"')" "[('cap', 'sleep')]"
eq "$(cp '"Space / PgUp / PgDn"')" "[('cap', 'space'), ('word', '/'), ('cap', 'pgup'), ('word', '/'), ('cap', 'pgdn')]"
eq "$(cp '"Super+drag / right-drag"')" "[('cap', '@key-super'), ('word', 'drag'), ('word', '/'), ('word', 'right-drag')]" "the pointer held with a key: its word after the cap"
eq "$(cp '"↑ / ↓ / the wheel"')" "[('cap', '↑'), ('word', '/'), ('cap', '↓'), ('word', '/'), ('word', 'the wheel')]" "keys beside what is none: caps, then its words"
for l in "the wheel" "a click on a tab" "next" "Space, then wait" "pen tip" "plug one in" "cd NAME" "Nf3 exd5 O-O"; do
  eq "$(py "print(kp.chord_parts(\"$l\"))")" "[('word', '$l')]" "no key: its words alone"
done
case_ "every key a sheet names is drawn as a keycap (S2.8): what stays words is no key"
eq "$(python3 -I -B - "$REPO/configs/home/.config/fedokawaii" "$REPO/bin/kawa-panel" <<'PY'
import glob, importlib.machinery, importlib.util, os, sys
loader = importlib.machinery.SourceFileLoader("kawa_panel", sys.argv[2])
spec = importlib.util.spec_from_loader("kawa_panel", loader); kp = importlib.util.module_from_spec(spec); loader.exec_module(kp)
for f in sorted(glob.glob(sys.argv[1] + "/keys/*.txt")) + [sys.argv[1] + "/keybinds.txt"]:
    for line in open(f, encoding="utf-8"):
        if not line.strip() or line.startswith(("#", "──")):
            continue
        k = line[:24].strip() if line[23:24] == " " else line.split("  ")[0].strip()
        if kp.chord_parts(k) == [("word", k)]:
            print(os.path.basename(f)[:-4] + ":", k)
PY
)" "chess: Nf3 exd5 O-O
chess: a click, or a drag
clip: type
torrents: any other key
keybinds: cd NAME
keybinds: plug one in
keybinds: the bar's drive mark
keybinds: eject first" "typing, the pointer, a command: nothing else"
case_ "every left column of every key sheet: caps or words, and the width drawn is the width measured"
eq "$(python3 -I -B - "$REPO/configs/home/.config/fedokawaii" "$REPO/bin/kawa-panel" "$P" <<'PY'
import glob, importlib.machinery, importlib.util, os, sys
sys.path.insert(0, sys.argv[3])
loader = importlib.machinery.SourceFileLoader("kawa_panel", sys.argv[2])
spec = importlib.util.spec_from_loader("kawa_panel", loader); kp = importlib.util.module_from_spec(spec); loader.exec_module(kp)
n, bad, words = 0, [], []
for f in glob.glob(sys.argv[1] + "/keys/*.txt") + [sys.argv[1] + "/keybinds.txt"]:
    for line in open(f, encoding="utf-8"):
        if not line.strip() or line.startswith(("#", "──")):
            continue
        k = line[:24].strip() if line[23:24] == " " else line.split("  ")[0].strip()
        parts = kp.chord_parts(k); n += 1
        w = kp.chord_w(k)
        if w <= 0 or w > 260: bad.append((k, w))
print(n > 300, bad)
PY
)" "True []" "every line of every sheet draws, and none wider than the keys' column can hold"
eq "$(py 'print(kp.cap_w("@key-super"), kp.cap_w("E"), kp.cap_w("enter"), kp.cap_w("print"), kp.chord_w("Super+Shift+E"), kp.chord_w("Print"), kp.chord_w("g g"), kp.chord_w("j / k"), kp.chord_w("the wheel"))')" \
  "14 14 48 48 46 48 32 52 72" "a picture's and a letter's cap 14; a word's its letters and 8; caps of a chord 2 apart; two chords 4; a word between: a column each side"

# ── the panel's footer: its keys, on the content's grid (§4) ──────────────────────────
case_ "hints: a key's cap and what it does, on one row, a gap above it: chosen by their key or a click; the cursor never lands there; with --stay the menu answers and stays"
H='["cell\t1", "hint\tLeft|h\tprevious", "hint\tRight|l\tnext", "hint\tt\ttoday"]'
eq "$(py "lay = kp.layout_menu(kp.Menu($H)); print([(i.key, i.kind, i.x, i.y, i.w, i.row, i.accel, i.name) for i in lay.items], lay.size)")" \
  "[('1', 'hint', 37, 53, 86, -1, 'Left|h', 'previous'), ('2', 'hint', 139, 53, 54, -1, 'Right|l', 'next'), ('3', 'hint', 209, 53, 62, -1, 't', 'today')] (386, 98)" \
  "from the rows' inset, two cells apart; 8 under the grid"
eq "$(py "fresh(); r = []; p.request('menu x', kp.Menu($H, index=True), lambda rc, t: r.append(t)); print(p.focus); p.key('Down'); p.key('Tab'); print(p.focus, r, p.visible)")" \
  "$(printf '%s\n' None "None [] True")" "no choice but its hints: no cursor, the arrows and Tab land nowhere"
for k in Left h Right l t; do
  eq "$(py "fresh(); r = []; p.request('menu x', kp.Menu($H, index=True, stay=True), lambda rc, t: r.append(t)); p.key('$k', '$k'); print(r, p.visible, p.holding)")" \
    "$(case $k in Left|h) echo "['1']";; Right|l) echo "['2']";; t) echo "['3']";; esac) True True" "$k: answered, the menu held for its next page"
done
eq "$(py "fresh(); r = []; p.request('menu x', kp.Menu($H, index=True, stay=True), lambda rc, t: r.append(t)); i = p.item('2'); p.press(i.x + 2, i.y + 2); print(r, p.visible)")" "['2'] True" "a click on it"
eq "$(py "fresh(); r = []; p.request('menu x', kp.Menu($H, index=True), lambda rc, t: r.append(t)); p.key('t', 't'); print(r, p.visible)")" "['3'] False" "without --stay: answered and closed"
eq "$(py "fresh(); M = lambda s=None: kp.Menu($H, index=True, stay=True, select=s); r = []; p.request('menu x', M(), lambda rc, t: r.append(t)); p.key('Right'); p.request('menu x', M(2), lambda rc, t: r.append(t)); print(p.focus, p.visible, 'hide' in u.calls)")" "2 True False" "the next page in place, its hint where it was"
eq "$(py "fresh(); M = lambda: kp.Menu($H, index=True, stay=True); r = []; p.request('menu x', M(), lambda rc, t: r.append(t)); u.timers.clear(); p.key('Right'); first = u.timers.pop(); p.request('menu x', M(), lambda rc, t: r.append(t)); p.key('Left'); second = u.timers.pop(); first(); a = p.visible; second(); print(r, a, p.visible)")" "['2', '1'] True False" "each hold's 1 s close is its own: the first key's second, run after its page came and a later key held again, leaves that later hold alone; the later one's closes it"
eq "$(py "print(kp.Menu(['hint\tt\ttoday']).inner(), kp.Menu(['hint\tLeft\tprevious', 'hint\tRight\tnext', 'hint\tt\ttoday', 'hint\tq\tand more words than room']).inner())")" "160 $(python3 -I -c 'print(-(-(16 + 86 + 54 + 62 + 214 + 48) // 8) * 8)')" "a menu as wide as its hints need"
case_ "a row's own key (the sixth field): a keycap at its end, pressed it chooses the row; typing into a field takes the letters first"
eq "$(py 'fresh(); r = []; p.request("menu x", kp.Menu(["row\tI\tfive\t\t\t1", "row\tI\tsix\t\t\t2"], index=True), lambda rc, t: r.append(t)); print(p.item("1").keys, p.item("1").accel); p.key("2", "2"); print(r, p.visible)')" \
  "$(printf '%s\n' "2 2" "['1'] False")"
eq "$(py 'fresh(); p.request("menu x", kp.Menu(["row\tI\tfive\t\t\tf"], prompt=""), lambda rc, t: 0); p.key("f", "f"); print(p.state.query, p.visible)')" "f True"
eq "$(py 'print(kp.Menu(["row\tI\tabcdefghijklmnopqrstuvwxyz\t\t\tc"]).inner())')" "$(python3 -I -c 'print(-(-(32 + 208 + 16 + 14 + 8) // 8) * 8)')" "the name, two cells, the cap, the row's inset"
case_ "a row's name: what follows TAIL is its muted end; it takes no width"
eq "$(py 'print(kp.px_of("25\x1f min"), kp.px_of("25 min"))')" "48 48"

# ── the power menu (the family): a second press ─────────────────────────────────────
case_ "restart and shut down need a second press (the family's power menu): the first says what it asks in the row's name's place; moving away takes it back; a key held down, or a double click (under 350 ms from the last press), is no second press"
S='["row\t@t-lock\tlock\t\t\tl", "row\t@t-sleep\tsleep\t\t\ts", "", "row\t@t-restart\trestart\t\t\tr\tagain to restart", "row\t@t-off\tshut down\t\t\td\tagain to shut down"]'
A="fresh(); r = []; p.request('menu x', kp.Menu($S, index=True, family=True), lambda rc, t: r.append(t)); tap = lambda k: (p.key(k), p.key_up()); tap('Down'); tap('Down'); tap('Down'); tap('Down')"
eq "$(py "$A; p.key('Return'); print(r, p.visible, p.armed, p.item(p.armed).confirm)")" "[] True 4 again to shut down" "the first press: nothing done"
eq "$(py "fresh(); r = []; p.request('menu x', kp.Menu($S, index=True, family=True), lambda rc, t: r.append(t)); p.key('d', 'd'); print(p.focus, p.armed, r)")" "4 4 []" "its letter takes the cursor to it and only asks"
eq "$(py "$A; p.key('Return'); p.key_up(); p.key('Return'); p.key_up(); print(r, p.visible, p.armed); u.t += 0.3; p.key('Return'); p.key_up(); print(r, p.visible); u.t += 0.4; p.key('Return'); print(r, p.visible)")" \
  "$(printf '%s\n' "[] True 4" "[] True" "['4'] False")" "pressed again at once, and 300 ms after that: nothing; 400 ms after the last: done"
HELD="$A; p.key('Return'); u.t += 0.3; p.key('Return'); [(setattr(u, 't', u.t + 0.029), p.key('Return')) for _ in range(100)]"
eq "$(py "$HELD; print(r, p.visible, p.armed)")" "[] True 4" "Enter held (dwl: 300 ms, then every 29 ms; GDK makes each a press), 3 s: nothing"
eq "$(py "$HELD; u.t += 5; p.key('Return'); print(r, p.visible)")" "[] True" "… a stalled machine, 5 s between two repeats, still no key let go: nothing"
eq "$(py "$HELD; p.key_up(); u.t += 0.1; p.key('Return'); p.key_up(); print(r, p.visible); u.t += 0.4; p.key('Return'); print(r, p.visible)")" \
  "$(printf '%s\n' "[] True" "['4'] False")" "… let go, and pressed again: too soon no, then done"
eq "$(py "$HELD; p.key_up(); tap('Up'); tap('Down'); print(p.armed, r); tap('Return'); print(p.armed, r)")" "$(printf '%s\n' "None []" "4 []")" "… moved away and back: asks again"
eq "$(py "$A; tap('Return'); u.t += 1; tap('Up'); print(p.armed, p.focus, r); u.t += 1; tap('Return'); print(p.armed, p.visible); u.t += 1; tap('Return'); print(r)")" \
  "$(printf '%s\n' "None 3 []" "3 True" "['3']")" "moved away: asked no more; restart asks for its own"
eq "$(py "$A; p.key('Return'); u.t += 1; i = p.item('0'); p.hover(i.x + 2, i.y + 2); print(p.armed, p.focus, r)")" "None 0 []" "the pointer moved off it too"
eq "$(py "fresh(); r = []; p.request('menu x', kp.Menu($S, index=True, family=True), lambda rc, t: r.append(t)); i = p.item('4'); p.press(i.x + 2, i.y + 2); a = (r[:], p.armed, p.visible); u.t += 0.1; p.press(i.x + 2, i.y + 2); b = (r[:], p.visible); u.t += 0.4; p.press(i.x + 2, i.y + 2); print(a, b, r, p.visible)")" \
  "([], '4', True) ([], True) ['4'] False" "by clicks: a double click is no second press; a click after it is"
eq "$(py "$A; p.key('Return'); p.key('Escape'); print(p.armed, r, p.visible); p.request('menu x', kp.Menu($S, index=True, family=True), lambda rc, t: r.append(t)); print(p.armed)")" "$(printf '%s\n' "None [''] False" None)" "Esc: nothing done (its caller told: dismissed), nothing remembered"
case_ "the options as kawa-menu passes them; no seal, dim, foot or ghost left (S232: one form of a choice, a menu's; no placeholder words)"
eq "$(py 'a = kp.menu_args(["--caps", "--prompt", ""]); print(a["caps"], "dim" in a, "ghost" in a, kp.menu_args(["--prompt"]), kp.menu_args(["--dim"]), kp.menu_args(["--ghost", "x"]))')" "True False False None None None"
eq "$(py 'c, m = kp.menu_request("kawa-help\n2\n--prompt\n\ninfo\t\tq\tquit\n"); print(c, m.prompt == "", m.caps, hasattr(m, "ghost"), "seal" in kp.LINE_KINDS, "foot" in kp.LINE_KINDS)')" "kawa-help True False False False False"
has "$(cat "$REPO/bin/kawa-menu")" '--caps)   pargs+=(--caps)'; lacks "$(cat "$REPO/bin/kawa-menu")" '--dim'; lacks "$(cat "$REPO/bin/kawa-menu")" '--ghost'
lacks "$(cat "$REPO/bin/kawa-panel")" 'kawa-dim'; lacks "$(cat "$REPO/bin/kawa-panel")" 'kawa-dialog'; lacks "$(cat "$REPO/bin/kawa-panel")" 'seal_tile'
case_ "a key sheet's rows: --caps draws its names as keys, the keys' column as wide as the longest chord, from the heading's words; the field holds what is typed alone (no placeholder words, S232)"
eq "$(py 'm = kp.Menu(["part\tI\tlaunch", "info\t\tSuper+Shift+E\tpower", "info\t\tq\tquit"], prompt="", caps=True); print(m.inner() % 8, kp.columns([("", "Super+Shift+E", "power", "")], kp.px_of, kp.HEAD_X, kp.chord_w)[0], kp.layout_menu(m).marks[0][-1])')" "0 86 " "the details 16 px after the keys: 24 + 46 + 16"
has "$(cat "$REPO/bin/kawa-help")" '--caps'
case_ "the grid (S207.2b): every row of every menu a whole number of 8 px steps from the one before, its left edge on the columns of 8 from x 21 (20 + 1, the family's band's edge: x ≡ 5 mod 8) — the family's and every other panel's the same grid, one spacing (S232.2) —, its top on the same rows from y 21; each kind of line a menu can hold"
eq "$(py 'out = []
for st in (STATE, NO_BT):
    fresh(st); out.append({(i.y - p.items[0].y) % 8 for i in p.items} | {i.x - 21 for i in p.items})
    paged(st); out.append({(i.y - p.items[0].y) % 8 for i in p.items} | {i.x - 21 for i in p.items})
M = kp.Menu(["part\tI\tlaunch", "info\t\tSuper+Shift+E\tpower", "key\tx\tprevious", "key\tx\tnext", "cell\t1", "cell\t2", "part\tI\tb", "row\tI\ta", "note\tn", "hint\th", "sand\t1000\t300", "row\t\tz"])
lay = kp.layout_menu(M); at = [(i.x, i.y) for i in lay.items] + [m[1:3] for m in lay.marks if m[0] != "sand"]
out.append({v for x, y in at for v in ((x - 5) % 8, (y - 5) % 8)})
print(out)')" "[{0}, {0}, {0}, {0}, {0}]"
case_ "a running timer, alive: its sand bar and its time drawn again each second while this menu shows, one timer at a time; the next menu, or none: no more"
eq "$(py 'fresh(); M = kp.Menu(["part\t@hourglass\ttimer", "sand\t1000\t300", "row\t\t 5\t\t\t1"], index=True); p.request("menu x", M, lambda rc, t: 0); n = len(u.timers); u.drawn.clear(); u.timers.pop(0)(); print(n, u.drawn, len(u.timers), [m[0] for m in p.marks], [m[4:] for m in p.marks]); p.close("chosen"); u.drawn.clear(); u.timers.pop(0)(); print(u.drawn, len(u.timers))')" \
  "$(printf '%s\n' "1 ['all'] 1 ['sand'] [('1000', '300')]" "[] 0")"
eq "$(py 'fresh(); kp.time = type("T", (), {"time": staticmethod(lambda: 1000.0 + NOW[0])}); NOW = [0.0]; out = []
for NOW[0] in (0.0, 0.25, 0.75, 0.9995):
    fresh(); p.request("menu x", kp.Menu(["sand\t2000\t300"]), lambda rc, t: 0); u.timers.pop(0)(); out.append([c for c in u.calls if c.startswith("later")])
print(out)')" "[['later 1001', 'later 1001'], ['later 751', 'later 751'], ['later 251', 'later 251'], ['later 2', 'later 2']]" \
  "each draw at the next whole second, as the bar's own (1 ms past it): the two never say two times (O109)"
eq "$(py 'fresh(); M = kp.Menu(["watch\t1000"]); p.request("menu x", M, lambda rc, t: 0); print(len(u.timers), [m[0] for m in p.marks])')" "1 ['watch']"
eq "$(py 'fresh(); M = kp.Menu(["row\tI\ta"]); p.request("menu x", M, lambda rc, t: 0); print(len(u.timers))')" 0 "nothing runs: nothing ticks"
eq "$(py 'lay = kp.layout_menu(kp.Menu(["part\tI\ttimer", "sand\t1000\t300", "row\t\ta"])); print(lay.marks[0][2], lay.items[0].y)')" "53 85" "8 px of air between what runs and the choices"
case_ "every row sits inside its band as it starts: its value's ink a cell in from the band's end, as its icon a cell in from its start (§4, the owner's 22, 23)"
has "$d" 'it.x + it.w - RIGHT_IN'
eq "$(py 'print(kp.GLYPH_X, kp.RIGHT_IN)')" "8 8"

# ── use ───────────────────────────────────────────────────────────────────────────────
case_ "--help: what it is; anything else: exit 2"
out=$(python3 -I "$REPO/bin/kawa-panel" --help); has "$out" "quick settings"; has "$out" "kawa-panel.in"; has "$out" "toggle MODE"
has "$out" "--sound"; has "$out" "--brightness"
rc 2 python3 -I "$REPO/bin/kawa-panel" --bogus; rc 2 python3 -I "$REPO/bin/kawa-panel" --open extra
rc 2 python3 -I "$REPO/bin/kawa-panel" --sound --brightness; rc 2 python3 -I "$REPO/bin/kawa-panel" sound
# ── where it comes from ───────────────────────────────────────────────────────────────
case_ "the session starts it (autostart, kept running), its colours come with each theme, the bar's cat asks for it"
has "$(cat "$REPO/configs/home/.config/dwl/autostart.sh")" 'keep kawa-panel'
for m in dark light; do [[ -s $REPO/configs/home/.config/fedokawaii/themes/$m/panel.conf ]] && _ok || _no "no $m panel.conf"; done
has "$(cat "$REPO/configs/home/.config/waybar/config.jsonc")" '"on-click": "kawa-quick"'
# ── the level display (kawa-osd's: design-system §9) ─────────────────────────────────
case_ "the level display: one row on the grid — 282 × 66 (2 × (the hairline and 28 of pad) wide, 2 × (the hairline and 20) high, a row of 24), its content 28 cells: the icon's column, the meter from cell 3, a gap, four letters right-aligned; 72 px above the screen's foot, gone 1.2 s after the last key"
eq "$(py 'print(kp.LEVEL_W, kp.LEVEL_H, kp.LEVEL_CONTENT, kp.LEVEL_CONTENT // kp.CELL, kp.LEVEL_SEG_X, kp.LEVEL_BOTTOM, kp.LEVEL_MS)')" "282 66 224 28 24 72 1200"
eq "$(py 'print(kp.LEVEL_SEG_X + kp.SPAN + kp.GAP + 4 * kp.COL <= kp.LEVEL_CONTENT, kp.LEVEL_SEG_X == kp.GLYPH_COL + kp.GAP)')" "True True" "the meter, a gap and \"100%\" fit; the meter a gap after the icon's column"
case_ "…asked through the fifo (level ICON PCT [off]: anything else ignored), a window of its own — the overlay layer, its own namespace (dwl's one-menu rule leaves it alone), no keyboard, no input region —, the panel's segments and frame, a marker while it shows"
P_=$(cat "$REPO/bin/kawa-panel")
has "$P_" 'elif len(f) in (3, 4) and f[0] == "level" and digits(f[2]) and f[3:] in ([], ["off"]):'
has "$P_" 'GtkLayerShell.set_namespace(win, "kawa-level")'
has "$P_" 'GtkLayerShell.set_keyboard_mode(win, GtkLayerShell.KeyboardMode.NONE)'
has "$P_" 'w.input_shape_combine_region(cairo.Region())'
has "$P_" 'segments(cr, lvl["off"], x0 + LEVEL_SEG_X'
has "$P_" 'window_frame(cr, W, H, "hair")' "the level display: a window's frame, the unfocused hairline (it never holds the keys)"
lacks "$P_" 'frame(cr, 0, 0, W, H, "hair", cut=True)' "no window frame with its corners cut"
lacks "$P_" 'SHADOW_' "no shadow constant is left"
lacks "$P_" 'MOUNT_' "no mount"
has "$P_" 'LEVEL_MARK = os.path.join(RUN, "kawa-level.shown")'

case_ "S60.3: panel.conf of every size and shape (missing, a folder, unreadable, 4 MB, noise, not UTF-8, odd lengths, other digits) — colours() never raises, takes only NAME=rrggbb[aa]"
out=$(python3 -B -I "$(dirname "$0")/panel_conf_fuzz.py" "$REPO/bin/kawa-panel" "$P" "$TMP/pconf" --rounds 300 --seed "$RANDOM" 2>&1); r=$?; ((r == 0)) && _ok || _no "exit $r: ${out: -900}"
has "$P_" 'pal.update(colours(os.path.join(CURRENT, "panel.conf")))'

# ── a menu in the family (kawa-menu --family: Super+U, power) ─────────────────────────────────────────────
case_ "a menu in the family (v9-spec 4): its rows 24 apart at x 21, 214 wide and 21 tall, an empty line the 8 px between two groups, 20 px inside the hairline above the first and under the last, the box 256 wide; a row's sign the character itself, its own letter, what it asks"
F='["row\tA\tlock\t\t\tl", "row\tB\tsleep\t\t\ts", "", "row\tC\trestart\t\t\tr\tagain to restart", "row\tD\tshut down\t\t\td\tagain to shut down"]'
eq "$(py "lay = kp.layout(kp.Menu($F, index=True, family=True), 'menu'); print([(i.key, i.kind, i.x, i.y, i.w, i.h, i.row, i.fam, i.glyph, i.accel, i.confirm) for i in lay.items]); print(lay.size, lay.marks, lay.heads)")" \
  "$(printf '%s\n' "[('0', 'row', 21, 21, 214, 21, 0, True, 'A', 'l', ''), ('1', 'row', 21, 45, 214, 21, 1, True, 'B', 's', ''), ('3', 'row', 21, 77, 214, 21, 2, True, 'C', 'r', 'again to restart'), ('4', 'row', 21, 101, 214, 21, 3, True, 'D', 'd', 'again to shut down')]" "(256, 143) [] []")" \
  "four rows in two groups: 21 + 2 × 24 + 8 + 2 × 24 − 3 + 21 = 143"
eq "$(py "print(kp.menu_args(['--family', '--index'])['family'], kp.menu_args(['--index'])['family'], kp.layout(kp.Menu($F, index=True), 'menu').size[0] != 256)")" "True False True" "--family asks for it; without it the menu as before"
eq "$(py "lay = kp.layout_family(kp.Menu(['', 'row\tA\tone', '', '', 'row\tB\ttwo', ''], family=True)); print([(i.key, i.y) for i in lay.items], lay.size)")" "[('1', 21), ('4', 53)] (256, 95)" "empty lines before the first row and after the last, or two running: one gap, no more"
case_ "… a row that asks (restart, shut down): the first press only asks, in its own row; a second, 350 ms on or later, does it; moving away takes it back; Esc: nothing"
A="fresh(); r = []; p.request('menu x', kp.Menu($F, index=True, family=True), lambda rc, t: r.append((rc, t)))"
eq "$(py "$A; p.key('d', 'd'); p.key_up(); print(p.focus, p.armed, r, p.visible); u.t += 0.2; p.key('d', 'd'); p.key_up(); print(r, p.visible); u.t += 0.4; p.key('d', 'd'); print(r, p.visible)")" \
  "$(printf '%s\n' "4 4 [] True" "[] True" "[(0, '4')] False")" "its letter: asked; again at once: nothing; 400 ms after the last: done"
eq "$(py "$A; p.key('d', 'd'); p.key_up(); p.key('Up'); print(p.focus, p.armed); u.t += 1; p.key('Return'); print(p.armed, r, p.visible)")" \
  "$(printf '%s\n' "3 None" "3 [] True")" "moved to restart: shut down no longer asked; Enter there: restart asks in its turn"
eq "$(py "$A; p.key('l', 'l'); print(r, p.visible)")" "[(0, '0')] False" "a row that asks nothing: at once"
eq "$(py "$A; p.key('d', 'd'); p.key_up(); u.t += 1; p.key('Escape'); print(r, p.visible)")" "[(1, '')] False" "Esc after the first press: dismissed, nothing done"

done_
