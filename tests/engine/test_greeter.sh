#!/usr/bin/env bash
# tests/engine/test_greeter.sh — kawa-greet, the login screen (greetd runs it in cage, as its
# own user), the lock's twin. Its window needs a screen, so GTK is a stand-in here (a small fake
# "gi" module: widgets that do nothing; cairo is the real one); what is tested is everything else
# — the conversation with greetd over its socket (a fake greetd, speaking greetd's real protocol:
# a 4-byte length in the machine's byte order, then JSON), what it says on a wrong password, which
# theme it wears, and the scene it reads (its own greet-scene.txt and pictures: LK-2's twin, the tanuki).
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
if mode == "gate":                             # the gate: shut, Tab, typed, Enter eats, a wrong word opens it
    import time, types
    w = kg.Greeter.__new__(kg.Greeter); w.asleep, w.woke = False, 0.0
    w.scene = types.SimpleNamespace(gn=5, gx=0, gy=0, gw=1, gh=1, rx=0, ry=0, pitch=1, rn=1, ms=1, mark_w=lambda: 3, mark_h=lambda: 3)
    w.redraw = lambda *a: None
    w.gate, w.gate_frame, w.gate_from, w.gate_src, w.gate_try, w.gate_t0 = kg.GATE_SHUT, 0, 0, 0, False, 0.0
    class Entry:
        text = ""
        def has_focus(self): return True
        def get_text(self): return self.text
        def set_text(self, t): self.text = t
        def is_sensitive(self): return True
    w.entry = Entry()
    tried = []
    w.login = lambda e: tried.append(e.text)
    key = lambda k, t=kg.Gdk.EventType.KEY_PRESS: types.SimpleNamespace(type=t, keyval=k)
    def settle():
        w.gate_t0 = time.monotonic() - 1
        w.gate_step()
    G = kg.Gdk; out = []
    out.append(("a shut", w.input(None, key(G.KEY_a)), w.gate))
    out.append(("enter shut", w.input(None, key(G.KEY_Return)), w.gate))
    out.append(("tab", w.input(None, key(G.KEY_Tab)), w.gate))
    settle(); out.append(("opened", w.gate, w.gate_frame))
    out.append(("a open", w.input(None, key(G.KEY_a)), w.gate))
    out.append(("empty enter open", w.input(None, key(G.KEY_Return)), w.gate))
    w.entry.text = "pw"
    out.append(("enter", w.input(None, key(G.KEY_Return)), w.gate, tried))
    settle(); out.append(("eaten", w.gate, w.gate_frame, tried))
    out.append(("tab again", w.input(None, key(G.KEY_Tab)), w.gate))
    settle()
    out.append(("esc", w.input(None, key(G.KEY_Escape)), w.gate, repr(w.entry.text)))
    settle(); out.append(("shut", w.gate, w.gate_frame))
    print(" | ".join(str(x) for x in out)); sys.exit(0)
if mode == "scene":                            # the lock's scene as the login reads it, both moods
    for t in ("dark", "light"):
        sc = kg.Scene(f"{sys.argv[4]}/{t}")
        print(t, sc.w, sc.h, sc.rn, sc.ms, len(sc.flames), sc.img.get_width(), sc.fit(1920, 1080), sc.fit(1366, 768), sc.fit(1280, 800),
              len(sc.states), sc.ln, sc.says.get_width(), sc.on, sc.kd, len(sc.anims))
    sys.exit(0)
if mode == "tanuki":                           # his states and line: keys, a delete, a wrong one, the right one
    import time, types
    sc = kg.Scene(sys.argv[4])
    w = kg.Greeter.__new__(kg.Greeter); w.asleep, w.woke, w.scene = False, 0.0, sc
    w.sam, w.sam_f, w.sam_src, w.sam_len, w.sam_cut, w.sam_trying = "idle", 0, 0, 0, 0, False
    w.says_wrong, w.says_src, w.length, w.flare_src, w.blink = 0.0, 0, 0, 0, 0
    w.way_t0, w.way_door_was, w.way_k_was = 0.0, 0, -1
    w.redraw = lambda *a: None
    class Entry:
        text = ""
        def has_focus(self): return True
        def get_text(self): return self.text
    w.entry = Entry(); out = []
    def key(t):
        w.entry.text = t; w.typed(w.entry); out.append((len(t), w.sam))
    for t in ("p", "pw", "pwd", "pwdx", "pwdxy", "pwdxyz", "pwdxyzq", "pwdxyz"):
        key(t)
    while w.sam_f < len(sc.states[w.sam][1]) - 1: w.sam_step()
    w.sam_step(); out.append(("after", w.sam, w.says_line(False), w.says_line(True)))
    w.sam_trying = True; key(""); out.append(("cleared trying", w.sam))
    w.sam_trying, w.says_wrong = False, 1.0; w.sam_go("wrong"); out.append(("wrong", w.says_line(True)))
    key("a"); out.append(("a key after", w.says_line(False)))
    w.sam_go("right"); out.append(("right", w.says_line(True)))
    w.way_t0 = time.monotonic() - 10; out.append(("way", w.way_door(time.monotonic()), w.way_walked(time.monotonic())))
    print(" | ".join(str(x) for x in out)); sys.exit(0)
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

