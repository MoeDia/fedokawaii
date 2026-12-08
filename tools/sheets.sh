#!/usr/bin/env bash
# tools/sheets.sh — every surface and its states, both themes, on the theme's own wallpaper, at 1920×1080: the
# assessment's shots (S203, S204: "every surface, seen"), one headless kit (tools/kit.sh, the real GPU) per area
# and theme, several at once; then one contact sheet per area — each state dark | light, cropped to what it drew
# against the area's empty desktop, at 1× — for a model to judge a sheet at a time. Nothing of the session is touched.
#   bash tools/sheets.sh [--areas A,B…] [--out DIR] [--jobs N] [KIT OPTION…]
#     (default KIT OPTION: --bin bin --repo-art, the tree as it stands; --areas: list them with --list)
# Out (default /dev/shm/r29/sheets): THEME/AREA/STATE.png (whole screens), AREA.png (the sheet; AREA-2.png … when
# long), index.png (every sheet halved), shots.tsv (area, state, theme, box: what is covered), kit-AREA-THEME.log.
# Exit 0 · 1 a state left no shot or drew nothing (shots.tsv says "none" or "nothing drawn") · 2 a kit could not run.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
out=/dev/shm/r29/sheets only="" jobs=6 kit=()
while (($#)); do
  case $1 in
    --out) out=${2:?}; shift 2 ;;
    --areas) only=${2:?}; shift 2 ;;
    --jobs) jobs=${2:?}; shift 2 ;;
    --list) only=--list; shift ;;
    *) kit+=("$1"); shift ;;
  esac
