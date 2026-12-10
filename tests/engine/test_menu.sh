#!/usr/bin/env bash
# tests/engine/test_menu.sh — Super+U: every entry of the menu and every `fedokawaii` command,
# used right and used wrong. Root's side is a stand-in (lib.sh): it says what it was asked
# and answers with the exit status a test gives it. The menu's rows and its right pane must
# fit their columns; the outcome line after a run must say what the run's status means.
. "$(dirname "$0")/lib.sh"

fresh() { sandbox; engine_world; }
console() { fresh; unset WAYLAND_DISPLAY; }   # (a text console: no desktop — the plain menu's place)
SECS="system update snapshots backups learning"
entries() { cut -f2 <<<"$1"; }   # entries ROWS — the entries' text

# ── help and misuse ──────────────────────────────────────────────────────────
fresh
case_ "help: the header, as text, for each way of asking"
for h in help --help -h; do
  out=$(fedokawaii "$h"); r=$?
  eq "$r" 0 "$h"
  has "$out" "fedokawaii update"; has "$out" "fedokawaii remind"; lacks "$out" "set -u"; lacks "$out" "# "
done
case_ "help names every command the engine answers, and every one it names is answered"
cmds=$(sed -n '/^case \${1:-} in/,/^esac/p' "$REPO/configs/setup/fedokawaii" | grep -oE '^  [a-z|-]+\)' | tr -d ' )' | tr '|' '\n' | grep -v '^-' | sort -u)
for c in $cmds; do [[ $c == help ]] && continue; has "$out" "fedokawaii $c" "help does not name: $c"; done
for c in $(grep -oE '^#   fedokawaii [a-z]+' "$REPO/configs/setup/fedokawaii" | awk '{print $3}' | sort -u); do
  grep -qx "$c" <<<"$cmds" && _ok || _no "help names $c, the engine does not answer it"
done
case_ "help says what the exit status means"
has "$out" "0 done"; has "$out" "2 misuse"

case_ "an unknown command: exit 2, and how to get help"
out=$(fedokawaii frobnicate 2>&1); eq "$?" 2; has "$out" 'unknown command "frobnicate"'; has "$out" "fedokawaii help"
rc 2 fedokawaii -x; rc 2 fedokawaii "up date"; rc 2 fedokawaii $'update\nrepair'
case_ "a command given more than it takes: exit 2, root's side never asked"
for c in update verify repair theme drift snapshots backup log inventory status copy diff apply learn settings; do
  rc 2 fedokawaii "$c" extra
done
rc 2 fedokawaii upgrade now; rc 2 fedokawaii upgrade --now extra
eq "$(front_calls)" "" "nothing ran as root"; not_called '^sudo'
case_ "keep without a file: exit 2"
rc 2 fedokawaii keep

# ── what runs as root: sudo, from the toolkit ─────────────────────────────────
case_ "update, verify, repair, theme, drift, upgrade (--now): the toolkit's front, through sudo"
fresh
for c in update verify repair theme drift upgrade; do rc 0 fedokawaii "$c"; done
rc 0 fedokawaii upgrade --now
eq "$(front_calls)" "$(printf 'front %s\n' update verify repair theme drift upgrade 'upgrade --now')"
called "^sudo bash $R/toolkit/fedokawaii.sh update"
case_ "root's exit status comes back: 3 (it ran, things need you), 4 (drift: optional parts), 1, 130"
echo 3 >"$R/rc-repair"; rc 3 fedokawaii repair
echo 4 >"$R/rc-drift"; rc 4 fedokawaii drift
echo 1 >"$R/rc-update"; rc 1 fedokawaii update
echo 130 >"$R/rc-update"; rc 130 fedokawaii update
case_ "the toolkit missing: said, and sudo never asked for a password"
fresh; rm -f "$R/toolkit/fedokawaii.sh"
out=$(fedokawaii update 2>&1); eq "$?" 1; has "$out" "the toolkit is missing: $R/toolkit"
not_called '^sudo'
case_ "sudo refusing (a wrong password, not an administrator): it says root is needed"
fresh; : >"$R/sudo-refused"
out=$(fedokawaii repair 2>&1); eq "$?" 1
has "$out" "needs root"; eq "$(front_calls)" ""
out=$(fedokawaii snapshots 2>&1); eq "$?" 1; has "$out" "needs root"

case_ "an update already running (root's lock held): said at once — no password, no wait"
fresh; : >"$R/state/lock"
( exec 9>"$R/state/lock"; flock 9; exec sleep 30 ) >/dev/null 2>&1 & holder=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do flock -n "$R/state/lock" true || break; sleep 0.1; done
for c in update repair upgrade; do
  out=$(fedokawaii "$c" 2>&1); eq "$?" 1 "$c"; has "$out" "running now"
done
not_called '^sudo'
case_ "…while verify and drift (read-only) still run"
rc 0 fedokawaii verify; rc 0 fedokawaii drift
kill "$holder" 2>/dev/null; wait "$holder" 2>/dev/null
case_ "the lock let go (its run crashed, the file left behind): runs again"
reset_calls; rc 0 fedokawaii update; called '^sudo bash .*fedokawaii.sh update'

