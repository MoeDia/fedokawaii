#!/usr/bin/env bash
# tools/lock-tanuki-proof.sh MOOD [DIR] — the lock (LOCK4) in the real gtklock and the real module, in a headless
# dwl fenced off the session (own runtime dir and home, no D-Bus, its own Wayland): types, deletes, a wrong try, the
# right one. Test-only and nowhere in the install: a PAM stand-in (fake words, no real password is ever near it) and
# a second module for Enter and BackSpace (wtype's never reach GTK 3's key bindings). DIR: a whole art folder
# (build-lock4.py --out), the shipped configs/home/.local/share/fedokawaii/MOOD when left out. Its frames: sheet.png
# (6 moments) to look at (LOCK4: ground, box, squares, caret), and states/ (O30: the sheets' lock rows, full size):
# lock.png at rest, lock-typed.png, lock-wrong.png (the shake's widest step), lock-unroll.png (the rod nearest the
# screen's middle, the desk's solid colour under it: swaybg with the theme's C_DESK, as the session has it). (The old samurai's map mode and its frame matcher went with the old lock: r28 sa31b2c.)
#   bash tools/lock-tanuki-proof.sh dark                 → /dev/shm/r28/l3/dark/: sheet.png, frames/
#   bash tools/lock-tanuki-proof.sh light /dev/shm/lock4/light
#   DWL=PATH: that dwl binary (a tree's: tools/kit-tree.sh), not the installed one
#   MEASURE=1 bash tools/lock-tanuki-proof.sh dark       → no recorder (it perturbs): frames.log (DWL_FRAMELOG,
#     tools/framestat.py) and cpu: gtklock's CPU ms over 5 s untouched and over the typing (r28 s79d)
set -eu
mood=$1
repo=$(cd "$(dirname "$0")/.." && pwd)
art=${2:-$repo/configs/home/.local/share/fedokawaii/$mood}
W=/dev/shm/r28/l3/$mood
rm -rf "$W"
mkdir -p "$W/run" "$W/home" "$W/art" "$W/bin" "$W/mod" "$W/frames"
chmod 700 "$W/run"
# (the pointer as start-dwl gives it: XCURSOR_THEME=default, the default theme a link to Sumi-MOOD; without it the
# kit's dwl draws wlroots' plain arrow, which is not the product — o42d)
mkdir -p "$W/home/.local/share/icons"
ln -s "/usr/share/icons/Sumi-$mood" "$W/home/.local/share/icons/default"

cp "$art"/lock-* "$W/art/"
# (the stylesheet kawa-lock gives it: the theme's, with the two pictures it names beside it)
cp "$repo/configs/home/.config/fedokawaii/themes/$mood/"{gtklock.css,stair-tl.png,stair-tr.png,stair-bl.png,stair-br.png} "$W/"

make -s -C "$repo/src/kawa-lockmod" O="$W/mod" CFLAGS="-O2 -pipe"
cat >"$W/mod/pam.c" <<'PAM_EOF'
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
/* (PAM's ABI as _pam_types.h and pam_appl.h give it: no pam-devel on this PC) */
enum { PAM_SUCCESS = 0, PAM_AUTH_ERR = 7, PAM_PROMPT_ECHO_OFF = 1 };
typedef struct pam_handle pam_handle_t;
struct pam_message { int msg_style; const char *msg; };
struct pam_response { char *resp; int resp_retcode; };
struct pam_conv { int (*conv)(int, const struct pam_message **, struct pam_response **, void *); void *appdata_ptr; };
static struct pam_conv c;
int pam_start(const char *s, const char *u, const struct pam_conv *conv, pam_handle_t **h) { (void)s, (void)u; c = *conv; *h = (pam_handle_t *)&c; return PAM_SUCCESS; }
int pam_authenticate(pam_handle_t *h, int f) {
	struct pam_message m = { PAM_PROMPT_ECHO_OFF, "word" }; const struct pam_message *mp = &m; struct pam_response *r = NULL;
	(void)h, (void)f;
	c.conv(1, &mp, &r, c.appdata_ptr);
	int ok = r && r->resp && !strcmp(r->resp, "rightword");
	usleep(ok ? 20000 : 300000);
	return ok ? PAM_SUCCESS : PAM_AUTH_ERR;
}
int pam_setcred(pam_handle_t *h, int f) { (void)h, (void)f; return PAM_SUCCESS; }
int pam_end(pam_handle_t *h, int s) { (void)h, (void)s; return PAM_SUCCESS; }
PAM_EOF
gcc -O1 -shared -fPIC -o "$W/mod/pam.so" "$W/mod/pam.c"
cat >"$W/mod/enter.c" <<'ENTER_EOF'
#include <gtk/gtk.h>
struct Window { GdkMonitor *monitor; GtkWidget *window, *overlay, *window_box, *body_revealer, *body_grid, *input_label, *input_field; };
const gchar module_name[] = "enter";
const guint module_major_version = 4, module_minor_version = 0;
static gboolean on_key(GtkWidget *w, GdkEventKey *ev, gpointer data) {
	GtkWidget *e = ((struct Window *)data)->input_field;
	(void)w;
	int n = gtk_entry_get_text_length(GTK_ENTRY(e));
	if (ev->keyval == GDK_KEY_Return && n) { gtk_widget_activate(e); return TRUE; }
	if (ev->keyval == GDK_KEY_BackSpace && n) { gtk_editable_delete_text(GTK_EDITABLE(e), n - 1, n); return TRUE; }
	return FALSE;
}
void on_window_create(void *g, struct Window *win) { (void)g; g_signal_connect(win->window, "key-press-event", G_CALLBACK(on_key), win); }
ENTER_EOF
# shellcheck disable=SC2046  # (pkg-config's flags split into words on purpose)
gcc -O1 -shared -fPIC -o "$W/mod/enter.so" "$W/mod/enter.c" $(pkg-config --cflags --libs gtk+-3.0)

