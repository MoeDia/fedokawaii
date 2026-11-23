#!/usr/bin/env bash
# tools/jellyfin-vm-proof.sh — Quick Connect for real (S204.3), in a harness VM with Jellyfin installed (setup.sh
# s_jellyfin): this tree's wizard run again (Quick Connect on), then a new device played through Jellyfin's own API
# (its calls: the server's /api-docs/openapi.json) — it asks for a code (POST /QuickConnect/Initiate), this tree's
# kawa-jellyfin --authorize signs the code in, the device then holds a token for dia (AuthenticateWithQuickConnect,
# /Users/Me). Also: a code nobody asked for refused, no session of the connect window's left behind, --address.
#   bash tools/jellyfin-vm-proof.sh [VM]      (f45; started if it is off) → its summary on stdout
# Exit 0 held · 1 broken (the line says) · 2 the VM could not be reached
set -u
here=$(cd "$(dirname "$0")" && pwd) repo=$(cd "$(dirname "$0")/.." && pwd)
vm=${1:-f45}
run() { bash "$here/vm-run.sh" "$vm" "$@"; }
bash "$here/vm-snap.sh" "$vm" start >/dev/null 2>&1 && run --wait 600 >/dev/null || { echo "jellyfin-vm-proof: $vm not reachable" >&2; exit 2; }
run 'mkdir -p /tmp/jfp && cat >/tmp/jfp/kawa-jellyfin && chmod +x /tmp/jfp/kawa-jellyfin' <"$repo/bin/kawa-jellyfin" || exit 2
run 'cat >/tmp/jfp/wizard && chmod +x /tmp/jfp/wizard' <"$repo/configs/setup/kawa-jellyfin-wizard" || exit 2
run 'bash -s' <<'IN'
set -u
B=http://127.0.0.1:8096 red=0
say() { printf '%-5s %s\n' "$1" "$2"; [[ $1 == red ]] && red=1; return 0; }
j() { curl -fsS -m 5 -H 'Content-Type: application/json' "$@"; }
get() { python3 -c 'import sys,json;d=json.load(sys.stdin)
for k in sys.argv[1].split("."): d=d[k]
print(d)' "$1"; }
rpm -q jellyfin-server | sed 's/^/info  /'
sudo /tmp/jfp/wizard "$HOME" >/dev/null 2>&1 && say ok "the wizard ran again (safe twice)" || say red "the wizard failed"
[[ $(j "$B/QuickConnect/Enabled") == true ]] && say ok "Quick Connect enabled (GET /QuickConnect/Enabled: true)" || say red "Quick Connect is off"
TV='MediaBrowser Client="Jellyfin Android TV", Device="proof tv", DeviceId="jfp-tv-'$$'", Version="0.18"'
qc=$(j -X POST -H "Authorization: $TV" "$B/QuickConnect/Initiate") || { say red "Initiate refused"; exit 1; }
code=$(get Code <<<"$qc") secret=$(get Secret <<<"$qc")
say ok "the TV asks: code $code (${#code} characters)"
[[ $(j -H "Authorization: $TV" "$B/QuickConnect/Connect?secret=$secret" | get Authenticated) == False ]] && say ok "not signed in before the code" || say red "signed in before the code"
/tmp/jfp/kawa-jellyfin --authorize 000000 2>/dev/null && say red "a code nobody asked for was taken" || say ok "a code nobody asked for: refused (exit 1)"
/tmp/jfp/kawa-jellyfin --authorize "$code" && say ok "kawa-jellyfin --authorize $code: exit 0" || say red "kawa-jellyfin --authorize failed"
[[ $(j -H "Authorization: $TV" "$B/QuickConnect/Connect?secret=$secret" | get Authenticated) == True ]] && say ok "the TV's request: Authenticated true" || say red "the TV's request is not authenticated"
tok=$(j -X POST -H "Authorization: $TV" "$B/Users/AuthenticateWithQuickConnect" -d "{\"Secret\":\"$secret\"}" | get AccessToken) || tok=""
[[ $tok ]] && say ok "the TV holds a token (AuthenticateWithQuickConnect)" || say red "no token for the TV"
me=$(j -H "Authorization: $TV, Token=\"$tok\"" "$B/Users/Me" | get Name 2>/dev/null)
[[ $me == dia ]] && say ok "the TV is signed in as dia (GET /Users/Me), no password typed" || say red "the TV is signed in as [$me]"
admin=$(j -X POST -H 'Authorization: MediaBrowser Client="proof", Device="proof", DeviceId="jfp-admin", Version="1"' "$B/Users/AuthenticateByName" -d '{"Username":"dia","Pw":""}' | get AccessToken)
A="Authorization: MediaBrowser Client=\"proof\", Device=\"proof\", DeviceId=\"jfp-admin\", Version=\"1\", Token=\"$admin\""
n=$(j -H "$A" "$B/Sessions" | python3 -c 'import sys,json;print(sum(s.get("DeviceId")=="fedokawaii-connect" for s in json.load(sys.stdin)))')
[[ $n == 0 ]] && say ok "no session of the connect window left (its sign-in ended)" || say red "$n sessions of the connect window left"
# (the proof's own devices taken away again: the TV's and the admin's)
j -X DELETE -H "$A" "$B/Devices?id=jfp-tv-$$" >/dev/null 2>&1
j -X POST -H "$A" "$B/Sessions/Logout" >/dev/null 2>&1
a=$(/tmp/jfp/kawa-jellyfin --address) && [[ $a =~ ^http://[0-9.]+:8096$ ]] && say ok "--address: $a" || say red "--address: [$a]"
q=$(qrencode -t ASCII -m 0 -l L -v 2 -- "$a" | wc -l)
[[ $q == 25 ]] && say ok "its code: 25 rows (version 2)" || say red "its code: $q rows"
exit "$red"
IN
