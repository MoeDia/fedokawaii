#!/usr/bin/env bash
# tools/vm-run-back.sh — a real reboot must bring the round back by itself within 5 minutes (S33.4,
# S36). In a VM (up, desktop built): the run's own scripts (tools/run/) installed as on the PC, a stand-in
# `claude` that logs each pass it is asked for, the old hung loop (claude-r27.service, enabled, "active"
# and doing nothing: what idled the PC for 9 hours on 8 Nov) in place, linger on; then `systemctl reboot`.
# Green: a stand-in pass starts within 300 s of the boot, claude-r27.service is off, the conductor on.
#   bash tools/vm-run-back.sh NAME
# Exit 0 green · 1 red · 2 misuse. The VM keeps the stand-ins afterwards (a throw-away test VM).
set -u
here=$(cd "$(dirname "$0")" && pwd)
name=${1:-}
[[ $name =~ ^[a-z0-9-]+$ ]] || { echo "usage: bash tools/vm-run-back.sh NAME" >&2; exit 2; }
run() { bash "$here/vm-run.sh" "$name" "$@"; }
bash "$here/vm-run.sh" "$name" --repo >/dev/null || { echo "RUNBACK red · no copy into $name"; exit 1; }
tar -C "$here/run" -cf - . | run 'rm -rf ~/rb04 && mkdir ~/rb04 && tar -C ~/rb04 -xf -' || { echo "RUNBACK red · no scripts in"; exit 1; }
run 'bash -s' <<'VM' || { echo "RUNBACK red · setup failed"; exit 1; }
set -e
U=~/.config/systemd/user; mkdir -p "$U" ~/.local/bin ~/repos ~/.cache ~/.config/fedokawaii
rm -rf ~/repos/fedokawaii; mkdir -p ~/repos/fedokawaii/.claude/notes
printf 'x1\tSun 8\tnow\ttask\t\t\tsonnet\n' > ~/repos/fedokawaii/.claude/notes/r28-plan.tsv
: > ~/.config/fedokawaii/r27-lanes
install -m755 ~/rb04/r27-conductor ~/rb04/r28-nonstop ~/.local/bin/
# the stand-in claude: logs the pass with the seconds since the boot, lives 60 s
cat > ~/.local/bin/claude <<'S'
#!/bin/bash
printf '%s up=%s\n' "$*" "$(cut -d. -f1 /proc/uptime)" >> ~/.cache/rb04-pass.log
sleep 60
S
chmod +x ~/.local/bin/claude; rm -f ~/.cache/rb04-pass.log
# the old loop as it hung: enabled, active, no pass
printf '[Unit]\nDescription=stand-in for the old hung loop\n[Service]\nExecStart=/bin/sleep infinity\n[Install]\nWantedBy=default.target\n' > "$U/claude-r27.service"
cp ~/rb04/r27-lane-conductor.service "$U/"
sed -i 's/^Description=.*/&/' "$U/r27-lane-conductor.service"
systemctl --user daemon-reload
systemctl --user enable claude-r27.service r27-lane-conductor.service >/dev/null 2>&1
sudo -n loginctl enable-linger "$USER"
VM
run 'sudo -n systemctl --no-ask-password reboot' >/dev/null 2>&1; sleep 20
bash "$here/vm-run.sh" "$name" --wait 600 >/dev/null || { echo "RUNBACK red · no ssh after the reboot"; exit 1; }
t=$SECONDS up=
while ((SECONDS - t < 330)); do
  up=$(run 'sed -n "s/.*up=//p;q" ~/.cache/rb04-pass.log 2>/dev/null' 2>/dev/null)
  [[ -n $up ]] && break; sleep 10
done
cr=$(run 'systemctl --user is-enabled claude-r27.service 2>&1; systemctl --user is-active claude-r27.service 2>&1; systemctl --user is-active r27-lane-conductor 2>&1' | tr '\n' ' ')
echo "first pass at up=${up:-never} s · claude-r27: $cr (enabled/active) · conductor last"
if [[ -n $up ]] && ((up <= 300)) && [[ $cr == "disabled inactive active "* ]]; then echo "RUNBACK green · the round came back $up s after the boot"; exit 0; fi
echo "RUNBACK red · pass at ${up:-never}, units: $cr"; exit 1
