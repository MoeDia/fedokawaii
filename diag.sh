#!/usr/bin/env bash
# diag.sh (Claude, 8 Nov 2026): read-only look at why the round-28 run starts no passes after the restart.
# Collects status and logs into the pulse folder and pushes them with r28-pulse. Changes nothing else.
set +e
export XDG_RUNTIME_DIR=/run/user/$(id -u) DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$(id -u)/bus
P=$HOME/.local/share/r28/pulse; O=$P/diag.txt; mkdir -p "$P"
red(){ sed -E 's/(sk-[A-Za-z0-9_-]{4})[A-Za-z0-9_-]{8,}/\1[cut]/g; s/(gh[pousr]_[A-Za-z0-9]{4})[A-Za-z0-9]{8,}/\1[cut]/g; s/((api|API)_?(key|KEY|token|TOKEN)[=: ]+)[^ ]+/\1[cut]/g'; }
{
echo "== $(date '+%a %d %b %H:%M:%S')  up $(uptime -p)"
echo "== units"; systemctl --user --no-pager status r27-lane-conductor 2>&1 | head -25
systemctl --user is-active r28-track r28-dark r28-pulse.timer fk-remote 2>&1 | paste -sd' '
echo "== conductor log (9 h)"; journalctl --user -u r27-lane-conductor --since "-9h" --no-pager 2>&1 | tail -80
echo "== hold / gate files"; ls -la ~/.local/share/r28/ ~/.config/fedokawaii/ 2>&1 | grep -iv secret | head -40
echo "== claude processes"; pgrep -af 'claude' | cut -c1-200
echo "== claude works?"; command -v claude; claude --version 2>&1 | head -2
( cd ~/repos/fedokawaii && timeout 90 claude -p "Reply with the single word ok." --max-turns 1 2>&1 | tail -5 )
echo "== conductor script"; sed -n 1,160p ~/.local/bin/r27-conductor 2>&1
echo "== lane loop (head)"; sed -n 1,60p ~/.local/bin/r27-lane-loop 2>&1
echo "== recent logs"; for f in $(find ~/.local/share ~/.cache -maxdepth 3 -name '*.log' -mmin -600 2>/dev/null | grep -i 'r27\|r28\|lane\|conduct' | head -8); do echo "-- $f"; tail -n 25 "$f"; done
} 2>&1 | red > "$O"
echo "wrote $(wc -l < "$O") lines; sending them to Claude..."
"$HOME/.local/bin/r28-pulse" && echo "sent. Claude can read it now." || echo "push failed; tell Claude"
