#!/usr/bin/env bash
# tools/stress-lock.sh [N] [MOOD] — S115.6's lock cycles: N (default 200) real gtklock runs one after the other in one
# headless dwl (the lock-tanuki-proof's fence: own runtime dir and home, PAM stand-in with fake words, nothing of the
# session). Each cycle: lock, one wrong try, the right word, the unlock. After all: dwl alive, every gtklock rc 0,
# no gtklock left, no core dump, dwl's memory not growing by more than 20 MB from cycle 10 to the last.
# Heavy: start it through systemd-run --user -p Nice=10 -p MemoryMax=4G. Exit 0 usable, 1 not. Summary: /var/tmp/kawa-stress/lock/summary.txt
set -eu
n=${1:-200}; mood=${2:-dark}
repo=$(cd "$(dirname "$0")/.." && pwd)
W=/dev/shm/kawa-stress-lock
OUT=/var/tmp/kawa-stress/lock
rm -rf "$W" "$OUT"
mkdir -p "$W/run" "$W/home" "$W/art" "$W/bin" "$W/mod" "$OUT"
chmod 700 "$W/run"
art=$repo/configs/home/.local/share/fedokawaii/$mood
since=$(date +%s)
cp "$art"/lock-* "$W/art/"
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
printf '#!/bin/sh\nexit 0\n' >"$W/bin/kawa-lock"
chmod +x "$W/bin/kawa-lock"

cat >"$W/play.sh" <<'PLAY_EOF'
#!/bin/bash
W=$1 repo=$2 mood=$3 N=$4
wlr-randr --output HEADLESS-1 --custom-mode 1920x1080@144Hz
. "$repo/configs/home/.config/fedokawaii/themes/$mood/colors.sh"
swaybg -c "#$C_DESK" >/dev/null 2>&1 &
sleep 0.3
: >"$W/rcs"; : >"$W/rss"
for ((i = 1; i <= N; i++)); do
  LD_PRELOAD=$W/mod/pam.so LANGUAGE=fk KAWA_LOCK_ART=$W/art gtklock -s "$W/gtklock.css" -x "$repo/configs/home/.config/fedokawaii/lock.ui" \
    -m "$W/mod/kawa-lockmod" -m "$W/mod/enter.so" >>"$W/gtklock.log" 2>&1 &
  g=$!
  sleep 1.2
  wtype -s 400 -d 20 -- "xy"; sleep .1; wtype -k Return; sleep .8
  rss=$(awk '/VmRSS/{print $2}' /proc/$(pgrep -x dwl | head -1)/status 2>/dev/null || echo 0)
  wtype -d 20 -- "rightword"; sleep .1
  wtype -k Return
  for ((t = 0; t < 100; t++)); do kill -0 "$g" 2>/dev/null || break; sleep .1; done
  wait "$g"; echo "$?" >>"$W/rcs"
  echo "$i $rss" >>"$W/rss"
  pgrep -x dwl >/dev/null || { echo "dwl gone at cycle $i" >>"$W/say"; break; }
done
PLAY_EOF

set +e
env -i HOME="$W/home" USER="$USER" LOGNAME="$USER" PATH="$W/bin:/usr/local/bin:/usr/bin" XDG_RUNTIME_DIR="$W/run" \
  DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent WLR_BACKENDS=headless WLR_RENDERER=gles2 WLR_LIBINPUT_NO_DEVICES=1 \
  WLR_HEADLESS_OUTPUTS=1 WLR_RENDER_DRM_DEVICE=/dev/dri/renderD128 XDG_CONFIG_HOME="$W/home/.config" \
  timeout -k 3 $((n * 14 + 60)) dwl -s "bash $W/play.sh $W $repo $mood $n; touch $W/done" >"$W/dwl.log" 2>&1 &
d=$!
until [[ -e $W/done ]] || ! kill -0 "$d" 2>/dev/null; do sleep .5; done
alive=0; kill -0 "$d" 2>/dev/null && alive=1
kill "$d" 2>/dev/null; wait "$d"
set -e
bad=()
((alive)) || bad+=("dwl not alive at the end")
[[ -e $W/say ]] && bad+=("$(cat "$W/say")")
ran=$(wc -l <"$W/rcs"); fail=$(grep -vc '^0$' "$W/rcs" || true)
((ran == n)) || bad+=("$ran of $n cycles ran")
((fail == 0)) || bad+=("$fail gtklock exits not 0")
pgrep -x gtklock >/dev/null && bad+=("a gtklock left")
cores=$(coredumpctl --no-pager --no-legend list --since="@$since" 2>/dev/null | grep -cE 'dwl|gtklock|kawa' || true)
((cores == 0)) || bad+=("$cores core dump(s)")
r10=$(awk '$1==10{print $2}' "$W/rss"); rl=$(awk 'END{print $2}' "$W/rss")
grow=$(( (${rl:-0} - ${r10:-0}) / 1024 ))
echo "dwl rss kB at cycle 10 ${r10:-?}, last ${rl:-?}: $grow MB" >"$OUT/summary.txt"
((grow <= 20)) || bad+=("dwl grew $grow MB over the cycles")
{ echo "cycles $ran of $n, gtklock exits not 0: $fail"; if ((${#bad[@]})); then printf 'PROBLEM: %s\n' "${bad[@]}"; else echo "0 problems"; fi; } >>"$OUT/summary.txt"
cat "$OUT/summary.txt"; rm -rf "$W"
((${#bad[@]} == 0))
