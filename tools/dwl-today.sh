#!/usr/bin/env bash
# tools/dwl-today.sh — the path of a dwl built from the repository as it is now: src/dwl/dwl.patch
# and config.h on the pinned commit (fedokawaii.conf DWL_COMMIT, from ~/.local/src/dwl's objects, no
# network), made as setup makes it (lib/manifest.sh DWL_MAKE, the kept wlroots). Not the edited tree
# ~/.local/src/dwl, which round 28 leaves behind the patch. Built once per sha256 of what it is made
# from, in ~/.cache/r28/dwl-today/SUM/ (the whole tree: config.h beside the binary, --asan rebuilds
# it); older builds there are removed. The headless tools' default dwl (hl-dwl.sh, kit.sh, …).
#   bash tools/dwl-today.sh        → …/dwl on stdout (the build's output on stderr)
# Exit 0 · 1 the build failed · 2 nothing to build from (no ~/.local/src/dwl, no kept wlroots).
set -u
repo=$(cd "$(dirname "$0")/.." && pwd)
pin() { sed -n "s/^$1=\"\\([^\"]*\\)\".*/\\1/p" "$repo/fedokawaii.conf"; }
. "$repo/lib/manifest.sh"
src=$HOME/.local/src/dwl c=$(pin DWL_COMMIT) v=$(pin DWL_WLROOTS)
wlr=/usr/local/lib/fedokawaii-wlroots-$v cache=$HOME/.cache/r28/dwl-today
[[ -e $src/.git && -r $wlr/cflags && -n $c ]] || { echo "dwl-today: nothing to build from ($src, $wlr)" >&2; exit 2; }
sum=$({ cat "$repo/src/dwl/config.h" "$repo/src/dwl/dwl.patch"; printf '%s\n' "$c" "${DWL_MAKE[@]}" "$wlr"; } | sha256sum | cut -c1-16)
d=$cache/$sum
[[ -x $d/dwl ]] && { printf '%s\n' "$d/dwl"; exit 0; }
mkdir -p "$cache" && t=$(mktemp -d "$cache/.build.XXXXXX") || exit 1
{
  git -C "$src" archive "$c" | tar -x -C "$t" && git -C "$t" init -q && git -C "$t" apply - <"$repo/src/dwl/dwl.patch" \
    && cp "$repo/src/dwl/config.h" "$t/" \
    && make -s -C "$t" -j"$(nproc)" "${DWL_MAKE[@]}" "WLR_INCS=$(<"$wlr/cflags")" \
      "WLR_LIBS=-L$wlr/lib -lwlroots-$v -Wl,--disable-new-dtags,-rpath,$wlr/lib"
} >&2 || { rm -rf "$t"; echo "dwl-today: the build failed" >&2; exit 1; }
rm -rf "$d" && mv "$t" "$d" || exit 1
for o in "$cache"/*; do [[ $o != "$d" ]] && rm -rf "$o"; done
printf '%s\n' "$d/dwl"
