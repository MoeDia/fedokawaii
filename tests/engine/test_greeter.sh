#!/usr/bin/env bash
# tests/engine/test_greeter.sh — kawa-greet, the login screen (greetd runs it in cage, as its
# own user), the lock's twin. Its window needs a screen, so GTK is a stand-in here (a small fake
# "gi" module: widgets that do nothing; cairo is the real one); what is tested is everything else
# — the conversation with greetd over its socket (a fake greetd, speaking greetd's real protocol:
# a 4-byte length in the machine's byte order, then JSON), what it says on a wrong password, which
# theme it wears, and the scene it draws (the lock's own pictures: LOCK4), drawn for real with cairo.
. "$(dirname "$0")/lib.sh"
need_py() { command -v python3 >/dev/null || { echo "test_greeter: skipped — needs python3"; exit 0; }; }
need_py

sandbox
G=$TMP/greet; mkdir -p "$G/gi/repository"
# the stand-in GTK: any widget, any call, any attribute — all do nothing
cat >"$G/gi/__init__.py" <<'EOF'
def require_version(*a): pass
EOF
cat >"$G/gi/repository/__init__.py" <<'EOF'
class _Any:
    def __init__(self, *a, **k): pass
    def __call__(self, *a, **k): return _Any()
    def __getattr__(self, n): return _Any()
    def __mro_entries__(self, bases): return (object,)
Gtk = _Any(); GLib = _Any(); Gio = _Any(); Pango = _Any()
class Gdk:                                     # (the keys and the event kind it compares)
    KEY_Return, KEY_KP_Enter, KEY_ISO_Enter, KEY_a, KEY_Tab, KEY_Escape = 0xff0d, 0xff8d, 0xfe34, 0x61, 0xff09, 0xff1b
    class EventType: KEY_PRESS, KEY_RELEASE, BUTTON_PRESS = 8, 9, 4
EOF
# drive.py SUN SCRIPT… — kawa-greet loaded as a module (its main() not run), its
# Greeter's login logic run against fake_greetd answers; prints what was said and asked
cat >"$G/drive.py" <<'EOF'
import importlib.machinery, importlib.util, json, os, socket, struct, sys, threading
sys.dont_write_bytecode = True               # (-I ignores PYTHONDONTWRITEBYTECODE: no __pycache__ in the repo)
sys.path.insert(0, os.path.dirname(__file__))
loader = importlib.machinery.SourceFileLoader("kawa_greet", sys.argv[1])
spec = importlib.util.spec_from_loader("kawa_greet", loader)
kg = importlib.util.module_from_spec(spec); loader.exec_module(kg)
kg.SUN = sys.argv[2]
kg.LAST = os.environ.get("KG_LAST", kg.LAST)
mode = sys.argv[3]
if mode == "leave":                            # its last picture for dwl: the window drawn into it, then gone
    import types
    w = kg.Greeter.__new__(kg.Greeter)
    w.get_allocated_width, w.get_allocated_height = (lambda: 6), (lambda: 4)
    def draw(cr):
        cr.set_source_rgb(1, 0, 0); cr.paint(); cr.set_source_rgb(0, 0, 1); cr.rectangle(0, 0, 3, 4); cr.fill()
    w.draw = draw
    quit_ = []
    kg.Gtk = types.SimpleNamespace(main_quit=lambda: quit_.append(1))
    print(w.leave(), quit_); sys.exit(0)
if mode == "last":
    print(kg.LAST); sys.exit(0)
if mode == "theme":
    print(kg.theme()); sys.exit(0)
if mode == "guard":                            # the wake guard and the empty Enter, step by step
    import time, types
    w = kg.Greeter.__new__(kg.Greeter); w.asleep, w.woke = False, 0.0
    w.scene = None
    class Entry:
        text = ""
        def has_focus(self): return True
        def get_text(self): return self.text
    w.entry = Entry()
    key = lambda k, t=kg.Gdk.EventType.KEY_PRESS: types.SimpleNamespace(type=t, keyval=k)
    sig = lambda v: w.sleeping(None, None, None, None, None, types.SimpleNamespace(unpack=lambda: (v,)))
    out = []
    out.append(("awake a", w.input(None, key(kg.Gdk.KEY_a))))
    out.append(("empty enter", w.input(None, key(kg.Gdk.KEY_Return))))
    w.entry.text = "pw"; out.append(("enter with a password", w.input(None, key(kg.Gdk.KEY_Return))))
    sig(True); out.append(("asleep enter", w.input(None, key(kg.Gdk.KEY_Return))))
    sig(False); out.append(("just woke enter", w.input(None, key(kg.Gdk.KEY_Return))))
    out.append(("just woke release", w.input(None, key(kg.Gdk.KEY_Return, kg.Gdk.EventType.KEY_RELEASE))))
    w.woke = time.monotonic() - kg.GUARD - 0.1
    out.append(("2 s later enter", w.input(None, key(kg.Gdk.KEY_Return))))
    print(" | ".join(f"{a}: {b}" for a, b in out)); sys.exit(0)
