#!/usr/bin/env bash
# tools/walk-vm.sh — a fresh user's first minutes in a harness VM (r28 s50b3): this tree applied, the desktop
# started (greetd's initial session), then keys from the VM's own keyboard (virsh send-key) as a newcomer would
# press them: the first screen, the launcher, quick settings, the calendar, the help, the power menu. A screenshot
# each step to look at and a check that every step drew something and left the desktop up (dwl, waybar).
# No password anywhere. The lock is proven apart (tools/lock-vm-proof.sh).
#   bash tools/walk-vm.sh [VM]      (f45) → /dev/shm/r28/walk-vm/: summary, shots/*.png
# Exit 0 walked · 1 a step broke (summary says) · 2 the VM could not be reached or applied
set -u
here=$(cd "$(dirname "$0")" && pwd) repo=$(cd "$(dirname "$0")/.." && pwd)
vm=${1:-f45} dom=fk-${1:-f45}
out=/dev/shm/r28/walk-vm; rm -rf "$out"; mkdir -p "$out/shots"
run() { bash "$here/vm-run.sh" "$vm" "$@"; }
V=(virsh -q -c qemu:///session)
red=0
say() { printf '%-5s %s\n' "$1" "$2" | tee -a "$out/summary"; [[ $1 == red ]] && red=1; return 0; }
shot() { "${V[@]}" screenshot "$dom" "$out/shots/$1.ppm" >/dev/null 2>&1 && magick "$out/shots/$1.ppm" "$out/shots/$1.png" && rm -f "$out/shots/$1.ppm"; }
key() { "${V[@]}" send-key "$dom" --holdtime 60 "$@" >/dev/null; sleep 0.15; }
{ bash "$here/vm-snap.sh" "$vm" start && run --wait 600 && run --apply "$repo"; } >"$out/apply.log" 2>&1 \
  || { echo "walk-vm: $vm could not be reached or applied (apply.log)" >&2; exit 2; }
printf '%s\n' '' '[initial_session]' 'command = "/usr/local/bin/start-dwl"' 'user = "dia"' \
  | run 'grep -q "^\[initial_session\]" /etc/greetd/fedokawaii.toml || sudo tee -a /etc/greetd/fedokawaii.toml >/dev/null; sudo rm -f /run/greetd.run; sudo systemctl restart greetd'
for _ in $(seq 60); do run 'pgrep -x waybar >/dev/null' && break; sleep 2; done
run 'pgrep -x waybar >/dev/null' || { say red "the desktop did not start in $vm"; exit 1; }
sleep 6
up() { run 'pgrep -x dwl >/dev/null && pgrep -x waybar >/dev/null'; }
step() {   # step NAME KEYS… : keys, a shot, the desktop still up, then Escape
  local n=$1; shift
  key "$@"; sleep 2.5; shot "$n"
  [[ -s $out/shots/$n.png ]] || say red "$n: no screenshot"
  up && say ok "$n" || say red "$n: the desktop went down"
  key KEY_ESC; sleep 1
}
shot first; up && say ok "first screen" || say red "first screen: not up"
step launcher KEY_LEFTMETA KEY_SPACE
step quick KEY_LEFTMETA KEY_X
step calendar KEY_LEFTMETA KEY_C
step help KEY_LEFTMETA KEY_SLASH
step power KEY_LEFTMETA KEY_LEFTSHIFT KEY_E
run 'sudo sed -i "/^\[initial_session\]/,\$d" /etc/greetd/fedokawaii.toml' >/dev/null 2>&1
exit $red