done
((${#kit[@]})) || kit=(--bin "$repo/bin" --repo-art)
# AREA:STATE|HOW (kit-play words, ';' between)|CLOSE|SECONDS TO DRAW — a day's order within an area
ROWS=(
  "desktop:desktop|:|:|0.5"
  "desktop:terminal|chord logo Return; nap 1.5; text 'cd ~/repos/demo'; key Return|chord logo q|1.5"
  "desktop:terminal-fetch|chord logo Return; nap 1.5; text 'fetch'; key Return|chord logo q|3"
  "desktop:terminal-error|chord logo Return; nap 1.5; text 'ls /nowhere'; key Return|chord logo q|1.5"
  "desktop:tiles-2|chord logo Return; nap 1.5; chord logo Return|chord logo q; nap 1; chord logo q|1.5"
  "desktop:tiles-3|chord logo Return; nap 1.5; chord logo Return; nap 1.5; chord logo Return|chord logo q; nap 1; chord logo q; nap 1; chord logo q|1.5"
  "desktop:workspace-2|chord logo 2; nap 1.2; chord logo Return|chord logo q; nap 0.8; chord logo 1|1.5"
  "desktop:workspace-3|chord logo 3; nap 1.2; chord logo Return|chord logo q; nap 0.8; chord logo 1|1.5"
  "desktop:terminal-output|chord logo Return; nap 1.5; text 'seq 1 40'; key Return|chord logo q|1.5"
  "desktop:terminal-selection|chord logo Return; nap 1.5; text 'echo select this line'; key Return; nap 1; at 100 85; click; click; click|chord logo q|1.5"
  "launcher:launcher|chord logo space|key Escape|1.2"
  "launcher:launcher-down|chord logo space; nap 1; key Down Down|key Escape|0.6"
  "launcher:launcher-query|chord logo space; nap 1; text 'jelly'|key Escape|0.8"
  "launcher:launcher-sum|chord logo space; nap 1; text '15% of 2400'|key Escape|1.5"
  "launcher:launcher-none|chord logo space; nap 1; text 'zqxw'|key Escape|0.8"
  "quick:quick|setsid -f kawa-quick|key Escape|4"
  "quick:quick-down|setsid -f kawa-quick; nap 4; key Down Down Down|key Escape|0.6"
  "quick:sound|setsid -f kawa-quick sound|key Escape|2"
  "quick:brightness|setsid -f kawa-quick brightness|key Escape|2"
  "quick:dnd|setsid -f kawa-quick dnd|key Escape|1.2"
  "quick:mixer|streams; setsid -f kawa-term --float --once mixer mixer 96x29 -- wiremix|key q; streams_off|3"
  "quick:pairing|bluez; nap 2; pairing|key q; bluez_off|3"
  "quick:pairing-rename|bluez; nap 2; pairing; nap 3; key e|key Escape; nap 0.5; key q; bluez_off|1.5"
  "quick:quick-up|setsid -f kawa-quick; nap 4; key Down Down Up|key Escape|0.6"
  "menus:calendar|setsid -f kawa-calendar|key Escape|1.5"
  "menus:timer|setsid -f kawa-timer|key Escape|1.5"
  "menus:drives|setsid -f kawa-drives|key Escape|1.5"
  "menus:downloads|setsid -f kawa-downloads|key Escape|1.5"
  "menus:power|setsid -f kawa-power|key Escape|1.5"
  "menus:power-down|setsid -f kawa-power; nap 1.5; key Down Down|key Escape|0.6"
  "menus:downloads-full|for n in 1 2 3; do head -c \$((n*3000000)) /dev/zero >\"\$HOME/downloads/file-\$n.iso\"; done; setsid -f kawa-downloads|key Escape; rm -f \"\$HOME/downloads\"/file-*.iso|1.5"
  "menus:weather|setsid -f kawa-weather --menu|key Escape|1.5"
  "menus:record|setsid -f kawa-record|key Escape|1.5"
  "menus:help|chord logo slash|key Escape|1.5"
  "menus:help-in-terminal|chord logo Return; nap 1.5; chord logo slash|key Escape; nap 0.5; chord logo q|1.5"
  "menus:wallpaper|chord logo w|key Escape|3"
  "menus:files-choose|setsid -f kawa-file --choose|key Escape|2.5"
  "menus:file-nothing|kawa-file >/dev/null 2>&1|makoctl dismiss -a|0.8"
  "menus:shrink-nothing|kawa-shrink >/dev/null 2>&1|makoctl dismiss -a|0.8"
  "notices:level|kawa-osd \"\$ICON_VOL_2\" volume 47|:|0.4"
  "notices:level-high|kawa-osd \"\$ICON_VOL_3\" volume 96|:|0.4"
  "notices:level-mute|kawa-osd \"\$ICON_VOL_MUTE\" volume 0|:|0.4"
  "notices:level-bright|kawa-osd \"\$ICON_SUN\" brightness 70|:|0.4"
  "notices:notice|notify-send -a desktop -- \"\$ICON_PICTURE  wallpaper\" 'a new one every four hours: on'|makoctl dismiss -a|0.8"
  "notices:notice-long|notify-send -a desktop -- 'a notice' 'its second line, long enough to wrap onto a second row of words and maybe a third one too'|makoctl dismiss -a|0.8"
  "notices:notice-critical|notify-send -a desktop -u critical -- \"\$ICON_DRIVE  backup\" 'the drive is full — nothing was backed up'|makoctl dismiss -a|0.8"
  "notices:notice-three|notify-send -a desktop -- one 'the first'; notify-send -a desktop -- two 'the second'; notify-send -a desktop -u critical -- three 'the third, critical'|makoctl dismiss -a|1"
  "notices:osd-low|kawa-osd \"\$ICON_SUN\" brightness 8|:|0.4"
  "system:system|chord logo u|key Escape|2.5"
  "system:system-down|chord logo u; nap 2.5; key Down Down|key Escape|0.6"
  "system:system-tab1|chord logo u; nap 2.5; key Tab|key Escape|0.8"
  "system:system-tab2|chord logo u; nap 2.5; key Tab Tab|key Escape|0.8"
  "system:system-tab3|chord logo u; nap 2.5; key Tab Tab Tab|key Escape|0.8"
  "system:config|chord2 shift u|key Escape|2.5"
  "apps:clipboard|chord logo v|key Escape|2.5"
  "apps:clipboard-query|chord logo v; nap 2.5; text 'ink'|key Escape|0.8"
  "apps:books|chord logo r|key Escape|3"
  "apps:notes|chord logo n|chord logo n|3"
  "apps:calculator|setsid -f kawa-calc|key Escape|1.5"
  "apps:calculator-sum|setsid -f kawa-calc; nap 1.5; text '5 ft to cm'|key Escape|1"
  "apps:git|kawa-term --app kawa-git Git kawa-git >/dev/null 2>&1 &|chord logo q|2.5"
  "apps:yazi|chord logo e|chord logo q|2.5"
  "apps:btop|setsid -f kawa-term --float --once btop btop 140x41 -- btop|chord logo q|3"
  "apps:nvim|chord logo Return; nap 1.5; text \"nvim $repo/README.md\"; key Return|key Escape; text ':q!'; key Return; nap 0.5; chord logo q|2.5"
  "apps:asobi|setsid -f kawa-asobi --window|chord logo q|2.5"
  "apps:browser|chord logo b|chord logo q|8"
  "apps:browser-page|chord logo b; nap 8; wtype -M ctrl -k l -m ctrl; nap 0.5; text 'about:about'; key Return|chord logo q|4"
  "apps:browser-link|chord logo b; nap 8; wtype -M ctrl -k l -m ctrl; nap 0.5; text 'about:about'; key Return; nap 3; at 790 443|chord logo q|2"
  "apps:notes-typed|chord logo n; nap 3; text 'a line of a note, typed'|chord logo n|1"
  "apps:books-down|chord logo r; nap 3; key Down Down|key Escape|0.6"
  "apps:books-open|chord logo r; nap 3; key Return|key Escape; nap 0.5; chord logo q|3"
  "torrents:torrents|torrents|chord logo q|3"
  "torrents:torrents-down|torrents; nap 3; key j j|chord logo q|0.6"
  "torrents:torrents-row|torrents; nap 3; key Return|chord logo q|1.5"
  "torrents:torrents-find|torrents; nap 3; key Tab|chord logo q|1"
  "torrents:torrents-found|torrents; nap 3; key Tab; nap 0.8; text 'debian'; key Return|chord logo q|4"
  "torrents:torrents-offer|clip_magnet; torrents|chord logo q|3"
  "torrents:torrents-offer-left|clip_magnet; torrents; nap 3; key j|chord logo q|0.6"
  "learning:typing|setsid -f kawa-term --float --once typing --dialog typing 81x39 -- kawa-typing|chord logo q|3"
  "learning:lessons|kawa-term --app kawa-learn lessons env KAWA_TOOLKIT=\$REPO kawa-learn >/dev/null 2>&1 &|chord logo q|3"
  "learning:lessons-down|kawa-term --app kawa-learn lessons env KAWA_TOOLKIT=\$REPO kawa-learn >/dev/null 2>&1 & nap 3; key Down Down|chord logo q|0.6"
  "learning:chess|setsid -f kawa-chess --window|chord logo q|4"
  "learning:typing-mid|setsid -f kawa-term --float --once typing --dialog typing 81x39 -- kawa-typing; nap 3; key Return; nap 1; text 'teh quick brwn fox'|chord logo q|1"
  "learning:typing-hint|setsid -f kawa-term --float --once typing --dialog typing 81x39 -- kawa-typing; nap 3; key Return; nap 1; text 'teh quick brwn fox'; nap 2|chord logo q|1"
  "learning:lessons-page|kawa-term --app kawa-learn lessons env KAWA_TOOLKIT=\$REPO kawa-learn first-print >/dev/null 2>&1 &|chord logo q|3"
  "learning:lessons-review|kawa-term --app kawa-learn lessons env KAWA_TOOLKIT=\$REPO kawa-learn --part review >/dev/null 2>&1 &|chord logo q|3"
  "learning:lessons-map|kawa-term --app kawa-learn lessons env KAWA_TOOLKIT=\$REPO kawa-learn --part map >/dev/null 2>&1 &|chord logo q|3"
  "learning:lessons-week|kawa-term --app kawa-learn lessons env KAWA_TOOLKIT=\$REPO kawa-learn --part week >/dev/null 2>&1 &|chord logo q|3"
  "learning:lessons-words|kawa-term --app kawa-learn lessons env KAWA_TOOLKIT=\$REPO kawa-learn --part words >/dev/null 2>&1 &|chord logo q|3"
  "learning:lessons-exercise|kawa-term --app kawa-learn lessons env KAWA_TOOLKIT=\$REPO kawa-learn first-print >/dev/null 2>&1 & nap 3; key Down Down Return|chord logo q|2"
  "learning:chess-move|setsid -f kawa-chess --window; nap 4; key Return|chord logo q|1"
  "menus:calendar-next|setsid -f kawa-calendar; nap 1.5; key Right Right Down|key Escape|0.6"
  "menus:timer-running|setsid -f kawa-timer start 25; nap 1; setsid -f kawa-timer|key Escape; kawa-timer cancel|0.8"
  "menus:drives-down|setsid -f kawa-drives; nap 1.5; key Down|key Escape|0.6"
  "menus:record-down|setsid -f kawa-record; nap 1.5; key Down|key Escape|0.6"
  "menus:help-down|chord logo slash; nap 1.5; key Down Down Down|key Escape|0.6"
  "launcher:launcher-query-down|chord logo space; nap 1; text 'e'; nap 0.5; key Down Down|key Escape|0.6"
  "launcher:launcher-error|chord logo space; nap 1; text '1/0'|key Escape|1"
  "quick:sound-up|setsid -f kawa-quick sound; nap 2; key Right Right Right Right Right Right Right Right|key Escape|0.6"
  "quick:brightness-down|setsid -f kawa-quick brightness; nap 2; key Left Left Left Left Left Left|key Escape|0.6"
  "apps:clipboard-none|chord logo v; nap 2.5; text 'zqxwv'|key Escape|0.8"
  "apps:calculator-error|setsid -f kawa-calc; nap 1.5; text '1/0'|key Escape|1"
  "apps:books-none|chord logo r; nap 3; text 'zqxwv'|key Escape|0.8"
  "apps:yazi-down|chord logo e; nap 2.5; key j j|chord logo q|0.6"
  "system:system-tab1-down|chord logo u; nap 2.5; key Tab; nap 0.8; key Down Down|key Escape|0.6"
  "system:system-tab2-down|chord logo u; nap 2.5; key Tab Tab; nap 0.8; key Down Down|key Escape|0.6"
  "system:config-down|chord2 shift u; nap 2.5; key Down Down|key Escape|0.6"
  "menus:power-up|setsid -f kawa-power; nap 1.5; key Down Down Up|key Escape|0.6"
  "menus:files-choose-down|setsid -f kawa-file --choose; nap 2.5; key Down Down|key Escape|0.6"
  "apps:git-down|kawa-term --app kawa-git Git kawa-git >/dev/null 2>&1 & nap 2.5; key j j|chord logo q|0.6"
  "apps:nvim-insert|chord logo Return; nap 1.5; text \"nvim $repo/README.md\"; key Return; nap 1; text 'ihello'|key Escape; text ':q!'; key Return; nap 0.5; chord logo q|1"
  "learning:chess-moves|setsid -f kawa-chess --window; nap 4; key Return; nap 1; key Right Return|chord logo q|1"
  "torrents:torrents-find-empty|torrents; nap 3; key Tab; nap 0.8; text 'zqxwv'; key Return|chord logo q|3"
  "torrents:torrents-down-up|torrents; nap 3; key j j k|chord logo q|0.6"
  "desktop:terminal-notice|chord logo Return; nap 1.5; notify-send -a desktop -- 'a notice' 'over a terminal'|makoctl dismiss -a; chord logo q|1.5"
  "desktop:launcher-over-terminal|chord logo Return; nap 1.5; chord logo space|key Escape; nap 0.5; chord logo q|1.2"
  "notices:level-bright-low|kawa-osd \"\$ICON_SUN\" brightness 2|:|0.4"
  "launcher:launcher-up|chord logo space; nap 1; key Down Down Down Up|key Escape|0.6"
  "quick:quick-bottom|setsid -f kawa-quick; nap 4; key Down Down Down Down Down Down Down Down|key Escape|0.6"
  "apps:clipboard-down|chord logo v; nap 2.5; key Down Down|key Escape|0.6"
  "menus:wallpaper-down|chord logo w; nap 3; key Down Down|key Escape|0.6"
  "system:system-up|chord logo u; nap 2.5; key Down Down Up|key Escape|0.6"
  "menus:calendar-prev|setsid -f kawa-calendar; nap 1.5; key Left Left Up|key Escape|0.6"
  "desktop:workspace-2-fetch|chord logo 2; nap 1.2; chord logo Return; nap 1.5; text 'fetch'; key Return|chord logo q; nap 0.8; chord logo 1|3"
  # (cp1: the terminal's cursor blinks, so its shot follows a key at once, lit; foot's scroll indicator shows scrolled back)
  "desktop:terminal-cursor|chord logo Return; nap 1.5; text 'ls'|chord logo q|0.15"
  "desktop:terminal-scrolled|chord logo Return; nap 1.5; text 'seq 1 200'; key Return; nap 1; chord shift Prior|chord logo q|0.6"
  "learning:typing-errors|setsid -f kawa-term --float --once typing --dialog typing 81x39 -- kawa-typing; nap 3; key Return; nap 1; text 'xxxxxxxxxxxxxxxxxxxx'|chord logo q|1"
  "learning:typing-board|setsid -f kawa-term --float --once typing --dialog typing 81x39 -- kawa-typing; nap 3; key Return; nap 1; chord ctrl b|chord ctrl b; chord logo q|1"
  "lock:saver|saver|:|3"
  "lock:lock|proof|:|0"
  "lock:lock-typed|proof|:|0"
  "lock:lock-wrong|proof|:|0"
  "lock:lock-unroll|proof|:|0"
  "lock:login|proof|:|0"
  "lock:login-typed|proof|:|0"
  "lock:login-full|proof|:|0"
  "lock:login-wrong|proof|:|0"
  "lock:login-again|proof|:|0"
  "lock:login-words|proof|:|0"
)
areas=()
for r in "${ROWS[@]}"; do a=${r%%:*}; [[ " ${areas[*]} " == *" $a "* ]] || areas+=("$a"); done
[[ $only == --list ]] && { printf '%s\n' "${areas[@]}"; exit 0; }
mkdir -p "$out"
rm -f "$out"/*.png "$out"/shots.tsv
# the theme's own wallpaper (kawa-wallpaper's default since S206.1: the desk's one solid colour, C_DESK), full screen
python3 -I - "$out" "$repo/configs/home/.config/fedokawaii/themes" <<'EOF' || exit 2
import sys, re
from PIL import Image
out, themes = sys.argv[1], sys.argv[2]
for th in ("dark", "light"):
    c = re.search(r"^C_DESK=([0-9a-f]{6})", open(f"{themes}/{th}/colors.sh").read(), re.M).group(1)
    Image.new("RGB", (1920, 1080), "#" + c).save(f"{out}/wall-{th}.png")
EOF
grep -q 'default   the desk' "$repo/bin/kawa-wallpaper" \
  || { echo "sheets: kawa-wallpaper's default is not the desk's solid colour any more: change them here" >&2; exit 2; }
play_of() {   # play_of AREA — the area's play: what every area needs, its empty desktop, then each state
  local a=$1 r name open close wait
  printf 'REPO=%q REAL=%q\n' "$repo" "$HOME"
  cat <<'PLAY'
. "$HOME/.config/fedokawaii/icons.sh"
# (the apps' own code and art: the installed files, the tree's over them where it has them)
mkdir -p "$HOME/.local/lib/fedokawaii" "$HOME/.local/share/fedokawaii" "$HOME/stub" "$HOME/downloads"
for f in "$REAL"/.local/lib/fedokawaii/*; do ln -sfn "$f" "$HOME/.local/lib/fedokawaii/"; done
for f in "$REPO"/configs/home/.local/lib/fedokawaii/*; do ln -sfn "$f" "$HOME/.local/lib/fedokawaii/"; done
for f in "$REPO"/configs/home/.local/share/fedokawaii/*; do ln -sfn "$f" "$HOME/.local/share/fedokawaii/"; done
for f in "$REAL"/.local/share/fedokawaii/*; do [[ -e $HOME/.local/share/fedokawaii/${f##*/} ]] || ln -s "$f" "$HOME/.local/share/fedokawaii/"; done
printf '#!/bin/sh\nexit 0\n' >"$HOME/stub/kawa-prowlarr"; printf '#!/bin/sh\nexit 0\n' >"$HOME/stub/logger"
# (the lock and the saver take their mood from the clock, kawa-sun: here the kit's theme, so each theme's sheet has its own)
TH=$(readlink "$HOME/.config/fedokawaii/current"); TH=${TH##*/}; printf '#!/bin/sh\necho %s\n' "$TH" >"$HOME/stub/kawa-sun"
chmod +x "$HOME/stub/"*
for t in "the first line of a poem about ink" "rm -rf ~/tmp/old" "15% of 2400 = 360"; do printf '%s' "$t" | cliphist store; done
mkdir -p "$HOME/repos/demo" && git -C "$HOME/repos/demo" init -q 2>/dev/null
# torrents: the window on tests/engine/torrents_mock.py (an engine and a Prowlarr that say what they are told), a
# stand-in key (zeros: never his), no Prowlarr to wake
torrents() {
  if [[ ! -S $XDG_RUNTIME_DIR/kawa-torrents.sock ]]; then
    printf 'PROWLARR_API_KEY=%s\n' 00000000000000000000000000000000 >"$HOME/.config/fedokawaii/secrets.sh"
    chmod 600 "$HOME/.config/fedokawaii/secrets.sh"
    # (a port of its own: the kits of both themes run at once, on the one machine's network)
    KAWA_PROWLARR_URL=http://127.0.0.1:$(python3 -I -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])')
    export KAWA_PROWLARR_URL
    MOCK_SLOW=0.3 python3 -I "$REPO/tests/engine/torrents_mock.py" >"$KIT_OUT/mock.log" 2>&1 &
    local _; for _ in $(seq 80); do [[ -S $XDG_RUNTIME_DIR/kawa-torrents.sock ]] && break; sleep 0.1; done
  fi
  PATH=$HOME/stub:$PATH KAWA_TORRENTS_LIB=$HOME/.local/lib/fedokawaii/kawa-torrents footclient -E -N -a kawa-torrents -T Torrents -- kawa-torrents >/dev/null 2>&1 &
}
# a magnet on the clipboard as the window opens (S206.2, A5): Fedora's own, legal (torrent.fedoraproject.org, 23 Nov);
# no .torrent new in ~/downloads, so one offer stands
clip_magnet() { wl-copy -- 'magnet:?xt=urn:btih:e2cf0c4090c782df4edba38c22ef966fc82ac5df&dn=Fedora-Server-dvd-x86_64-45&tr=http%3a%2f%2ftorrent.fedoraproject.org%3a6969%2fannounce'; sleep 0.2; }
. "$REPO/tools/figplays/streams.sh"; . "$REPO/tools/figplays/bluez.sh"
# the screensaver as a look at it (kawa-saver with no --idle: it draws at once, nothing locks; --idle needs the lock's
# PAM and the saver switch): keys only, never Return
chord2() { wtype -s 300 -M logo -M "$1" -k "$2" -m "$1" -m logo; sleep 0.05; }   # (Super with a second key held)
saver() { PATH=$HOME/stub:$PATH KAWA_SAVER_MOOD=$TH KAWA_LOCK_SLEEP=0 kawa-saver >"$KIT_OUT/saver.log" 2>&1 & }
panel; warm; nap 1.5; shot _base
PLAY
  for r in "${ROWS[@]}"; do
    [[ ${r%%:*} == "$a" ]] || continue
    IFS='|' read -r name open close wait <<<"${r#*:}"
    [[ $open == proof ]] && continue   # (run_one takes these from the lock's own proof)
    printf '%s\nnap %s\nshot %s\n%s\nnap 0.8\n' "$open" "$wait" "$name" "$close"
  done
}
run_one() {   # run_one AREA THEME
  local a=$1 th=$2 d=$out/$2/$1
  rm -rf "$d"; mkdir -p "$d"
  play_of "$a" >"$out/play-$a.sh"
  bash "$here/kit.sh" --theme "$th" --time 900 --wall "$out/wall-$th.png" "${kit[@]}" --out "$d" --play "$out/play-$a.sh" play \
    >"$out/kit-$a-$th.log" 2>&1 || echo "kit failed" >>"$out/kit-$a-$th.log"
  # (the lock's states, O30: the real gtklock and module in a dwl of their own, tools/lock-tanuki-proof.sh — a PAM
  # stand-in, never a password —, its four frames at full size: rest, typed, the wrong try's shake, the unroll)
  if [[ $a == lock ]]; then
    bash "$here/lock-tanuki-proof.sh" "$th" >"$out/proof-$th.log" 2>&1 && cp /dev/shm/r28/l3/"$th"/states/*.png "$d/" \
      || echo "kit failed: the lock's proof (proof-$th.log)" >>"$out/kit-$a-$th.log"
    # (and the login's: the real kawa-greet against a stand-in greetd, tools/greet-proof.sh)
    bash "$here/greet-proof.sh" "$th" >"$out/greet-$th.log" 2>&1 && cp /dev/shm/r29/greet/"$th"/frames/login{,-typed,-full,-wrong,-again,-words}.png "$d/" \
      || echo "kit failed: the login's proof (greet-$th.log)" >>"$out/kit-$a-$th.log"
  fi
}
n=0
for a in "${areas[@]}"; do
  [[ -z $only || ,$only, == *",$a,"* ]] || continue
  for th in dark light; do
    run_one "$a" "$th" &
    ((++n % jobs == 0)) && wait -n
    touch "$HOME/.local/share/r29/last-sitting" 2>/dev/null
  done
done
wait
# the sheets: each state cropped to what differs from the area's empty desktop (the bar's 40 rows apart: its clock
# moves), padded 16, dark | light side by side at 1×, labelled; an area is split into pages of at most 3000 rows
printf '%s\n' "${ROWS[@]}" >"$out/rows.txt"
python3 -I - "$out" "${only:-}" <<'EOF'
import os, sys
from PIL import Image, ImageChops, ImageDraw
out, only = sys.argv[1], sys.argv[2]
rows = [l.split("|")[0].split(":", 1) for l in open(os.path.join(out, "rows.txt")).read().splitlines() if l]
order = {}
for a, s in rows:
    if not only or a in only.split(","):
        order.setdefault(a, []).append(s)
tsv = open(os.path.join(out, "shots.tsv"), "w")
tsv.write("area\tstate\ttheme\tbox\n")
missing = 0; index = []
def crop(a, th, s):
    p = os.path.join(out, th, a, s + ".png")
    if not os.path.exists(p):
        return None, "none"
    im = Image.open(p).convert("RGB"); W, H = im.size
    bp = os.path.join(out, th, a, "_base.png")
    base = Image.open(bp).convert("RGB") if os.path.exists(bp) else Image.new("RGB", (W, H))
    if a == "lock":   # (the whole screen at 1×, O30: a 10 px square judged at its size; drawn = differs from the
        # empty desktop anywhere but the clock — the saver draws the plain desk and takes the bar away)
        m = Image.new("L", (W, H), 255); m.paste(0, (800, 0, 1120, 40))
        d = ImageChops.difference(im, base).convert("L").point(lambda v: 255 if v > 6 else 0)
        return im, "nothing drawn" if not ImageChops.multiply(d, m).getbbox() else "whole"
    if s == "desktop":   # (the whole screen is theirs)
        return im.resize((W // 2, H // 2), Image.NEAREST), "whole, halved"
    d = ImageChops.difference(im.crop((0, 40, W, H)), base.crop((0, 40, W, H))).convert("L").point(lambda v: 255 if v > 6 else 0).getbbox()
    if not d:
        return im.crop((0, 0, W, 40)), "nothing drawn"
    b = (max(0, d[0] - 16), max(0, d[1] + 40 - 16), min(W, d[2] + 16), min(H, d[3] + 40 + 16))
    return im.crop(b), "%d,%d %dx%d" % (b[0], b[1], b[2] - b[0], b[3] - b[1])
for a, states in order.items():
    blocks = []
    for s in states:
        cs = []
        for th in ("dark", "light"):
            c, box = crop(a, th, s)
            tsv.write(f"{a}\t{s}\t{th}\t{box}\n")
            missing += box in ("none", "nothing drawn")
            if c is not None:
                cs.append(c)
        if not cs:
            continue
        w = sum(c.width for c in cs) + 16 * (len(cs) + 1); h = max(c.height for c in cs) + 40
        b = Image.new("RGB", (w, h), (96, 96, 96)); dr = ImageDraw.Draw(b)
        dr.text((16, 8), f"{a} / {s}   (dark | light)", fill=(240, 240, 240))
        x = 16
        for c in cs:
            b.paste(c, (x, 28)); x += c.width + 16
        blocks.append(b)
    pages, cur, hgt = [], [], 0
    for b in blocks:
        if cur and hgt + b.height > 3000:
            pages.append(cur); cur, hgt = [], 0
        cur.append(b); hgt += b.height
    if cur:
        pages.append(cur)
    for i, pg in enumerate(pages):
        W = max(b.width for b in pg); H = sum(b.height for b in pg)
        sheet = Image.new("RGB", (W, H), (72, 72, 72)); y = 0
        for b in pg:
            sheet.paste(b, (0, y)); y += b.height
        name = a if i == 0 else f"{a}-{i + 1}"
        sheet.save(os.path.join(out, name + ".png")); index.append(sheet)
if index:
    W = max(s.width for s in index) // 3; H = sum(s.height // 3 + 6 for s in index)
    idx = Image.new("RGB", (W, H), (60, 60, 60)); y = 0
    for s in index:
        t = s.resize((s.width // 3, s.height // 3)); idx.paste(t, (0, y)); y += t.height + 6
    idx.save(os.path.join(out, "index.png"))
print(f"sheets: {len(order)} areas, {sum(map(len, order.values()))} states x 2 themes, {missing} without a shot or drawing nothing → {out}")
sys.exit(1 if missing else 0)
EOF
rc=$?
grep -l 'kit failed' "$out"/kit-*.log 2>/dev/null | sed 's/^/sheets: a kit failed: /' >&2
grep -q 'kit failed' "$out"/kit-*.log 2>/dev/null && exit 2
exit "$rc"
