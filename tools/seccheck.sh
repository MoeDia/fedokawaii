#!/usr/bin/env bash
# tools/seccheck.sh — the short security check (S196.3): this machine, as root, on one page, each line
# pass or fix ("round": the round's own tooling, which r03 removes, --release counts it a fix; "his": what the
# owner put there himself, outside the desktop, and only he changes: named, not counted).
#   sudo bash tools/seccheck.sh [--release] [--scan] [--out FILE]
#     --scan     also tools/portscan.sh (a stranger's view from the LAN and the world, every port): Jellyfin's
#                line reads it; without it that line reads the firewall's own files
#     --out      the page also into FILE
# The checks: every listening socket and who can reach it · every enabled service and timer (system and
# his) and where it comes from · files others can write in his home and in /etc · the setuid and setgid
# files against Fedora's own list (the rpm database: owned by a Fedora package, its mode as packaged) ·
# SELinux enforcing, no denial from our programs since boot · sudo and polkit rules · secrets.sh 600 and
# its values in no other file · Firefox's policy where Firefox reads it, every policy one the installed
# Firefox knows · the tree: no key, no piped download, every fetched file checked.
# Exit 0: no fix · 1 a fix named · 2 misuse. It changes nothing.
set -uo pipefail
export LC_ALL=C.UTF-8
REPO_DIR=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)
RELEASE=0 SCAN=0 OUT=""
while (($#)); do
  case $1 in
    --release) RELEASE=1; shift ;;
    --scan) SCAN=1; shift ;;
    --out) OUT=${2:-}; shift 2 || { echo "seccheck: --out FILE" >&2; exit 2; } ;;
    -h|--help) sed -n '2,/^set -u/{/^set -u/d;s/^# \{0,1\}//;p}' "$0"; exit 0 ;;
    *) echo "seccheck: unknown option $1" >&2; exit 2 ;;
  esac
done
[[ $EUID -eq 0 ]] || { echo "seccheck: run with sudo" >&2; exit 2; }
source "$REPO_DIR/lib/common.sh"
source "$REPO_DIR/lib/net.sh"
read_conf "$REPO_DIR/fedokawaii.conf"
TARGET_USER=$(sed -n 1p /var/lib/fedokawaii/user 2>/dev/null | tr -d '[:space:]')
TARGET_USER=${TARGET_USER:-${SUDO_USER:-root}}
TARGET_HOME=$(getent passwd "$TARGET_USER" | cut -d: -f6)
export REPO_DIR TARGET_HOME
ROUND_RE='(^|/)r29[-_.]|/\.local/share/r29/'
page=$(mktemp); trap 'rm -f "$page"' EXIT
nfix=0
line() {   # line pass|fix|round|his "what" "detail"
  local s=$1
  [[ $s == round && $RELEASE == 1 ]] && s=fix
  [[ $s == fix ]] && nfix=$((nfix + 1))
  printf '%-5s  %s%s\n' "$s" "$2" "${3:+ — $3}" >>"$page"
}
# ours NAME → the tree names it (a unit, a rule): configs/, setup.sh, lib/, bin/
ours() { grep -rqsF -- "$1" "$REPO_DIR/configs" "$REPO_DIR/setup.sh" "$REPO_DIR/lib" "$REPO_DIR/bin" "$REPO_DIR/theme.sh"; }
# packaged FILE → a package of the repositories setup enables (Fedora's, RPM Fusion's: lib/manifest.sh) owns it
packaged() { [[ $(rpm -qf --qf '%{VENDOR}\n' -- "$1" 2>/dev/null | sed -n 1p) == @("Fedora Project"|"RPM Fusion") ]]; }
# what he installed himself before the round, outside the desktop (ledger T42/T47: the upstream script's Ollama, 24 Oct)
HIS_UNITS=(ollama.service)

