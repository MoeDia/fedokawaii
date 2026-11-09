#!/usr/bin/env bash
# tools/regress/bar-titles.sh — never again a bar that grows with a title (r26-fu-4: 46 px with an
# Arabic, an emoji or a Thai title, whose fallback faces are taller than ours): the real bar on the
# real GPU, both themes, a real window under each title, then each as what plays (a stand-in player)
# — its rows the same to the pixel as with nothing there, the title really drawn, and a title longer than
# the bar pushing nothing off its place.
#   bash tools/regress/bar-titles.sh [KIT OPTION…]
# Exit 0 held · 1 broken (each title said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-titles.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
kit=() given=""
while (($#)); do case $1 in --bin) given=$2; shift 2 ;; *) kit+=("$1"); shift ;; esac; done
b=$out/bin; mkdir "$b"
if [[ -n $given ]]; then for f in "$given"/*; do ln -s "$(realpath "$f")" "$b/"; done; fi
: >"$out/feed"
cat >"$b/playerctl" <<STUB_END
#!/bin/sh
case "\$*" in
  *--follow*) exec tail -n +1 -f "$out/feed" ;;
  *metadata*) tail -n 1 "$out/feed" ;;
esac
STUB_END
printf '#!/bin/sh\nexec sleep 300\n' >"$b/pw-metadata"
printf '#!/bin/sh\nexec sleep 300\n' >"$b/cava"
chmod +x "$b"/playerctl "$b"/pw-metadata "$b"/cava
long="$(printf 'a very long title of many words that goes on %.0s' {1..12})"
titles=('مرحبا بالعالم — نافذة' '🎉 party 👍🏽 🇯🇵' 'สวัสดีชาวโลก ทดสอบ' '日本語のタイトル・テスト' 'A plain title' "$long")
{
  echo 'nap 1.5; shot empty 0,0 1920x40'
  for i in "${!titles[@]}"; do
    printf 'foot --title %q sh -c "exec sleep 30" & w=$!; nap 1.5; shot w%d 0,0 1920x40; kill "$w"; wait "$w" 2>/dev/null; nap 0.6\n' "${titles[i]}" "$i"
  done
  for i in "${!titles[@]}"; do
    printf 'printf "mpv\\037Playing\\037%%s\\037%%s\\037file:///v/a.mkv\\037\\n" %q %q >>%q; nap 1.5; shot p%d 0,0 1920x40\n' "${titles[i]}" "${titles[i]}" "$out/feed" "$i"
  done
} >"$out/play.sh"
fail=0
for th in dark light; do
  bash "$here/../kit.sh" --theme "$th" "${kit[@]}" --bin "$b" --time 200 --out "$out/$th" --play "$out/play.sh" play >"$out/kit-$th.log" 2>&1 \
    || { echo "bar-titles: the kit failed: $(tail -n 2 "$out/kit-$th.log")" >&2; exit 2; }
  : >"$out/feed"
  fibre=$HOME/.config/fedokawaii/themes/$th/kami-fibre.png
  [[ " ${kit[*]} " == *" --repo-art "* ]] && fibre=$here/../../configs/home/.config/fedokawaii/themes/$th/kami-fibre.png
  want=$(python3 -I "$here/shots.py" bar "$out/$th/empty.png" "$fibre" | grep '^rows ') || { echo "bar-titles: no bar measured" >&2; exit 2; }
  [[ $want == "rows 0+4 4+1 5+30 35+1 36+1 37+1 38+1" ]] || { echo "bar-titles ($th): the empty bar's $want" >&2; fail=1; }
  for n in w p; do for i in "${!titles[@]}"; do
    w=window; [[ $n == p ]] && w="what plays"
    got=$(python3 -I "$here/shots.py" bar "$out/$th/$n$i.png" "$fibre" | grep '^rows ')
    [[ $got == "$want" ]] || { echo "bar-titles ($th): $w [${titles[i]:0:40}]: $got (want $want)" >&2; fail=1; }
    # (however long: the clock in its place, the far tile on its hairline, nothing pushed off)
    [[ $(python3 -I "$here/shots.py" bar "$out/$th/$n$i.png" "$fibre" | grep '^tile ' | tail -n 1 | cut -d' ' -f3) == 1912 ]] \
      || { echo "bar-titles ($th): $w [${titles[i]:0:40}]: the far tile pushed off its place" >&2; fail=1; }
    [[ $(python3 -I "$here/shots.py" middle "$out/$th/$n$i.png" 13) == "$(python3 -I "$here/shots.py" middle "$out/$th/empty.png" 13)" ]] \
      || { echo "bar-titles ($th): $w [${titles[i]:0:40}]: the clock pushed off the middle" >&2; fail=1; }
    python3 -I "$here/shots.py" differ "$out/$th/empty.png" "$out/$th/$n$i.png" 60,4,1800,20 >/dev/null \
      || { echo "bar-titles ($th): $w [${titles[i]:0:40}] was not drawn" >&2; fail=1; }
  done; done
done
((fail)) && exit 1
echo "bar-titles: held — 39 rows, the clock and the far tile in their place, under Arabic, emoji, Thai, Japanese, plain and over-long titles, a window and what plays, both themes"
