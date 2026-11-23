#!/usr/bin/env bash
# tools/greet-proof.sh MOOD — the login (kawa-greet, LK-2's twin: r28 sa31d) in a headless dwl fenced off the
# session (own runtime dir and home, no D-Bus session, its own Wayland), against a stand-in greetd (greetd's
# protocol; "right" is right, anything else wrong: no real password is ever near it). Test-only and nowhere in the
# install: a copy of kawa-greet reading the repo's configs/setup/greeter/MOOD, its Enter also on a key press
# (wtype's never reach GTK 3's activate). Frames: /dev/shm/r28/greet/MOOD/sheet.png (rest, keys, wrong, the doors, the walk; Caps Lock: test_greeter, wtype never sets it).
set -eu
mood=$1
repo=$(cd "$(dirname "$0")/.." && pwd)
W=/dev/shm/r28/greet/$mood
rm -rf "$W"; mkdir -p "$W/run" "$W/home" "$W/share/$mood" "$W/frames"; chmod 700 "$W/run"
cp "$repo/configs/setup/greeter/$mood/"greet-* "$repo/configs/home/.config/fedokawaii/themes/$mood/"{gtklock.css,lock-scroll.png,lock-fibre.png} "$W/share/$mood/"
printf '#!/bin/sh\necho %s\n' "$mood" >"$W/sun"; chmod +x "$W/sun"   # (the mood by the clock since s73b: kawa-sun stood in)
sed -e "s|^SHARE = .*|SHARE = \"$W/share\"|" -e "s|^SUN = .*|SUN = \"$W/sun\"|" \
    -e 's|^        # an Enter in an empty field: nothing to try$|        if ev.type == Gdk.EventType.KEY_PRESS and ev.keyval in ENTER and self.entry.get_text() and self.entry.is_sensitive():\n            self.login(self.entry); return True   # (proof only)\n&|' \
    "$repo/configs/setup/kawa-greet" >"$W/kawa-greet"
grep -q '(proof only)' "$W/kawa-greet" && grep -q "^SUN = \"$W/sun\"" "$W/kawa-greet"
cat >"$W/greetd.py" <<'PY_EOF'
import json, os, socket, struct, sys
s = socket.socket(socket.AF_UNIX); s.bind(sys.argv[1]); s.listen(1)
c, _ = s.accept()
def rd(n):
    b = b""
    while len(b) < n:
        k = c.recv(n - len(b))
        if not k: sys.exit(0)
        b += k
    return b
def say(m):
    d = json.dumps(m).encode(); c.sendall(struct.pack("=I", len(d)) + d)
while True:
    m = json.loads(rd(struct.unpack("=I", rd(4))[0]))
    t = m["type"]
    if t == "create_session":
        say({"type": "auth_message", "auth_message_type": "secret", "auth_message": "Password: "})
    elif t == "post_auth_message_response":
        say({"type": "success"} if m.get("response") == "right" else {"type": "error", "error_type": "auth_error", "description": "no"})
    else:
        say({"type": "success"})
PY_EOF
cat >"$W/play.sh" <<'PLAY_EOF'
W=$1
wlr-randr --output HEADLESS-1 --custom-mode 1920x1080@144Hz
python3 -I "$W/greetd.py" "$W/run/greetd.sock" & sleep 0.3
GREETD_SOCK=$W/run/greetd.sock python3 -B "$W/kawa-greet" kawau 2>"$W/greet.log" &
shot() { grim "$W/frames/$1.png"; }
sleep 2.5; shot 1-rest
wtype -s 1000 -k a; sleep 0.03; shot 2-start
sleep 0.4; wtype -d 140 -- "bcdef"; sleep 0.02; shot 3-keys
wtype -k Return; sleep 0.1; shot 5a-wrong; sleep 0.3; shot 5b-wrong; sleep 0.6; shot 5c-wrong; sleep 1.2; shot 5d-wrong
sleep 0.1; wtype -- "right"; sleep 0.2; wtype -k Return; sleep 0.75; shot 6-doors
sleep 0.65; shot 7-walk
sleep 1.5
pkill -P $$ 2>/dev/null
PLAY_EOF
HOME=$W/home XDG_RUNTIME_DIR=$W/run DBUS_SESSION_BUS_ADDRESS=disabled: \
  WLR_BACKENDS=headless WLR_RENDERER=gles2 WLR_LIBINPUT_NO_DEVICES=1 WLR_HEADLESS_OUTPUTS=1 WLR_RENDER_DRM_DEVICE=/dev/dri/renderD128 \
  timeout 40 env -u WAYLAND_DISPLAY -u DISPLAY dwl -s "bash $W/play.sh $W" >"$W/dwl.log" 2>&1 || true
python3 -B - "$W" <<'SHEET_EOF'
import pathlib, sys
from PIL import Image
w = pathlib.Path(sys.argv[1]); fs = sorted((w / "frames").glob("*.png"))
ims = [Image.open(f).convert("RGB").resize((640, 360), Image.NEAREST) for f in fs]
sheet = Image.new("RGB", (640 * 4, 360 * ((len(ims) + 3) // 4)))
for i, im in enumerate(ims):
    sheet.paste(im, (640 * (i % 4), 360 * (i // 4)))
sheet.save(w / "sheet.png"); print(len(ims), "frames:", " ".join(f.stem for f in fs))
SHEET_EOF
