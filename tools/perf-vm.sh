#!/usr/bin/env bash
# tools/perf-vm.sh — the VM baselines of docs/performance.md §3 (r28 s68b): a tree applied on a
# harness VM's built state, then RUNS real reboots (`systemctl reboot`), the desktop started each
# time by greetd's initial session (no password), and per boot: systemd-analyze (firmware, loader,
# kernel, initrd, userspace), session → bar (dwl's start to waybar's, from /proc starttime: the bar's
# process, not its first frame), then after a gap drawn from the seed, 30 s untouched: CPU busy %
# (/proc/stat), wake-ups per s of the desktop's processes (dwl, waybar, foot, kawa-*: /proc/PID/
# schedstat's run count), their PSS (smaps_rollup). Once: disk after install (df, du, journal).
#   bash tools/perf-vm.sh [VM] [RUNS] [SEED] [TREE]   (f45, 10, from date, this repo)
# Writes ~/.cache/fedokawaii-perf/vm-<VM>-<date-time>/: header, runs.tsv (every run), chain.txt
# (the first boot's critical-chain), disk.txt, report.txt (median, p95, MAD per metric).
# Exit 0 · 1 a boot or the desktop did not come up · 2 the VM could not be reached or applied.
set -u
here=$(cd "$(dirname "$0")" && pwd)
vm=${1:-f45} runs=${2:-10} seed=${3:-$(date +%s)} tree=${4:-$(cd "$here/.." && pwd)}
out=$HOME/.cache/fedokawaii-perf/vm-$vm-$(date +%Y%m%d-%H%M%S); mkdir -p "$out"
run() { bash "$here/vm-run.sh" "$vm" "$@"; }
RANDOM=$seed
{ bash "$here/vm-snap.sh" "$vm" revert pressed && bash "$here/vm-snap.sh" "$vm" start \
    && run --wait 600 && run --apply "$tree"; } >"$out/apply.log" 2>&1 \
  || { echo "perf-vm: $vm could not be reached or applied ($out/apply.log)" >&2; exit 2; }