if mode == "draw":                             # the scene drawn for real: SHARE/MOOD, then states; each a PNG and what stands in it
    import types, cairo
    share, out = sys.argv[4], sys.argv[5]
    for t in ("dark", "light"):
        s = kg.Scene(f"{share}/{t}")
        W, H = 1920, 1080
        w = kg.Greeter.__new__(kg.Greeter); w.scene, w.asleep = s, False
        w.shown, w.dx, w.card, w.moving = 0, 0, None, False
        class Entry:
            text, focus = "", True
            def get_text(self): return self.text
            def has_focus(self): return self.focus
            def is_sensitive(self): return True
        w.entry = Entry()
        area = types.SimpleNamespace(get_allocated_width=lambda: W, get_allocated_height=lambda: H, queue_draw_area=lambda *a: None,
                                     queue_draw=lambda: None)
        w.area = area
        def shot(name):
            surf = cairo.ImageSurface(cairo.FORMAT_RGB24, W, H)
            w.draw_scene(area, cairo.Context(surf)); surf.write_to_png(f"{out}/{t}-{name}.png")
        shot("rest")
        w.entry.focus = False; shot("unfocused"); w.entry.focus = True
        for n in (1, 6, 14, 30):
            w.entry.text = "x" * n; w.typed(w.entry); shot(f"typed{n}")
        w.entry.text, w.shown, w.moving, w.dx = "", 6, True, -10   # (a wrong try of six: the shake's first step)
        shot("wrong")
        w.moving, w.dx = False, 0; w.typed(w.entry); shot("wrong-later")   # (still again: the dots gone)
        w.moving, w.card = True, kg.narrowed(s.back, 0.5); shot("turn")   # (the turn: half the back's columns, nearest)
        w.card = s.face; shot("face")
        w.moving, w.card = False, None
        print(t, s.fit(1920, 1080), s.fit(1366, 768), s.fit(1280, 800), s.fit(2560, 1440), s.fit(3840, 2160))
    sys.exit(0)
answers = json.loads(sys.argv[4])          # the fake greetd's answer to each request, in turn
a, b = socket.socketpair()
log = []
def greetd():
    for ans in answers:
        n = struct.unpack("=I", b.recv(4, socket.MSG_WAITALL))[0]
        req = json.loads(b.recv(n, socket.MSG_WAITALL).decode())
        log.append(req)
        data = json.dumps(ans).encode()
        b.sendall(struct.pack("=I", len(data)) + data)
t = threading.Thread(target=greetd, daemon=True); t.start()
g = kg.Greetd.__new__(kg.Greetd); g.sock = a
w = kg.Greeter.__new__(kg.Greeter); w.greetd = g; w.user = "kawau"
said = []
ok = w.run_pam(sys.argv[5], said.append)
t.join(2)
print(json.dumps({"ok": ok, "said": said, "asked": log}, ensure_ascii=False))
EOF
drive() { python3 -I "$G/drive.py" "$REPO/configs/setup/kawa-greet" "$TMP/theme" pam "$1" "$2"; }
field() { python3 -I -c 'import json, sys; print(json.dumps(json.load(sys.stdin)[sys.argv[1]], ensure_ascii=False))' "$1"; }
SECRET='{"type":"auth_message","auth_message_type":"secret","auth_message":"Password: "}'
OK='{"type":"success"}'

