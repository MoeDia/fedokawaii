#!/usr/bin/env bash
# tools/soak.sh — the long run (S207.4, the 8-hour soak; S60.3's monkey): the desktop's real surfaces in a
# headless kit (tools/kit.sh: dwl on the real GPU, the bar, the notices, the panel, foot's server; a throw-away
# home), driven for HOURS by a seeded monkey of everyday moves — terminals opened, tiled and closed, the
# launcher and quick settings opened, typed in and put away, workspaces switched, notices sent, the theme
# switched — while every minute a sample is taken of each of the kit's processes: its memory (RSS, and its own
# memory: Private_Dirty + Swap of /proc/PID/smaps_rollup) and how many files it holds open. Nothing of the
# session or the real home is touched.
#   bash tools/soak.sh [--hours H] [--minutes M] [--seed N] [--out DIR] [KIT OPTION…]
#   bash tools/soak.sh --judge DIR   the verdict again from DIR's samples.tsv and moves.log (the kit not run)
#     --hours / --minutes  how long (default 8 h); --seed  the monkey's seed (default: the date's day number)
#     --out   DIR (default /var/tmp/kawa-soak: kept over a reboot) gets samples.tsv (minute, process, RSS kB,
#             open files, own kB), moves.log (each move, by minute), summary.txt (the verdict) and the kit's logs
#     KIT OPTION  passed to tools/kit.sh (default --bin bin --repo-art: the tree as it stands)
# The verdict (summary.txt, exit status): 0 dwl lived to the end, no core dumped, no process's memory grew by
# more than 5 MB an hour over the second half (a leak), no process's open files grew; 1 one of those failed; 2 misuse.
# A leak is judged on the own memory, not on RSS (O32, 23 Nov: under load the kernel took back shared pages of dwl,
# the panel and the bar at once, RSS fell 16-26 MB with no restart; RSS cannot tell a leak from that).
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
mins=480 seed=$((10#$(date +%j))) out=/var/tmp/kawa-soak kit=() judge=
while (($#)); do
  case $1 in
    --hours) mins=$(($2 * 60)); shift 2 ;;
    --minutes) mins=$2; shift 2 ;;
    --seed) seed=$2; shift 2 ;;
    --out) out=$2; shift 2 ;;
    --judge) judge=$2; shift 2 ;;
    -h|--help) sed -n '2,/^set -u/{/^set -u/d;s/^# \{0,1\}//;p}' "$0"; exit 0 ;;
    *) kit+=("$1"); shift ;;
  esac
done
[[ $mins =~ ^[0-9]+$ && $seed =~ ^[0-9]+$ ]] && ((mins > 0)) || { echo "soak: --hours/--minutes and --seed take whole numbers" >&2; exit 2; }
judge() {   # DIR KIT-EXIT CORES MINUTES: summary.txt and the exit status
python3 -I - "$@" <<'PY' | tee "$1/summary.txt"
import sys, collections, os
out, rc, cores, mins = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
rows = [l.rstrip("\n").split("\t") for l in open(f"{out}/samples.tsv")] if os.path.exists(f"{out}/samples.tsv") else []
moves = sum(1 for _ in open(f"{out}/moves.log")) if os.path.exists(f"{out}/moves.log") else 0
last = max((int(r[0]) for r in rows), default=0)
own = all(len(r) >= 5 for r in rows)   # samples before O32 have no own column: judged on RSS, said so
by = collections.defaultdict(lambda: collections.defaultdict(lambda: [0, 0, 0]))   # name -> minute -> [rss, fds, own]
for r in rows:
    v = by[r[1]][int(r[0])]; v[0] += int(r[2]); v[1] += int(r[3]); v[2] += int(r[4]) if own else 0
bad = []
print(f"soak: {last} of {mins} minutes, {moves} moves, kit exit {rc}, {cores} core dump(s); leaks judged on {'own memory (Private_Dirty + Swap)' if own else 'RSS (no own column)'}")
if last < mins - 2: bad.append(f"ended at minute {last} of {mins} (dwl gone or the kit stopped: kit.log)")
if cores: bad.append(f"{cores} core dump(s): coredumpctl list")
if rc not in ("0", "-"): bad.append(f"kit exit {rc}")
def slope(half, k):   # MB an hour, least squares
    xs = [m / 60 for m, _ in half]; ys = [v[k] / 1024 for _, v in half]
    mx, my = sum(xs) / len(xs), sum(ys) / len(ys)
    return sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / (sum((x - mx) ** 2 for x in xs) or 1)
for n, ms in sorted(by.items()):
    pts = sorted(ms.items())
    half = [(m, v) for m, v in pts if m >= last / 2]
    if len(half) < 3: continue
    s_rss, s_own = slope(half, 0), slope(half, 2)
    fd0, fd1 = half[0][1][1], half[-1][1][1]
    line = f"  {n:16} RSS {pts[0][1][0] / 1024:7.1f} -> {pts[-1][1][0] / 1024:7.1f} MB, {s_rss:+6.2f} MB/h"
    if own: line += f"; own {pts[0][1][2] / 1024:7.1f} -> {pts[-1][1][2] / 1024:7.1f} MB, {s_own:+6.2f} MB/h"
    print(line + f" (second half); open files {pts[0][1][1]} -> {pts[-1][1][1]}")
    s = s_own if own else s_rss
    if s > 5: bad.append(f"{n}: memory grows {s:.1f} MB/h")
    if fd1 > fd0 + 8 and fd1 > fd0 * 1.2: bad.append(f"{n}: open files {fd0} -> {fd1}")
print("verdict: " + ("pass" if not bad else "FAIL: " + "; ".join(bad)))
sys.exit(1 if bad else 0)
PY
return "${PIPESTATUS[0]}"
}
if [[ $judge ]]; then
  [[ -f $judge/samples.tsv ]] || { echo "soak: no $judge/samples.tsv" >&2; exit 2; }
  m=$(awk -F'\t' '$1 > m {m = $1} END {print m + 0}' "$judge/samples.tsv")
  judge "$judge" - 0 "$m"; exit