printf '%s\n' '' '[initial_session]' 'command = "/usr/local/bin/start-dwl"' 'user = "fkuser"' \
  | run 'grep -q "^\[initial_session\]" /etc/greetd/fedokawaii.toml || sudo tee -a /etc/greetd/fedokawaii.toml >/dev/null'
{ echo "perf-vm $vm · runs $runs · seed $seed · tree $(git -C "$tree" rev-parse --short HEAD) · $(date '+%F %T %z')"
  run 'echo "kernel $(uname -r) · $(nproc) cpus · $(free -m | awk "/^Mem/{print \$2}") MiB · fedora $(rpm -E %fedora) · mood $(cat ~/.config/fedokawaii/mood 2>/dev/null || echo default)"'
  echo "host load $(cut -d' ' -f1-3 /proc/loadavg) · host top 5 by CPU:"; ps -eo pcpu=,comm= --sort=-pcpu | head -5
} >"$out/header" 2>&1
run 'sudo bash -s' >"$out/disk.txt" 2>&1 <<'DISK'
df -B1 --output=used,size / | tail -1 | awk '{print "root used " $1 " of " $2}'
for d in /usr /var /home /boot; do du -sxB1 "$d" 2>/dev/null; done
journalctl --disk-usage
DISK
printf 'run\tgap\tfirmware\tloader\tkernel\tinitrd\tuserspace\tsession_to_bar\tidle_cpu_pct\twakeups_per_s\tpss_mib\tprocs\n' >"$out/runs.tsv"
red=0
for i in $(seq "$runs"); do
  gap=$((5 + RANDOM % 16))
  run 'sudo systemctl reboot' >/dev/null 2>&1; sleep 15
  run --wait 600 >/dev/null 2>&1 || { echo "run $i: no ssh after reboot" >>"$out/header"; red=1; break; }
  line=$(run "bash -s -- $gap $i" 2>>"$out/err.log" <<'MEASURE'
gap=$1 i=$2
for _ in $(seq 120); do systemd-analyze time >/dev/null 2>&1 && break; sleep 1; done
for _ in $(seq 60); do pgrep -x waybar >/dev/null && break; sleep 1; done
pgrep -x waybar >/dev/null || { echo NODESKTOP; exit 1; }
[[ $i == 1 ]] && systemd-analyze critical-chain >/tmp/chain.txt 2>&1
t=$(systemd-analyze time | head -1)
num() { sed -n "s/.* \([0-9.]*\(min\|s\|ms\)\) ($1).*/\1/p" <<<"$t" | awk '{v=$1; if (v ~ /ms$/) v/=1000; else if (v ~ /min$/) v*=60; else v+=0; print v+0}'; }
st() { awk -v hz="$(getconf CLK_TCK)" '{sub(/.*\) /,""); print $20/hz}' "/proc/$1/stat"; }
s2b=$(awk -v a="$(st "$(pgrep -xo dwl)")" -v b="$(st "$(pgrep -xo waybar)")" 'BEGIN{printf "%.3f", b-a}')
sleep "$gap"
pids() { ps -u "$USER" -o pid=,comm= | awk '$2 ~ /^(dwl|waybar|foot|kawa-)/ {print $1}'; }
mapfile -t P < <(pids)
runs() { local s=0 p; for p in "${P[@]}"; do [[ -r /proc/$p/schedstat ]] && s=$((s + $(cut -d' ' -f3 "/proc/$p/schedstat"))); done; echo $s; }
cpu() { awk '/^cpu /{b=0; for(k=2;k<=NF;k++) b+=$k; print b, $5+$6}' /proc/stat; }
read -r t0 i0 < <(cpu); w0=$(runs); sleep 30; read -r t1 i1 < <(cpu); w1=$(runs)
pss=0; for p in "${P[@]}"; do v=$(sudo awk '/^Pss:/{print $2}' "/proc/$p/smaps_rollup" 2>/dev/null); pss=$((pss + ${v:-0})); done
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$gap" "$(num firmware)" "$(num loader)" "$(num kernel)" "$(num initrd)" "$(num userspace)" "$s2b" \
  "$(awk -v a=$((t1 - t0)) -v b=$((i1 - i0)) 'BEGIN{printf "%.2f", 100 * (a - b) / a}')" "$(awk -v d=$((w1 - w0)) 'BEGIN{printf "%.1f", d / 30}')" \
  "$(awk -v k=$pss 'BEGIN{printf "%.1f", k / 1024}')" "${#P[@]}"
MEASURE
)
  [[ $line == NODESKTOP || -z $line ]] && { echo "run $i: the desktop did not come up" >>"$out/header"; red=1; continue; }
  printf '%s\t%s\n' "$i" "$line" >>"$out/runs.tsv"
  [[ $i == 1 ]] && run 'cat /tmp/chain.txt' >"$out/chain.txt" 2>&1
done
run 'sudo sed -i "/^\[initial_session\]/,\$d" /etc/greetd/fedokawaii.toml' >/dev/null 2>&1
bash "$here/vm-snap.sh" "$vm" stop >/dev/null 2>&1
python3 -I -B - "$out/runs.tsv" >"$out/report.txt" <<'STATS'
import csv, statistics as st, sys
rows = list(csv.DictReader(open(sys.argv[1]), delimiter='\t'))
print(f"{'metric':16} {'runs':>4} {'median':>9} {'p95':>9} {'MAD':>8}")
for k in list(rows[0])[2:] if rows else []:
    v = sorted(float(r[k]) for r in rows if r[k] not in ('', None))
    if not v: print(f"{k:16} {0:>4}  (none)"); continue
    m = st.median(v); mad = st.median(abs(x - m) for x in v)
    p95 = v[min(len(v) - 1, int(round(0.95 * (len(v) - 1))))]
    print(f"{k:16} {len(v):>4} {m:>9.3f} {p95:>9.3f} {mad:>8.3f}")
STATS
cat "$out/header" "$out/report.txt"
echo "PERF-VM $([[ $red == 0 ]] && echo green || echo red) · $out"
exit "$red"
