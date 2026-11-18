# tools/hover-play.sh — (named by tools/hover-diff.py) a kit play (tools/kit.sh --play): the pointer over the bar, every 60 px, shot as a strip
# (compare each with hover-rest by tools/hover-diff.py), and over the quick settings window's tiles.
panel; ready
shot hover-rest 0,0 1920x40
for x in $(seq 30 60 1890); do at "$x" 20; nap 0.25; shot "hover-bar-$x" 0,0 1920x40; done
at 960 600; chord logo x; nap 4.5; shot hover-quick-rest
for p in "760 420" "860 420" "960 420" "1060 420" "760 500" "860 500" "960 500" "1060 500"; do
  set -- $p; at "$1" "$2"; nap 0.3; shot "hover-quick-${1}x${2}"
done