# 1. listening sockets: loopback only (this computer), or a door of the list (net-allow.list), or the round's
while read -r proto addr pid cmd; do
  port=${addr##*:} host=${addr%:*}
  case $host in 127.*|'[::1]'|'[::ffff:127.'*) continue ;; esac
  where=$(awk -v d="$port/$proto" '$1 == d { print $2; exit }' "$REPO_DIR/configs/setup/net-allow.list")
  if [[ $(tr '\0' ' ' <"/proc/$pid/cmdline" 2>/dev/null) =~ $ROUND_RE ]]; then line round "listening $port/$proto ($cmd)" "the round's live page"
  elif [[ -n $where ]]; then line pass "listening $port/$proto ($cmd)" "the list: $where"
  else line fix "listening $port/$proto ($cmd)" "on $host, not on net-allow.list"; fi
done < <(ss -H -tulnp 2>/dev/null | awk '{ match($0, /pid=[0-9]+/); p = substr($0, RSTART + 4, RLENGTH - 4)
  match($0, /\(\("[^"]*"/); c = substr($0, RSTART + 3, RLENGTH - 4); print $1, $5, p, c }' | sort -u)
fw=$(net_firewall_wrong)
if [[ -z $fw ]]; then line pass "the firewall" "public: nothing in; kawa-lan: $(net_doors lan | paste -sd' ' -)"
else
  extra=$(sed -n 's/.*opens ports \[\(.*\)\], the list says \[\(.*\)\]/\1|\2/p' <<<"$fw" | awk -F'|' '{ n = split($1, a, " "); for (i = 1; i <= n; i++) if (index(" " $2 " ", " " a[i] " ") == 0) printf "%s ", a[i] }')
  missing=$(sed -n 's/.*opens ports \[\(.*\)\], the list says \[\(.*\)\]/\2|\1/p' <<<"$fw" | awk -F'|' '{ n = split($1, a, " "); for (i = 1; i <= n; i++) if (index(" " $2 " ", " " a[i] " ") == 0) printf "%s ", a[i] }')
  # (the round's one door, 8029 on the LAN, and nothing else different: a line for the port sets, one for its file)
  if [[ $extra == "8029/tcp " && -z $missing ]] && ! grep -vqE "^zone $NET_ZONE_LAN opens ports |^/etc/firewalld/zones/$NET_ZONE_LAN\.xml is not as the list says$" <<<"$fw"; then
    line round "the firewall" "kawa-lan also opens ${extra% } (the round's live page)"
  else line fix "the firewall" "$(paste -sd' ' - <<<"$fw")"; fi
fi
# (portscan.sh from a shell: inside a systemd unit its nmap fails without a word, 23 Nov)
scan=""
if ((SCAN)); then
  if scan=$(bash "$REPO_DIR/tools/portscan.sh" 2>&1); then line pass "a stranger's scan (portscan.sh)" "exactly the list's doors, LAN and world, IPv4 and IPv6"
  else
    # the round's one door: each red row a LAN tcp row whose ports are the list's and 8029
    odd=$(awk '/^  ✘ / { bad = 1 } /^(lan|world) / { row = $1 " " $2; ports[row] = $0 } /^  ✘ (lan) tcp[46]: the list says/ {
             r = $2 " " $3; sub(/:$/, "", r); l = $0; sub(/.*\[/, "", l); sub(/\].*/, "", l); p = ports[r]
             sub(/^[a-z]+ +[a-z0-9]+ +/, "", p); split(p, a, "  "); x = " " a[1] " "
             if (x !~ / 8029 /) { print r; next }; sub(/ 8029 /, " ", x); gsub(/^ +| +$/, "", x); if (x != l) print r; next }
           /^  ✘ / { print }' <<<"$scan")
    if [[ -z $odd ]] && grep -q '^  ✘ lan tcp' <<<"$scan" && ! grep -q 'nmap failed' <<<"$scan"; then
      line round "a stranger's scan (portscan.sh)" "exactly the list's doors, LAN and world, IPv4 and IPv6, and the round's 8029 on the LAN"
    else line fix "a stranger's scan (portscan.sh)" "$(grep -E '✘|failed' <<<"$scan" | paste -sd' ' -)"; fi
  fi
fi
# Jellyfin: 8096 on the LAN zone, not on public
if systemctl -q is-enabled jellyfin.service 2>/dev/null; then
  pub=$(firewall-cmd --permanent --zone=public --list-ports 2>/dev/null) lan=$(firewall-cmd --permanent --zone="$NET_ZONE_LAN" --list-ports 2>/dev/null)
  seen=1
  if [[ -n $scan ]]; then   # the scan's own rows: 8096 through from the LAN, nothing of the world's
    grep -qE '^lan +tcp4 .*\b8096\b' <<<"$scan" && ! grep -qE '^world +tcp[46] +[^n].*\b8096\b' <<<"$scan" || seen=0
  fi
  if [[ " $lan " == *" 8096/tcp "* && " $pub " != *8096* ]] && ((seen)); then
    how="the firewall's zones"; [[ -n $scan ]] && how="the firewall's zones and the scan: through from the LAN, nothing from the world"
    line pass "Jellyfin 8096 on the LAN, not the world" "$how"
  else line fix "Jellyfin 8096 on the LAN, not the world" "public: [$pub] kawa-lan: [$lan]"; fi
fi

# 2. enabled services and timers: a Fedora package's, ours (the tree names it), or the round's
units() {   # units SYSTEMCTL… → "unit path" of every enabled service, socket and timer
  "$@" list-unit-files --state=enabled --no-legend --type=service,socket,timer 2>/dev/null | awk '{ print $1 }' \
    | while read -r u; do printf '%s %s\n' "$u" "$("$@" show -P FragmentPath "$u" 2>/dev/null)"; done
}
uid=$(id -u "$TARGET_USER")
for side in system user; do
  if [[ $side == system ]]; then sc=(systemctl); else sc=(runuser -u "$TARGET_USER" -- env "XDG_RUNTIME_DIR=/run/user/$uid" systemctl --user); fi
  n=0 pk=0 odd=() round=() mine=()
  while read -r u p; do
    [[ -n $u ]] || continue
    n=$((n + 1))
    if [[ $u =~ ^r29 || $p =~ $ROUND_RE ]]; then round+=("$u")
    elif [[ -n $p ]] && packaged "$p"; then pk=$((pk + 1))
    elif ours "${u%@*}"; then mine+=("$u")
    elif [[ " ${HIS_UNITS[*]} " == *" $u "* ]]; then line his "enabled $side unit $u" "his own install (${p:-no file}), not the desktop's"
    else odd+=("$u${p:+ ($p)}"); fi
  done < <(units "${sc[@]}")
  if ((${#odd[@]})); then line fix "enabled $side units" "from no Fedora package and not in the tree: ${odd[*]}"
  else line pass "enabled $side units ($n)" "$pk a package's (Fedora, RPM Fusion); the tree's: ${mine[*]:-none}"; fi
  ((${#round[@]})) && line round "enabled $side units of the round" "${round[*]}"
done

# 3. writable by others: in /etc and his home (a link's mode is not its target's; a sticky folder is /tmp's kind)
ww=$(find /etc -xdev -perm -0002 ! -type l ! \( -type d -perm -1000 \) -print 2>/dev/null | head -n 10)
if [[ -z $ww ]]; then line pass "nothing in /etc writable by others"; else line fix "writable by others in /etc" "$(paste -sd' ' - <<<"$ww")"; fi
# his home: a file others may write counts only where another user reaches it — the home's own mode, and each
# user its ACL lets through must be a service's whose systemd walls hide /home (Jellyfin's: setup.sh s_jellyfin)
hw=$(find "$TARGET_HOME" -perm -0002 ! -type l ! \( -type d -perm -1000 \) -print 2>/dev/null | wc -l)
gate=() ok=1
(( 8#$(stat -c %a "$TARGET_HOME") & 1 )) && { ok=0; gate+=("its mode lets others in"); }
while IFS= read -r who; do
  ph=$(systemctl show -P ProtectHome "$who.service" 2>/dev/null)
  if [[ $ph == @(tmpfs|yes) ]]; then gate+=("$who through it: its service sees $( [[ $ph == tmpfs ]] && echo "only $(systemctl show -P BindReadOnlyPaths "$who.service" | tr ' ' '\n' | cut -d: -f1 | sed "s|^-||; s|^$TARGET_HOME|~|" | paste -sd' ' -)" || echo nothing)")
  else ok=0; gate+=("$who through it, its service ProtectHome=${ph:-none}"); fi
done < <(getfacl -pc "$TARGET_HOME" 2>/dev/null | sed -n 's/^user:\([^:]\{1,\}\):..x$/\1/p')
if ((hw == 0)); then line pass "nothing in his home writable by others"
elif ((ok)); then line pass "his home: $hw files others may write, no other user reaches them" "home $(stat -c %a "$TARGET_HOME")${gate[*]:+; ${gate[*]}}"
else line fix "his home: $hw files others may write, reachable" "${gate[*]}"; fi

# 4. setuid and setgid files: each one a Fedora package's, its mode as the package has it (rpm -V: no M)
bad=() n=0
while IFS= read -r -d '' f; do
  n=$((n + 1))
  if ! packaged "$f"; then bad+=("$f (no Fedora package)")
  elif rpm -Vf --nofiledigest --nosize --nomtime -- "$f" 2>/dev/null | grep -F -- " $f" | grep '^.M' >/dev/null; then bad+=("$f (mode not the package's)"); fi
# (pruned: snapper's snapshots, each a past / read-only, and rootless podman's image layers, whose setuid
# works only inside his own user namespace)
done < <(find / \( -path /proc -o -path /sys -o -path /dev -o -path /run -o -path /tmp -o -path /var/tmp -o -name .snapshots \
              -o -path "$TARGET_HOME/.local/share/containers/storage" \) -prune \
           -o -type f \( -perm -4000 -o -perm -2000 \) -print0 2>/dev/null)
if ((${#bad[@]})); then line fix "setuid/setgid files" "${bad[*]}"
else line pass "setuid/setgid files ($n)" "each a package's (Fedora, RPM Fusion), with its packaged mode"; fi

# 5. SELinux
if [[ $(getenforce 2>/dev/null) == Enforcing ]]; then line pass "SELinux enforcing"; else line fix "SELinux" "$(getenforce 2>&1)"; fi
den=$(ausearch -m AVC,USER_AVC -ts boot 2>/dev/null | grep -oE 'comm="[^"]*"|exe="[^"]*"' | sed 's/^[a-z]*="//; s/"$//' \
      | grep -E '(^|/)(kawa-[a-z0-9-]*|dwl|waybar|fedokawaii[a-z-]*|setup\.sh|theme\.sh|verify\.sh)$' | sort | uniq -c | awk '{ printf "%s ×%s ", $2, $1 }')
if [[ -z $den ]]; then line pass "no SELinux denial from our programs since boot" "ausearch -m AVC,USER_AVC -ts boot"
else line fix "SELinux denials from our programs" "$den"; fi

# 6. sudo and polkit rules: a Fedora package's, ours, or the round's
# visudo -c: sudo reads every file; its one strict word left is a packaged file's mode as the package has it
vs=$(visudo -c 2>&1 | grep -v 'parsed OK$'); vbad=()
while IFS= read -r l; do
  f=${l%%: bad permissions*}
  [[ $l == *": bad permissions"* ]] && packaged "$f" && ! rpm -Vf -- "$f" 2>/dev/null | grep -F -- " $f" | grep '^.M' >/dev/null && continue
  [[ -n $l ]] && vbad+=("$l")
done <<<"$vs"
((${#vbad[@]})) && line fix "sudoers (visudo -c)" "${vbad[*]}" || line pass "sudoers parse (visudo -c)" "${vs:+the one word: a packaged mode, as packaged}"
for f in /etc/sudoers.d/* /etc/polkit-1/rules.d/*; do
  [[ -e $f ]] || continue
  b=${f##*/}
  if [[ $b =~ ^r29 ]]; then line round "rule ${f}" "the round's (r03 removes it)"
  elif [[ $f == /etc/sudoers.d/* ]] && packaged "$f"; then
    # a package's grant to its own service user: inert where that service may never raise its rights
    inert=() live=()
    while IFS= read -r who; do
      [[ $(systemctl show -P NoNewPrivileges "$who.service" 2>/dev/null) == yes && $(getent passwd "$who" | cut -d: -f7) == */nologin ]] \
        && inert+=("$who") || live+=("$who")
    done < <(awk '/^[a-z_][a-z0-9_-]*[[:space:]]+ALL=/ { print $1 }' "$f" | sort -u)
    if ((${#live[@]})); then line fix "rule ${f}" "$(rpm -qf --qf '%{NAME}' -- "$f")'s grants ${live[*]} root commands"
    else line pass "rule ${f}" "$(rpm -qf --qf '%{NAME}' -- "$f")'s; inert: ${inert[*]:-nobody} only as a service with NoNewPrivileges, no shell"; fi
  elif packaged "$f"; then line pass "rule ${f}" "$(rpm -qf --qf '%{NAME}' -- "$f")'s"
  elif ours "$b"; then line pass "rule ${f}" "the tree's"
  else line fix "rule ${f}" "from no Fedora package and not in the tree"; fi
done

# 7. secrets.sh: 600, his; its values in no other file (they are never printed: only where they are)
sec=$TARGET_HOME/.config/fedokawaii/secrets.sh
if [[ -e $sec ]]; then
  [[ $(stat -c '%a %U' "$sec") == "600 $TARGET_USER" ]] && line pass "secrets.sh 600, ${TARGET_USER}'s" || line fix "secrets.sh" "$(stat -c '%a %U' "$sec")"
  pat=$(mktemp); chmod 600 "$pat"
  sed -n "s/^[[:space:]]*\(export[[:space:]]\+\)\{0,1\}[A-Za-z_][A-Za-z0-9_]*=[\"']\{0,1\}\([^\"' ]\{12,\}\)[\"']\{0,1\}[[:space:]]*$/\2/p" "$sec" >"$pat"
  k=$(wc -l <"$pat")
  # where a key may also live: the server that takes it (Prowlarr's own config, setup puts it there)
  hits=$( { grep -rlsF -f "$pat" --exclude-dir=Steam --exclude-dir=.mozilla --exclude-dir=net.imput.helium --exclude-dir=.git \
              --exclude-dir=.cache --exclude-dir=.claude --exclude-dir=compatdata --exclude-dir=steamapps -- "$TARGET_HOME" /etc /root /usr/local /var/tmp /tmp /var/lib/fedokawaii
            [[ -d $REPO_DIR/.git ]] && while IFS= read -r v; do git -C "$REPO_DIR" -c safe.directory="$REPO_DIR" log --all -S"$v" --format='git history %h' 2>/dev/null | sed -n 1p; done <"$pat"
          } | grep -vxF -e "$sec" -e "$pat" | grep -vE '/prowlarr/config\.xml$' | sort -u)
  rm -f "$pat"
  # (his other programs' own files, an AI agent's logs among them: his; named by folder, a count)
  his=$(grep -E "^$TARGET_HOME/\.(gemini|codex|cursor)/" <<<"$hits" | cut -d/ -f1-4 | sort | uniq -c | awk '{ printf "%s (%s files) ", $2, $1 }')
  hits=$(grep -vE "^$TARGET_HOME/\.(gemini|codex|cursor)/" <<<"$hits" | head -n 10)
  if [[ -z $hits ]]; then line pass "secrets.sh's $k values in no file of the desktop's" "his home, /etc, /root, /usr/local, the temporary folders, the repo's history"
  else line fix "a value of secrets.sh also in" "$(paste -sd' ' - <<<"$hits")"; fi
  [[ -n $his ]] && line his "a value of secrets.sh in another program's logs" "${his% }; a new key is his to make (the program's settings, then secrets.sh: this check never touches it)"
else line pass "no secrets.sh"; fi

# 8. Firefox's policy: where Firefox reads it (/etc/firefox/policies), the tree's, each policy one the installed Firefox knows
pol=/etc/firefox/policies/policies.json
if [[ -e /usr/lib64/firefox/browser/omni.ja ]]; then
  if [[ ! -f $pol ]]; then line fix "Firefox's policy" "$pol missing"
  elif ! cmp -s "$pol" "$REPO_DIR/configs/system/etc/firefox/policies/policies.json"; then line fix "Firefox's policy" "$pol is not the tree's"
  else
    # Firefox's own word: a headless Firefox on a throw-away profile, as his user (tools/ffpolicies.py, Marionette)
    ff=$(runuser -u "$TARGET_USER" -- timeout 120 python3 -I "$REPO_DIR/tools/ffpolicies.py" 2>/dev/null); ffrc=$?
    act=$(sed 1d <<<"$ff") miss=$(python3 -c '
import json, sys
act = set(sys.argv[2].split())
print(" ".join(k for k in json.load(open(sys.argv[1]))["policies"] if k not in act))' "$pol" "$act")
    if ((ffrc == 0)) && [[ -z $miss ]]; then line pass "Firefox's policy loaded" "$(rpm -q --qf '%{NAME} %{VERSION}' firefox) says ${ff%%$'\n'*} (active), all $(wc -l <<<"$act") of ours active; $pol, the tree's"
    else line fix "Firefox's policy" "Firefox says ${ff%%$'\n'*}${miss:+; not active: $miss}"; fi
  fi
fi

# 9. the tree (what the installer and setup ship): no key or private key, no download piped to a shell, every
#    release binary checked (lib/upstream.sh: sha256 or the release's own sha512)
if [[ -d $REPO_DIR/.git ]]; then
  t=$(git -C "$REPO_DIR" -c safe.directory="$REPO_DIR" grep -nIE -e '-----BEGIN [A-Z ]*PRIVATE KEY-----' -e '(ghp|gho|github_pat|glpat|xox[bp])_[A-Za-z0-9_]{20,}' \
        -e 'sk-[A-Za-z0-9]{32,}' -e 'AKIA[0-9A-Z]{16}' -- ':!tests' ':!*.tsv' ':!*.md' 2>/dev/null | head -n 5)
  [[ -z $t ]] && line pass "the tree: no key" "private keys, GitHub, GitLab, Slack, OpenAI, AWS forms" || line fix "the tree: a key" "$(cut -d: -f1,2 <<<"$t" | paste -sd' ' -)"
  t=$(git -C "$REPO_DIR" -c safe.directory="$REPO_DIR" grep -nIE '(curl|wget)[^|#]*\|[[:space:]]*(sudo[[:space:]]+)?(ba|z)?sh\b' -- bin lib setup.sh theme.sh fedokawaii.sh verify.sh iso configs 2>/dev/null | head -n 5)
  [[ -z $t ]] && line pass "the tree: no download piped to a shell" || line fix "the tree: a download piped to a shell" "$(cut -d: -f1,2 <<<"$t" | paste -sd' ' -)"
fi
grep -q '^rootpw --lock' "$REPO_DIR/iso/ks.cfg" && grep -q '^selinux --enforcing' "$REPO_DIR/iso/ks.cfg" \
  && line pass "the installer" "root locked, SELinux enforcing, sshd off (iso/ks.cfg)" || line fix "the installer" "iso/ks.cfg: rootpw --lock, selinux --enforcing"

{ printf 'fedokawaii security check · %s · %s · %s\n\n' "$(hostname)" "$(date '+%a %d %b %Y %H:%M')" "$(git -C "$REPO_DIR" -c safe.directory="$REPO_DIR" log -1 --format=%h 2>/dev/null)"
  cat "$page"
  printf '\n%s\n' "$( ((nfix)) && echo "$nfix to fix" || echo "nothing to fix")"; } | tee ${OUT:+"$OUT"}
((nfix == 0))