case_ "an update running as a unit of its own: a press follows it — its output so far, its status; no password"
fresh; mkdir -p "$R/state/update"; echo "▸ the update on the running system" >"$R/state/update/run.log"
stub systemctl 'case "$*" in "is-active"*) exit 0 ;; *MainPID*) echo 0 ;; *ExecMainStatus*) echo 0 ;; esac'
out=$(fedokawaii update 2>&1); eq "$?" 0; has "$out" "the update on the running system"; not_called '^sudo'

# ── the menu's rows ──────────────────────────────────────────────────────────
# ── the right pane ───────────────────────────────────────────────────────────
# ── run: an entry chosen, its outcome, a key back ─────────────────────────────
outcome() { tty_free fedokawaii --run "$1" </dev/null 2>&1 | tail -n3; }   # (the outcome's row, a blank line, the footer)
case_ "status: shown, then finished"
fresh; out=$(tty_free fedokawaii --run status </dev/null 2>&1)
has "$out" $'\e[H\e[2J'; has "$out" "release   Fedora 45"; has "$out" "finished"; has "$out" "any key goes back to the menu"
case_ "the outcome line says what each exit status means"
rec last-update-done "$(ago_s 100)"   # (the update due: before its season it asks first)
for a in update verify repair theme drift; do
  echo 0 >"$R/rc-$a"; has "$(outcome "$a")" "finished" "$a 0"
  echo 1 >"$R/rc-$a"; has "$(outcome "$a")" "it ended with an error (1)" "$a 1"
done
for a in verify repair drift; do echo 3 >"$R/rc-$a"; has "$(outcome "$a")" "done · some things still need you" "$a 3"; done
echo 4 >"$R/rc-drift"; has "$(outcome drift)" "done · some things still need you" "drift 4: in sync but for optional parts"
for a in update theme; do echo 3 >"$R/rc-$a"; has "$(outcome "$a")" "error (3)" "$a 3 is no outcome of its"; done
echo 4 >"$R/rc-verify"; has "$(outcome verify)" "error (4)" "only drift has a 4"
echo 130 >"$R/rc-update"; has "$(outcome update)" "error (130)"
case_ "an update before its season (S47.B2): asked first; no yes, nothing runs"
fresh; rec last-update-done "$(ago_s 10)"; reset_calls
out=$(tty_free fedokawaii --run update </dev/null 2>&1)
has "$out" "the next update is due in 80 days"; has "$out" "update now anyway? y/n"; has "$out" "nothing changed"
eq "$(front_calls)" "" "no update without the yes"; has "$out" "finished"
case_ "every line a run prints fits the 88-column window (nothing wraps)"
fresh; all=""; rec last-update-done "$(ago_s 100)"
for a in update verify repair drift; do for r in 0 1 3 4 130; do echo "$r" >"$R/rc-$a"; all+=$(outcome "$a")$'\n'; done; done
: >"$R/sudo-refused"; all+=$(tty_free fedokawaii --run update </dev/null 2>&1)$'\n'; rm -f "$R/sudo-refused"
echo ext4 >"$R/fstype"; all+=$(tty_free fedokawaii --run snapshots </dev/null 2>&1)$'\n'
: >"$R/state/lock"; ( exec 9>"$R/state/lock"; flock 9; exec sleep 30 ) >/dev/null 2>&1 & holder=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do flock -n "$R/state/lock" true || break; sleep 0.1; done
all+=$(tty_free fedokawaii --run update </dev/null 2>&1)$'\n'; kill "$holder" 2>/dev/null; wait "$holder" 2>/dev/null
all+=$(fedokawaii upgrade later 2>&1)$'\n'$(fedokawaii frobnicate 2>&1)$'\n'$(fedokawaii update now 2>&1)
all=$(sed "s|$TMP/stubs/fedokawaii: line [0-9]*: /dev/tty: No such device or address||; s|$TMP|/tmp/kawa-test.XXXXXX|g" <<<"$all")   # (the test's own noise, and its folder's name)
(( $(widest "$all") <= 88 )) && _ok || _no "a line of $(widest "$all"): $(plain "$all" | awk 'length > 88' | head -n 2)"
case_ "an unknown entry: nothing runs"
fresh; out=$(tty_free fedokawaii --run bogus </dev/null 2>&1); eq "$?" 0; eq "$(front_calls)" ""
out=$(tty_free fedokawaii --run "" </dev/null 2>&1); eq "$?" 0
case_ "the outcome waits for a key, on the terminal (not on whatever stdin is)"
out=$(on_tty "x" fedokawaii --run status); has "$out" "finished"; has "$out" "any key goes back"
eq "$?" 0
case_ "…its columns (§7): the heading's icon at the screen's first, the facts under its name (as the menu's pane), the outcome a row one cell in, the key back at the heading's column"
p=$(plain "$out"); h=$(grep -m1 $'\xf3\xbf\x80\x8e' <<<"$p"); lh=${h%%[! ]*}
r=$(grep -m1 'release' <<<"$p"); l=${r%%[! ]*}; eq "${#l}" "$((${#lh} + 3))" "release under the heading's name: [$r] [$h]"
r=$(grep -m1 'finished' <<<"$p"); l=${r%%[! ]*}; eq "${#l}" "$((${#lh} + 1))" "the outcome's glyph one cell in: [$r]"
r=$(grep -m1 'any key' <<<"$p"); l=${r%%[! ]*}; eq "${#l}" "${#lh}" "the key back at the heading's column: [$r]"

