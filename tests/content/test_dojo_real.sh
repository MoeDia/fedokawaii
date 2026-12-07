#!/usr/bin/env bash
# tests/content/test_dojo_real.sh — the REAL box (rootless podman, the image already built; no
# network): Python, Bash, gcc with AddressSanitizer, cargo, psql, a page on localhost, the
# checker time limit, the process cap, reset keeping files. Own container/volumes/folder/ports
# (DOJO_NAME=dojotest), so the owner's dojo is never touched. Skips when podman or the image is missing.
. "$(dirname "$0")/lib.sh"
command -v podman >/dev/null || { echo "test_dojo_real: skipped (no podman)"; exit 0; }
REAL=${REAL_HOME:-$(getent passwd "$(id -u)" | cut -d: -f6)}
rel=$(. /etc/os-release; echo "$VERSION_ID")
HOME=$REAL podman image exists "localhost/dojo:f$rel" || { echo "test_dojo_real: skipped (the image is not built)"; exit 0; }

D=$(mktemp -d /dev/shm/dojotest.XXXXXX)
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd); dojo() { "$ROOT/bin/dojo" "$@"; }
podman tag "localhost/dojo:f$rel" "localhost/dojotest:f$rel"
export HOME=$REAL DOJO_IMAGE=localhost/dojotest:f$rel DOJO_NAME=dojotest DOJO_DIR=$D DOJO_PORTS=8200-8209 DOJO_DBPORT=5499 DOJO_PIN=$D/.pin
box() { (cd "$D/p" && dojo run "$@" 2>&1); }
cleanup() { podman rm -f dojotest >/dev/null 2>&1; podman volume rm -f dojotest-home dojotest-pg >/dev/null 2>&1; podman rmi -f "localhost/dojotest:f$rel" >/dev/null 2>&1; rm -rf "$D"; }
trap cleanup EXIT
mkdir -p "$D/p"

case_ "python and bash run in the box"
has "$(box python3 -c 'print(6*7)')" "42"
has "$(box bash -c 'echo $((6*7))')" "42"

case_ "gcc with AddressSanitizer catches an overflow"
printf '#include <stdlib.h>\nint main(void){char*p=malloc(4);p[4]=1;return 0;}\n' >"$D/p/a.c"
out=$(box bash -c 'gcc -g -fsanitize=address a.c -o a && ./a'); has "$out" "heap-buffer-overflow"

case_ "cargo builds and runs"
box bash -c 'cargo new --quiet hi --offline && cd hi && cargo run --quiet --offline' | grep -q "Hello, world" && _ok || _no "cargo"

case_ "psql reaches the database"
dojo db >/dev/null 2>&1; has "$(box psql -tAc 'select 6*7')" "42"

case_ "a page served in the box answers on localhost"
echo ok >"$D/p/index.html"
(cd "$D/p" && setsid -f "$ROOT/bin/dojo" run -t 8 -- python3 -m http.server 8200 --bind 0.0.0.0 >/dev/null 2>&1)
for _ in 1 2 3 4 5 6 7 8 9 10; do out=$(curl -s --max-time 1 http://127.0.0.1:8200/index.html) && [[ -n $out ]] && break; sleep 1; done
has "$out" "ok"

case_ "the checker time limit stops a runaway; a fork bomb is held by the process cap"
s=$SECONDS; box -t 2 bash -c 'while :; do :; done'; (( SECONDS - s < 12 )) && _ok || _no "no stop"
box -t 10 bash -c 'for i in $(seq 1 3000); do sleep 5 & done; wait' >/dev/null 2>&1
has "$(box echo alive)" "alive"

case_ "reset keeps the files"
echo keep >"$D/p/keep.txt"
dojo reset >/dev/null 2>&1; [[ -f $D/p/keep.txt ]] && _ok || _no "reset deleted"
has "$(box python3 -c 'print(1)')" "1"

case_ "reset rebuilds the box: a package, a home file and a table made before it are gone, the tools are back"
dojo db >/dev/null 2>&1; box psql -qc 'create table marker(x int)' >/dev/null
box bash -c 'echo m >"$HOME/marker"; mkdir -p "$HOME/.local/bin"; echo "#!/bin/sh" >"$HOME/.local/bin/mytool"' >/dev/null
has "$(box psql -tAc "select to_regclass('marker')")" "marker"
dojo reset >/dev/null 2>&1; dojo db >/dev/null 2>&1
[[ -z $(box bash -c 'ls "$HOME/marker" "$HOME/.local/bin/mytool" 2>/dev/null') ]] && _ok || _no "home file survived the reset"
[[ -z $(box psql -tAc "select to_regclass('marker')") ]] && _ok || _no "the table survived the reset"
for t in gcc cargo psql python3; do box bash -c "command -v $t" | grep -q "$t" && _ok || _no "$t missing after reset"; done

done_