# Caps Lock really locked (wtype's Caps_Lock never locks it): tools/vkbd.c, a keyboard of its own
wayland-scanner client-header "$repo/tools/protocols/virtual-keyboard-unstable-v1.xml" "$W/mod/vk-protocol.h"
wayland-scanner private-code "$repo/tools/protocols/virtual-keyboard-unstable-v1.xml" "$W/mod/vk-protocol.c"
# shellcheck disable=SC2046  # (pkg-config's flags split into words on purpose)
gcc -O1 -I"$W/mod" -o "$W/bin/vkbd" "$repo/tools/vkbd.c" "$W/mod/vk-protocol.c" $(pkg-config --cflags --libs wayland-client xkbcommon)

# (the 5 s dark: only asked for, nothing to answer it here)
printf '#!/bin/sh\nexit 0\n' >"$W/bin/kawa-lock"
chmod +x "$W/bin/kawa-lock"

cat >"$W/play.sh" <<'PLAY_EOF'
#!/bin/bash
W=$1 repo=$2 measure=$3 mood=$4
ms() { awk '{print ($14 + $15) * 1000 / '"$(getconf CLK_TCK)"'}' "/proc/$1/stat"; }
wlr-randr --output HEADLESS-1 --custom-mode 1920x1080@144Hz
mark() { echo "$1 $(date +%s.%N)" >>"$W/marks"; }
# (the desk under the lock: what the unroll uncovers, as the session's — not the bare compositor's black)
. "$repo/configs/home/.config/fedokawaii/themes/$mood/colors.sh"
swaybg -c "#$C_DESK" >/dev/null 2>&1 &
sleep 0.3
LD_PRELOAD=$W/mod/pam.so LANGUAGE=fk KAWA_LOCK_ART=$W/art gtklock -s "$W/gtklock.css" -x "$repo/configs/home/.config/fedokawaii/lock.ui" \
  -m "$W/mod/kawa-lockmod" -m "$W/mod/enter.so" >"$W/gtklock.log" 2>&1 &
g=$!
sleep 1.5
if [[ -n $measure ]]; then
  a=$(ms "$g"); sleep 5; b=$(ms "$g"); echo "idle5s_ms $((${b%.*} - ${a%.*}))" >"$W/cpu"
else
wf-recorder -y -o HEADLESS-1 -c libx264rgb -p crf=0 -p preset=ultrafast -f "$W/rec.mkv" >"$W/rec.log" 2>&1 &
r=$!
mark rec
fi
sleep 3
a=$(ms "$g")
{ sleep 1; echo "L 2"; sleep 1; echo "L 0"; sleep .3; } | vkbd; sleep .5
mark type
wtype -s 1000 -d 160 -- "abcdef"; sleep .6
wtype -k BackSpace; sleep .3; wtype -k BackSpace; sleep .5
wtype -d 110 -- "gh"; sleep .3
mark wrong
wtype -k Return; sleep 2
wtype -d 160 -- "rightword"; sleep .4
b=$(ms "$g"); echo "typing_ms $((${b%.*} - ${a%.*}))" >>"$W/cpu"
mark right
wtype -k Return
wait "$g"; echo "gtklock rc $?" >"$W/rc"
sleep 1   # (the unlock's roll-up, nagare 600 ms (§11), whole in the log and the recording)
[[ -n $measure ]] || { kill -INT "$r"; wait "$r"; }
PLAY_EOF

