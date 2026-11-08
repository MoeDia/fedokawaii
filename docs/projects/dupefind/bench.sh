#!/bin/sh
# Time dupefind against `captures dupes` on the same synthetic folder.
# usage: ./bench.sh [files] (default 3000); runs ../captures from its folder
set -eu
n=${1:-3000}
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
head -c 4000000 /dev/urandom > "$dir/big0"
i=0
while [ "$i" -lt "$n" ]; do
    head -c $((20000 + i % 50)) /dev/urandom > "$dir/f$i"
    [ $((i % 10)) -eq 0 ] && cp "$dir/f$i" "$dir/copy$i"
    [ $((i % 500)) -eq 0 ] && cp "$dir/big0" "$dir/bigcopy$i"
    i=$((i + 1))
done
cargo build --release -q
t() { s=$(date +%s%N); "$@" >/dev/null || true; e=$(date +%s%N); echo "$1: $(( (e - s) / 1000000 )) ms"; }
t ./target/release/dupefind "$dir"
PYTHONPATH=../captures t python3 -B -m captures dupes "$dir"