case_ "the right password: a session for you (no name to type), then the desktop starts"
out=$(KG_LAST=$TMP/none/last.raw drive "[$SECRET,$OK,$OK]" 'r1ght pass')   # (not the host's /run/kawa-login: an installed PC has it)
eq "$(field ok <<<"$out")" true
eq "$(field asked <<<"$out")" '[{"type": "create_session", "username": "kawau"}, {"type": "post_auth_message_response", "response": "r1ght pass"}, {"type": "start_session", "cmd": ["/usr/local/bin/start-dwl"], "env": []}]'
eq "$(field said <<<"$out")" '[]'

case_ "§11 login → desktop: with setup's folder there, the session is told where the login's last picture lies (KAWA_LOGIN_PICTURE); it is the window as drawn, \"kawa-login W H\" then XRGB8888 rows, the greeter's own, the group's to read; without the folder, nothing told, the greeter still goes"
mkdir -p "$TMP/klogin"; chmod 2770 "$TMP/klogin"
out=$(KG_LAST=$TMP/klogin/last.raw drive "[$SECRET,$OK,$OK]" 'r1ght pass')
has "$(field asked <<<"$out")" "{\"type\": \"start_session\", \"cmd\": [\"/usr/local/bin/start-dwl\"], \"env\": [\"KAWA_LOGIN_PICTURE=$TMP/klogin/last.raw\"]}"
eq "$(KG_LAST=$TMP/klogin/last.raw python3 -I "$G/drive.py" "$REPO/configs/setup/kawa-greet" "$TMP/theme" leave)" "False [1]"
python3 -I - "$TMP/klogin/last.raw" <<'PY' && _ok || _no "the last picture is not the window as drawn"
import sys
d = open(sys.argv[1], "rb").read()
head, px = d.split(b"\n", 1)
assert head == b"kawa-login 6 4", head
assert len(px) == 6 * 4 * 4
rows = [px[y * 24:(y + 1) * 24] for y in range(4)]
assert all(r[:12] == bytes((255, 0, 0, 0)) * 3 or r[:12] == bytes((255, 0, 0, 255)) * 3 for r in rows), rows[0][:12]   # (B G R X: blue)
assert all(r[12:16] in (bytes((0, 0, 255, 0)), bytes((0, 0, 255, 255))) for r in rows)                                   # (red)
PY
eq "$(stat -c %a "$TMP/klogin/last.raw")" 640
[[ ! -e $TMP/klogin/last.raw.new ]] && _ok || _no "its half-written twin left behind"
out=$(KG_LAST=$TMP/none/last.raw drive "[$SECRET,$OK,$OK]" 'r1ght pass')
has "$(field asked <<<"$out")" '"env": []}'
eq "$(KG_LAST=$TMP/none/last.raw python3 -I "$G/drive.py" "$REPO/configs/setup/kawa-greet" "$TMP/theme" leave 2>/dev/null)" "False [1]"
has "$(sed -n '/^greetd_config()/,/^}/p' "$REPO/setup.sh")" 'd /run/kawa-login 2770 greetd $(id -gn "$TARGET_USER") -' "setup's folder at every boot (tmpfiles.d)"
has "$(sed -n '/^greetd_config()/,/^}/p' "$REPO/setup.sh")" 'write_file /usr/local/lib/tmpfiles.d/fedokawaii-login.conf' "the line out of /etc: a host-only initrd copies /etc/tmpfiles.d and knows no greetd"
has "$(sed -n '/^greetd_config()/,/^}/p' "$REPO/setup.sh")" 'install -d -m 2770 -o greetd -g "$TARGET_GID" /run/kawa-login' "setup's folder now"
eq "$(python3 -I "$G/drive.py" "$REPO/configs/setup/kawa-greet" "$TMP/theme" last)" /run/kawa-login/last.raw   # the greeter's own path: setup's folder
has "$(grep -F 'KAWA_LOGIN_PICTURE' "$REPO/src/dwl/dwl.patch")" 'getenv("KAWA_LOGIN_PICTURE")' "dwl reads the file the variable names"

case_ "a wrong password: the session cancelled (the next try starts afresh), said in the desktop's words"
out=$(drive "[$SECRET,{\"type\":\"error\",\"error_type\":\"auth_error\",\"description\":\"pam_authenticate: AUTH_ERR\"},$OK]" wrong)
eq "$(field ok <<<"$out")" false
has "$(field asked <<<"$out")" '{"type": "cancel_session"}'
eq "$(field said <<<"$out")" '["wrong password"]'