case_ "backup: kawa-backup, as you (never through sudo); its status comes back"
fresh; stub kawa-backup 'exit "$(cat "$FK_R/rc-backup" 2>/dev/null || echo 0)"'
has "$(outcome backup)" "finished"; called '^kawa-backup $'; not_called '^sudo'
echo 1 >"$R/rc-backup"; has "$(outcome backup)" "it ended with an error (1)"
reset_calls; rc 1 fedokawaii backup; called '^kawa-backup $'; not_called '^sudo'
case_ "backup without kawa-backup installed: said plainly"
out=$(without kawa-backup -- fedokawaii backup 2>&1); eq "$?" 1; has "$out" "kawa-backup is missing"
case_ "drive: kawa-backup's picker, as you; none plugged in or none picked (4) is not an error; its other status comes back"
fresh; stub kawa-backup 'exit "$(cat "$FK_R/rc-backup" 2>/dev/null || echo 0)"'
rc 0 fedokawaii drive; called '^kawa-backup pick$'; not_called '^sudo'
echo 4 >"$R/rc-backup"; rc 0 fedokawaii drive
echo 1 >"$R/rc-backup"; rc 1 fedokawaii drive
out=$(without kawa-backup -- fedokawaii drive 2>&1); eq "$?" 1; has "$out" "kawa-backup is missing"
case_ "carry, stick, bring: each runs its own tool, as you, never through sudo; the tool's status comes back"
fresh; stub kawa-carry 'exit "$(cat "$FK_R/rc-carry" 2>/dev/null || echo 0)"'; stub kawa-stick 'exit "$(cat "$FK_R/rc-stick" 2>/dev/null || echo 0)"'
rc 0 fedokawaii carry; called '^kawa-carry pack$'
rc 0 fedokawaii bring; called '^kawa-carry back$'
rc 0 fedokawaii stick; called '^kawa-stick $'
echo 3 >"$R/rc-carry"; echo 5 >"$R/rc-stick"; rc 3 fedokawaii carry; rc 3 fedokawaii bring; rc 5 fedokawaii stick; not_called '^sudo'
case_ "restore: kawa-backup's times, as you (never through sudo); no backup on the drive said plainly, status 0"
fresh; stub kawa-backup 'case $1 in times) ;; esac'
out=$(fedokawaii restore 2>&1); eq "$?" 0; has "$out" "no backup on the drive yet"; called '^kawa-backup times$'; not_called '^sudo'
case_ "restore, drive, carry, stick, bring take no argument: exit 2, nothing run"
fresh; reset_calls
for c in restore drive carry stick bring; do rc 2 fedokawaii "$c" extra; done
not_called '^kawa-'; not_called '^sudo'
snaplist() { stub kawa-snap 'case $1 in list) printf "1\tsingle\t2026-10-01 10:00:00\tfedokawaii baseline\t-\n41\tpre\t2026-10-15 09:00:00\tdnf install htop\t-\n42\tpost\t2026-10-15 09:01:00\tdnf install htop\t-\nold\tsingle\t2026-10-16 08:00:00\tthe system before the last restore\t-\n" ;; esac'; stub systemctl; }
case_ "snapshots: kawa-snap's list from the disk, as root (a dnf pair shown once, by its pre); enter restores none"
fresh; snaplist; out=$(outcome snapshots); has "$out" "finished"; called '^sudo kawa-snap list$'; not_called 'kawa-snap restore'
out=$(tty_free fedokawaii --run snapshots </dev/null 2>&1)
has "$out" "fedokawaii baseline"; has "$out" "dnf install htop"; eq "$(grep -c 'dnf install htop' <<<"$out")" 1
has "$out" "the system before the last restore"
# aligned SCREEN WORD — on a terminal: SCREEN's first row holding WORD starts its icon one cell in
# from the heading's (a list under its heading, design-system §7: Super+U's grid, heading x 25, rows
# x 33), and ends a cell in from the heading's rule's end (each row a line of its own)
aligned() {
  local h r lh lr; h=$(grep -m1 $'\xf3\xbf\x80\x8e' <<<"$1"); r=$(grep -m1 -- "$2" <<<"$1")
  lh=${h%%[! ]*} lr=${r%%[! ]*}
  eq "${#lr}" "$((${#lh} + 1))" "the icon one cell in from the heading's: [$r] [$h]"
  eq "$(($(LC_ALL=C.UTF-8 wc -L <<<"$r") + 1))" "$(LC_ALL=C.UTF-8 wc -L <<<"$h")" "ending a cell in from the rule's end: [$r] [$h]"
}
case_ "snapshots on a terminal: a row a line, the icon one cell in from the heading's, the date's end one cell in from its rule's"
fresh; snaplist; out=$(plain "$(on_tty $'\n' fedokawaii --run snapshots)")
aligned "$out" "fedokawaii baseline"; aligned "$out" "the system before the last restore"
eq "$(grep -c -E 'baseline|htop|last restore' <<<"$out")" 3 "three rows, three lines"
case_ "snapshots: a long description cut at a word's end, never mid-word, never an …; the boot menu's way said"
fresh; stub kawa-snap 'case $1 in list) printf "9\tpre\t2026-10-15 09:00:00\tdnf install libreoffice-writer libreoffice-calc libreoffice-impress hunspell\t-\n" ;; esac'
out=$(plain "$(tty_free fedokawaii --run snapshots </dev/null 2>&1)")
has "$out" "9     dnf install libreoffice-writer "; lacks "$out" "libreoffice-c"; lacks "$out" "…"
has "$out" "or at power-on: hold Shift (Esc/F8) for the boot menu → snapshots"
case_ "snapshots: a number, then yes — that one restored as root, the restart asked (n: none)"
fresh; snaplist; stub mountpoint 'exit 0'; out=$(on_tty $'41\nyes\nn' fedokawaii --run snapshots)
called '^sudo kawa-snap restore 41$'; not_called '^systemctl reboot'; has "$out" "home stays as it is"
fresh; snaplist; stub mountpoint 'exit 0'; on_tty $'old\nyes\ny' fedokawaii --run snapshots >/dev/null
called '^sudo kawa-snap restore old$'; called '^systemctl reboot'
case_ "snapshots while /home is inside the system: said that his home goes back too — his yes is the consent (--with-home)"
fresh; snaplist; stub mountpoint 'exit 1'; out=$(on_tty $'41\nyes\nn' fedokawaii --run snapshots)
has "$out" "home goes back to then too"; lacks "$out" "home stays as it is"
called '^sudo kawa-snap restore 41 --with-home$'
case_ "snapshots: anything but yes, or a number not listed — nothing restored"
fresh; snaplist; on_tty $'41\nno\n' fedokawaii --run snapshots >/dev/null; not_called 'kawa-snap restore'
out=$(on_tty $'42\nyes\n' fedokawaii --run snapshots); has "$out" "no snapshot 42 in the list"; not_called 'kawa-snap restore'
# ── a file, back: /home's snapshots, as you ───────────────────────────────────
# homesnaps — three snapshots of /home (snapper's layout: N/info.xml, N/snapshot holding /home,
# your home in it under its name): 7 today 00:00 UTC, 6 yesterday 12:00, 3 five days ago; in each
# your notes as they were. kawa-pick a stand-in: logs its call and its environment, answers what
# $TMP/pick lists (a path a line, under the snapshot it was started in: @ is that start)
homesnaps() {
  local S=${HOME%/*}/.snapshots n d h
  rm -rf -- "$S"; mkdir -p "$S"
  for n in 7:"$(date -u +%F) 00:00:00" 6:"$(date -u -d yesterday +%F) 12:00:00" 3:"$(date -u -d '-5 days' +%F) 09:30:00"; do
    d=${n#*:} n=${n%%:*} h=$S/$n/snapshot/${HOME##*/}
    mkdir -p "$h/notes/old project"
    printf '<?xml version="1.0"?>\n<snapshot>\n  <type>single</type>\n  <num>%s</num>\n  <date>%s</date>\n  <description>timeline</description>\n  <cleanup>timeline</cleanup>\n</snapshot>\n' "$n" "$d" >"$S/$n/info.xml"
    echo "notes as at $n" >"$h/notes/notes.md"; echo "plan $n" >"$h/notes/old project/plan.txt"
  done
  mkdir -p "$S/9"                                   # (a number with no snapshot in it: left out)
  : >"$TMP/pick"
  stub kawa-pick 'printf "%s\n" "env $KAWA_PICK_TITLE | $KAWA_PICK_ROOT" >>"$CALLS"
[ "$1" = --inside ] && [ "$2" = back ] || exit 9
sed "s|^@|$3|" "$TMP/pick" >"$4/answer"'
}
case_ "a file, back: the snapshots of your files, newest first — each its number, time and day"
fresh; homesnaps; out=$(plain "$(TZ=UTC on_tty $'\n' fedokawaii --run file)")
has "$out" "a file, back"; lacks "$out" "9    "
l=$(grep -n -E '^ +. +(7|6|3) ' <<<"$out" | cut -d: -f1 | tr '\n' ' '); [[ $(wc -w <<<"$l") == 3 ]] && _ok || _no "three rows: $out"
has "$out" "7    00:00"; has "$out" "today"; has "$out" "6    12:00"; has "$out" "yesterday"; has "$out" "3    09:30"; has "$out" "$(date -u -d '-5 days' '+%-d %b')"
[[ $(grep -n '7    00:00' <<<"$out" | cut -d: -f1) -lt $(grep -n '3    09:30' <<<"$out" | cut -d: -f1) ]] && _ok || _no "not newest first"
has "$out" "copied into"; not_called '^kawa-pick'; [[ -e $HOME/Restored ]] && _no "a folder made for nothing" || _ok
# shellcheck disable=SC2088  # (~ is the words on the screen)
has "$out" "~/Restored — what is there now stays as it is"
aligned "$out" "7    00:00"; aligned "$out" "3    09:30"; eq "$(grep -c -E '(7|6|3)    [0-9]{2}:[0-9]{2}' <<<"$out")" 3 "a row a line"
case_ "…a number: the dialog in that snapshot's home, its heading the moment; the file copied into ~/Restored/DATE/, the one now untouched"
fresh; homesnaps; mkdir -p "$HOME/notes"; echo "notes now" >"$HOME/notes/notes.md"
echo "@/notes/notes.md" >"$TMP/pick"; out=$(TZ=UTC on_tty $'6\n' fedokawaii --run file)
called "^kawa-pick --inside back ${HOME%/*}/.snapshots/6/snapshot/${HOME##*/} "; called "^env as it was yesterday at 12:00 | ${HOME%/*}/.snapshots/6/snapshot/${HOME##*/}$"
r=$(find "$HOME/Restored" -name notes.md); eq "$(cat "$r")" "notes as at 6"; eq "$(cat "$HOME/notes/notes.md")" "notes now" "the one there now"
[[ ${r#"$HOME/Restored/"} =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}-[0-9]{6}/notes\.md$ ]] && _ok || _no "where: $r"
has "$out" "as it was yesterday at 12:00, into ~/Restored/"; has "$out" "notes/notes.md"
[[ -w $r ]] && _ok || _no "not yours to change: $(stat -c %A "$r")"
case_ "…today's and an older one: the heading says at, or on DAY at"
fresh; homesnaps; echo "@/notes/notes.md" >"$TMP/pick"; TZ=UTC on_tty $'7\n' fedokawaii --run file >/dev/null; called "^env as it was at 00:00 | "
fresh; homesnaps; echo "@/notes/notes.md" >"$TMP/pick"; TZ=UTC on_tty $'3\n' fedokawaii --run file >/dev/null
called "^env as it was on $(date -u -d '-5 days' '+%-d %b') at 09:30 | "
case_ "…a folder and two of one name: each copied whole, the second beside the first as the desktop names a second file — \"notes (1).md\" (never over it)"
fresh; homesnaps; printf '%s\n' "@/notes/old project" "@/notes/notes.md" "@/notes/notes.md" >"$TMP/pick"
TZ=UTC on_tty $'7\n' fedokawaii --run file >/dev/null
d=$(find "$HOME/Restored" -mindepth 1 -maxdepth 1 -type d); eq "$(cat "$d/old project/plan.txt")" "plan 7"
eq "$(cat "$d/notes.md")" "notes as at 7"; eq "$(cat "$d/notes (1).md")" "notes as at 7"; eq "$(find "$HOME/Restored" -mindepth 1 -maxdepth 1 | grep -c .)" 1 "one folder for one taking"
case_ "…the dialog cancelled, enter for none, a number not listed, a path outside the snapshot: nothing taken, nothing made"
fresh; homesnaps; out=$(TZ=UTC on_tty $'6\n' fedokawaii --run file); has "$out" "nothing taken"; [[ -e $HOME/Restored ]] && _no "made: $(ls -R "$HOME/Restored")" || _ok
fresh; homesnaps; out=$(TZ=UTC on_tty $'8\n' fedokawaii --run file); has "$out" "no snapshot 8 in the list — nothing taken"; not_called '^kawa-pick'
fresh; homesnaps; out=$(TZ=UTC on_tty $'9\n' fedokawaii --run file); has "$out" "no snapshot 9 in the list"
fresh; homesnaps; echo "/etc/passwd" >"$TMP/pick"; TZ=UTC on_tty $'6\n' fedokawaii --run file >/dev/null
[[ -z $(find "$HOME/Restored" -type f 2>/dev/null) ]] && _ok || _no "copied from outside: $(find "$HOME/Restored" -type f)"
case_ "…snapshots you cannot read (no ACL), or none yet: said plainly, with what puts it right"
fresh; homesnaps; chmod 000 "${HOME%/*}/.snapshots"; out=$(tty_free fedokawaii --run file </dev/null 2>&1); chmod 755 "${HOME%/*}/.snapshots"
has "$out" "cannot be read here — fedokawaii repair lets you read them"; not_called '^kawa-pick'
fresh; rm -rf -- "${HOME%/*}/.snapshots"; mkdir -p "${HOME%/*}/.snapshots"; out=$(tty_free fedokawaii --run file </dev/null 2>&1); has "$out" "no snapshots of your files yet"
fresh; rm -rf -- "${HOME%/*}/.snapshots"; out=$(tty_free fedokawaii --run file </dev/null 2>&1); has "$out" "no snapshots of your files yet"; lacks "$out" "repair" "no folder at all (before the split, the first hour): none yet, not repair"
# ── restore: a backup on the drive, as you ─────────────────────────────────────
# backups — kawa-backup a stand-in: times lists three backups of your home, newest first (a1 today
# 09:00 UTC, b2 yesterday 21:00, c3 five days ago 08:15); mount DIR fills DIR/ids/ID/<home>/ with
# your notes as each held them and serves until fusermount3 (a stand-in) marks DIR unmounted;
# drive answers $TMP/drive; kawa-pick as above
backups() {
  local t1 t2 t3
  t1="$(date -u +%F)T09:00:00.5+00:00" t2="$(date -u -d yesterday +%F)T21:00:00.5+00:00" t3="$(date -u -d '-5 days' +%F)T08:15:00.5+00:00"
  printf 'a1a1a1a1\t%s\t%s\nb2b2b2b2\t%s\t%s\nc3c3c3c3\t%s\t%s\n' "$t1" "$HOME" "$t2" "$HOME" "$t3" "$HOME" >"$TMP/times"
  printf 'KINGSTON\topen\t123000000000\t500000000000\n' >"$TMP/drive"; : >"$TMP/pick"; rm -f "$TMP/mount-fails"
  stub kawa-backup 'case $1 in
  times) cat "'"$TMP"'/times" ;;
  mount) [ -e "'"$TMP"'/mount-fails" ] && { echo "restic: wrong password or no key found" >&2; exit 1; }
         for id in a1a1a1a1 b2b2b2b2 c3c3c3c3; do mkdir -p "$2/ids/$id'"$HOME"'/notes"; echo "notes in $id" >"$2/ids/$id'"$HOME"'/notes/notes.md"; done
         g="'"$TMP"'/unmounted.${2##*/}"; while [ ! -e "$g" ]; do sleep 0.05; done; rm -f "$g" ;;
  drive) cat "'"$TMP"'/drive" ;;
  pick)  exit 4 ;;
