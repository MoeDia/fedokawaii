#!/usr/bin/env bash
# tools/lock-tanuki-proof.sh MOOD [DIR] — the lock (LK-2) in the real gtklock and the real module, in a headless
# dwl fenced off the session (own runtime dir and home, no D-Bus, its own Wayland): types, deletes, a wrong try, the
# right one. Test-only and nowhere in the install: a PAM stand-in (fake words, no real password is ever near it) and
# a second module for Enter and BackSpace (wtype's never reach GTK 3's key bindings). DIR: a whole art folder
# (build-lk2.py's), the shipped configs/home/.local/share/fedokawaii/MOOD when left out. Its frames: sheet.png
# (6 moments) to look at. (The old samurai's map mode and its frame matcher went with the old lock: r28 sa31b2c.)
#   bash tools/lock-tanuki-proof.sh dark                 → /dev/shm/r28/l3/dark/: sheet.png, frames/
#   bash tools/lock-tanuki-proof.sh light /dev/shm/lk2/light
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

cp "$art"/lock-* "$W/art/"
: >"$W/gtklock.css"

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
W=$1 repo=$2 measure=$3
ms() { awk '{print ($14 + $15) * 1000 / '"$(getconf CLK_TCK)"'}' "/proc/$1/stat"; }
wlr-randr --output HEADLESS-1 --custom-mode 1920x1080@144Hz
LD_PRELOAD=$W/mod/pam.so LANGUAGE=fk KAWA_LOCK_ART=$W/art gtklock -s "$W/gtklock.css" -x "$repo/configs/home/.config/fedokawaii/lock.ui" \
  -m "$W/mod/kawa-lockmod" -m "$W/mod/enter.so" >"$W/gtklock.log" 2>&1 &
g=$!
sleep 1.5
if [[ -n $measure ]]; then
  a=$(ms "$g"); sleep 5; b=$(ms "$g"); echo "idle5s_ms $((${b%.*} - ${a%.*}))" >"$W/cpu"
else
wf-recorder -y -o HEADLESS-1 -c libx264rgb -p crf=0 -p preset=ultrafast -f "$W/rec.mkv" >"$W/rec.log" 2>&1 &
r=$!
fi
sleep 3
a=$(ms "$g")
{ sleep 1; echo "L 2"; sleep 1; echo "L 0"; sleep .3; } | vkbd; sleep .5
wtype -s 1000 -d 160 -- "abcdef"; sleep .6
wtype -k BackSpace; sleep .3; wtype -k BackSpace; sleep .5
wtype -d 110 -- "gh"; sleep .3
wtype -k Return; sleep 2
wtype -d 160 -- "rightword"; sleep .4
b=$(ms "$g"); echo "typing_ms $((${b%.*} - ${a%.*}))" >>"$W/cpu"
wtype -k Return
wait "$g"; echo "gtklock rc $?" >"$W/rc"
sleep .5
[[ -n $measure ]] || { kill -INT "$r"; wait "$r"; }
PLAY_EOF

set +e
env -i HOME="$W/home" USER="$USER" LOGNAME="$USER" PATH="$W/bin:/usr/local/bin:/usr/bin" XDG_RUNTIME_DIR="$W/run" \
  DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent WLR_BACKENDS=headless WLR_RENDERER=gles2 WLR_LIBINPUT_NO_DEVICES=1 \
  WLR_HEADLESS_OUTPUTS=1 WLR_RENDER_DRM_DEVICE=/dev/dri/renderD128 XDG_CONFIG_HOME="$W/home/.config" \
  ${MEASURE:+DWL_FRAMELOG=$W/frames.log} timeout -k 3 60 dwl -s "bash $W/play.sh $W $repo ${MEASURE:-''}; touch $W/done" >"$W/dwl.log" 2>&1 &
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
# his line (lock-says.png) in each frame, as runs: which line, from which frame (the scene 4x at 0, 0)
import numpy as np
txt = open(f"{W}/art/lock-scene.txt").read().split("\n")
says = [list(map(int, l.split()[1:6])) for l in txt if l.startswith("says ")]
if says:
    x, y, w, h, n = says[0]
    st = np.asarray(Image.open(f"{W}/art/lock-says.png").convert("RGB"))
    lines = [st[:, i * w:(i + 1) * w].repeat(4, 0).repeat(4, 1) for i in range(n)]
    runs = []
    for i, f in enumerate(fr):
        a = np.asarray(Image.open(f).convert("RGB"))[4 * y:4 * (y + h), 4 * x:4 * (x + w)]
        k = next((j for j, m in enumerate(lines) if (a == m).all()), "?")
        if not runs or runs[-1][0] != k:
            runs.append([k, i])
    open(f"{W}/says.txt", "w").write("".join(f"line {k} from frame {i}\n" for k, i in runs))
    print("says:", " ".join(f"{k}@{i}" for k, i in runs))
SHEET_EOF