fi
((${#kit[@]})) || kit=(--bin "$repo/bin" --repo-art)
rm -rf "$out"; mkdir -p "$out" || exit 2
since=$(date +%s)
play=$out/play.sh
# the monkey, in kit-play.sh's words; samples by the kit's own runtime folder (its processes, no others)
cat >"$play" <<EOF
RANDOM=$seed
end=\$((\$(date +%s) + $mins * 60)); next=0; theme=dark
sample() {   # a line a process: minute, name, RSS kB, open files, own kB (Private_Dirty + Swap)
  local m=\$(( (\$(date +%s) - $since) / 60 )) p n r f o
  for p in /proc/[0-9]*; do
    grep -qzx "XDG_RUNTIME_DIR=\$XDG_RUNTIME_DIR" "\$p/environ" 2>/dev/null || continue
    n=\$(cat "\$p/comm" 2>/dev/null) || continue
    r=\$(awk '/^VmRSS/{print \$2}' "\$p/status" 2>/dev/null); f=\$(ls "\$p/fd" 2>/dev/null | wc -l)
    o=\$(awk '/^(Private_Dirty|Swap):/{s += \$2} END {print s + 0}' "\$p/smaps_rollup" 2>/dev/null)
    printf '%s\t%s\t%s\t%s\t%s\n' "\$m" "\$n" "\${r:-0}" "\$f" "\${o:-0}" >>"$out/samples.tsv"
  done
}
move() { printf '%s\t%s\n' "\$(( (\$(date +%s) - $since) / 60 ))" "\$*" >>"$out/moves.log"; "\$@"; }
terms() { local i; for ((i = 0; i < \$1; i++)); do chord logo Return; nap 1.2; done; nap 1
          for ((i = 0; i < \$1; i++)); do chord logo q; nap 0.6; done; }
launch() { chord logo space; nap 1; text "\$1"; nap 0.8; key Escape; nap 0.6; }
quick()  { setsid -f kawa-quick >/dev/null 2>&1; nap 3; key Down Down Up; nap 0.4; key Escape; nap 0.6; }
space()  { chord logo "\$1"; nap 0.8; chord logo Return; nap 1.2; chord logo q; nap 0.6; chord logo 1; nap 0.8; }
notice() { notify-send -a soak -- "notice \$RANDOM" 'a second line'; nap 1.5; makoctl dismiss -a; }
switch() { [[ \$theme == dark ]] && theme=light || theme=dark; kawa-theme "\$theme" >/dev/null 2>&1; nap 3; }
panel; ready
while (( \$(date +%s) < end )); do
  (( \$(date +%s) >= next )) && { sample; next=\$((\$(date +%s) + 60)); }
  pgrep -x dwl >/dev/null || { say "dwl gone"; break; }
  case \$((RANDOM % 20)) in
    0|1|2|3) move terms \$((RANDOM % 3 + 1)) ;;
    4|5|6)   move launch jelly ;;
    7|8)     move launch '15% of 2400' ;;
    9|10|11) move quick ;;
    12|13|14) move space \$((RANDOM % 2 + 2)) ;;
    15|16|17) move notice ;;
    18) move switch ;;
    19) move nap 5 ;;
  esac
done
sample; say "monkey ended at minute \$(( (\$(date +%s) - $since) / 60 ))"
EOF
# bash reads a script as it runs: an edit of tools/ during hours of soaking reached the running kit
# (8 Nov soak: "kit.sh: line 262: syntax error"). So the kit runs from a frozen copy of tools/, the
# rest of the tree linked beside it.
frozen=$out/frozen; mkdir -p "$frozen" && cp -a "$here" "$frozen/tools" || exit 2
for f in "$here"/../* "$here"/../.[!.]*; do [[ -e $f && ${f##*/} != tools ]] && ln -sfn "$(cd "$(dirname "$f")" && pwd)/${f##*/}" "$frozen/${f##*/}"; done
bash "$frozen/tools/kit.sh" "${kit[@]}" --out "$out" --time $((mins * 60 + 600)) --play "$play" play >"$out/kit.log" 2>&1
rc=$?
cores=$(coredumpctl --no-pager --no-legend list --since="@$since" 2>/dev/null | grep -cE 'dwl|waybar|kawa|mako|foot')
judge "$out" "$rc" "$cores" "$mins"
