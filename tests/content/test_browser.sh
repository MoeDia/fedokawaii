#!/usr/bin/env bash
# tests/content/test_browser.sh — kawa-browser, the launcher in ~/.local/bin that Super+B, links
# and a shell all go through: Firefox started on Wayland, every argument passed on as it is, its exit
# status back; --help, --is-open and --warm answered without starting it; Firefox missing says so.
# Firefox is a stand-in at /usr/bin/firefox under a made-up root (the launcher is run as a copy looking there).
. "$(dirname "$0")/lib.sh"

setup() {
  sandbox
  R=$TMP/root; mkdir -p "$R/usr/bin"
  sed -e "2,\$ s#/usr/bin/#$R/usr/bin/#g" "$REPO/bin/kawa-browser" >"$TMP/kawa-browser"
  chmod +x "$TMP/kawa-browser"
  export ARGS=$TMP/args
}
install_ff() {   # install_ff [STATUS] — a stand-in: its name, MOZ_ENABLE_WAYLAND, then each argument on a line
  printf '#!/bin/sh\nprintf "%%s\\n" "$0" "$MOZ_ENABLE_WAYLAND" "$@" >"$ARGS"\nexit %s\n' "${1:-0}" >"$R/usr/bin/firefox"; chmod +x "$R/usr/bin/firefox"
}
got() { cat "$ARGS" 2>/dev/null; }
B() { "$TMP/kawa-browser" "$@"; }

case_ "--help answers itself: the browser never started"
setup; install_ff; out=$(B --help 2>&1); eq "$?" 0 "$out"; has "$out" "kawa-browser"; [[ ! -e $ARGS ]] && _ok || _no "Firefox started"

case_ "the copy looks only under the made-up root"
setup
eq "$(grep -c "$R" "$TMP/kawa-browser")" "$(tail -n +2 "$REPO/bin/kawa-browser" | grep -cE '/usr/bin/')"

case_ "not installed: says so and how to get it, status 127, nothing started"
setup
out=$(B https://example.com 2>&1); r=$?
eq "$r" 127; has "$out" "Firefox is not installed (sudo dnf install firefox)"

case_ "installed: started on Wayland, the arguments exactly as given (order, spaces, quotes, \$(…), unicode, a leading dash)"
setup; install_ff
B; eq "$(got)" "$R/usr/bin/firefox
1"
B 'https://a.b/?q=x y' '$(id)' '"q"' 'é' --private-window
eq "$(got)" "$R/usr/bin/firefox
1
https://a.b/?q=x y
\$(id)
\"q\"
é
--private-window"

case_ "Firefox's own exit status comes back"
setup; install_ff 7; B x; eq "$?" 7

case_ "--is-open and --warm: answered without starting Firefox; --warm is 0"
setup; install_ff
B --warm; eq "$?" 0
B --is-open; r=$?; [[ $r == 0 || $r == 1 ]] && _ok || _no "status $r"
[[ ! -e $ARGS ]] && _ok || _no "Firefox started"

case_ "a home with a space and an accent (links open from there)"
setup; install_ff; HOME="$TMP/h é m" B https://x.y; eq "$?" 0; has "$(got)" "https://x.y"

case_ "every policy of ours does something in the installed Firefox: a handler in its own Policies.sys.mjs (sec1: Firefox 160 still accepts DisablePocket in its schema, and does nothing with it)"
oj=/usr/lib64/firefox/browser/omni.ja
if [[ -r $oj ]] && command -v unzip >/dev/null; then
  impl=$(unzip -p "$oj" modules/policies/Policies.sys.mjs 2>/dev/null)
  for k in $(python3 -c 'import json, sys; print(" ".join(json.load(open(sys.argv[1]))["policies"]))' "$REPO/configs/system/etc/firefox/policies/policies.json"); do
    grep -qE "^  $k: \{" <<<"$impl" && _ok || _no "$k: no handler in $(rpm -q firefox 2>/dev/null)"
  done
else _ok; fi

case_ "tracking protection is Firefox's own Strict (S119.2): its category, not a hand-picked set it calls custom (n09: social trackers were let through)"
p=$(python3 -c 'import json, sys; print(json.dumps(json.load(open(sys.argv[1]))["policies"]["EnableTrackingProtection"], sort_keys=True))' "$REPO/configs/system/etc/firefox/policies/policies.json")
eq "$p" '{"Category": "strict", "Locked": false}'
if [[ -r $oj ]] && command -v unzip >/dev/null; then
  unzip -p "$oj" modules/policies/policies-schema.json 2>/dev/null | python3 -c 'import json, sys; sys.exit("Category" not in json.load(sys.stdin)["properties"]["EnableTrackingProtection"]["properties"])' \
    && _ok || _no "the installed Firefox has no Category in EnableTrackingProtection"
else _ok; fi

done_
