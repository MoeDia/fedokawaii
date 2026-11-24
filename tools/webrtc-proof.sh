#!/usr/bin/env bash
# tools/webrtc-proof.sh [DIR] — S118.1: Firefox's own WebRTC, both ends in one headless page, on a private pipewire
# (its own runtime dir: the live audio graph is never touched). A null sink's monitor is the microphone; ffmpeg plays
# a "voice" (440 Hz) and a shared "tone" (880 Hz, a second stream) into the sink; the page takes getUserMedia on
# that microphone, sends it over an RTCPeerConnection to its own second end, records the far end with MediaRecorder
# and posts the recording to a local server; python/numpy then looks for both frequencies in it (and for silence
# when the sources are off). Exit 0 both heard, far end silent without them · 1 not · 2 the kit failed.
set -u
OUT=${1:-/dev/shm/webrtc-proof}; rm -rf "$OUT"; mkdir -p "$OUT"/{run,ff}; chmod 700 "$OUT/run"
HERE=$(cd "$(dirname "$0")" && pwd)
export XDG_RUNTIME_DIR=$OUT/run HOME=$OUT/home; mkdir -p "$HOME"
pids=()
cleanup() { kill "${pids[@]}" 2>/dev/null; wait 2>/dev/null; }; trap cleanup EXIT
pipewire >"$OUT/pw.log" 2>&1 & pids+=($!)
for _ in $(seq 50); do [[ -S $XDG_RUNTIME_DIR/pipewire-0 ]] && break; sleep 0.1; done
wireplumber >"$OUT/wp.log" 2>&1 & pids+=($!)
pipewire-pulse >"$OUT/pp.log" 2>&1 & pids+=($!)
for _ in $(seq 50); do pactl info >/dev/null 2>&1 && break; sleep 0.1; done
pactl info >/dev/null 2>&1 || { echo "webrtc-proof: no private pipewire-pulse" >&2; exit 2; }
pactl load-module module-null-sink sink_name=share >/dev/null
pactl set-default-sink share; pactl set-default-source share.monitor
mkdir -p "$OUT/www"; cp "$HERE/webrtc-proof.html" "$OUT/www/index.html"
python3 -I "$HERE/webrtc-proof.py" "$OUT" & pids+=("$!")
for _ in $(seq 50); do [[ -s $OUT/port ]] && break; sleep 0.1; done
PORT=$(cat "$OUT/port")
run() { # MODE: on (voice+tone) | off (nothing)
  rm -f "$OUT/rec-$1.webm"; rm -rf "$OUT/ff"; mkdir -p "$OUT/ff"
  local src=()
  if [[ $1 == on ]]; then
    ffmpeg -loglevel error -re -f lavfi -i "sine=f=440:r=48000" -f pulse -device share "voice" & src+=("$!")
    ffmpeg -loglevel error -re -f lavfi -i "sine=f=880:r=48000" -f pulse -device share "tone" & src+=("$!")
  fi
  sleep 1
  cat >"$OUT/ff/user.js" <<JS
user_pref("media.navigator.permission.disabled", true);
user_pref("media.navigator.streams.fake", false);
user_pref("media.peerconnection.ice.loopback", true);
user_pref("media.autoplay.default", 0);
user_pref("browser.shell.checkDefaultBrowser", false);
JS
  mkdir -p "$OUT/ff/p"; cp "$OUT/ff/user.js" "$OUT/ff/p/user.js"
  timeout 40 firefox --headless --no-remote --profile "$OUT/ff/p" "http://127.0.0.1:$PORT/?mode=$1" >"$OUT/ff-$1.log" 2>&1 &
  local f=$!
  for _ in $(seq 300); do [[ -s $OUT/rec-$1.webm || -s $OUT/page-$1.json ]] && break; sleep 0.1; done
  sleep 0.5; kill "${src[@]}" $f 2>/dev/null; wait $f 2>/dev/null; pkill -u "$UID" -f "profile $OUT/ff/p" 2>/dev/null; true
}
run on; run off
python3 -I "$HERE/webrtc-proof.py" --check "$OUT"; rc=$?
exit $rc
