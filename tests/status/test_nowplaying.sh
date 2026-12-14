#!/usr/bin/env bash
# tests/status/test_nowplaying.sh — kawa-nowplaying: its label on the right of the bar (one
# long-running script feeding waybar JSON: the picture — the cassette for sound, the television
# for a video, one drawing that never steps —, then the title, a dash and the artist) and the
# media keys (kawa-nowplaying play-pause|next|previous). S225.18: nothing on the tile moves and
# there is no meter, so no cava, no wings, no counter of frames: a line goes to the bar only when
# the label changes, and a stand-in cava and pw-metadata record that they are never run.
# playerctl is fake_playerctl: the players and what `--follow` reports come from a script of
# steps. Every line the bar gets must parse as JSON, and its text as Pango markup.
. "$(dirname "$0")/lib.sh"
setup() {
  box; . "$HOME/.config/fedokawaii/icons.sh"
  export NP=$TMP/np; mkdir -p "$NP/steps"; : >"$NP/players"
  stub playerctl 'exec bash '"$SD"'/fake_playerctl "$@"'
  stub cava; stub pw-metadata
}
# fields, its address (xesam:url) and its picture's address (mpris:artUrl) empty unless given
P() { printf '%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s' "$1" "$2" "$3" "$4" "${5:-}" "${6:-}"; }
FILM=file:///home/you/downloads/film.mkv                 # a video's address, as mpv gives it
step() {   # step EMIT [PLAYER…] — the follow stream prints EMIT ("" = no player); the players then
  local n; n=$(printf '%02d' $(($(find "$NP/steps" -name '*.emit' | wc -l) + 1)))
  printf '%s\n' "$1" >"$NP/steps/$n.emit"; shift
  : >"$NP/steps/$n.state"; local p; for p; do printf '%s\n' "$p" >>"$NP/steps/$n.state"; done
}
bar() { timeout 20 kawa-nowplaying 2>"$TMP/err"; }   # the bar's lines, once the follow stream ends
# shown OUT — each line as "class|text" with the markup taken off (the meter's glyphs stay)
shown() {
  python3 -I -c '
import json, sys, xml.dom.minidom as X
def text(n): return "".join(c.data if c.nodeType == c.TEXT_NODE else text(c) for c in n.childNodes)
for l in sys.argv[1].splitlines():
    j = json.loads(l)
    try: t = text(X.parseString("<m>" + j["text"] + "</m>").documentElement)
    except Exception as e: t = "BAD MARKUP: " + j["text"]
    c = j.get("class", "")
    print((c[0] if isinstance(c, list) else c) + "|" + t)' "$1"
}
markup_ok() { [[ $(shown "$1") != *"BAD MARKUP"* ]] && _ok || _no "not Pango markup: $(shown "$1" | grep 'BAD MARKUP' | head -n 2)"; }
last() { shown "$1" | tail -n 1; }
# minipath TOOL… — a PATH of the stubs, the repository's helpers and just these tools (so a
# real playerctl installed on this machine is never reached)
minipath() {
  mkdir -p "$TMP/bin"; local c; for c; do ln -sf "$(command -v "$c")" "$TMP/bin/$c"; done
  printf '%s' "$STUBS:$REPO/bin:$TMP/bin"
}
alive() { local p; for p in $(cat "$@" 2>/dev/null); do kill -0 "$p" 2>/dev/null && return 0; done; return 1; }
clean() { local p; for p in $(cat "$NP/pids" 2>/dev/null); do kill "$p" 2>/dev/null; done; }
# strip LINE — a shown label's words: its class and its ICON_BAR_* picture taken off
strip() {
  local t=${1#*|} v
  for v in ICON_BAR_CASSETTE_A ICON_BAR_TV_0; do [[ $t == "${!v}"* ]] && { t=${t#"${!v}"}; break; }; done
  printf '%s' "$t"
}
# pic LINE — the picture a shown label (class|text) starts with: 0 the television, a the
# cassette, - neither (the tile has just these two, each one drawing)
pic() {
  local t=${1#*|} k=-
  [[ $t == "$ICON_BAR_TV_0"* ]] && k=0
  [[ $t == "$ICON_BAR_CASSETTE_A"* ]] && k=a
  printf '%s' "$k"
}
# pics OUT — the picture of every label the bar sent, in order (the hidden lines left out)
pics() { local l s=""; while IFS= read -r l; do [[ -n ${l#*|} ]] && s+=$(pic "$l"); done < <(shown "$1"); printf '%s' "$s"; }
# png W H FILE — a real PNG, W by H pixels (one bit deep, all white: a few hundred bytes);
# art W H — a player's picture: the file:// address of a PNG that size, made in the sandbox
png() {
  python3 -I -c '
import struct, sys, zlib
w, h, f = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
def chunk(t, d): return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
raw = (b"\0" + b"\xff" * ((w + 7) // 8)) * h
open(f, "wb").write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 1, 0, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))' "$1" "$2" "$3"
}
art() { local f=$TMP/art-$1x$2.png; [[ -e $f ]] || png "$1" "$2" "$f"; printf 'file://%s' "$f"; }

# ── no player, one player ────────────────────────────────────────────────────
case_ "no player: one empty line (the module hidden), then nothing more"
setup; step ""
out=$(bar); r=$?
eq "$out" '{"text":""}'; eq "$r" 0 "ends when the player watcher ends (waybar starts it again)"

case_ "a song plays: the cassette, the title, a dash, then the artist; class playing"
setup; step "$(P spotify Playing 'Mariya Takeuchi' 'Plastic Love')"
out=$(bar)
json_lines "$out"; markup_ok "$out"
eq "$(last "$out")" "playing|${ICON_BAR_CASSETTE_A}Plastic Love - Mariya Takeuchi"
eq "$(cat "$XDG_RUNTIME_DIR/kawa-nowplaying.player")" spotify "the player shown, kept for the keys"
eq "$(tail -n 1 <<<"$out" | python3 -c 'import json,sys; print(json.load(sys.stdin)["class"])')" "['playing', 'r3']" "its class: playing, and the last letter's own air (the i of Takeuchi, bold: 3 px)"
setup; step "$(P mpv Playing '' 'holiday.mkv')"; eq "$(bar | tail -n 1 | python3 -c 'import json,sys; print(json.load(sys.stdin)["class"])')" "['playing', 'r1']" "no artist: the title's last letter (v: its column of air, as every letter's)"
setup; step "$(P spotify Paused 'Cool' 'Song')"; eq "$(bar | tail -n 1 | python3 -c 'import json,sys; print(json.load(sys.stdin)["class"])')" "['paused', 'r3']" "paused; l (of Cool), bold: 3 px of air"
setup; step "$(P spotify Playing 'Mariya Takeuchi' 'Plastic Love')"; out=$(bar)
has "$(tail -n 1 <<<"$out")" "\"${ICON_BAR_CASSETTE_A}<span line_height='8192'>Plastic Love - Mariya Takeuchi</span>\"" "one ink: a dash, then the artist; the title's line under the sign's 12 px (14 grew the bar 2 px while it played, 12 one under a taller face: bar-titles.sh)"

case_ "… in the light theme: the same label, no colour of its own in it (the bar's style gives the inks)"
setup; ln -sfn themes/light "$HOME/.config/fedokawaii/current"
step "$(P spotify Playing 'Mariya Takeuchi' 'Plastic Love')"
out=$(bar); json_lines "$out"
eq "$(last "$out")" "playing|${ICON_BAR_CASSETTE_A}Plastic Love - Mariya Takeuchi"
lacks "$out" "color=" "no ink in the label's own markup"

case_ "no artist (a video): the television and just the title — no dash"
setup; step "$(P mpv Playing '' 'holiday.mkv' file:///home/you/downloads/holiday.mkv)"
out=$(bar); eq "$(last "$out")" "playing|${ICON_BAR_TV_0}holiday.mkv"; lacks "$out" " - " "no artist, no dash"

# ── the tile is still, there is no meter (S225.18) ───────────────────────────
case_ "a song playing for 2 s, the player saying so again and again: one hidden line, one label, nothing else — the picture never steps"
setup; : >"$NP/hold"
for _ in 1 2 3 4 5 6; do step "$(P spotify Playing A Song)" "$(P spotify Playing A Song)"; done
out=$( export NP_GAP=0.4; timeout 2.6 kawa-nowplaying 2>"$TMP/err" ); json_lines "$out"
eq "$(wc -l <<<"$out")" 2 "the hidden line at the start, then the label once"
eq "$(pics "$out")" a "the cassette's one picture"
eq "$(last "$out")" "playing|${ICON_BAR_CASSETTE_A}Song - A"
setup; : >"$NP/hold"
for _ in 1 2 3 4 5 6; do step "$(P mpv Playing '' film.mkv "$FILM")" "$(P mpv Playing '' film.mkv "$FILM")"; done
out=$( export NP_GAP=0.4; timeout 2.6 kawa-nowplaying 2>"$TMP/err" ); json_lines "$out"
eq "$(wc -l <<<"$out")" 2 "a video: the hidden line, then the label once"
eq "$(pics "$out")" 0 "the television's one picture (never its other three)"
case_ "a line only for a change of state: playing, paused, playing again, another title — the picture the same each time"
setup
step "$(P spotify Playing A Song)" "$(P spotify Playing A Song)"
step "$(P spotify Paused A Song)" "$(P spotify Paused A Song)"
step "$(P spotify Playing A Song)" "$(P spotify Playing A Song)"
step "$(P spotify Playing A Other)" "$(P spotify Playing A Other)"
out=$(bar); json_lines "$out"
eq "$(shown "$out" | cut -d'|' -f1 | tr '\n' ,)" ",playing,paused,playing,playing," "hidden, then one line a change"
eq "$(pics "$out")" aaaa "the cassette, never another picture"
setup
step "$(P mpv Playing '' film.mkv "$FILM")" "$(P mpv Playing '' film.mkv "$FILM")"
step "$(P mpv Paused '' film.mkv "$FILM")" "$(P mpv Paused '' film.mkv "$FILM")"
eq "$(pics "$(bar)")" 00 "the television, playing and paused, the same drawing"
case_ "no cava, no meter: the stand-in cava and pw-metadata never run, whatever the player does"
setup; : >"$NP/hold"
step "$(P spotify Paused A Song)" "$(P spotify Paused A Song)"
step "$(P spotify Playing A Song)" "$(P spotify Playing A Song)"
( export NP_GAP=0.5; timeout 2 kawa-nowplaying >"$TMP/out" 2>/dev/null )
not_called '^cava'; not_called '^pw-metadata'
eq "$(find "$XDG_RUNTIME_DIR/kawa-nowplaying" 2>/dev/null | wc -l)" 0 "no wing fifo, no pid file, nothing in its folder"
eq "$(grep -v "^#" "$REPO/bin/kawa-nowplaying" | grep -ciE "cava|wing|GRACE|pw-metadata|EPOCHREALTIME")" 0 "the script knows no cava, wing, grace, default-output watcher or click clock"
rc 2 kawa-nowplaying --wing left
case_ "the bar's config: the one tile's module, no wing modules, its clicks the subcommands"
has "$(cat "$REPO/configs/home/.config/waybar/config.jsonc")" '"on-click": "kawa-nowplaying play-pause"'
lacks "$(cat "$REPO/configs/home/.config/waybar/config.jsonc")" "--wing"
lacks "$(cat "$REPO/lib/manifest.sh")" " cava" "no cava package"
[[ ! -e $REPO/configs/home/.config/fedokawaii/cava.conf ]] && _ok || _no "cava.conf still shipped"

# ── a video or sound ─────────────────────────────────────────────────────────
# One run of the bar over many players, each playing a title of its own (k1, k2 …: no two labels
# alike, so none is dropped as a repeat): kind WANT WHY INSTANCE [URL [ART]] adds one player,
# kinds_check runs the bar and compares each label's picture (pic) with its WANT.
KW=() KY=()
kind() { local n=$((${#KW[@]} + 1)); step "$(P "$3" Playing '' "k$n" "${4:-}" "${5:-}")"; KW+=("$1"); KY+=("$2"); }
kinds_check() {
  local out l t i; local -A got=()
  out=$( export NP_GAP=0.05; bar ); json_lines "$out"
  while IFS= read -r l; do t=${l#*|}; [[ -n $t ]] && got[${t:${#ICON_BAR_TV_0}}]=$(pic "$l"); done < <(shown "$out")   # (k1 … after the icon and its gap)
  for i in "${!KW[@]}"; do eq "${got[k$((i + 1))]:-none}" "${KW[i]}" "${KY[i]}"; done
  KW=() KY=()
}
case_ "mpv: a video or sound by the file's address — an audio file's extension (mp3 flac ogg oga opus m4a wav aac wma ape alac aiff mka, in any case) or no address is sound, any other address a video; its picture is never looked at"
setup
kind 0 "a .mkv file: the television" mpv "$FILM"
for e in mp4 webm avi mov; do kind 0 "a .$e file: the television" mpv "file:///home/you/downloads/clip.$e"; done
kind 0 "a web address (a stream): the television" mpv 'https://www.youtube.com/watch?v=abc'
kind 0 "a second mpv window (mpv.instance4242): the same" mpv.instance4242 "$FILM"
kind a "no address: the cassette" mpv
for e in mp3 flac ogg oga opus m4a wav aac wma ape alac aiff mka; do kind a "a .$e file: the cassette" mpv "file:///home/you/downloads/song.$e"; done
kind a "capitals (SONG.FLAC): the cassette" mpv file:///home/you/downloads/SONG.FLAC
kind a "a name with spaces (%20): the cassette" mpv 'file:///home/you/downloads/My%20Song.mp3'
kind a "a song with a wide cover: the address says song" mpv file:///home/you/downloads/song.flac "$(art 1280 720)"
kind 0 "a video with a square picture: the address says video" mpv "$FILM" "$(art 640 640)"
kinds_check
case_ "any other player (a browser): a video or sound by its picture — a PNG file wider than 5:4 (width×4 above height×5) is a video's frame, any other shape, or no picture to read, is sound; its address means nothing"
setup
kind 0 "chromium.instance1234, a 1280×720 picture: the television" chromium.instance1234 '' "$(art 1280 720)"
kind a "a 640×640 sleeve: the cassette" chromium.instance1234 '' "$(art 640 640)"
kind a "a portrait 720×1280 picture: the cassette" chromium.instance1234 '' "$(art 720 1280)"
kind a "exactly 5:4 (1280×1024): not wide, the cassette" chromium.instance1234 '' "$(art 1280 1024)"
kind 0 "a hair wider than 5:4 (1281×1024): the television" chromium.instance1234 '' "$(art 1281 1024)"
kind 0 "firefox.instance99, 1920×1080: the same (any player that is not mpv)" firefox.instance99 '' "$(art 1920 1080)"
kind a "no picture at all: the cassette" chromium.instance1234
kind a "a picture on the web (http): not read, the cassette" chromium.instance1234 '' https://i.ytimg.com/vi/abc/maxresdefault.jpg
kind a "a picture file that is not there: the cassette" chromium.instance1234 '' "file://$TMP/no-such.png"
: >"$TMP/empty.png"; kind a "an empty picture file: the cassette" chromium.instance1234 '' "file://$TMP/empty.png"
printf '\x89PNG\r\n\x1a\n' >"$TMP/cut.png"; kind a "a picture cut off after its signature: the cassette" chromium.instance1234 '' "file://$TMP/cut.png"
kind a "vlc playing a .mkv (only mpv's address is read): the cassette" vlc "$FILM"
kind a "a video's address and a square picture, in a browser: the picture decides" chromium.instance1234 "$FILM" "$(art 640 640)"
python3 -I -c 'from PIL import Image; import sys; Image.new("RGB", (1280, 720)).save(sys.argv[1], "WEBP")' "$TMP/wide.webp"
kind a "a wide picture that is not a PNG (WebP): its bytes there are not a size — the cassette" chromium.instance1234 '' "file://$TMP/wide.webp"
kinds_check
case_ "the next track is of the other kind: the picture follows it (a song, a video, a song again)"
setup
step "$(P mpv Playing '' one.flac file:///home/you/downloads/one.flac)"
step "$(P mpv Playing '' two.mkv file:///home/you/downloads/two.mkv)"
step "$(P mpv Playing '' three.mp3 file:///home/you/downloads/three.mp3)"
eq "$(pics "$(bar)")" a0a "the cassette, the television, the cassette"
case_ "…the same name, now a video (mpv: its address is part of what makes a track new): the television"
setup
step "$(P mpv Playing '' film file:///home/you/downloads/film.flac)"
step "$(P mpv Playing '' film file:///home/you/downloads/film.mkv)"
eq "$(pics "$(bar)")" a0 "the cassette, then the television"


case_ "paused: the same picture as playing, still (no pause sign) — the cassette for sound —, the title, the dash and the artist, class paused"
setup
step "$(P spotify Playing A Song)" "$(P spotify Playing A Song)"
step "$(P spotify Paused A Song)" "$(P spotify Paused A Song)"
out=$(bar); json_lines "$out"
eq "$(last "$out")" "paused|${ICON_BAR_CASSETTE_A}Song - A"
eq "$(pics "$out")" aa "playing and paused: the one drawing"
setup; step "$(P mpv Paused '' film.mkv "$FILM")"
eq "$(last "$(bar)")" "paused|${ICON_BAR_TV_0}film.mkv" "a paused video: the television"

case_ "stopped, or no title yet: hidden"
setup; step "$(P spotify Stopped A Song)" "$(P spotify Stopped A Song)"
eq "$(last "$(bar)")" "|"
setup; step "$(P chromium Playing 'Some Channel' '')" "$(P chromium Playing 'Some Channel' '')"
eq "$(last "$(bar)")" "|"

# ── several players ──────────────────────────────────────────────────────────
case_ "music plays, then a video in a Firefox tab (a wide picture) is paused: the music stays on the bar, its cassette"
setup; bv=$(P chromium.instance42 Paused 'Some Channel' 'A video' '' "$(art 1280 720)")
step "$(P spotify Playing Artist Song)" "$(P spotify Playing Artist Song)"
step "$bv" "$bv" "$(P spotify Playing Artist Song)"
out=$(bar)
eq "$(last "$out")" "playing|${ICON_BAR_CASSETTE_A}Song - Artist"
eq "$(cat "$XDG_RUNTIME_DIR/kawa-nowplaying.player")" spotify
case_ "both paused: the last one paused is shown (a video: its television, still)"
setup; fv=$(P mpv Paused '' film.mkv "$FILM")
step "$(P spotify Paused Artist Song)" "$(P spotify Paused Artist Song)"
step "$fv" "$(P spotify Paused Artist Song)" "$fv"
eq "$(last "$(bar)")" "paused|${ICON_BAR_TV_0}film.mkv"
case_ "the player shown quits mid-song: the other one (paused) takes its place — with its own picture (the video's television, then the song's cassette)"
setup; mv=$(P mpv Playing '' film.mkv "$FILM")
step "$mv" "$(P spotify Paused Artist Song)" "$mv"
step "$(P spotify Paused Artist Song)" "$(P spotify Paused Artist Song)"
out=$(bar)
has "$(shown "$out")" "playing|${ICON_BAR_TV_0}film.mkv" "the video first"
eq "$(last "$out")" "paused|${ICON_BAR_CASSETTE_A}Song - Artist"
case_ "the last player quits: hidden"
setup
step "$(P mpv Playing '' film.mkv)" "$(P mpv Playing '' film.mkv)"
step ""
out=$(bar); json_lines "$out"
eq "$(tail -n 1 <<<"$out")" '{"text":""}'
case_ "a player vanishes between the event and the look at all players: no error, hidden or the rest"
setup
step "$(P mpv Paused '' film.mkv "$FILM")"
out=$(bar); json_lines "$out"
eq "$(last "$out")" "paused|${ICON_BAR_TV_0}film.mkv" "the event's own line is used (its address too)"

# ── odd titles ───────────────────────────────────────────────────────────────
case_ "titles with & < > ' \" and a backslash: valid JSON, escaped markup, shown as they are"
setup
step "$(P spotify Playing "Tom & Jerry's \"Band\"" "<Live> 'Hall' \\ & more")"
out=$(bar)
json_lines "$out"; markup_ok "$out"
eq "$(last "$out")" "playing|${ICON_BAR_CASSETTE_A}<Live> 'Hall' \\ & more - Tom & Jerry's" "(an artist over 16 letters: cut at a word's end)"
case_ "… also while paused"
setup; step "$(P spotify Paused "A&B" "<x>")"
out=$(bar); json_lines "$out"; markup_ok "$out"
eq "$(last "$out")" "paused|${ICON_BAR_CASSETTE_A}<x> - A&B"
case_ "control characters (tab, ESC, CR) in a title: spaces, still valid JSON"
setup; step "$(P spotify Playing $'Art\tist' $'Ti\x1btle\rhere')"
out=$(bar); json_lines "$out"
eq "$(last "$out")" "playing|${ICON_BAR_CASSETTE_A}Ti tle here - Art ist"
case_ "a title with a line break: the first line shown, the rest skipped, nothing stops"
setup
step "$(P mpv Playing '' $'Part one\nPart two')" "$(P mpv Playing '' 'Part one')"
out=$(bar); json_lines "$out"
eq "$(last "$out")" "playing|${ICON_BAR_CASSETTE_A}Part one"
case_ "a very long title: the artist cut at a word's end to 16 letters or fewer, the title to what is left of 40 (the dash between them counts for two) — never an ellipsis"
setup; step "$(P spotify Playing 'Some Extremely Long Artist Name That Goes On' 'An Even Longer Title Of A Song That Never Ends At All')"
t=$(last "$(bar)"); t=$(strip "$t")
eq "$t" "An Even Longer Title Of - Some Extremely"
((${#t} - 1 <= 40)) && _ok || _no "${#t} characters with the dash and its spaces, which count for two"; lacks "$t" "…"
case_ "one long word: its last letters go (never half a letter: an accent stays with its letter)"
setup; step "$(P spotify Playing '' "Abcdefghijklmnopqrstuvwxyzabcdefghijklm"$'e\u0301'"xyz")"
t=$(last "$(bar)"); t=$(strip "$t")
eq "$t" "Abcdefghijklmnopqrstuvwxyzabcdefghijklm" "the e and its accent (letters 40 and 41) go together"
case_ "Arabic and Japanese: counted in characters (never cut mid-letter), valid JSON"
setup; step "$(P spotify Playing 'فيروز' 'نسم علينا الهوى من مفرق الوادي يا هوى دخل الهوى خدني على بلادي')"
out=$(bar); json_lines "$out"
t=$(last "$out"); t=$(strip "$t")
eq "$t" "نسم علينا الهوى من مفرق الوادي يا - فيروز" "Arabic is written with spaces: cut at a word's end"
setup; step "$(P spotify Playing '竹内まりや' 'プラスティック・ラヴ（2021リマスター・エクステンデッド・クラブ・ミックス・バージョン）')"
out=$(bar); json_lines "$out"
t=$(last "$out"); t=$(strip "$t")
eq "$t" "プラスティック・ラヴ（2021リマスター・エクステンデッド・クラブ - 竹内まりや" "Japanese has no spaces: cut at a character, all 33 that are left of the 40 (the artist 5, the rule 2)"
case_ "… also when the session's locale is C (byte counting would cut a letter in half)"
setup; step "$(P spotify Playing '竹内まりや' 'プラスティック・ラヴ（2021リマスター・エクステンデッド・クラブ・ミックス・バージョン）')"
out=$(LC_ALL=C bar); json_lines "$out"
t=$(last "$out"); t=$(strip "$t")
eq "$t" "プラスティック・ラヴ（2021リマスター・エクステンデッド・クラブ - 竹内まりや"
setup; step "$(P spotify Playing 'คาราบาว' 'เมดอินไทยแลนด์เวอร์ชันพิเศษที่ยาวมากจนต้องตัดออกบ้าง')"
out=$(LC_ALL=C bar); json_lines "$out"
t=$(last "$out"); t=$(strip "$t")
eq "${#t}" 41 "Thai has no spaces either: a character's edge (31 of the title, the dash, 7 of the artist)"; eq "$t" "เมดอินไทยแลนด์เวอร์ชันพิเศษที่ย - คาราบาว"

# ── the program around it ────────────────────────────────────────────────────
case_ "playerctl missing: the module hidden, and the script ends (waybar starts it again a second later)"
setup; rm "$STUBS/playerctl"
out=$(PATH=$(minipath bash cat timeout) timeout 10 kawa-nowplaying 2>/dev/null); r=$?
eq "$out" '{"text":""}'; eq "$r" 0
case_ "the bar goes away (waybar killed: SIGPIPE ignored, the next write fails): the script ends, playerctl with it"
setup; : >"$NP/hold"
step "$(P spotify Playing A Song)" "$(P spotify Playing A Song)"
step "$(P spotify Paused A Song)" "$(P spotify Paused A Song)"
step "$(P spotify Playing A Song)" "$(P spotify Playing A Song)"
( trap '' PIPE; exec timeout 20 kawa-nowplaying ) | head -n 1 >/dev/null
waitfor 3 eval '! alive "$NP/pids"' && _ok || { _no "playerctl outlived the bar"; clean; }
case_ "… also when it happens at any moment of the first lines (12 tries)"
left=0
for i in {1..12}; do
  setup; : >"$NP/hold"
  step "$(P spotify Playing A Song)" "$(P spotify Playing A Song)"
  step "$(P spotify Paused A Song)" "$(P spotify Paused A Song)"
  step "$(P spotify Playing A Song)" "$(P spotify Playing A Song)"
  ( trap '' PIPE; export NP_GAP=0.02; exec timeout 20 kawa-nowplaying ) 2>/dev/null | head -n $((i % 3 + 1)) >/dev/null
  waitfor 3 eval '! alive "$NP/pids"' || { left=$((left + 1)); clean; }
done
eq "$left" 0 "runs that left playerctl behind"
case_ "killed by waybar (SIGTERM): playerctl goes too"
setup; : >"$NP/hold"
step "$(P spotify Playing A Song)" "$(P spotify Playing A Song)"
kawa-nowplaying >"$TMP/out" 2>/dev/null & np=$!
waitfor 3 test -s "$NP/pids"
kill -TERM "$np"; wait "$np" 2>/dev/null
waitfor 3 eval '! alive "$NP/pids"' && _ok || { _no "playerctl outlived the script"; clean; }
json_lines "$(cat "$TMP/out")"

# ── the media keys ───────────────────────────────────────────────────────────
keys() { printf '%s\n' "$@" >"$NP/players"; }
acted() { cat "$NP/acted" 2>/dev/null; }
case_ "play-pause with music playing and a video paused (the video started first): the music"
setup; keys "$(P chromium.instance42 Paused Ch Video)" "$(P spotify Playing A Song)"
rc 0 kawa-nowplaying play-pause
eq "$(acted)" "play-pause spotify"
case_ "next / previous: to the player that plays"
: >"$NP/acted"; kawa-nowplaying next; kawa-nowplaying previous
eq "$(acted)" "next spotify"$'\n'"previous spotify"
case_ "two playing: the one the bar shows"
setup; keys "$(P mpv Playing '' film)" "$(P spotify Playing A Song)"; echo spotify >"$XDG_RUNTIME_DIR/kawa-nowplaying.player"
kawa-nowplaying play-pause; eq "$(acted)" "play-pause spotify"
case_ "nothing playing: the one the bar shows (the last paused), not the first player"
setup; keys "$(P chromium Paused Ch Video)" "$(P spotify Paused A Song)"; echo spotify >"$XDG_RUNTIME_DIR/kawa-nowplaying.player"
kawa-nowplaying play-pause; eq "$(acted)" "play-pause spotify"
case_ "the bar's player has quit since: playerctl's own pick"
setup; keys "$(P chromium Paused Ch Video)"; echo spotify >"$XDG_RUNTIME_DIR/kawa-nowplaying.player"
rc 0 kawa-nowplaying play-pause; eq "$(acted)" "play-pause chromium"
case_ "the bar not running (no file): a playing one, else playerctl's own pick"
setup; keys "$(P chromium Paused Ch Video)" "$(P mpv Playing '' film)"
kawa-nowplaying play-pause; eq "$(acted)" "play-pause mpv"
case_ "no player at all: could not (1)"
setup
rc 1 kawa-nowplaying play-pause
case_ "playerctl missing: could not (1)"
setup; rm "$STUBS/playerctl"
PATH=$(minipath bash cat timeout) kawa-nowplaying play-pause 2>/dev/null; eq "$?" 1
case_ "a player name with spaces or a leading dash is passed as one argument"
setup; keys "$(P '-weird player' Playing A Song)"
kawa-nowplaying next; eq "$(acted)" "next -weird player"

case_ "misuse (2); --help (0)"
setup
rc 2 kawa-nowplaying stop
rc 2 kawa-nowplaying --frobnicate
out=$(kawa-nowplaying --help); r=$?
eq "$r" 0; has "$out" "kawa-nowplaying play-pause|next|previous"

case_ "play-pause leaves nothing for the bar to read but the player shown: no click noted, no folder made (the label has no meter to light early)"
setup; printf '%s\n' "$(P spotify Paused A Song)" >"$NP/players"; echo spotify >"$XDG_RUNTIME_DIR/kawa-nowplaying.player"
kawa-nowplaying play-pause; eq "$(tail -n 1 "$NP/acted")" "play-pause spotify"
[[ ! -e $XDG_RUNTIME_DIR/kawa-nowplaying ]] && _ok || _no "a folder or a click file made: $(ls "$XDG_RUNTIME_DIR/kawa-nowplaying")"

done_