esac'
  # (fusermount3 as an unmount is: the folder empty again — and a word to the stand-in's mount that it is over)
  stub fusermount3 'for a; do d=$a; done; [ -d "$d/ids" ] && { rm -rf "$d/ids"; : >"'"$TMP"'/unmounted.${d##*/}"; }'
  stub kawa-pick 'printf "%s\n" "env $KAWA_PICK_TITLE | $KAWA_PICK_ROOT" >>"$CALLS"
[ "$1" = --inside ] && [ "$2" = back ] || exit 9
sed "s|^@|$3|" "$TMP/pick" >"$4/answer"'
}
mounts_left() { ls -d "$XDG_RUNTIME_DIR"/fedokawaii-back* 2>/dev/null; }
case_ "restore: the backups on the drive, newest first — each its number, time and day; enter for none: nothing opened, nothing made"
fresh; backups; out=$(plain "$(TZ=UTC on_tty $'\n' fedokawaii --run restore)")
has "$out" "restore"; has "$out" "1    09:00"; has "$out" "today"; has "$out" "2    21:00"; has "$out" "yesterday"
has "$out" "3    08:15"; has "$out" "$(date -u -d '-5 days' '+%-d %b')"
[[ $(grep -n '1    09:00' <<<"$out" | cut -d: -f1) -lt $(grep -n '3    08:15' <<<"$out" | cut -d: -f1) ]] && _ok || _no "not newest first"
aligned "$out" "1    09:00"; aligned "$out" "3    08:15"; eq "$(grep -c -E '[123]    [0-9]{2}:[0-9]{2}' <<<"$out")" 3 "a row a line"
not_called '^kawa-backup mount'; not_called '^kawa-pick'; [[ -e $HOME/Restored ]] && _no "a folder made for nothing" || _ok
case_ "…a number: that backup opened read-only, the dialog in its copy of your home under the moment; the file into ~/Restored, the one now untouched; the backup closed, nothing left"
fresh; backups; mkdir -p "$HOME/notes"; echo "notes now" >"$HOME/notes/notes.md"; echo "@/notes/notes.md" >"$TMP/pick"
out=$(plain "$(TZ=UTC on_tty $'2\n' fedokawaii --run restore)")
called "^kawa-backup mount $XDG_RUNTIME_DIR/fedokawaii-backup\.[A-Za-z0-9]+$"; called "^env as it was yesterday at 21:00 \| $XDG_RUNTIME_DIR/fedokawaii-backup\.[A-Za-z0-9]+/ids/b2b2b2b2$HOME$"
r=$(find "$HOME/Restored" -name notes.md); eq "$(cat "$r")" "notes in b2b2b2b2"; eq "$(cat "$HOME/notes/notes.md")" "notes now" "the one there now"
has "$out" "as it was yesterday at 21:00, into ~/Restored/"; has "$out" "notes/notes.md"; has "$out" "opening the backup"
called '^fusermount3 -u'; eq "$(mounts_left)" "" "the mount and the dialog's folder gone"
case_ "…all of it back in place is not offered (restic's restore still replaces a file where the backup has a folder, and resets folders' dates: the master's T48 verdict 4) — a number goes to the dialog, nothing else"
fresh; backups; out=$(plain "$(TZ=UTC on_tty $'3\n' fedokawaii --run restore)"); lacks "$out" "all of it back"; lacks "$out" "in place"; not_called 'everything'
case_ "…a number not listed, or one written another way (08): nothing taken, nothing opened, no shell words"
fresh; backups; out=$(TZ=UTC on_tty $'4\n' fedokawaii --run restore); has "$out" "no backup 4 in the list — nothing taken"; not_called '^kawa-backup mount'
fresh; backups; out=$(TZ=UTC on_tty $'08\n' fedokawaii --run restore); has "$out" "no backup 08 in the list — nothing taken"; lacks "$out" "value too great"; not_called '^kawa-backup mount'
case_ "…q at the home's own top (the home itself): said, never \"nothing taken\" for a choice"
fresh; backups; echo "@" >"$TMP/pick"; out=$(TZ=UTC on_tty $'1\n' fedokawaii --run restore); has "$out" "the whole home is not taken in one go — mark its folders"
case_ "…a backup of last year says its year (backups live twelve months)"
fresh; backups; ly=$(( $(date -u +%Y) - 1 )); sed -i "3s/\t[0-9-]*T/\t${ly}-11-20T/" "$TMP/times"
out=$(plain "$(TZ=UTC on_tty $'\n' fedokawaii --run restore)"); has "$out" "20 Nov $ly"; has "$out" "today"
case_ "…the dialog cancelled: nothing taken, the backup closed; a backup that cannot be opened: restic's reason, nothing left"
fresh; backups; out=$(TZ=UTC on_tty $'1\n' fedokawaii --run restore); has "$out" "nothing taken"; called '^fusermount3 -u'; eq "$(mounts_left)" ""
fresh; backups; : >"$TMP/mount-fails"; out=$(TZ=UTC on_tty $'1\n' fedokawaii --run restore)
has "$out" "the backup could not be opened: restic: wrong password or no key found"; not_called '^kawa-pick'; eq "$(mounts_left)" ""
case_ "…the window closed while the backup is open (the dialog showing): the backup closed all the same — fusermount3 called, no folder left (the master's T48 should-fix 4)"
fresh; backups; stub kawa-pick 'printf "%s\n" "env $KAWA_PICK_TITLE | $KAWA_PICK_ROOT" >>"$CALLS"; sleep 30'
printf '1\n' | python3 -I "$REPO/tests/lib/pty_run.py" --stdin --hangup 3 --timeout 20 -- fedokawaii --run restore >/dev/null 2>&1
for _ in $(seq 1 50); do [[ -z $(mounts_left) ]] && break; sleep 0.1; done
called '^kawa-pick --inside back '; called '^fusermount3 -uz'; eq "$(mounts_left)" "" "the mount's folder and the dialog's gone"
case_ "…no backup there yet, or kawa-backup cannot reach it (not plugged in): said, nothing asked"
fresh; backups; : >"$TMP/times"; out=$(tty_free fedokawaii --run restore </dev/null 2>&1); has "$out" "no backup on the drive yet — back up now makes the first"
fresh; backups; stub kawa-backup 'echo "  KINGSTON is not plugged in" >&2; exit 1'; out=$(tty_free fedokawaii --run restore </dev/null 2>&1)
has "$out" "KINGSTON is not plugged in"; not_called '^kawa-pick'
case_ "snapshots without snapper, or on a root that is not Btrfs: said plainly"
reset_calls
out=$(without snapper -- "$SETSID" -w fedokawaii --run snapshots </dev/null 2>&1); has "$out" "snapper is not installed"; not_called '^sudo'
fresh; echo ext4 >"$R/fstype"
out=$(tty_free fedokawaii --run snapshots </dev/null 2>&1); has "$out" "/ is ext4"; has "$out" "Btrfs"; not_called '^sudo'
out=$(fedokawaii snapshots 2>&1); eq "$?" 1; has "$out" "/ is ext4"