case_ "a password with Arabic or Japanese letters: its length counted in bytes, as greetd reads it"
out=$(drive "[$SECRET,$OK,$OK]" 'كلمة·パス')
eq "$(field ok <<<"$out")" true
has "$(field asked <<<"$out")" '"response": "كلمة·パス"'

case_ "a note from the system on the way (PAM info: an expiring password): shown, acknowledged, then the password"
out=$(drive "[{\"type\":\"auth_message\",\"auth_message_type\":\"info\",\"auth_message\":\"Your password expires in 3 days\n\"},$SECRET,$OK,$OK]" pw)
eq "$(field ok <<<"$out")" true
eq "$(field said <<<"$out")" '["Your password expires in 3 days"]'
has "$(field asked <<<"$out")" '{"type": "post_auth_message_response"}, {"type": "post_auth_message_response", "response": "pw"}'

case_ "the desktop cannot start (greetd refuses the session): cancelled, and why is said"
out=$(drive "[$SECRET,$OK,{\"type\":\"error\",\"error_type\":\"error\",\"description\":\"could not start\"},$OK]" pw)
eq "$(field ok <<<"$out")" false
eq "$(field said <<<"$out")" '["could not start"]'
has "$(field asked <<<"$out")" '{"type": "cancel_session"}'

case_ "its theme: the clock's mood (kawa-sun: light from sunrise to sunset where the PC is); no answer, dark"
th() { python3 -I "$G/drive.py" "$REPO/configs/setup/kawa-greet" "$TMP/theme" theme; }
rm -f "$TMP/theme"; eq "$(th)" dark "kawa-sun missing: dark"
printf '#!/bin/sh\necho light\n' >"$TMP/theme"; chmod +x "$TMP/theme"; eq "$(th)" light
printf '#!/bin/sh\necho dark\n' >"$TMP/theme"; eq "$(th)" dark
printf '#!/bin/sh\necho ../../etc\n' >"$TMP/theme"; eq "$(th)" dark "a name that is not a mood: dark, never a path"

case_ "the wake guard: asleep, and 2 s after waking, keys and clicks only wake; an empty Enter is never a try"
eq "$(python3 -I "$G/drive.py" "$REPO/configs/setup/kawa-greet" "$TMP/theme" guard)" \
  "awake a: False | empty enter: True | enter with a password: False | asleep enter: True | just woke enter: True | just woke release: True | 2 s later enter: False"
grep -qF '"PrepareForSleep"' "$REPO/configs/setup/kawa-greet" && _ok || _no "the greeter does not hear of a sleep"

case_ "the lock's own scene (LOCK4: O92): the same pictures, whole pixels, centred, the screen covered at every size — no handheld, no gate, no creature, no words of its own"
g=$REPO/configs/setup/kawa-greet; D=$TMP/draw; mkdir -p "$D"
eq "$(python3 -I "$G/drive.py" "$g" "$TMP/theme" draw "$REPO/configs/home/.local/share/fedokawaii" "$D" 2>&1)" \
  "dark (1, 0, 0) (1, -277, -156) (1, -320, -140) (2, -640, -360) (2, 0, 0)
