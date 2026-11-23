#!/usr/bin/env bash
# tools/regress/bar-titles.sh — never again a bar that grows with a title (r26-fu-4: 46 px with an
# Arabic, an emoji or a Thai title, whose fallback faces are taller than ours): the real bar on the
# real GPU, both themes, a real window under each title (its name is not on the bar: §8), then each
# as what plays (a stand-in player) — the box, the clock and the arrow the same to the pixel as with
# nothing there, the title really drawn, and a title longer than the bar pushing nothing off its place.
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
  css=$HOME/.config/fedokawaii/themes/$th/waybar.css
  [[ " ${kit[*]} " == *" --repo-art "* ]] && css=$here/../../configs/home/.config/fedokawaii/themes/$th/waybar.css
  bar() { python3 -I "$here/shots.py" bar "$out/$th/$1.png" "$css"; }
  # (what stays: the box, the clock's figures and AM/PM, the arrow — the seconds tick between shots, so
  # the clock is held by its place, not its pixels)
  fixed() { grep -E '^box |^item (923 976|983 996|1889 1898) ' <<<"$1"; }
  e=$(bar empty) || { echo "bar-titles: no bar measured" >&2; exit 2; }
  [[ $(fixed "$e" | wc -l) == 4 && $e == *"box 8 1911 8 33"* ]] || { echo "bar-titles ($th): the empty bar is not §8's: $(fixed "$e" | tr '\n' ' ')" >&2; fail=1; }
  for i in "${!titles[@]}"; do
    # a window: its name is not on the bar (§8) — nothing right of the middle changes
    m=$(bar "w$i")
    [[ $(fixed "$m") == "$(fixed "$e")" ]] || { echo "bar-titles ($th): window [${titles[i]:0:40}]: the bar moved: $(fixed "$m" | tr '\n' ' ')" >&2; fail=1; }
    python3 -I "$here/shots.py" differ "$out/$th/empty.png" "$out/$th/w$i.png" 1100,0,820,40 >/dev/null \
      && { echo "bar-titles ($th): window [${titles[i]:0:40}]: its name drawn on the bar" >&2; fail=1; }
    # what plays: drawn before the arrow, however long or whatever its script — the box, the clock and the arrow in place
    m=$(bar "p$i")
    [[ $(fixed "$m") == "$(fixed "$e")" ]] || { echo "bar-titles ($th): what plays [${titles[i]:0:40}]: the bar moved: $(fixed "$m" | tr '\n' ' ')" >&2; fail=1; }
    python3 -I "$here/shots.py" differ "$out/$th/empty.png" "$out/$th/p$i.png" 1100,9,780,24 >/dev/null \
      || { echo "bar-titles ($th): what plays [${titles[i]:0:40}] was not drawn" >&2; fail=1; }
    # (a title in the bar's own face on the letters' rows, as the rest of the bar)
    [[ ${titles[i]} == "A plain title" && $(awk '$1 == "item" && $2 > 1100 && $2 < 1889 { if (!n++ || $4 < a) a = $4; if ($5 > b) b = $5 } END { print a, b }' <<<"$m") != "16 25" ]] && { echo "bar-titles ($th): what plays [A plain title] is not on the letters' rows 16–25: $(grep '^item ' <<<"$m" | tr '\n' ' ')" >&2; fail=1; }
  done
done
((fail)) && exit 1
echo "bar-titles: held — the box on 8–1911 × 8–33, the clock and the arrow in their place under Arabic, emoji, Thai, Japanese, plain and over-long titles; no window's name on the bar; what plays drawn; both themes"