case_ "reminders: each Enter the next step — 14, 30, 60 days, off, back to 14"
fresh
for want in "EVERY=30" "EVERY=60" "REMIND=no" "EVERY=90"; do
  tty_free fedokawaii --run remind </dev/null >/dev/null 2>&1
  has "$(cat "$HOME/.config/fedokawaii/upkeep.conf")" "$want"
done

case_ "log: root's log at its end, in less — root reads it, less runs as you (a root pager's ! would be a root shell)"
fresh; printf 'first line\nlast line\n' >"$R/fedokawaii.log"
tty_free fedokawaii --run log </dev/null >/dev/null 2>&1
called "^sudo cat -- $R/fedokawaii.log$"; called '^less \+G$'; not_called '^sudo less'
eq "$(cat "$R/less.out")" $'first line\nlast line' "less shows the log"
reset_calls; rm -f "$R/less.out"; fedokawaii log >/dev/null 2>&1; called "^sudo cat -- $R/fedokawaii.log$"; called '^less \+G$'
case_ "log with sudo refusing: said, and no pager"
fresh; : >"$R/sudo-refused"; out=$(fedokawaii log 2>&1); has "$out" "needs root"; not_called '^less'
case_ "the lessons: a window of their own, tiled (the menu never waits for it)"
fresh; export WAYLAND_DISPLAY=wayland-1; stub kawa-learn; stub kawa-term
tty_free fedokawaii --run learn </dev/null >/dev/null 2>&1; called "^setsid -f kawa-term --app kawa-learn lessons kawa-learn$"
reset_calls; fedokawaii learn; called "^setsid -f kawa-term --app kawa-learn lessons kawa-learn$"
case_ "the lessons missing, or kawa-learn: said, not a silent nothing"
rm -f "$R/toolkit/docs/lessons/days.tsv"
out=$(fedokawaii learn 2>&1); eq "$?" 1; has "$out" "the lessons are missing"
fresh; export WAYLAND_DISPLAY=wayland-1
out=$(without kawa-learn -- fedokawaii learn 2>&1); eq "$?" 1; has "$out" "kawa-learn is missing"
case_ "the lessons on a text console (no desktop: the rescue screen): the next as text, no window"
fresh; unset WAYLAND_DISPLAY; stub kawa-learn; stub kawa-term
fedokawaii learn; called "^kawa-learn --text$"; not_called kawa-term
case_ "the old Guide is gone: no such command, no PDF named"
out=$(fedokawaii guide 2>&1); eq "$?" 2; has "$out" 'unknown command "guide"'
lacks "$(cat "$(command -v fedokawaii)")" "Fedokawaii-Guide"".pdf"
# ── settings: a copy edited, checked by root, only then saved ─────────────────
editor() { printf '#!/bin/sh\n%s\n' "$1" >"$TMP/ed"; chmod +x "$TMP/ed"; export VISUAL=$TMP/ed; }
case_ "settings unchanged: nothing asked of root"
fresh; editor 'true'
out=$(tty_free fedokawaii --run settings </dev/null 2>&1)
has "$out" "unchanged"; has "$out" "finished"; eq "$(front_calls)" ""
case_ "settings changed and valid: root checks the copy, saves it"
editor 'sed -i "s/^WALLPAPER_PACK=\"yes\"/WALLPAPER_PACK=\"no\"/" "$1"'
out=$(tty_free fedokawaii --run settings </dev/null 2>&1)
has "$(front_calls)" "front conf "; has "$(cat "$R/toolkit/fedokawaii.conf")" 'WALLPAPER_PACK="no"'; has "$out" "finished"
case_ "settings with a slip: not saved, the reason shown, the temp copy gone"
fresh; editor 'echo "BAD=1" >>"$1"'
out=$(tty_free fedokawaii --run settings </dev/null 2>&1)
has "$out" "not saved"; has "$out" "error (1)"; lacks "$(cat "$R/toolkit/fedokawaii.conf")" "BAD"
eq "$(find "$XDG_RUNTIME_DIR" -name 'fedokawaii.conf.*' | wc -l)" 0 "the edited copy is removed"
case_ "settings with a slip: edit it again (y) keeps your edit; fixed, it is saved"
fresh
# (first: a slip; the second time the editor sees it, it takes the slip out again)
editor 'if grep -q BAD "$1"; then sed -i "/BAD/d; s/^WALLPAPER_PACK=\"yes\"/WALLPAPER_PACK=\"no\"/" "$1"; else echo "BAD=1" >>"$1"; fi'
out=$(on_tty "yx" fedokawaii --run settings)
has "$out" "edit it again"; has "$(cat "$R/toolkit/fedokawaii.conf")" 'WALLPAPER_PACK="no"'
has "$out" "finished"
case_ "settings with a slip: n gives up — nothing saved"
fresh; editor 'echo "BAD=1" >>"$1"'
out=$(on_tty "nx" fedokawaii --run settings)
has "$out" "not saved"; lacks "$(cat "$R/toolkit/fedokawaii.conf")" "BAD"
case_ "settings: an editor that does not exist is said, nothing asked of root"
fresh; export VISUAL=/nonexistent/editor
out=$(tty_free fedokawaii --run settings </dev/null 2>&1); has "$out" "/nonexistent/editor"; lacks "$out" "unchanged"; eq "$(front_calls)" ""
case_ "settings: VISUAL with its own options (code --wait style)"
fresh; printf '#!/bin/sh\n[ "$1" = --wait ] || exit 9\nsed -i "s/^WALLPAPER_PACK=\\"yes\\"/WALLPAPER_PACK=\\"no\\"/" "$2"\n' >"$TMP/ed2"; chmod +x "$TMP/ed2"
export VISUAL="$TMP/ed2 --wait"
tty_free fedokawaii --run settings </dev/null >/dev/null 2>&1; has "$(cat "$R/toolkit/fedokawaii.conf")" 'WALLPAPER_PACK="no"'
unset VISUAL

