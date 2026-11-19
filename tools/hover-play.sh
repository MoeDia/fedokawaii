# tools/hover-play.sh — (named by tools/hover-diff.py) a kit play (tools/kit.sh --play): the pointer over the bar, every 60 px, shot as a strip
# (compare each with hover-rest by tools/hover-diff.py), and over the quick settings rows (the panel hangs under the bar's right end, rows at x 1660-1910).
# shellcheck shell=bash
panel; ready
shot hover-rest 0,0 1920x40
for x in $(seq 30 60 1890); do at "$x" 20; nap 0.25; shot "hover-bar-$x" 0,0 1920x40; done
at 960 600; chord logo x; nap 4.5; shot hover-quick-rest
for p in "1780 72" "1780 96" "1780 128" "1780 152" "1780 176" "1780 200" "1780 232"; do
  set -- $p; at "$1" "$2"; nap 0.3; shot "hover-quick-${1}x${2}"
done
