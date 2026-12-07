#!/usr/bin/env bash
# tests/content/test_dojo.sh — dojo, the learning sandbox: the box is made with ONE host folder
# (~/dojo, labelled), no capabilities, no new privileges, memory/CPU/process caps, ports on
# 127.0.0.1 only; a run outside ~/dojo is refused (3); run gives the command a time limit; wipe
# asks and deletes nothing unless "wipe" is typed; reset never touches ~/dojo. podman is a
# stand-in that logs its arguments (the real box is proved by hand: ledger r28-sb01).
. "$(dirname "$0")/lib.sh"

setup() {
  sandbox
  mkdir -p "$HOME/dojo/p"; echo keep >"$HOME/dojo/p/file.txt"
  # a podman that remembers whether the box runs: "image exists" yes, inspect says running once run
  stub podman 'case $1 in
    image) exit 0 ;;
    inspect) [ -e "'"$TMP"'/up" ] && echo true || echo false; exit 0 ;;
    run) touch "'"$TMP"'/up" ;;
    rm|container) rm -f "'"$TMP"'/up" ;;
  esac'
  rm -f "$TMP/up"
}

case_ "the box: one bind mount (~/dojo, relabelled), no caps, no new privileges, caps, localhost ports, psql finds the database"
setup
(cd "$HOME/dojo/p" && dojo run -- true) >/dev/null 2>&1
run=$(grep '^podman run' "$CALLS" | head -n1)
has "$run" "-v $HOME/dojo:$HOME/dojo:Z"
n=$(grep -o ' -v [^ ]*' <<<"$run" | grep -v "dojo-home\|dojo-pg\|$HOME/dojo:" | wc -l); eq "$n" 0 "no other host folder"
has "$run" "--cap-drop=all"; has "$run" "no-new-privileges"
has "$run" "--memory 4g"; has "$run" "--pids-limit 1024"; has "$run" "--cpus 4"
has "$run" "-p 127.0.0.1:8000-8019:8000-8019"
has "$run" "-e PGHOST=127.0.0.1 -e PGUSER=dojo -e PGDATABASE=dojo"   # (sb05: plain psql in the box)
[[ $run != *" -p 8"* && $run != *" -p 0.0.0.0"* && $run != *"--privileged"* ]] && _ok || _no "a public port or privileged: $run"

case_ "its ports are its own: none of this desktop's services stands in them (Jellyfin's 8096 did: podman refused to start the box)"
r=$(sed -n 's/^PORTS=${DOJO_PORTS:-\([0-9-]*\)}.*/\1/p' "$REPO/bin/dojo"); lo=${r%-*} hi=${r#*-}
taken=$(grep -rhoE '(localhost|127\.0\.0\.1|0\.0\.0\.0|port|Port|PORT)[^0-9]{1,3}[0-9]{4,5}\b|8096' "$REPO"/configs "$REPO"/lib "$REPO"/setup.sh "$REPO"/bin/kawa-* 2>/dev/null | grep -oE '[0-9]{4,5}$' | sort -un)
has " $(tr '\n' ' ' <<<"$taken")" " 8096 " "Jellyfin's port is not found in the tree"
for p in $taken; do ((p < lo || p > hi)) || _no "port $p is the desktop's own"; done; _ok

case_ "run: in the folder under ~/dojo, with a time limit; outside ~/dojo: 3"
setup
(cd "$HOME/dojo/p" && dojo run -t 7 -- python3 x.py) >/dev/null 2>&1
has "$(grep 'exec' "$CALLS" | tail -n1)" "-w $HOME/dojo/p"
has "$(grep 'exec' "$CALLS" | tail -n1)" "timeout --foreground -k 5 7 python3 x.py"
(cd "$HOME" && rc 3 dojo run ls)
rc 3 dojo shell "$HOME/.ssh"
rc 3 dojo shell "$HOME/dojo/../x"

case_ "wipe: asks; anything but wipe deletes nothing; reset leaves the files"
setup
out=$(dojo wipe </dev/null 2>&1); echo "$?" >/dev/null; has "$out" "asks you at a terminal"
[[ -f $HOME/dojo/p/file.txt ]] && _ok || _no "wipe without a terminal deleted"
tty_run 80 bash -c 'echo no | dojo wipe' >/dev/null 2>&1
[[ -f $HOME/dojo/p/file.txt ]] && _ok || _no "wipe answered no deleted"
(dojo reset) >/dev/null 2>&1
[[ -f $HOME/dojo/p/file.txt ]] && _ok || _no "reset deleted a project file"
has "$(cat "$CALLS")" "volume rm"

case_ "limits: one file at most 4096 MB, no core dumps; a pinned base is reused; a full ~/dojo refuses runs"
setup
(cd "$HOME/dojo/p" && dojo run -- true) >/dev/null 2>&1
run=$(grep '^podman run' "$CALLS" | head -n1)
has "$run" "--ulimit fsize=4294967296"; has "$run" "--ulimit core=0"
mkdir -p "$HOME/.local/state/dojo"; echo sha256:0123456789abcdef0123456789abcdef >"$HOME/.local/state/dojo/base-f$(. /etc/os-release; echo "$VERSION_ID").digest"
: >"$CALLS"; (dojo build) >/dev/null 2>&1
has "$(cat "$CALLS")" "podman build"
out=$(cd "$HOME/dojo/p" && DOJO_DISK_GB=0 dojo run -- true 2>&1); has "$out" "reached its 0 GB cap"

case_ "dojo open: Firefox (kawa-browser) gets http://localhost:PORT, 8000 by default; a bad port is refused (S23.2c)"
setup; stub firefox 'exit 0'; stub kawa-browser 'echo "kawa-browser $*" >>"'"$TMP"'/opened"'
rm -f "$TMP/opened"; dojo open 8123 >/dev/null 2>&1; dojo open >/dev/null 2>&1
for _ in 1 2 3 4 5 6 7 8 9 10; do [[ $(wc -l <"$TMP/opened" 2>/dev/null) -ge 2 ]] && break; sleep 0.2; done
has "$(cat "$TMP/opened" 2>/dev/null)" "kawa-browser http://localhost:8123"
has "$(cat "$TMP/opened" 2>/dev/null)" "kawa-browser http://localhost:8000"
rc 2 dojo open x

case_ "misuse: 2; help: 0"
setup; rc 2 dojo frob; rc 2 dojo run -t x ls
rc 0 dojo --help

done_