case_ "its theme: the clock's mood (kawa-sun: light from sunrise to sunset in Sharjah); no answer, dark"
th() { python3 -I "$G/drive.py" "$REPO/configs/setup/kawa-greet" "$TMP/theme" theme; }
rm -f "$TMP/theme"; eq "$(th)" dark "kawa-sun missing: dark"
printf '#!/bin/sh\necho light\n' >"$TMP/theme"; chmod +x "$TMP/theme"; eq "$(th)" light
printf '#!/bin/sh\necho dark\n' >"$TMP/theme"; eq "$(th)" dark
printf '#!/bin/sh\necho ../../etc\n' >"$TMP/theme"; eq "$(th)" dark "a name that is not a mood: dark, never a path"

case_ "the gate (the owner, 4 Nov: \"a secret key opens his mouth; he closes it like he ate the password\"): shut, every key is nothing; Tab opens it; open, keys type and an empty Enter tries nothing; Enter shuts it and only then tries; Esc shuts it, the line cleared"
eq "$(python3 -I "$G/drive.py" "$REPO/configs/setup/kawa-greet" "$TMP/theme" gate)" \
  "('a shut', True, 0) | ('enter shut', True, 0) | ('tab', True, 1) | ('opened', 2, 4) | ('a open', False, 2) | ('empty enter open', True, 2) | ('enter', True, 3, ['pw']) | ('eaten', 0, 0, ['pw']) | ('tab again', True, 1) | ('esc', True, 3, \"''\") | ('shut', 0, 0)"
case_ "the wake guard: asleep, and 2 s after waking, keys and clicks only wake; an empty Enter is never a try"
eq "$(python3 -I "$G/drive.py" "$REPO/configs/setup/kawa-greet" "$TMP/theme" guard)" \
  "awake a: False | empty enter: True | enter with a password: False | asleep enter: True | just woke enter: True | just woke release: True | 2 s later enter: False"
grep -qF '"PrepareForSleep"' "$REPO/configs/setup/kawa-greet" && _ok || _no "the greeter does not hear of a sleep"

case_ "the lock's twin: its own scene (LK-2 by build-lk2.py, greet-*, both moods), 4× on 1080p, all of it on the screen, centred; the tanuki's 11 states, his 4 lines, the doors' 21 frames, the walk's 130 rows, 8 strips (dark), 4 (light) — no date, no time, no keys"
eq "$(python3 -I "$G/drive.py" "$REPO/configs/setup/kawa-greet" "$TMP/theme" scene "$REPO/configs/setup/greeter")" \
  "dark 480 270 17 1 0 480 (4.0, 0, 0) (2.8444444444444446, 0, 0) (2.6666666666666665, 0, 40) 11 4 592 21 130 8
light 480 270 17 1 0 480 (4.0, 0, 0) (2.8444444444444446, 0, 0) (2.6666666666666665, 0, 40) 11 4 592 21 130 4"
case_ "…the greeter's set is still LK-2's own, whole (build-lk2.py; the lock itself is design v9's since 17 Nov 2026: the login takes its scene in its own row); his lines are the login's (GREET_SAYS)"
for t in dark light; do
  for n in scene.png scene.txt says.png tanuki.png tanuki.txt marks.png opens.png walk.png glass.png layout.png lamp.png; do
    [[ -s $REPO/configs/setup/greeter/$t/greet-$n ]] && _ok || _no "$t: no greet-$n"
  done
  for f in $(sed -n 's/^anim \([^ ]*\) .*/\1/p' "$REPO/configs/setup/greeter/$t/greet-scene.txt"); do
    [[ -s $REPO/configs/setup/greeter/$t/greet-$f.png ]] && _ok || _no "$t: no greet-$f.png"
  done
done
grep -qF 'GREET_SAYS = ("Ah, you are back!", "Whoa, CAPS LOCK!", "Hmm... not you.", "Come in, come in!")' "$REPO/tools/build-lk2.py" && _ok || _no "the login's lines changed"
case_ "the tanuki (the login's own: the lock has none since LOCK4): the first key starts him, then five reactions in turn, a delete, never a delete while greetd has the password; his line: Caps, a wrong one until the next key, the right one; the way in ends with the doors open and the view walked"
eq "$(python3 -I "$G/drive.py" "$REPO/configs/setup/kawa-greet" "$TMP/theme" tanuki "$REPO/configs/setup/greeter/dark")" \
  "(1, 'start') | (2, 'key0') | (3, 'key1') | (4, 'key2') | (5, 'key3') | (6, 'key4') | (7, 'key0') | (6, 'delete') | ('after', 'ready', 0, 1) | (0, 'ready') | ('cleared trying', 'ready') | ('wrong', 2) | (1, 'start') | ('a key after', 0) | ('right', 3) | ('way', 20, 130)"
