#!/usr/bin/env bash
# tools/stress.sh — S115.6's stress list, one case a run, in the headless kit (tools/kit.sh: a dwl of its own,
# a throw-away home; nothing of the session). Each run must end usable: dwl alive, no core dump, the bar and
# the notices still up, and a terminal still opens and closes.
#   bash tools/stress.sh CASE [N] [--out DIR]
#     themes N    N theme switches (default 500), the second half with no wait: switched mid-animation
#     windows N   N terminals opened at once (default 60), then all closed at once
#     keys N      N rapid focus changes (Super+j/k) across 6 windows (default 300)
#     text N      N lines of Arabic, emoji and a 4000-column line typed into a terminal, then the launcher opened on the same
#     config N    N rounds of the bar's and the notifier's config empty, garbage, missing, read-only, each started on it, then restored
#     fonts N     N rounds of the bar's and the notifier's pixel families named as one that is not installed, each started on it, then restored
#     kill N      the bar and the notifier killed N times (default 50), each time started again by the kit's supervision or by hand
# Heavy runs (themes 500): start them through ~/.local/share/r29/r29-run (it sets WorkingDirectory) or systemd-run --user -p WorkingDirectory=$PWD -p Nice=10 -p MemoryMax=4G -p CPUWeight=20 (S216.3).
# Exit 0 usable at the end, 1 not, 2 misuse. Summary: DIR/summary.txt (default /var/tmp/kawa-stress/CASE).
set -u
here=$(cd "$(dirname "$0")" && pwd)
case=${1:-}; n=${2:-}; out=
[[ $n == --out ]] && n=
for ((i = 1; i <= $#; i++)); do [[ ${!i} == --out ]] && { j=$((i + 1)); out=${!j}; }; done
declare -A dflt=([themes]=500 [windows]=60 [keys]=300 [kill]=50 [text]=20 [config]=5 [fonts]=5)
[[ -n ${dflt[$case]:-} ]] || { sed -n '2,/^set -u/{/^set -u/d;s/^# \{0,1\}//;p}' "$0"; exit 2; }
[[ $n =~ ^[0-9]+$ ]] || n=${dflt[$case]}
out=${out:-/var/tmp/kawa-stress/$case}
rm -rf "$out"; mkdir -p "$out"
since=$(date +%s)
per=3; [[ $case == text ]] && per=20   # 4000 typed characters a round
cat >"$out/play.sh" <<PLAY
N=$n
alive() { pgrep -x dwl >/dev/null; }
panel; ready
case $case in
themes)
  t=dark; pids=(); : >$out/theme.err; t0=\$SECONDS
  for ((i = 0; i < N; i++)); do
    [[ \$t == dark ]] && t=light || t=dark
    { kawa-theme \$t >>$out/theme.err 2>&1; r=\$?; echo "\$t rc \$r" >>$out/theme.err; exit \$r; } &
    pids+=(\$!)
    (( i < N / 2 )) && wait \$! || sleep 0.05
    alive || { say "dwl gone at switch \$i"; break; }
  done; wait "\${pids[@]}"; bad=\$(grep -c "rc [1-9]" $out/theme.err); nap 3
  say "themes: \$N switches in \$((SECONDS - t0)) s, \$bad exited not 0 (a switch that finds one running exits 0: it is folded into it), the theme link says \$(readlink \$HOME/.config/fedokawaii/current)" ;;
windows)
  for ((i = 0; i < N; i++)); do chord logo Return; done; nap 6
  say "windows: \$(pgrep -xc footclient) footclients"
  for ((i = 0; i < N + 5; i++)); do chord logo q; done; nap 4 ;;
keys)
  for ((i = 0; i < 6; i++)); do chord logo Return; nap 0.8; done
  for ((i = 0; i < N; i++)); do chord logo j; (( i % 3 == 0 )) && chord logo k; done; nap 2
  for ((i = 0; i < 8; i++)); do chord logo q; nap 0.3; done ;;
text)
  chord logo Return; nap 1.5
  long=\$(printf 'x%.0s' \$(seq 1 4000))
  for ((i = 0; i < N; i++)); do
    text "مرحبا بالعالم \$i"; key Return; text "😀🎌🐧👨‍👩‍👧 日本語 \$i"; key Return; text "\$long"; key Return
  done; nap 2
  chord logo space; nap 1; text "مرحبا😀"; nap 1; key Escape; nap 1 ;;