# ── the plain menu (no fzf, a text console) ──────────────────────────────────
case_ "bare fedokawaii on the text console: the status, no characters the console font may lack"
console; out=$(TERM=linux tty_free fedokawaii 2>&1 </dev/null)
lacks "$out" "·"; lacks "$out" "—"; lacks "$out" "…"; lacks "$out" "→"; has "$out" "release"
out=$(TERM=linux fedokawaii status); lacks "$out" "·"
case_ "the job's window: a dialog, one at a time; inside, the job, then a key that closes it"
fresh; rec last-update-done "$(ago_s 100)"; rc 0 fedokawaii --job update
called "^kawa-term --float --once system-job --dialog system · update 100x27 -- .*fedokawaii --job-run update$"; not_called '^notify-send'
out=$(FEDOKAWAII_POPUP=yes tty_free fedokawaii --job-run update </dev/null 2>&1)
eq "$(front_calls)" "front update" "run inside, never handed on again"; has "$out" "finished"; has "$out" "any key closes this window"
case_ "the job's window that cannot open, or one already running: a notice says so"
stub kawa-term 'exit 1'; reset_calls; rc 1 fedokawaii --job update
called '^notify-send -a desktop -u critical -- .*  upkeep the terminal server is not running — fedokawaii repair puts it back$'
stub kawa-term 'exit 3'; reset_calls; rc 3 fedokawaii --job backup
called '^notify-send -a desktop -- .*  upkeep a job of the system menu is running in its window'
case_ "change: the part-by-part menu"
fedokawaii change; called '^kawa-config'

done_
