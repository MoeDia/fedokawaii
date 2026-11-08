#!/usr/bin/env bash
# tools/vm-restart.sh — a restart must bring everything back as it was: the surfaces of
# tools/surfaces.sh read, the VM restarted (a real reboot, `systemctl reboot`), read again, compared;
# twice, the second against the state before the first. The VM must be up with the desktop built.
#   bash tools/vm-restart.sh NAME [TIMES]       (default 2)
# Prints each restart's seconds to ssh and any surface that changed (before → after); a line
# "RESTART green|red …" at the end. Exit 0 green · 1 a surface changed or no ssh · 2 misuse.
set -u
here=$(cd "$(dirname "$0")" && pwd)
name=${1:-} times=${2:-2}
[[ $name =~ ^[a-z0-9-]+$ ]] || { echo "usage: bash tools/vm-restart.sh NAME [TIMES]" >&2; exit 2; }
run() { bash "$here/vm-run.sh" "$name" "$@"; }
read_state() { run 'bash -s' <"$here/surfaces.sh"; }
tmp=$(mktemp -d /dev/shm/vm-restart.XXXXXX); trap 'rm -rf "$tmp"' EXIT
read_state >"$tmp/0" || { echo "RESTART red · no ssh to $name"; exit 1; }
bad=0
for ((i = 1; i <= times; i++)); do
  id=$(run 'cat /proc/sys/kernel/random/boot_id')
  run 'sudo systemctl --no-ask-password reboot' >/dev/null 2>&1
  t=$SECONDS
  until n=$(run 'cat /proc/sys/kernel/random/boot_id' 2>/dev/null) && [[ -n $n && $n != "$id" ]]; do
    ((SECONDS - t > 600)) && { echo "RESTART red · restart $i: no ssh after 600 s"; exit 1; }
    sleep 5
  done
  run 'systemctl is-system-running --wait >/dev/null 2>&1; true' >/dev/null 2>&1
  echo "restart $i: ssh back in $((SECONDS - t)) s"
  read_state >"$tmp/$i" || { echo "RESTART red · restart $i: no state"; exit 1; }
  if ! diff "$tmp/0" "$tmp/$i" >"$tmp/d$i"; then
    bad=1; echo "restart $i changed:"; sed -n 's/^< /  before: /p;s/^> /  after:  /p' "$tmp/d$i"
  fi
done
# (the boot menu must be there at every start: the grub environment hides none, the timeout is above 0)
if grep -Eq '^grubenv .*menu_auto_hide' "$tmp/0" || ! grep -Eq '^etc-default-grub .*GRUB_TIMEOUT=[1-9]' "$tmp/0"; then
  bad=1; echo "the boot menu is hidden or has no timeout:"; grep -E '^(grubenv|etc-default-grub)' "$tmp/0"
fi
((bad)) && { echo "RESTART red · a surface changed"; exit 1; }
echo "RESTART green · $times restarts, $(wc -l <"$tmp/0") surfaces unchanged"