set +e
env -i HOME="$W/home" USER="$USER" LOGNAME="$USER" PATH="$W/bin:/usr/local/bin:/usr/bin" XDG_RUNTIME_DIR="$W/run" XCURSOR_THEME=default XCURSOR_SIZE=24 \
  DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent WLR_BACKENDS=headless WLR_RENDERER=gles2 WLR_LIBINPUT_NO_DEVICES=1 \
  WLR_HEADLESS_OUTPUTS=1 WLR_RENDER_DRM_DEVICE=/dev/dri/renderD128 XDG_CONFIG_HOME="$W/home/.config" \
  ${MEASURE:+DWL_FRAMELOG=$W/frames.log} timeout -k 3 60 "${DWL:-dwl}" -s "bash $W/play.sh $W $repo '${MEASURE:-}' $mood; touch $W/done" >"$W/dwl.log" 2>&1 &
d=$!
until [[ -e $W/done ]] || ! kill -0 "$d" 2>/dev/null; do sleep .2; done
kill "$d" 2>/dev/null
wait "$d"
set -e
cat "$W/rc"
[[ -z ${MEASURE:-} ]] || { cat "$W/cpu"; python3 -B "$repo/tools/framestat.py" "$W/frames.log" --hz 144; exit; }
ffmpeg -nostdin -loglevel error -i "$W/rec.mkv" -fps_mode passthrough "$W/frames/%05d.png"
ffprobe -loglevel error -select_streams v -show_entries packet=pts_time -of csv=p=0 "$W/rec.mkv" | tr -d , >"$W/times.txt"
python3 -B - "$W" <<'SHEET_EOF'
import sys, glob
from PIL import Image
W = sys.argv[1]
fr = sorted(glob.glob(f"{W}/frames/*.png"))
pick = [fr[int(i * (len(fr) - 1) / 5)] for i in range(6)]
sheet = Image.new("RGB", (960 * 3, 540 * 2))
for i, f in enumerate(pick):
    sheet.paste(Image.open(f).convert("RGB").resize((960, 540), Image.NEAREST), (960 * (i % 3), 540 * (i // 3)))
sheet.save(f"{W}/sheet.png")
print(len(fr), "frames, sheet", f"{W}/sheet.png")
SHEET_EOF
# the four states (O30), by the marks and by what the frames show: rest a little before the first key, typed just
# before the wrong Return; the wrong try the frame after it whose middle band sits furthest from the typed one's
# place (the shake: 6 px right first); the unroll the frame after the right Return whose rod (a full-width row of
# one colour, neither the lock's ground nor the desk's) is nearest the middle
python3 -B - "$W" <<'STATES_EOF'
import sys, os
from PIL import Image, ImageChops
W = sys.argv[1]
marks = dict((k, float(v)) for k, v in (l.split() for l in open(f"{W}/marks")))
ts = [float(t) for t in open(f"{W}/times.txt").read().split()]
fr = sorted(os.listdir(f"{W}/frames"))
at = [marks["rec"] + t for t in ts[:len(fr)]]
def img(i):
    return Image.open(f"{W}/frames/{fr[i]}").convert("RGB")
def last_before(t):
    return max([i for i, a in enumerate(at) if a <= t] or [0])
os.makedirs(f"{W}/states", exist_ok=True)
rest, typed = last_before(marks["type"] - 0.3), last_before(marks["wrong"] - 0.05)
img(rest).save(f"{W}/states/lock.png"); T = img(typed); T.save(f"{W}/states/lock-typed.png")
band = (480, 380, 1440, 700)
tb = T.crop(band).convert("L")
def shift(im):
    b = im.crop(band).convert("L")
    return min(range(-8, 9), key=lambda dx: sum(ImageChops.difference(b.crop((8 + dx, 0, b.width - 8 + dx, b.height)), tb.crop((8, 0, tb.width - 8, tb.height))).getdata()))
wrong = [i for i, a in enumerate(at) if marks["wrong"] < a < marks["wrong"] + 1.2]
best = max(wrong, key=lambda i: abs(shift(img(i))))
img(best).save(f"{W}/states/lock-wrong.png")
g0, g1 = img(rest).getpixel((4, 1076)), img(len(fr) - 1).getpixel((4, 4))
def rod(im):
    ys = [y for y in range(im.height) if len({im.getpixel((x, y)) for x in (40, 500, 960, 1400, 1880)}) == 1 and im.getpixel((960, y)) not in (g0, g1)]
    return sorted(ys)[len(ys) // 2] if ys else None
after = [(i, rod(img(i))) for i, a in enumerate(at) if a > marks["right"]]
after = [(i, y) for i, y in after if y is not None]
u = min(after, key=lambda p: abs(p[1] - 540)) if after else None
if u:
    img(u[0]).save(f"{W}/states/lock-unroll.png")
print("states: rest", rest, "typed", typed, "wrong", best, "dx", shift(img(best)), "unroll", u)
STATES_EOF
