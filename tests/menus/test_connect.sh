#!/usr/bin/env bash
# tests/menus/test_connect.sh — kawa-jellyfin (S204.3): the connect window's pages (the panel a stand-in that answers
# as told), the address from the default route (ip a stand-in), the QR code's modules, copy, and a Quick Connect code
# signed in through Jellyfin's API (a stand-in server of its calls: jellyfin_standin.py) — a code it knows, one it does
# not, a user with a password, no server, no network.
. "$(dirname "$0")/../lib/harness.sh"
. "$(dirname "$0")/lib.sh"
. "$REPO/configs/home/.config/fedokawaii/icons.sh"
T=$'\t'

setup() {
  menus_sandbox
  stub ip '[ "$*" = "-4 route get 1.1.1.1" ] || exit 1; [ -f "$W/offline" ] && exit 2; echo "1.1.1.1 via 10.0.0.1 dev enp8s0 src 10.0.0.42 uid 1000"'
  stub wl-copy 'cat >"$W/clip"'
  export W=$TMP/w JF=$TMP/jf; mkdir -p "$W" "$JF"
  ( python3 -I "$REPO/tests/menus/jellyfin_standin.py" "$JF" & echo $! >"$JF/pid" )   # (not this shell's job: no "Killed" said)
  on_exit "kill $(cat "$JF/pid") 2>/dev/null"
  local _; for _ in {1..100}; do [[ -s $JF/port ]] && break; sleep 0.02; done
  export KAWA_JELLYFIN_URL=http://127.0.0.1:$(cat "$JF/port")
}
jf() { kawa-jellyfin "$@"; }
reqs() { cut -d' ' -f1,2 "$JF/log" 2>/dev/null | sed 's/?.*//' | tr '\n' '|'; }

case_ "--address: the source of the default route, port 8096; no route: exit 1, said"
setup; eq "$(jf --address)" "http://10.0.0.42:8096"
touch "$W/offline"; rc 1 jf --address; has "$(jf --address 2>&1)" "no network"
case_ "wrong use: exit 2; --help: the header"
setup; rc 2 jf; rc 2 jf --authorize; rc 2 jf --connect x; rc 2 jf --nope
has "$(jf --help)" "kawa-jellyfin --connect"