for v in 'SAM_NAMES = ("idle", "start", "ready", "key0", "key1", "key2", "key3", "key4", "delete", "right", "wrong")' 'SAYS_WRONG = 1.9'; do grep -qF "$v" "$REPO/configs/setup/kawa-greet" && _ok || _no "kawa-greet lacks $v"; done
case_ "…markscale read from the scene, as the lock reads it"
mkdir -p "$TMP/ms"; cp -r "$REPO/configs/setup/greeter/dark" "$REPO/configs/setup/greeter/light" "$TMP/ms/"
for t in dark light; do sed -i "/^markscale /d" "$TMP/ms/$t/greet-scene.txt"; echo "markscale 3" >>"$TMP/ms/$t/greet-scene.txt"; done
has "$(python3 -I "$G/drive.py" "$REPO/configs/setup/kawa-greet" "$TMP/theme" scene "$TMP/ms")" "dark 480 270 17 3 0 480"
g=$REPO/configs/setup/kawa-greet
lacks "$(cat "$g")" 'Gtk.Button(' "no keys"; lacks "$(cat "$g")" 'strftime' "no date or time"
grep -q 'self.get_style_context().add_class("kawa")' "$g" && _ok || _no "its window not marked: gtklock.css would show the line"
grep -q 'threading.Thread(target=self.check' "$g" && _ok || _no "the check on the screen's own thread: the flames would stop while greetd answers"
grep -qF 'SHAKE, SHAKE_STEP = (6, -5, 4, -3, 2, -1, 0), 0.040' "$g" && _ok || _no "the wrong password's shake is not §11's"
grep -qF 'shake_px[] = { 6, -5, 4, -3, 2, -1, 0 };' "$REPO/src/kawa-lockmod/kawa-lockmod.c" && grep -qF '#define SHAKE_STEP_US (40 * 1000)' "$REPO/src/kawa-lockmod/kawa-lockmod.c" && _ok || _no "the lock's shake moved: the twins differ"
lacks "$(cat "$g")" 'paint_with_alpha(1 if step' "the tried hearts dim (nothing fades)"
# the line of words: its scene's rows (greet-scene.txt, by the overlay), each its own line; the lock's under its box
grep -qF 'self.wy0, self.wy1 = map(int, kv["words"][0])' "$g" && grep -qF 'layers.connect("get-child-position", self.place_words)' "$g" \
  && grep -qF 'r.y = oy + int(n * self.scene.wy0) + (int(n * (self.scene.wy1 - self.scene.wy0 + 1)) - r.height) // 2' "$g" \
  && _ok || _no "the line of words not in its scene's rows"
grep -qF 'r->y = oy + (BOX_Y + bh + 32) * n;' "$REPO/src/kawa-lockmod/kawa-lockmod.c" && _ok || _no "the lock's line of words not under its box (LOCK4)"
grep -qF 'self.say("\n".join(notes))' "$g" && _ok || _no "the words not each on its own line (the lock's)"

case_ "kawa-theme still notes the theme (the boot splash reads it); the login screen goes by the clock"
grep -q '/var/lib/fedokawaii-greeter/theme' "$REPO/bin/kawa-theme" && _ok || _no "kawa-theme does not write the theme note"

case_ "setup's greetd settings and verify's check agree (cage on the desktop's card, kawa-greet, your name)"
grep -qF 'command = "env \$(/usr/local/bin/start-dwl --gpu) \\"XCURSOR_THEME=Sumi-\$(/usr/local/bin/kawa-sun)\\" systemd-cat -t kawa-greet cage -d -s -- /usr/local/bin/kawa-greet $TARGET_USER"' "$REPO/setup.sh" && _ok || _no "setup.sh's greetd command changed"
grep -qF 'command = \"env \$(/usr/local/bin/start-dwl --gpu) \\\"XCURSOR_THEME=Sumi-\$(/usr/local/bin/kawa-sun)\\\" systemd-cat -t kawa-greet cage -d -s -- /usr/local/bin/kawa-greet $TARGET_USER\"' "$REPO/verify.sh" && _ok || _no "verify.sh's check does not match setup's line"

case_ "its look: every file it loads is one setup installs (both themes)"
for t in dark light; do
  for f in "$REPO/configs/home/.config/fedokawaii/themes/$t/"{gtklock.css,lock-scroll.png,lock-fibre.png} "$REPO/configs/setup/greeter/$t/"greet-{scene,tanuki}.{png,txt} "$REPO/configs/setup/greeter/$t/"greet-{says,opens,walk,marks}.png; do
    [[ -s $f ]] && _ok || _no "no $f"
  done
  while IFS= read -r u; do
    [[ $u == lock-scroll.png || $u == lock-fibre.png ]] && _ok || _no "$t gtklock.css names $u: not installed beside it by setup.sh"
  done < <(grep -o 'url("[^"]*")' "$REPO/configs/home/.config/fedokawaii/themes/$t/gtklock.css" | sed 's/url("//; s/")//')
done
has "$(sed -n '/^greetd_config()/,/^}/p' "$REPO/setup.sh")" '"$REPO_DIR/configs/setup/greeter/$t/"greet-* "$d/"' "setup installs the scene beside the css"
done_