config)
  c=\$HOME/.config
  for ((i = 0; i < N; i++)); do
    for f in waybar/config.jsonc waybar/style.css mako/config; do
      [[ -e \$c/\$f ]] || continue
      cp \$c/\$f /tmp/stress-keep.\$\$
      for mode in empty garbage missing readonly; do
        case \$mode in
          empty) : >\$c/\$f ;;
          garbage) head -c 2000 /dev/urandom >\$c/\$f ;;
          missing) rm -f \$c/\$f ;;
          readonly) cp /tmp/stress-keep.\$\$ \$c/\$f; chmod 444 \$c/\$f ;;
        esac
        pkill -x waybar; pkill -x mako; nap 0.3
        setsid -f waybar >/dev/null 2>&1; setsid -f mako >/dev/null 2>&1; nap 1
        alive || { say "dwl gone: \$f \$mode"; break 3; }
        chmod 644 \$c/\$f 2>/dev/null; rm -f \$c/\$f
      done
      cp /tmp/stress-keep.\$\$ \$c/\$f; rm -f /tmp/stress-keep.\$\$
    done
  done
  pkill -x waybar; pkill -x mako; nap 0.3
  setsid -f waybar >/dev/null 2>&1; setsid -f mako >/dev/null 2>&1; nap 2 ;;
fonts)
  c=\$HOME/.config
  for ((i = 0; i < N; i++)); do
    cp \$c/waybar/style.css /tmp/stress-css.\$\$; cp \$c/mako/config /tmp/stress-mako.\$\$
    sed -i 's/Sumi [A-Za-z0-9]*/NoSuchFace/g' \$c/waybar/style.css \$c/mako/config
    pkill -x waybar; pkill -x mako; nap 0.3
    setsid -f waybar >/dev/null 2>&1; setsid -f mako >/dev/null 2>&1; nap 1.5
    alive || { say "dwl gone on missing fonts, round \$i"; break; }
    cp /tmp/stress-css.\$\$ \$c/waybar/style.css; cp /tmp/stress-mako.\$\$ \$c/mako/config; rm -f /tmp/stress-css.\$\$ /tmp/stress-mako.\$\$
  done
  pkill -x waybar; pkill -x mako; nap 0.3
  setsid -f waybar >/dev/null 2>&1; setsid -f mako >/dev/null 2>&1; nap 2 ;;
kill)
  for ((i = 0; i < N; i++)); do
    pkill -x waybar; pkill -x mako; nap 0.4
    setsid -f waybar >/dev/null 2>&1; setsid -f mako >/dev/null 2>&1; nap 0.8
    alive || { say "dwl gone at kill \$i"; break; }
  done; nap 2 ;;
esac
alive && say "dwl alive"
pgrep -x waybar >/dev/null && say "bar up" || say "bar DOWN"
pgrep -x mako >/dev/null && say "mako up" || say "mako DOWN"
chord logo Return; nap 2; pgrep -x foot >/dev/null && say "terminal opens" || say "terminal DID NOT OPEN"
chord logo q; nap 1
PLAY
bash "$here/kit.sh" --bin "$here/../bin" --repo-art --out "$out" --time $((n * per + 300)) --play "$out/play.sh" play >"$out/kit.log" 2>&1
rc=$?
cores=$(coredumpctl --no-pager --no-legend list --since="@$since" 2>/dev/null | grep -cE 'dwl|waybar|kawa|mako|foot')
bad=()
((rc == 0)) || bad+=("kit exit $rc")
((cores == 0)) || bad+=("$cores core dump(s)")
grep -q 'dwl alive' "$out/play.log" || bad+=("dwl not alive at the end")
grep -qE "DOWN|DID NOT|gone" "$out/play.log" && bad+=("$(grep -hE "DOWN|DID NOT|gone" "$out/play.log" | tr '\n' ';')")
{ echo "stress $case $n: ${#bad[@]} problem(s)"; printf '  %s\n' "${bad[@]}"; } | tee "$out/summary.txt"
((${#bad[@]} == 0))