light (1, 0, 0) (1, -277, -156) (1, -320, -140) (2, -640, -360) (2, 0, 0)"
[[ ! -e $REPO/configs/setup/greeter && ! -e $REPO/tools/build-lk2.py ]] && _ok || _no "LK-2's parts are back"
lacks "$(tr -d '\n' <"$g")" 'tanuki'; lacks "$(cat "$g")" 'you are back'; lacks "$(cat "$g")" 'GATE'
case_ "…drawn (his card, S239, S241.1): the ground one colour; the card face down, 4 px an art px, centred, its top at y 230, no frame round it (on light its 1 px hairline, its outermost pixels: S245.1); the box 284 × 40 at 818,666; a dot a key (8 × 8, 16 px apart, the row centred, fourteen at most), then the caret 2 × 16 only with the keyboard and nothing moving; wrong: the card shaken, then the dots gone; the turn: nearest columns, centred; the face"
out=$(python3 -I - "$REPO/configs/home/.local/share/fedokawaii" "$D" <<'PY'
import sys
from PIL import Image, ImageChops, ImageFilter
art, d = sys.argv[1:]
bad = []
for t in ("dark", "light"):
    pic = lambda n: Image.open(f"{art}/{t}/lock-{n}.png").convert("RGBA")
    ground, box, dot, caret, back, face = map(pic, ("ground", "box", "dot", "caret", "card-back", "card-face"))
    def card(side, cols=None):
        w, h = side.size
        cols = cols or w
        c = Image.new("RGBA", (cols, h))
        for x in range(cols):
            c.paste(side.crop((min(w - 1, int((x + 0.5) * w / cols)), 0, min(w - 1, int((x + 0.5) * w / cols)) + 1, h)), (x, 0))
        c = c.resize((cols * 4, h * 4), Image.NEAREST)
        if t == "light":                   # (S245.1: its hairline, the card's outermost pixels: one whose 8 neighbours are not all card)
            a = c.getchannel("A").point(lambda v: 255 if v else 0)
            edge = ImageChops.subtract(a, a.filter(ImageFilter.MinFilter(3)))
            frame = Image.new("L", a.size, 255); frame.paste(0, (1, 1, a.width - 1, a.height - 1))   # (and the picture's own border)
            edge = ImageChops.lighter(edge, ImageChops.multiply(a, frame))
            c.paste(Image.open(f"{art}/light/lock-card-rim.png").convert("RGBA").resize(c.size), (0, 0), edge)
        return c
    def want(k, car=True, dx=0, side=back, cols=None):
        im = ground.copy()
        c = card(side, cols)
        im.alpha_composite(c, (960 + dx - c.width // 2, 230))
        im.alpha_composite(box, (818, 666))
        row = k * 16 + (6 if car else 0)
        sx = 818 + (284 - row) // 2 + 8
        for i in range(k):
            im.alpha_composite(dot, (sx + 16 * i - 4, 682))
        if car:
            im.alpha_composite(caret, (sx + 16 * k - 4 + (2 if k else 0) - (0 if k else 1), 678))
        return im.convert("RGB")
    cases = {"rest": want(0), "unfocused": want(0, car=False), "typed1": want(1), "typed6": want(6), "typed14": want(14), "typed30": want(14),
             "wrong": want(6, car=False, dx=-10), "wrong-later": want(0), "turn": want(0, car=False, cols=round(71 * 0.5)), "face": want(0, car=False, side=face)}
    for n, w in cases.items():
        b = ImageChops.difference(Image.open(f"{d}/{t}-{n}.png").convert("RGB"), w).getbbox()
        if b: bad.append(f"{t} {n} differs in {b}")
print("; ".join(bad) or "held")
PY
)
eq "$out" held
case_ "…and kawa-lockmod's numbers are its numbers (one lock, drawn by two programs)"
m=$REPO/src/kawa-lockmod/kawa-lockmod.c
for v in 'SCENE_W, SCENE_H = 1920, 1080' 'CARD_S, CARD_TOP, BOX_GAP = 4, 230, 32' 'PITCH, SHOWN = 16, 14' 'WORDS_Y = 32' \
    'SHAKE, SHAKE_MS = (-10, 10, -8, 8, -5, 5, -2, 0), 40' 'TURN_STEPS, TURN_MS, FACE_MS = 6, 34, 1200'; do grep -qF "$v" "$g" && _ok || _no "kawa-greet lacks $v"; done
for v in '#define CARD_S 4' '#define CARD_TOP 230' '#define BOX_GAP 32' '#define PITCH 16' '#define MAX_SHOWN 14' '#define SHAKE_MS 40' '#define TURN_MS 34' '#define TURN_STEPS 6' '#define FACE_MS 1200' \
    'static const int shake[] = { -10, 10, -8, 8, -5, 5, -2, 0 };' 'r->y = oy + (CARD_TOP + kh * CARD_S + BOX_GAP + bh + 32) * n;'; do grep -qF "$v" "$m" && _ok || _no "kawa-lockmod.c lacks $v: the twins differ"; done
grep -qF 'r.y = oy + (s.box_y + s.bh + WORDS_Y) * n' "$g" && grep -qF 'layers.connect("get-child-position", self.place_words)' "$g" && _ok || _no "the line of words not under its box"
lacks "$(cat "$g")" 'Gtk.Button(' "no keys"; lacks "$(cat "$g")" 'strftime' "no date or time"; lacks "$(cat "$g")" 'paint_with_alpha' "nothing fades"
grep -q 'self.get_style_context().add_class("kawa")' "$g" && _ok || _no "its window not marked: gtklock.css would show the line"
grep -q 'threading.Thread(target=self.check' "$g" && _ok || _no "the check on the screen's own thread: the screen would wait while greetd answers"
eq "$(grep -c 'GLib.timeout_add' "$g")" 3 "its timers: the shake's step, the turn's step (and the face's hold), the turn's start after the yes — nothing else moves (§11)"; lacks "$(cat "$g")" 'add_tick_callback' "a frame loop of its own"
grep -qF 'self.say("\n".join(notes))' "$g" && _ok || _no "the words not each on its own line (the lock's)"
grep -qF 'FcConfigAppFontAddFile(None, f"{art}/SumiFace.ttf".encode())' "$g" && _ok || _no "the words' face not loaded from its folder (it lies in your home, not greetd's)"
for t in dark light; do has "$(cat "$REPO/configs/home/.config/fedokawaii/themes/$t/gtklock.css")" 'font-family: "Sumi Face"; font-size: 12px; }'; lacks "$(grep 'error-label' "$REPO/configs/home/.config/fedokawaii/themes/$t/gtklock.css")" 'text-shadow: 0 0'; done

case_ "kawa-theme still notes the theme (the boot splash reads it); the login screen goes by the clock"
grep -q '/var/lib/fedokawaii-greeter/theme' "$REPO/bin/kawa-theme" && _ok || _no "kawa-theme does not write the theme note"

case_ "setup's greetd settings and verify's check agree (cage on the desktop's card, kawa-greet, your name)"
grep -qF 'command = "env \$(/usr/local/bin/start-dwl --gpu) \\"XCURSOR_THEME=Sumi-\$(/usr/local/bin/kawa-sun)\\" systemd-cat -t kawa-greet cage -d -s -- /usr/local/bin/kawa-greet $TARGET_USER"' "$REPO/setup.sh" && _ok || _no "setup.sh's greetd command changed"
grep -qF 'command = \"env \$(/usr/local/bin/start-dwl --gpu) \\\"XCURSOR_THEME=Sumi-\$(/usr/local/bin/kawa-sun)\\\" systemd-cat -t kawa-greet cage -d -s -- /usr/local/bin/kawa-greet $TARGET_USER\"' "$REPO/verify.sh" && _ok || _no "verify.sh's check does not match setup's line"

case_ "its look: every file it loads is one setup installs (both themes), and a scene of before is taken away"
for t in dark light; do
  for f in "$REPO/configs/home/.config/fedokawaii/themes/$t/"{gtklock.css,stair-tl.png,stair-tr.png,stair-bl.png,stair-br.png} "$REPO/configs/home/.local/share/fedokawaii/$t/"lock-{ground,box,dot,caret,card-back,card-face}.png "$REPO/configs/home/.local/share/fonts/SumiFace.ttf"; do
    [[ -s $f ]] && _ok || _no "no $f"
  done
  [[ $t == dark ]] || { [[ -s $REPO/configs/home/.local/share/fedokawaii/light/lock-card-rim.png ]] && _ok || _no "no light/lock-card-rim.png"; }
  while IFS= read -r u; do
    [[ $u == stair-[tb][lr].png ]] && _ok || _no "$t gtklock.css names $u: not installed beside it by setup.sh"
  done < <(grep -o 'url("[^"]*")' "$REPO/configs/home/.config/fedokawaii/themes/$t/gtklock.css" | sed 's/url("//; s/")//')
done
fn=$(sed -n '/^greetd_config()/,/^}/p' "$REPO/setup.sh")
has "$fn" '"$REPO_DIR/configs/home/.local/share/fedokawaii/$t/"lock-{ground,box,dot,caret,card-back,card-face}.png' "setup installs the lock's pictures beside the css"
has "$fn" '"$REPO_DIR/configs/home/.local/share/fonts/SumiFace.ttf" "$d/"'
has "$fn" '[[ $t == dark ]] || install -m 0644 "$REPO_DIR/configs/home/.local/share/fedokawaii/$t/lock-card-rim.png" "$d/"' "setup installs the light card's hairline ink"
has "$fn" "find \"\$d\" -maxdepth 1 \\( -name 'greet-*' -o -name 'lock-*' \\) -delete"
done_
