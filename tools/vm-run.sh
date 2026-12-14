#!/usr/bin/env bash
# tools/vm-run.sh — a command in a test VM (tools/vm-create.sh) over ssh, its exit status back;
# or files in and out.
#   bash tools/vm-run.sh NAME CMD…           run CMD (a shell line) as fkuser in the VM
#   bash tools/vm-run.sh NAME --repo [DIR]   this repository's tracked files (as they are in the
#                                            working tree) into ~/fedokawaii in the VM (DIR: another)
#   bash tools/vm-run.sh NAME --apply [DIR]  the same, then `fedokawaii apply` from it, as on the PC
#                                            before a press: the toolkit, the theme, our builds, repair
#                                            (its 3 — verify still names something — is no failure)
#   bash tools/vm-run.sh NAME --get PATH OUT a file from the VM (PATH) to OUT on this PC
#   bash tools/vm-run.sh NAME --wait [S]     until ssh answers (default 600 s)
# Exit: CMD's status · 255 ssh could not reach it · 2 misuse.
set -u
H=$HOME/VM/harness
name=${1:-}
[[ $name =~ ^[a-z0-9-]+$ && -d $H/$name && $# -ge 2 ]] || { echo "usage: bash tools/vm-run.sh NAME CMD… | --repo | --apply | --get PATH OUT | --wait" >&2; exit 2; }
shift
port=$(cat "$H/$name/port" 2>/dev/null) || { echo "vm-run: $name has no port (not created by vm-create.sh?)" >&2; exit 2; }
SSH=(ssh -q -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=5
     -o ServerAliveInterval=15 -i "$H/id_ed25519" -p "$port" fkuser@127.0.0.1)
case $1 in
  --apply)
    bash "$0" "$name" --repo "${2:-}" || exit 1
    "${SSH[@]}" 'sudo FEDOKAWAII_COPY=$HOME/fedokawaii /usr/local/bin/fedokawaii apply; r=$?; ((r == 0 || r == 3))' || exit 1
    # (what the apply queued for the next start — an older layout's /home split, T48 — done as on
    # the PC: restarted until nothing waits; the update refuses to start before)
    for _ in 1 2 3; do
      "${SSH[@]}" 'test -e /system-update || test -L /system-update' || exit 0
      "${SSH[@]}" 'sudo systemctl reboot' >/dev/null 2>&1; sleep 20
      bash "$0" "$name" --wait 900 || exit 1
    done
    echo "vm-run: $name still has an update waiting for a restart after three" >&2; exit 1 ;;
  --repo)
    src=${2:-$(cd "$(dirname "$0")/.." && pwd)}
    # (a Minimal Install has no tar: the README's first command puts it there, as here)
    "${SSH[@]}" 'command -v tar >/dev/null || sudo dnf install -y -q tar >/dev/null' || exit 1
    # (tracked files, from the working tree: what apply would take, uncommitted edits included)
    git -C "$src" ls-files -z | tar -C "$src" --null -T - -cf - \
      | "${SSH[@]}" 'rm -rf ~/fedokawaii && mkdir -p ~/fedokawaii && tar -C ~/fedokawaii -xf -' ;;
  --get)
    [[ $# -eq 3 ]] || { echo "usage: bash tools/vm-run.sh NAME --get PATH OUT" >&2; exit 2; }
    "${SSH[@]}" "cat -- '$2'" >"$3" ;;
  --wait)
    end=$((SECONDS + ${2:-600}))
    until "${SSH[@]}" true 2>/dev/null; do
      ((SECONDS >= end)) && { echo "vm-run: $name: no ssh within ${2:-600} s" >&2; exit 255; }
      sleep 5
    done ;;
  *) "${SSH[@]}" "$*" ;;
esac
