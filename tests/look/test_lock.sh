#!/usr/bin/env bash
# tests/look/test_lock.sh — kawa-lock (Super+Escape, before sleep, the power menu), its keeper
# (gtklock started again should it ever stop without the password, the desktop locked
# meanwhile) and the idle chain autostart.sh sets up: the screensaver and the lock at 15 min, the screens off at 30, nothing
# else. gtklock is a stand-in that keeps its arguments and environment, runs its
# --lock-command (the moment a real one has locked every screen) and runs on as the lock does:
# until "$TMP/unlock" is there (the password) or SIGTERM (gtklock's own way out), both a clean
# exit; SIGKILL stands for a crash. The journal lines are logger's (a stand-in).
. "$(dirname "$0")/../lib/harness.sh"
. "$(dirname "$0")/lib.sh"
need python3 flock setsid

# the stand-in gtklock's body (sh): its environment and inherited locks noted, the lock taken,
# then running until unlocked (BODY_PRE runs first: a gate, a crash at start…)
FAKE_LOCK='echo "LANGUAGE=$LANGUAGE KAWA_LOCK_ART=$KAWA_LOCK_ART" >>"$FAKE_TMP/gtklock.env"
[ -e /proc/$$/fd/9 ] && echo "busy lock held" >>"$FAKE_TMP/fd9"
[ -e /proc/$$/fd/8 ] && echo "keeper lock held" >>"$FAKE_TMP/fd8"
trap "exit 0" TERM
echo "gtklock $$" >>"$FAKE_PROCS"
while [ $# -gt 0 ]; do [ "$1" = --lock-command ] && sh -c "$2"; shift; done
while [ ! -e "$FAKE_TMP/unlock" ]; do [ -d "$FAKE_TMP" ] || exit 1; /bin/sleep 0.05; done
exit 0'
setup() {
  look
  config .config/fedokawaii/lock.ui .local/share/fedokawaii/dark .local/share/fedokawaii/light
  SHARE=$HOME/.local/share/fedokawaii CSS=$HOME/.config/fedokawaii/themes/dark/gtklock.css
  UI=$HOME/.config/fedokawaii/lock.ui
  argv gtklock "$FAKE_LOCK"
  argv wlopm
  stub logger; stub pw-play
  stub kawa-sun 'cat "$FAKE_TMP/mood" 2>/dev/null || echo dark'   # (the clock\'s mood: a note of it)
  stub kawa-rgb; stub kawa-display
  MOD=$HOME/.local/lib/fedokawaii/kawa-lockmod.so   # (theme.sh builds it: src/kawa-lockmod)
  mkdir -p "${MOD%/*}"; : >"$MOD"
  # pkill -xu UID gtklock: this sandbox's stand-ins only (SIGTERM, as the real one sends)
  stub pkill 'while read -r n p; do [ "$n" = gtklock ] && kill "$p" 2>/dev/null; done <"$FAKE_PROCS"'
  daemon dwl >/dev/null                             # the desktop runs
  # shellcheck source=/dev/null
  . "$HOME/.config/fedokawaii/icons.sh"
}
locks() { grep -c '^gtklock' "$CALLS"; }              # (counted safely when two run at once)
waitfor() { local i; for i in {1..50}; do eval "$1" && return 0; /bin/sleep 0.1; done; return 1; }
lastlock() { awk '$1 == "gtklock" { p = $2 } END { print p }' "$FAKE_PROCS"; }   # the newest gtklock's pid
keeping() { ! flock -n "$XDG_RUNTIME_DIR/kawa-lock.held" true; }                 # the keeper runs
said() { grep -E "^logger -t kawa-lock -- $1" "$CALLS"; }
unlock() { : >"$TMP/unlock"; waitfor '! keeping'; rm -f "$TMP/unlock"; }       # the password

# ── a lock ───────────────────────────────────────────────────────────────────
setup
case_ "Super+Escape: gtklock with the theme's stylesheet, the layout and the module, which finds the mood's scene; the desktop's words"
rc 0 kawa-lock
eq "$(locks)" 1
args_eq gtklock 1 -s "$CSS" -x "$UI" -m "$MOD" --lock-command "kawa-lock --up"
eq "$(cat "$TMP/gtklock.env")" "LANGUAGE=fk KAWA_LOCK_ART=$SHARE/dark" "LANGUAGE=fk (gtklock's words, seen without the module), the dark scene"
[[ ! -e $TMP/fd9 ]] && _ok || _no "gtklock keeps kawa-lock's lock: every later call would wait"
[[ ! -e $TMP/fd8 ]] && _ok || _no "gtklock keeps its keeper's lock: the desktop would look locked after the password"
case_ "… it runs under its keeper, and the journal says the lock is up"
keeping && _ok || _no "no keeper holds the lock"
[[ -e $XDG_RUNTIME_DIR/kawa-lock.locked ]] && _ok || _no "not marked locked"
called '^logger -t kawa-lock -- lock up$'
called '^kawa-rgb lock$'
not_called '^kawa-rgb unlock$'
case_ "the password: gtklock ends well, the keeper with it — unlocked, said so, the lights back, and the next press locks anew"
unlock
called '^logger -t kawa-lock -- unlocked$'
called '^kawa-rgb unlock$'
sleep 0.3; called "^pw-play $XDG_RUNTIME_DIR/kawa-unlock.wav$"   # (the chime: 0.2 s, 8 bit, 8 kHz)
[[ $(python3 -I -c 'import wave,sys;w=wave.open(sys.argv[1]);print(w.getnframes(),w.getframerate(),w.getsampwidth())' "$XDG_RUNTIME_DIR/kawa-unlock.wav") == '1600 8000 1' ]] && _ok || _no "the unlock chime is not a 0.2 s 8-bit WAV"
[[ ! -e $XDG_RUNTIME_DIR/kawa-lock.locked ]] && _ok || _no "still marked locked after the password"
rc 0 kawa-lock; eq "$(locks)" 2 "a new lock"; unlock

case_ "the layout: every id gtklock reads present, none of its own words or keys shown — the scene is the module's"
for f in "$SHARE"/{dark,light}/lock-{scene.png,scene.txt,typed.png}; do [[ -s $f ]] && _ok || _no "missing $f"; done
for id in window-box info-box time-box clock-label date-label body-revealer body-grid input-label input-field \
          message-revealer message-scrolled-window message-box unlock-button error-label warning-label; do
  grep -q "id=\"$id\"" "$UI" && _ok || _no "the layout has no $id"
done
python3 -c 'import sys, xml.dom.minidom as m; m.parse(sys.argv[1])' "$UI" && _ok || _no "the layout is not well-formed XML"
grep -q '<property name="invisible-char">◆</property>' "$UI" && _ok || _no "the box's dots are not ◆ (GtkBuilder reads a gunichar as the character itself)"
python3 -I -c '
import sys, xml.etree.ElementTree as E
r = E.parse(sys.argv[1]).getroot()
def hidden(o): return any(p.get("name") == "no-show-all" and p.text == "1" for p in o.findall("property"))
for i in ("info-box", "input-label", "message-revealer", "unlock-button"):
    o = r.find(f".//object[@id=\"{i}\"]")
    print(i, "hidden" if o is not None and hidden(o) else "SHOWN")' "$UI" >"$TMP/shown"
eq "$(cat "$TMP/shown")" "info-box hidden
input-label hidden
message-revealer hidden
unlock-button hidden" "no time, date, hint or button of gtklock's"

case_ "the light mood (the clock says day, whatever the desktop's theme): its own stylesheet and scene"
setup
echo light >"$TMP/mood"
ln -sfn themes/dark "$HOME/.config/fedokawaii/current"
kawa-lock --now
eq "$(cat "$TMP/gtklock.env")" "LANGUAGE=fk KAWA_LOCK_ART=$SHARE/light"
args_eq gtklock 1 -s "$HOME/.config/fedokawaii/themes/light/gtklock.css" -x "$UI" -m "$MOD" --lock-command "kawa-lock --up"

case_ "already locked (a second press, idle while locked): nothing more"
setup
kawa-lock --now
rc 0 kawa-lock; rc 0 kawa-lock --now
eq "$(locks)" 1

case_ "two at once (a double press while the first is still starting): one lock"
setup
argv gtklock "$(wait_gate gtklock)
$FAKE_LOCK"
gate gtklock
kawa-lock & a=$!
at_gate gtklock || _no "the first never started gtklock"
kawa-lock & b=$!
/bin/sleep 0.3
eq "$(locks)" 1 "the second waits for the first"
open_gate gtklock
wait "$a"; ra=$?; wait "$b"; rb=$?
eq "$ra$rb" 00
eq "$(locks)" 1 "one gtklock"

case_ "a held key (20 presses in a row): one lock"
setup
for _ in {1..20}; do kawa-lock --now; done
eq "$(locks)" 1

# ── the keeper: the lock holds whatever happens to gtklock ──────────────────────
case_ "gtklock crashing while locked (a screen gone as the machine slept): started again at once, the desktop locked all along"
setup
kawa-lock; first=$(lastlock)
kill -KILL "$first"
waitfor '(( $(locks) == 2 ))' || _no "gtklock was not started again"
waitfor 'said "lock up" | sed -n 2p | grep -q .' || _no "the second gtklock did not lock"
keeping && _ok || _no "the keeper is gone: the desktop would sit locked with no lock screen"
[[ -e $XDG_RUNTIME_DIR/kawa-lock.locked ]] && _ok || _no "no longer marked locked"
called '^logger -t kawa-lock -- locker exited rc=137 — the desktop stays locked: started again$'
case_ "… a press meanwhile finds it locked (no second lock), and the password still ends it"
rc 0 kawa-lock; eq "$(locks)" 2
unlock; called '^logger -t kawa-lock -- unlocked$'
case_ "gtklock crashing again and again: started again each time, never faster than once a second"
setup
argv gtklock 'echo "gtklock $$" >>"$FAKE_PROCS"
while [ $# -gt 0 ]; do [ "$1" = --lock-command ] && sh -c "$2"; shift; done
n=$(cat "$FAKE_TMP/n" 2>/dev/null || echo 0); echo $((n + 1)) >"$FAKE_TMP/n"
[ "$n" -lt 3 ] && kill -KILL $$
while [ ! -e "$FAKE_TMP/unlock" ]; do [ -d "$FAKE_TMP" ] || exit 1; /bin/sleep 0.05; done'
start=$SECONDS; rc 0 kawa-lock
for _ in {1..150}; do (( $(locks) >= 4 )) && break; /bin/sleep 0.1; done   # (three pauses of a second: up to 15 s on a busy machine)
(( $(locks) >= 4 )) || _no "not started again each time: $(locks)"
/bin/sleep 0.5; eq "$(locks)" 4 "four starts: the crash, two more, the one that holds"
has "$(grep '^gtklock' "$CALLS" | sed -n 3p)" " -m " "the third start still with the module"
lacks "$(grep '^gtklock' "$CALLS" | sed -n 4p)" " -m " "after three quick stops: the plain lock, without the module"
called '^logger -t kawa-lock -- three quick stops: started without its module'
keeping && _ok || _no "the keeper gave up"
((SECONDS - start >= 2)) && _ok || _no "restarted in a busy loop"
unlock
case_ "gtklock gone because the desktop has ended (dwl gone): the keeper ends too, nothing started again"
setup
kawa-lock; pid=$(awk '$1 == "dwl" { print $2 }' "$FAKE_PROCS"); kill "$pid"
kill -KILL "$(lastlock)"
waitfor '! keeping' || _no "the keeper outlived the desktop"
eq "$(locks)" 1
called '^logger -t kawa-lock -- locker exited rc=137 — the desktop has ended$'
called '^kawa-rgb unlock$'

case_ "the machine wakes (swayidle's after-resume): the screens lit, the journal says whether it is locked"
setup
rc 0 kawa-lock --resumed; called '^logger -t kawa-lock -- resumed — not locked$'
args_eq wlopm 1 --on '*'; eq "$(cat "$XDG_RUNTIME_DIR/kawa-screens")" resumed "the lock screen's note: lit as the machine woke"
kawa-lock --now; reset_calls
rc 0 kawa-lock --resumed; called '^logger -t kawa-lock -- resumed — locked$'
eq "$(locks)" 0 "it only looks: it never locks"

# ── the screens: dark before a sleep's lock, and the note the lock screen's wake guard reads ──
case_ "--now (before every sleep): the screens go dark first, then the lock comes up on them — no lock shows before the sleep"
setup
rc 0 kawa-lock --now
eq "$(grep -E '^(wlopm|gtklock)' "$CALLS" | cut -d' ' -f1-2 | tr '\n' '|')" "wlopm --off|gtklock -s|" "dark, then locked"
eq "$(cat "$XDG_RUNTIME_DIR/kawa-screens")" off "the note says dark (the lock screen only wakes at a key)"
called '^logger -t kawa-lock -- screens off$'
case_ "… a plain lock (Super+Escape) stays in sight: the screens untouched"
setup; rc 0 kawa-lock; not_called '^wlopm'
case_ "--screens off|on: wlopm, and the note written before they go dark and after they are lit"
setup
argv wlopm 'echo "note: $(cat "$XDG_RUNTIME_DIR/kawa-screens" 2>/dev/null)" >>"$FAKE_TMP/notes"'
rc 0 kawa-lock --screens off; rc 0 kawa-lock --screens on
args_eq wlopm 1 --off '*'; args_eq wlopm 2 --on '*'
eq "$(tr '\n' '|' <"$TMP/notes")" "note: off|note: off|" "off before the dark; on only once lit"
eq "$(cat "$XDG_RUNTIME_DIR/kawa-screens")" on
waitfor 'grep -q "^kawa-display --monitor$" "$CALLS"' && _ok || _no "lit: the monitor's menu not looked at"
rc 2 kawa-lock --screens; rc 2 kawa-lock --screens dim
case_ "--screens on when wlopm fails: the note stays dark, written anew (the lock's next input tries again) and it says so"
setup
echo off >"$XDG_RUNTIME_DIR/kawa-screens"; touch -d '1 hour ago' "$XDG_RUNTIME_DIR/kawa-screens"
argv wlopm 'exit 1'
rc 1 kawa-lock --screens on
eq "$(cat "$XDG_RUNTIME_DIR/kawa-screens")" off
eq "$(( $(date +%s) - $(stat -c %Y "$XDG_RUNTIME_DIR/kawa-screens") < 60 ))" 1 "a new time on the note: the module answers it again"
rm "$XDG_RUNTIME_DIR/kawa-screens"; rc 1 kawa-lock --screens on
eq "$(ls "$XDG_RUNTIME_DIR/kawa-screens" 2>/dev/null)" "" "no note made where none was"
called '^logger -t kawa-lock -- screens on failed \(wlopm: .*\)$'
case_ "the module (the scene, the wake guard) missing: it still locks, and says what to repair"
setup; rm "$MOD"
rc 0 kawa-lock; eq "$(locks)" 1
called "notify-send -a desktop -u critical -- .*lock screen .*kawa-lockmod.so.*fedokawaii repair"
case_ "autostart clears the note at login (a session that ended in the dark leaves none behind)"
grep -q '"$XDG_RUNTIME_DIR/kawa-screens"' "$REPO/configs/home/.config/dwl/autostart.sh" && _ok || _no "kawa-screens is not cleared at login"

# ── kawa-lockmod: the wake guard and the keys (built here with GTK 3's headers, if present) ──
case_ "the screens (kawa-lockmod): dark after 5 s untouched, never under the screensaver; any input lights them — the key only wakes when they were dark over 2 s, or in the 2 s after a sleep"
if command -v cc >/dev/null && pkg-config --exists gtk+-3.0 2>/dev/null; then
  cat >"$TMP/guard.c" <<'EOF'
#include "kawa-lockmod.c"
#include <stdio.h>
#include <utime.h>
static void say(const char *s, long ago_s) {
	FILE *f = fopen(screens, "w"); fputs(s, f); fclose(f);
	struct utimbuf t = { time(NULL) - ago_s, time(NULL) - ago_s }; utime(screens, &t);
}
static int asked(void) {   /* what kawa-lock --screens was asked since the last look (on 1 · off 2) */
	usleep(300000);
	FILE *f = fopen(getenv("CALLS_AT"), "r"); char l[64]; int r = 0;
	if (f) { while (fgets(l, sizeof l, f)) r |= strstr(l, " on") ? 1 : strstr(l, " off") ? 2 : 0; fclose(f); }
	remove(getenv("CALLS_AT"));
	return r;
}
int main(void) {
	int w, q;
#define LOOK(label) (w = waking(), q = asked(), printf(label " %d %d", w, q))
	on_activation(NULL, 0);
	LOOK("none"); printf("|");
	say("off\n", 3600); LOOK("dark long"); LOOK(", again"); printf("|");
	say("off\n", 0); LOOK("just dark"); printf("|");
	say("on\n", 0); LOOK("lit"); printf("|");
	say("resumed\n", 0); w = waking(); printf("resumed %d|", w);
	say("resumed\n", 3); w = waking(); printf("resumed 3 s ago %d|", w);
	say("on\n", 10); touched_at -= 6 * G_USEC_PER_SEC; idle_tick(NULL); printf("idle 6 s %d|", asked());
	say("on\n", 10); idle_tick(NULL); printf("just reset %d|", asked());
	int lk = open(saver, O_CREAT | O_RDWR, 0600); flock(lk, LOCK_EX);
	touched_at -= 9 * G_USEC_PER_SEC; idle_tick(NULL); printf("under the saver %d|", asked());
	close(lk); idle_tick(NULL); printf("the saver gone %d|", asked());
	say("off\n", 0); touched_at -= 9 * G_USEC_PER_SEC; idle_tick(NULL); printf("dark already %d|", asked());
	return 0;
}
EOF
  mkdir -p "$TMP/bin-kl"; printf '#!/bin/sh\necho "kawa-lock $*" >>"$CALLS_AT"\n' >"$TMP/bin-kl/kawa-lock"
  chmod +x "$TMP/bin-kl/kawa-lock"
  # (the module's own source, with GTK's headers: its rules run, no display needed)
  # shellcheck disable=SC2046  # (pkg-config's words)
  if cc -std=gnu11 -I"$REPO/src/kawa-lockmod" $(pkg-config --cflags gtk+-3.0) -o "$TMP/guard" "$TMP/guard.c" $(pkg-config --libs gtk+-3.0) 2>"$TMP/cc.log"; then
    eq "$(XDG_RUNTIME_DIR=$TMP CALLS_AT=$TMP/kl.calls PATH="$TMP/bin-kl:$PATH" "$TMP/guard")" \
      "none 0 0|dark long 1 1, again 0 0|just dark 0 1|lit 0 0|resumed 1|resumed 3 s ago 0|idle 6 s 2|just reset 0|under the saver 0|the saver gone 0|dark already 0|"
  else _no "kawa-lockmod.c does not build: $(head -n 3 "$TMP/cc.log")"; fi
else echo "  (no cc or GTK 3 headers here: the rules' run skipped)"; fi
case_ "markscale (a scene drawn pixel for pixel): a mark's every pixel M times the size, round the same point"
if command -v cc >/dev/null && pkg-config --exists gtk+-3.0 2>/dev/null; then
  cat >"$TMP/marks.c" <<'EOF'
#include "kawa-lockmod.c"
#include <stdio.h>
static void row(cairo_surface_t *s, int y) {   /* x 10 to 22 of row y: arms, core, corner or nothing */
	cairo_surface_flush(s);
	unsigned char *d = cairo_image_surface_get_data(s);
	for (int x = 10; x <= 22; x++) {
		unsigned p = *(unsigned *)(d + y * cairo_image_surface_get_stride(s) + 4 * x) & 0xffffff;
		putchar(p == 0xff0000 ? 'a' : p == 0x00ff00 ? 'c' : p == 0x0000ff ? 'k' : '.');
	}
	putchar('|');
}
int main(void) {
	static const ink arms = { 1, 0, 0 }, core = { 0, 1, 0 }, corner = { 0, 0, 1 };
	for (S.ms = 1; S.ms <= 3; S.ms += 2) {
		cairo_surface_t *s = cairo_image_surface_create(CAIRO_FORMAT_RGB24, 32, 32);
		cairo_t *cr = cairo_create(s);
		mark(cr, 16, 16, &arms, &core, &corner);
		cairo_destroy(cr);
		row(s, 16 - S.ms);
		row(s, 16);
		cairo_surface_destroy(s);
	}
	return 0;
}
EOF
  # shellcheck disable=SC2046  # (pkg-config's words)
  if cc -std=gnu11 -I"$REPO/src/kawa-lockmod" $(pkg-config --cflags gtk+-3.0) -o "$TMP/marks" "$TMP/marks.c" $(pkg-config --libs gtk+-3.0) 2>"$TMP/cc.log"; then
    eq "$("$TMP/marks")" ".....kak.....|.....aca.....|..kkkaaakkk..|..aaacccaaa..|"
  else _no "kawa-lockmod.c does not build: $(head -n 3 "$TMP/cc.log")"; fi
else echo "  (no cc or GTK 3 headers here: the rules' run skipped)"; fi
case_ "a scene's ink (hexink): six hex digits or no ink — never \"ff\", \"0x12ab\", \"12zz56\" read as some other colour (s60f7)"
if command -v cc >/dev/null && pkg-config --exists gtk+-3.0 2>/dev/null; then
  cat >"$TMP/ink.c" <<'EOF'
#include "kawa-lockmod.c"
#include <stdio.h>
int main(int argc, char **argv) {
	for (int i = 1; i < argc; i++) {
		ink c = { -1, -1, -1 };
		gboolean ok = hexink(argv[i], &c);
		printf("%s=", argv[i]);
		if (ok) printf("%02x%02x%02x ", (int)(c.r * 255 + .5), (int)(c.g * 255 + .5), (int)(c.b * 255 + .5));
		else printf("no ");
	}
	return 0;
}
EOF
  # shellcheck disable=SC2046  # (pkg-config's words)
  if cc -std=gnu11 -I"$REPO/src/kawa-lockmod" $(pkg-config --cflags gtk+-3.0) -o "$TMP/ink" "$TMP/ink.c" $(pkg-config --libs gtk+-3.0) 2>"$TMP/cc.log"; then
    eq "$("$TMP/ink" c8102e C8102E ff 0x12ab 12zz56 -12345 c8102e00 '')" "c8102e=c8102e C8102E=c8102e ff=no 0x12ab=no 12zz56=no -12345=no c8102e00=no =no "
  else _no "kawa-lockmod.c does not build: $(head -n 3 "$TMP/cc.log")"; fi
else echo "  (no cc or GTK 3 headers here: the rules' run skipped)"; fi
case_ "kawa-lock --resumed notes the wake as \"resumed\" (the lock's 2 s after a sleep), --screens on as \"on\""
setup
stub kawa-dwlstatus
kawa-lock --resumed; eq "$(cat "$XDG_RUNTIME_DIR/kawa-screens")" resumed
called "^kawa-dwlstatus --wake"   # (the bar's clock waits a minute on a clock a sleep stopped)
kawa-lock --screens on; eq "$(cat "$XDG_RUNTIME_DIR/kawa-screens")" on
case_ "kawa-lockmod: an empty Enter is no try; every key, release and click passes the guard; theme.sh builds it"
L=$REPO/src/kawa-lockmod/kawa-lockmod.c
grep -q 'gtk_entry_get_text_length(GTK_ENTRY(win->input_field)) == 0' "$L" && _ok || _no "the empty Enter"
for e in key-press-event key-release-event button-press-event button-release-event motion-notify-event scroll-event; do
  grep -q "\"$e\"" "$L" && _ok || _no "$e does not pass the guard"
done
grep -q 'module_major_version = 4;' "$L" && _ok || _no "not a gtklock 4 module"
grep -q 'TOOLS=(.*kawa-lockmod' "$REPO/theme.sh" && _ok || _no "theme.sh does not build it"

# ── a lock you asked for: sleep 90 s later ─────────────────────────────────────
case_ "Super+Escape (--sleep): locked, and still locked when the time is up — the computer sleeps"
setup; stub systemctl
KAWA_LOCK_SLEEP=1 kawa-lock --sleep; r=$?
eq "$r" 0; eq "$(locks)" 1
waitfor 'grep -q "^systemctl suspend" "$CALLS"'
called '^systemctl suspend$'
called '^logger -t kawa-lock -- still locked after 1 s: sleep$'
case_ "--sleep, unlocked before the time is up: it stays awake"
setup; stub systemctl
KAWA_LOCK_SLEEP=2 kawa-lock --sleep
unlock
/bin/sleep 3
not_called '^systemctl suspend'
case_ "--sleep: gtklock crashing and started again meanwhile is still the same lock — the computer sleeps"
setup; stub systemctl
KAWA_LOCK_SLEEP=2 kawa-lock --sleep
kill -KILL "$(lastlock)"
waitfor 'grep -q "^systemctl suspend" "$CALLS"' || _no "no sleep after a restarted gtklock"
case_ "--sleep: 90 s unless KAWA_LOCK_SLEEP says otherwise (0: never); --now and a plain lock never sleep"
grep -q 'sleep_after=90' "$REPO/bin/kawa-lock" && _ok || _no "the default is not 90 s"
setup; stub systemctl
KAWA_LOCK_SLEEP=0 kawa-lock --sleep; /bin/sleep 1.5; not_called '^systemctl'
setup; stub systemctl
KAWA_LOCK_SLEEP=1 kawa-lock --now; /bin/sleep 1.5; not_called '^systemctl'
setup; stub systemctl
KAWA_LOCK_SLEEP=1 kawa-lock; /bin/sleep 1.5; not_called '^systemctl'
case_ "the key and the power menu's lock ask for it (--sleep); the power menu's sleep and the Sleep key do not wait"
grep -q 'XKB_KEY_Escape, *spawn, *SHCMD("kawa-lock --sleep")' "$REPO/src/dwl/config.h" && _ok || _no "Super+Escape"
grep -q '0) exec kawa-lock --sleep ;;' "$REPO/bin/kawa-power" && _ok || _no "power menu lock"
grep -q '1) sleep_now ;;' "$REPO/bin/kawa-power" && _ok || _no "power menu sleep"
grep -q 'sleep) sleep_now; exit ;;' "$REPO/bin/kawa-power" && _ok || _no "the Sleep key (kawa-power sleep)"
grep -q 'kawa-lock --now || ' "$REPO/bin/kawa-power" && _ok || _no "kawa-power sleeps only once kawa-lock has locked (on dark screens)"

# ── when it cannot lock: said, and never a sleep unlocked ───────────────────────
case_ "gtklock missing: says so (a notice too) and fails, so the power menu does not suspend"
setup
hide gtklock
out=$(kawa-lock 2>&1); r=$?
eq "$r" 1
has "$out" "gtklock is not installed"
called "^notify-send -a desktop -u critical -- $ICON_LOCK  could not lock the screen"
called '^logger -t kawa-lock -- could not lock: gtklock is not installed'
case_ "gtklock stopping before it locks (a crash at start): failed within about a second, not 10 — and not started again"
setup; stub systemctl
argv gtklock 'exit 1'
start=$SECONDS; KAWA_LOCK_SLEEP=1 kawa-lock --sleep 2>"$TMP/err"; r=$?; took=$((SECONDS - start))
eq "$r" 1; eq "$(cat "$TMP/err")" "kawa-lock: gtklock stopped before it locked" "said on stderr too"
((took <= 3)) && _ok || _no "it waited $took s for a gtklock that had stopped"
/bin/sleep 1.5; not_called '^systemctl'
has "$(grep notify-send "$CALLS")" "gtklock stopped before it locked"
eq "$(locks)" 1 "a gtklock that never locked is not started again"
called '^logger -t kawa-lock -- locker exited rc=1 before it locked$'
case_ "gtklock running but never locking: given up after 10 s, failed (kawa-lock && suspend would not suspend)"
setup
argv gtklock 'trap "exit 0" TERM; echo "gtklock $$" >>"$FAKE_PROCS"; while :; do /bin/sleep 0.05; done'
out=$( { kawa-lock && echo suspended; } 2>/dev/null)
eq "$out" "" "a lock that never came does not suspend"
waitfor '! keeping' || _no "its keeper stayed"
eq "$(locks)" 1
case_ "the layout missing: it still locks (plain: gtklock's own look) and says what to repair — a sleep never finds it unlocked"
setup
rm "$HOME/.config/fedokawaii/lock.ui"
out=$(kawa-lock 2>&1); r=$?
eq "$r" 0; eq "$(locks)" 1; called 'notify-send .*lock screen .*lock.ui.*fedokawaii repair'
lacks "$(grep "^gtklock" "$CALLS")" " -x "

case_ "HOME with a space: the stylesheet, layout and scene paths arrive whole"
setup
mkdir -p "$TMP/my home"; cp -a "$HOME/." "$TMP/my home/"; export HOME="$TMP/my home"
kawa-lock --now
args_eq gtklock 1 -s "$HOME/.config/fedokawaii/themes/dark/gtklock.css" -x "$HOME/.config/fedokawaii/lock.ui" -m "$HOME/.local/lib/fedokawaii/kawa-lockmod.so" --lock-command "kawa-lock --up"
eq "$(cat "$TMP/gtklock.env")" "LANGUAGE=fk KAWA_LOCK_ART=$HOME/.local/share/fedokawaii/dark"

case_ "--help shows how it is used"
setup
out=$(kawa-lock --help 2>&1); r=$?
eq "$r" 0; has "$out" "kawa-lock --now"; has "$out" "journalctl -t kawa-lock"
eq "$(locks)" 0 "--help does not lock"

# ── the idle chain (autostart.sh's swayidle line) ─────────────────────────────
# swayidle here: runs each timeout's command in order (as sh -c, which is bash on Fedora),
# then the screens' resume, then before-sleep — the order an idle hour and a suspend give
idle() {   # idle — autostart.sh's own swayidle arguments, played through
  local block
  block=$(sed -n '/^keep swayidle/,/<\/dev\/null &$/p' "$REPO/configs/home/.config/dwl/autostart.sh" | sed 's|</dev/null &$||')
  [[ -n $block ]] || { _no "no swayidle line in autostart.sh"; return; }
  keep() { "$@"; }
  swayidle() {
    local t=() c=() r=() bs="" ar="" i
    while (($#)); do
      case $1 in
        -w) shift ;;
        timeout) t+=("$2") c+=("$3"); r+=(""); shift 3
                 [[ ${1:-} == resume ]] && { r[${#r[@]} - 1]=$2; shift 2; } ;;
        before-sleep) bs=$2; shift 2 ;;
        after-resume) ar=$2; shift 2 ;;
        *) _no "swayidle: unknown argument $1"; return ;;
      esac
    done
    printf '%s\n' "${t[@]}" >"$TMP/idle.times"
    for i in "${!t[@]}"; do echo "idle ${t[i]}s" >>"$CALLS"; bash -c "${c[i]}"; done
    for i in "${!t[@]}"; do [[ -n ${r[i]} ]] && { echo "resume" >>"$CALLS"; bash -c "${r[i]}"; }; done
    [[ -n $bs ]] && { echo "before-sleep" >>"$CALLS"; bash -c "$bs"; }
    [[ -n $ar ]] && { echo "after-resume" >>"$CALLS"; bash -c "$ar"; }
  }
  eval "$block"
  unset -f keep swayidle
}
case_ "away: 15 min the screensaver and the lock behind it, 30 min the screens dark; nothing sleeps"
setup
argv kawa-saver
argv notify-send
stub playerctl; stub systemd-inhibit                # (nothing playing, nothing holding idle)
idle
eq "$(tr '\n' ' ' <"$TMP/idle.times")" "900 1800 " "15 minutes, then 30"
called '^kawa-saver --idle$' "15 min: the screensaver, the lock behind it (kawa-saver --idle)"
eq "$(locks)" 1 "locked only for the sleep (below) here: the stand-in screensaver never locks"
not_called '^systemctl'
args_eq wlopm 1 --off '*'
args_eq wlopm 2 --on '*'
args_eq wlopm 3 --off '*'
args_eq wlopm 4 --on '*'
eq "$(grep -E '^(idle|kawa-saver|resume|before|after|notify|gtklock|wlopm)' "$CALLS" | cut -d' ' -f1-2 | tr '\n' '|')" \
  "idle 900s|kawa-saver --idle|idle 1800s|wlopm --off|resume|resume|wlopm --on|before-sleep|wlopm --off|gtklock -s|after-resume|wlopm --on|" \
  "screensaver, screens off, on again at a key; before a sleep: dark, then locked; awake again: the screens on, said"
called '^logger -t kawa-lock -- resumed — locked$' "the wake in the journal, the lock still up"
case_ "a suspend while unlocked: locked at once before the machine sleeps"
setup
idle_bs=$(sed -n "s/^  before-sleep '\(.*\)' <\/dev\/null &\$/\1/p" "$REPO/configs/home/.config/dwl/autostart.sh")
eq "$idle_bs" "kawa-lock --now"
bash -c "$idle_bs"
eq "$(locks)" 1
[[ -e $XDG_RUNTIME_DIR/kawa-lock.locked ]] && _ok || _no "not locked before the sleep"
case_ "the machine awake again: swayidle's after-resume tells the journal (the health report reads it)"
grep -qF "  after-resume 'kawa-lock --resumed' \\" "$REPO/configs/home/.config/dwl/autostart.sh" && _ok || _no "no after-resume line"

case_ "the scene (design v9, build-lock.py → lock-scene.txt): the screen's own pixels; the dark one ground alone (its stars are the module's), the light one ground and sun; every strip its frames' size and inside the picture; a key's mark ≥ 3 : 1 on the ground, in the accent with Caps Lock; the right one gathers in the lantern's box, or the sun's middle; what shakes holds the sun"
for t in dark light; do
  out=$(python3 -I - "$REPO/configs/home/.local/share/fedokawaii/$t" "$t" <<'PY' 2>&1
import pathlib, sys
from PIL import Image
d, mood = pathlib.Path(sys.argv[1]), sys.argv[2]
w = {}
for ln in (d / "lock-scene.txt").read_text().splitlines():
    ln = ln.split("#")[0].split()
    if ln:
        w.setdefault(ln[0], []).append(ln[1:])
def lum(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    c = [v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4 for v in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
def ratio(a, b):
    a, b = sorted((lum(a), lum(b)), reverse=True)
    return (a + 0.05) / (b + 0.05)
hexof = lambda p: "%02x%02x%02x" % p[:3]
W, H = map(int, w["size"][0])
assert (W, H) == (1920, 1080), "not the screen's pixels"
scene = Image.open(d / "lock-scene.png").convert("RGB")
assert scene.size == (W, H)
ground = w["ground"][0][0]
cols = {hexof(c) for _, c in scene.getcolors(1 << 20)}
assert hexof(scene.getpixel((0, 0))) == ground
assert w["shake"] == [["6", "80"]], "the shake is not one lantern's pixel, 80 ms a side"
y0, y1 = map(int, w["words"][0]); assert 0 <= y0 <= y1 < H
tw, th, tn, tmin, tapart = map(int, w["typed"][0][:5])
strip = Image.open(d / "lock-typed.png").convert("RGBA")
assert strip.size == (tw * tn, th), f"lock-typed.png is {strip.size}"
inks = {hexof(c) for _, c in strip.getcolors(1 << 16) if c[3]}
assert len(inks) == 1, f"a mark of {len(inks)} inks"
assert {c[3] for _, c in strip.getcolors(1 << 16)} <= {0, 255}, "a mark's pixel half see-through"
ink = inks.pop()
assert ratio(ink, ground) >= 3, f"a mark {ratio(ink, ground):.2f} : 1 on the ground"
caps = w["caps"][0][0]
assert caps != ink and ratio(caps, ground) >= 3, f"Caps Lock's ink {ratio(caps, ground):.2f} : 1"
assert (tmin, tapart) == (210, 150), "a mark's distances are not the design's"
gx, gy, gms = map(int, w["gather"][0]); assert gms == 500
if mood == "dark":
    assert cols == {ground}, "the night's picture holds more than its ground"
    assert w["sky"][0][:2] == ["54", "230"], "the stars' number or the clear middle"
    name, ax, ay, aw, ah, an, ams = w["anim"][0]; ax, ay, aw, ah, an = map(int, (ax, ay, aw, ah, an))
    lant = Image.open(d / f"lock-{name}.png")
    assert lant.size == (aw * an, ah) and ax >= 0 and ay >= 0 and ax + aw <= W and ay + ah <= H
    assert ax + aw / 2 == W / 2, "the lantern is not on the screen's middle"
    assert ay + (ah - 6) / 2 + 3 == H / 2, "…nor, between its two heights, on its middle row"
    ox, oy, ow, oh, on, oms, oat = map(int, w["opens"][0])
    assert Image.open(d / "lock-opens.png").size == (ow * on, oh) and oat == gms and on * oms == 200
    assert ax <= ox and ox + ow <= ax + aw and ay <= oy and oy + oh <= ay + ah, "the fill is not in the lantern"
    assert ox <= gx < ox + ow and oy <= gy < oy + oh, "the stars do not gather in the light box"
    assert int(w["typed"][0][5]) == 300, "the flash is not 0.3 s"
    assert "plate" not in w
    # no disc of light, nothing round it (S171.4): frame 0's corners are clear
    f0 = lant.convert("RGBA").crop((0, 0, aw, ah))
    assert all(f0.getpixel(p)[3] == 0 for p in ((0, 0), (aw - 1, 0), (0, ah - 1), (aw - 1, ah - 1)))
else:
    assert len(cols) == 2, f"the day's picture holds {len(cols)} colours"
    sun = (cols - {ground}).pop()
    xs = [x for x in range(W) if hexof(scene.getpixel((x, H // 2))) == sun]
    ys = [y for y in range(H) if hexof(scene.getpixel((W // 2, y))) == sun]
    assert (xs[0], xs[-1], ys[0], ys[-1]) == (W // 2 - 78, W // 2 + 77, H // 2 - 78, H // 2 + 77), "the sun is not 78 px round the middle"
    assert (gx, gy) == (W // 2, H // 2), "the birds do not gather in the sun"
    cx, cy, cr = map(int, w["plate"][0]); assert (cx, cy) == (W // 2, H // 2) and cr == 78 + 6, "what shakes does not hold the sun"
    assert "sky" not in w and "anim" not in w and "opens" not in w
    assert w["typed"][0][5:] == ["0", "400"], "a bird's wings: no flash, a beat of 400 ms"
    assert caps == sun
print("scene ok")
PY
)
  eq "$out" "scene ok" "$t"
done

case_ "the night's rules (kawa-lockmod on the shipped scenes): both load; a key's mark lands ≥ 210 px from the middle, ≥ 150 px from the others, 48 px inside the screen, over 500 skies of 14 keys; 200 keys are 96 marks, a delete takes the last; the stars 54, none within 230 px of the middle, and the saver's picture has every one where the module puts it"
if command -v cc >/dev/null && pkg-config --exists gtk+-3.0 2>/dev/null; then
  cat >"$TMP/night.c" <<'EOF'
#include "kawa-lockmod.c"
#include <stdio.h>
#include <math.h>
int main(int argc, char **argv) {
	(void)argc;
	if (!scene_load(argv[1])) { puts("no scene"); return 1; }
	double dmin = 1e9, amin = 1e9; int bad = 0;
	for (int r = 0; r < 500; r++) {
		ntyped = 0; typed_sync(14);
		bad += ntyped != 14;
		for (int i = 0; i < ntyped; i++) {
			dmin = fmin(dmin, hypot(typed[i].x + S.tw / 2 - S.w / 2, typed[i].y + S.th / 2 - S.h / 2));
			for (int j = 0; j < i; j++) amin = fmin(amin, hypot(typed[i].x - typed[j].x, typed[i].y - typed[j].y));
			bad += typed[i].x < 48 || typed[i].y < 48 || typed[i].x + S.tw > S.w - 48 || typed[i].y + S.th > S.h - 48;
		}
	}
	ntyped = 0; typed_sync(200); int many = ntyped;
	typed_sync(3);
	double smin = 1e9;
	for (int i = 0; i < S.sky_n; i++) smin = fmin(smin, hypot(star[i].x - S.w / 2, star[i].y - S.h / 2));
	printf("%d %d %d %d %d %d %d\n", dmin >= S.tmin, amin >= S.tapart, bad, many, ntyped, S.sky_n, S.sky_n ? smin >= S.sky_clear : 1);
	for (int i = 0; i < S.sky_n; i++) printf("star %d %d %d %d\n", star[i].x, star[i].y, star[i].s, star[i].hi);
	return 0;
}
EOF
  # shellcheck disable=SC2046  # (pkg-config's words)
  if cc -std=gnu11 -I"$REPO/src/kawa-lockmod" $(pkg-config --cflags gtk+-3.0) -o "$TMP/night" "$TMP/night.c" $(pkg-config --libs gtk+-3.0) -lm 2>"$TMP/cc.log"; then
    eq "$("$TMP/night" "$REPO/configs/home/.local/share/fedokawaii/dark" | head -n 1)" "1 1 0 96 3 54 1" "dark"
    eq "$("$TMP/night" "$REPO/configs/home/.local/share/fedokawaii/light" | head -n 1)" "1 1 0 96 3 0 1" "light"
    "$TMP/night" "$REPO/configs/home/.local/share/fedokawaii/dark" | python3 -I -c '
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
ink = {0: (0x42, 0x3b, 0x32), 1: (0x68, 0x5e, 0x4e)}
n = 0
for ln in sys.stdin:
    f = ln.split()
    if f[0] != "star": continue
    x, y, s, hi = map(int, f[1:]); n += 1
    assert all(im.getpixel((x + i, y + j)) == ink[hi] for i in range(s) for j in range(s)), f"star {n} at {x},{y}"
print(n)' "$REPO/configs/home/.local/share/fedokawaii/dark/saver-wall.png" >"$TMP/stars" 2>&1
    eq "$(cat "$TMP/stars")" 54 "the saver's stars"
  else _no "kawa-lockmod.c does not build: $(head -n 3 "$TMP/cc.log")"; fi
else echo "  (no cc or GTK 3 headers here: the rules' run skipped)"; fi
case_ "the module's night (kawa-lockmod.c): the scene's words read; wrong: the marks fall for 400 ms and the middle shakes; right: they gather, the strips held, then the fill, on the application's shutdown; nothing of it fades (no alpha but 1)"
m=$REPO/src/kawa-lockmod/kawa-lockmod.c
for v in 'sscanf(line, "sky %d %d %15s %15s"' 'sscanf(line, "typed %d %d %d %d %d %d %d"' 'sscanf(line, "gather %d %d %d"' 'sscanf(line, "shake %d %d"' \
    '#define FALL_US (400 * 1000)' 'dx = fall < S.shake_ms * 1000 ? -S.shake : fall < 2 * S.shake_ms * 1000 ? S.shake : 0;' \
    'if (S.typed && !sam_trying)' 'memcpy(fell, typed, sizeof fell);' 'if (S.typed && sam_trying && !asleep) {' \
    'int f = S.typed && way_t0 ? 0 : (int)(ms / an->ms % an->n);' 'if (S.sam || S.typed)' 'guint r = 0x9E3779B9u;'; do
  grep -qF -- "$v" "$m" && _ok || _no "kawa-lockmod.c lacks: $v"
done
grep -Pzq 'add_class\(gtk_widget_get_style_context\(win->window\), "kawa"\);\n\tif \(S.typed\).*\n\t\tgtk_style_context_add_class\(gtk_widget_get_style_context\(win->window\), "plain"\);' "$m" && _ok || _no "the night's window not marked plain"
for t in dark light; do
  grep -qF 'window.kawa.plain #error-label { text-shadow: none; font-family: "Sumi Face"; font-size: 12px; }' "$REPO/configs/home/.config/fedokawaii/themes/$t/gtklock.css" && _ok || _no "$t: PAM's words on the lock keep the login's halo, or are not in the desktop's face"
done
f=$(sed -n '/^static void typed_paint/,/^}/p' "$m")
lacks "$f" "paint_with_alpha" "a mark drawn see-through"; lacks "$f" "rgba" "a mark's ink see-through"
grep -q 'sscanf(line, "says %d %d %d %d %d"' "$m" && _ok || _no "the module never reads his lines"
grep -q 'sscanf(line, "walk %d %d %d %d %d %d %d %d"' "$m" && grep -q 't < S.kms && f < 0.3 ? MIN(k + 1, S.kd) : k;' "$m" && grep -q 'g_timeout_add(1000 / 60, way_tick, NULL);' "$m" && _ok || _no "the module never walks through the gate"
grep -q 'gtk_style_context_add_class(gtk_widget_get_style_context(win->window), "kawa");' "$m" && _ok || _no "the module does not mark its windows"
grep -q 'gtk_widget_set_opacity(win->window_box, 0);' "$m" && _ok || _no "gtklock's line could show for frames before the stylesheet hides it (master T20/1)"
grep -q '"notify::secondary-icon-name", G_CALLBACK(no_icon)' "$m" && _ok || _no "gtklock's eye drawn (and loaded) on the line"
# (nit 5 of the master's T20 verdict 2) PAM's words — gtklock's info bars in its unseen box — the
# scene's line of words: read from the box, placed in lock-scene.txt's rows, the newest try's only,
# each its own line; and no signal of gtklock's widgets reaches the module's freed look
grep -q 'g_signal_connect(win->message_box, "add", G_CALLBACK(on_bars), l);' "$m" && _ok || _no "PAM's words have no place on the scene"
grep -q 'g_signal_connect(win->overlay, "get-child-position", G_CALLBACK(place_words), l);' "$m" && _ok || _no "the line of words not placed by the scene's rows"
grep -q 'sscanf(line, "words %d %d", &S.wy0, &S.wy1)' "$m" && _ok || _no "lock-scene.txt's words not read"
grep -q 'bars_read(l, n, NULL);' "$m" && _ok || _no "every try's words would pile up (gtklock keeps them all)"
grep -q 's->len ? "\\n" : ""' "$m" && _ok || _no "the words not each on its own line"
grep -q 'g_signal_handlers_disconnect_by_data(win->input_field, l);' "$m" && _ok || _no "a signal of a destroyed window could reach the freed look"
done_
