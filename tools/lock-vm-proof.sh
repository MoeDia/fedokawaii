#!/usr/bin/env bash
# tools/lock-vm-proof.sh — the lock (LK-2) for real, in a harness VM (r28 sa31e): this tree applied, the desktop
# started (greetd's initial session), kawa-lock in it — gtklock's ext-session-lock, the shipped module, the real
# PAM (/etc/pam.d/gtklock) — and keys from the VM's own PS/2 keyboard (virsh send-key: the kernel, libinput, dwl,
# GTK, as a person's). The VM's user has no password (tools/vm-create.sh): it gets a throw-away word made here for
# this run only, never printed, typed only through send-key and taken away again at the end (locked as before).
# Each mood: an empty Enter, a wrong try, Caps Lock on and off, the screens dark after 5 s and a key that wakes
# them (only wakes: the right word after it still opens), the right word — the lock gone, the same dwl. Then the
# word looked for in the VM's journal, logs, caches and /tmp (grep -F -f -: never on a command line, sudo logs
# those). A 15 s recording of the dark run (wf-recorder in the VM) and a screenshot each step to look at.
#   bash tools/lock-vm-proof.sh [VM]      (f45) → /dev/shm/r28/lock-vm/: summary, shots/*.png, dark.mp4
# Exit 0 held · 1 broken (summary says) · 2 the VM could not be reached or applied
set -u
here=$(cd "$(dirname "$0")" && pwd) repo=$(cd "$(dirname "$0")/.." && pwd)
vm=${1:-f45} dom=fk-${1:-f45}
out=/dev/shm/r28/lock-vm; rm -rf "$out"; mkdir -p "$out/shots"; chmod 700 "$out"
run() { bash "$here/vm-run.sh" "$vm" "$@"; }
V=(virsh -q -c qemu:///session)
red=0 walked=0
say() { printf '%-5s %s\n' "$1" "$2" | tee -a "$out/summary"; [[ $1 == red ]] && red=1; return 0; }
shot() { "${V[@]}" screenshot "$dom" "$out/shots/$1.ppm" >/dev/null 2>&1 && magick "$out/shots/$1.ppm" "$out/shots/$1.png" && rm -f "$out/shots/$1.ppm"; }
key() { "${V[@]}" send-key "$dom" --holdtime 40 "$@" >/dev/null; sleep 0.12; }
word() { local s=$1 c i; for ((i = 0; i < ${#s}; i++)); do c=${s:i:1}; key "KEY_${c^^}"; done; }
pw=""
cleanup() {
  run 'sudo usermod -p "!" dia; sudo sed -i "/^\[initial_session\]/,\$d" /etc/greetd/fedokawaii.toml' >>"$out/vm.log" 2>&1
  pw=""
}
trap cleanup EXIT

# the tree applied (the shipped LK-2), the desktop at the start of greetd
{ bash "$here/vm-snap.sh" "$vm" start && run --wait 600 && run --apply "$repo"; } >"$out/apply.log" 2>&1 \
  || { echo "lock-vm-proof: $vm could not be reached or applied (apply.log)" >&2; exit 2; }
run 'ls ~/.local/share/fedokawaii/dark/' >"$out/art.txt" 2>&1
grep -q '^lock-walk' "$out/art.txt" || { say red "the applied lock is not LK-2 (art.txt)"; exit 1; }
# (greetd runs [initial_session] only at its first start of a boot: its runfile goes, then the restart starts it;
# the section comes in on stdin, its quotes intact)
printf '%s\n' '' '[initial_session]' 'command = "/usr/local/bin/start-dwl"' 'user = "dia"' \
  | run 'grep -q "^\[initial_session\]" /etc/greetd/fedokawaii.toml || sudo tee -a /etc/greetd/fedokawaii.toml >/dev/null; sudo rm -f /run/greetd.run; sudo systemctl restart greetd' >>"$out/vm.log" 2>&1
for _ in $(seq 60); do run 'pgrep -x waybar >/dev/null' && break; sleep 2; done
run 'pgrep -x waybar >/dev/null' || { say red "the desktop did not start in $vm"; exit 1; }
sleep 5
# the session's own environment for what runs in it (from waybar, a child of dwl: dwl sets WAYLAND_DISPLAY after it starts, its own environ lacks it)
E='env $(tr "\0" "\n" </proc/$(pgrep -x waybar)/environ | grep -E "^(WAYLAND_DISPLAY|XDG_RUNTIME_DIR|DBUS_SESSION_BUS_ADDRESS|PATH|XDG_CONFIG_HOME|HOME)=")'
since=$(run 'date "+%F %T"')

# the throw-away word: 12 letters from here, into chpasswd's stdin
pw=$(tr -dc '[:lower:]' </dev/urandom | head -c 12)
printf 'dia:%s\n' "$pw" | run 'sudo chpasswd' >>"$out/vm.log" 2>&1 || { say red "no word could be set in the VM"; exit 1; }

locked() { run 'pgrep -x gtklock >/dev/null'; }
# (the keeper starts a new gtklock should one end without the word: the same pid or it broke)
same() { [[ $(run 'pgrep -x gtklock') == "$gl" ]]; }
for mood in dark light; do
  run "$E kawa-theme $mood" >>"$out/vm.log" 2>&1; sleep 3
  dwl0=$(run 'pgrep -x dwl')
  [[ $mood == dark ]] && run "$E setsid -f wf-recorder -y -f /tmp/lock-dark.mp4 >/dev/null 2>&1" >>"$out/vm.log" 2>&1
  run "$E KAWA_LOCK_SLEEP=0 setsid -f kawa-lock >/dev/null 2>&1" >>"$out/vm.log" 2>&1
  sleep 3; locked && say ok "$mood: locked" || { say red "$mood: no lock"; continue; }
  gl=$(run 'pgrep -x gtklock')
  shot "$mood-1-up"
  key KEY_ENTER; sleep 1.5; same && say ok "$mood: an empty Enter, still locked" || say red "$mood: an empty Enter unlocked or ended the lock"
  shot "$mood-2-empty"
  word nope; shot "$mood-3-typed"; key KEY_ENTER; sleep 0.6; shot "$mood-4-wrong"; sleep 2
  same && say ok "$mood: a wrong word, still locked" || say red "$mood: a wrong word ended the lock"
  key KEY_CAPSLOCK; sleep 0.8; shot "$mood-5-caps"; word "$pw"; key KEY_ENTER; sleep 2.5   # (Caps on: the right word in capitals is refused)
  same && say ok "$mood: Caps Lock on, the word in capitals refused" || say red "$mood: Caps Lock on, the capitals opened or ended the lock"
  key KEY_CAPSLOCK; sleep 0.8; shot "$mood-6-capsoff"
  [[ $mood == dark ]] && { sleep 1; run 'pkill -INT -x wf-recorder' >>"$out/vm.log" 2>&1; }
  sleep 8; s=$(run "$E sh -c 'cat \$XDG_RUNTIME_DIR/kawa-screens'" 2>/dev/null)
  [[ $s == off* ]] && say ok "$mood: the screens dark after 5 s still" || say red "$mood: the screens not dark after 8 s (kawa-screens: ${s:-none})"
  shot "$mood-7-dark"
  key KEY_A; s=""
  for _ in 1 2 3 4 5 6 7 8 9 10 11 12; do   # (the wake is a spawned kawa-lock: poll up to 6 s, run 3 read "off" at 1.5 s with the screen lit)
    sleep 0.5; s=$(run "$E sh -c 'cat \$XDG_RUNTIME_DIR/kawa-screens'" 2>/dev/null); [[ $s == on* ]] && break
  done
  [[ $s == on* ]] && say ok "$mood: a key lit them" || { say red "$mood: a key left them ${s:-unknown}"; run "journalctl --since '$since' -t kawa-lock -t dwl -o cat | tail -40" >"$out/$mood-wake-journal" 2>&1; }
  shot "$mood-8-woken"; same || say red "$mood: the waking key ended the lock"
  key KEY_BACKSPACE  # (the waking A, should it have been typed)
  word "$pw"; key KEY_ENTER; sleep 4
  if locked; then say red "$mood: the right word did not open (or the waking A was typed)"; run 'pkill -x gtklock' >/dev/null 2>&1
  else say ok "$mood: the right word opened"; fi
  [[ $(run 'pgrep -x dwl') == "$dwl0" ]] && say ok "$mood: the same dwl after" || say red "$mood: dwl changed or died"
  shot "$mood-9-open"; walked=$((walked + 1))
done
((walked == 2)) || say red "the walk ended early: $walked of 2 moods (vm.log)"

# the word nowhere: patterns on stdin only
# (journalctl reads the journal, grep's stdin is journalctl's: the word comes in on fd 3 instead)
n=$(printf '%s\n' "$pw" | run "sudo bash -c 'exec 3<&0; journalctl --since \"$since\" -o cat </dev/null | grep -c -F -f /dev/fd/3'" 2>/dev/null)
[[ ${n:-x} == 0 ]] && say ok "the word not in the journal since $since" || say red "the word in the journal (${n:-?} lines)"
n=$(printf '%s\n' "$pw" | run "sudo bash -c 'exec 3<&0; grep -r -l -F -f /dev/fd/3 /var/log /tmp /home/you/.cache /home/you/.local/state /run/user/1000 </dev/null 2>/dev/null | grep -v \"\\.mp4\$\" | wc -l'" 2>/dev/null)
[[ ${n:-x} == 0 ]] && say ok "the word in no file of logs, caches, state, /tmp, the runtime dir" || say red "the word in ${n:-?} files"
run --get /tmp/lock-dark.mp4 "$out/dark.mp4" >>"$out/vm.log" 2>&1 || say red "no recording came back"
((red)) && { echo "lock-vm-proof: broken (summary)"; exit 1; }
echo "lock-vm-proof: held"