case_ "the window, in the family: the QR code, the address, the server's name, then copy (c) and quick connect (q) with their signs; it stays (its pages in place) and opens on its first row (no --select)"
setup; answer esc; rc 0 jf --connect
mapfile -t L < <(fz_rows)
eq "${#L[@]}" 6 "six lines: the code, two lines, the air, two rows"
eq "${L[1]}" "note${T}http://10.0.0.42:8096"; eq "${L[2]}" "foot${T}fedokawaii"; eq "${L[3]}" ""
eq "${L[4]}" "row$T$ICON_SIGN_COPY_BAR${T}copy address$T$T${T}c"
eq "${L[5]}" "row$T$ICON_SIGN_CONNECT_BAR${T}quick connect$T$T${T}q"
eq "$(fz_arg family)" set; eq "$(fz_arg index)" set; eq "$(fz_arg stay)" set; eq "$(fz_arg select)" ""
eq "$(fz_arg prompt)" "" "no field on the first page"
case_ "…the code: 25 rows of 25 modules (version 2, level L), qrencode's own for the address"
q=${L[0]#qr$T}
eq "${L[0]%%$T*}" qr
eq "$(tr ',' '\n' <<<"$q" | awk '{print length}' | sort -u | tr '\n' ' ')" "25 " "every row 25 modules"
eq "$(tr ',' '\n' <<<"$q" | wc -l)" 25
eq "$(tr -d '01,' <<<"$q")" "" "0s and 1s only"
eq "$q" "$(qrencode -t ASCII -m 0 -l L -v 2 -- http://10.0.0.42:8096 | sed 's/##/1/g; s/  /0/g' | paste -sd,)"
eq "${q:0:7}" 1111111 "the finder's top row"
case_ "…an address wider than the band (27 letters: 255.255.255.200): the address alone, no http:// (every app takes it so); the code still version 2"
setup; stub ip 'echo "1.1.1.1 via 192.168.100.1 dev enp8s0 src 192.168.100.200 uid 1000"'; answer esc; jf --connect
mapfile -t L < <(fz_rows); eq "${L[1]}" "note${T}192.168.100.200:8096"
eq "$(tr ',' '\n' <<<"${L[0]#qr$T}" | wc -l)" 25 "the code holds the whole http:// address"

case_ "copy: the address on the clipboard, the page again in place with \"copied\" on its row, the cursor on it"
setup; answer "pick copy address" esc; jf --connect
eq "$(cat "$W/clip")" "http://10.0.0.42:8096"
eq "$(fz_n)" 2 "a second page"; has "$(fz_rows 2)" "copy address$T${T}copied${T}c"; eq "$(fz_arg select 2)" 4

case_ "quick connect: a field (the code), the six characters typed signed in through the API — signed in as dia with no password, the code authorized with that token, the session ended — then the first page again, \"signed in\" on its row, the cursor on it"
setup; answer "pick quick connect" "typed 123456" esc; jf --connect
has "$(fz_args 2 | tr '\n' ' ')" "--prompt  " "page 2: a field, nothing before what is typed"; eq "$(fz_arg ghost 2)" "six characters"; eq "$(fz_arg family 2)" set; eq "$(fz_arg stay 2)" set
eq "$(fz_rows 2)" "foot${T}the code on the new device"
eq "$(reqs)" "GET /System/Info/Public|POST /Users/AuthenticateByName|POST /QuickConnect/Authorize|POST /Sessions/Logout|"
has "$(cat "$JF/log")" "POST /QuickConnect/Authorize?code=123456 tok-1"
has "$(cat "$JF/log")" "POST /Sessions/Logout tok-1"
has "$(fz_rows 3)" "quick connect$T${T}signed in${T}q"; eq "$(fz_arg select 3)" 5
case_ "…a code it does not know: the field again, \"no such code: try again\"; the next right one signs in"
setup; answer "pick quick connect" "typed 999999" "typed 123456" esc; jf --connect
eq "$(fz_rows 3)" "foot${T}no such code: try again"; has "$(fz_rows 4)" "signed in"
case_ "…spaces typed are dropped; what is no code (a slash, a dot) asks nothing of the server"
setup; answer "pick quick connect" "typed 123 456" esc; jf --connect; has "$(fz_rows 3)" "signed in"
setup; answer "pick quick connect" "typed ../x" esc; jf --connect
eq "$(fz_rows 3)" "foot${T}no such code: try again"; lacks "$(cat "$JF/log")" "Authenticate"
case_ "…a user with a password now: the web page does it, the window says so; Esc on the field closes, exit 0"
setup; touch "$JF/password"; answer "pick quick connect" "typed 123456" esc; rc 0 jf --connect
eq "$(fz_rows 3)" "foot${T}password set: use the web"
lacks "$(cat "$JF/log")" "QuickConnect"

case_ "--authorize CODE: 0 signed in, 1 no such code (said)"
setup; rc 0 jf --authorize 123456; rc 1 jf --authorize 111111; has "$(jf --authorize 111111 2>&1)" "no such code"

case_ "no server: the window says so (and where to look), nothing else on it; no network: the same; exit 1"
setup; export KAWA_JELLYFIN_URL=http://127.0.0.1:9; answer esc; rc 1 jf --connect
eq "$(fz_rows | tr '\n' '|')" "note${T}jellyfin does not answer|foot${T}systemctl status jellyfin|"
eq "$(fz_arg stay)" "" "nothing to page"
setup; touch "$W/offline"; answer esc; rc 1 jf --connect
eq "$(fz_rows | tr '\n' '|')" "note${T}no network|foot${T}connect a cable or a wi-fi|"

case_ "every line fits the family's band (214 px: 26 letters of the face), the longest address too"
for t in "http://192.168.100.20:8096" "the code on the new device" "no such code: try again" "password set: use the web" \
         "jellyfin does not answer" "systemctl status jellyfin" "connect a cable or a wi-fi" "fedokawaii"; do
  ((${#t} <= 26)) && _ok || _no "$t: ${#t} letters"
done

done_
