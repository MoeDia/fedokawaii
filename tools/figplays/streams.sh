# sourced by a kit play (tools/sheets.sh, wm-play.sh): a pipewire of the kit's own, in the kit's runtime folder,
# with no sound card (wireplumber's hardware off): one silent-ended sink, "speakers", and two mpv streams on it
streams() {
  case $XDG_RUNTIME_DIR in /run/user/*) echo "streams: not in a kit" >&2; return 1 ;; esac
  local c=$HOME/.config n id _
  mkdir -p "$c/wireplumber/wireplumber.conf.d" "$c/pipewire/pipewire.conf.d"
  printf 'wireplumber.profiles = { main = { hardware.audio = disabled hardware.bluetooth = disabled hardware.video-capture = disabled } }\n' \
    >"$c/wireplumber/wireplumber.conf.d/99-kit.conf"
  printf 'context.objects = [ { factory = adapter args = { factory.name = support.null-audio-sink node.name = speakers node.description = "speakers" media.class = Audio/Sink audio.position = [ FL FR ] monitor.channel-volumes = true } } ]\n' \
    >"$c/pipewire/pipewire.conf.d/99-kit.conf"
  pipewire >"$KIT_OUT/pipewire.log" 2>&1 & sleep 1; wireplumber >"$KIT_OUT/wireplumber.log" 2>&1 & sleep 2
  pw-dump | grep -q '"alsa_output' && { echo "streams: a sound card in the kit" >&2; return 1; }
  ffmpeg -loglevel error -f lavfi -i sine=f=330:d=600 -f lavfi -i sine=f=440:d=600 -filter_complex amix -y "$HOME/tone.mka"
  for n in "radio:0.80:Hokusai radio" "lofi:0.55:Kuniyoshi lofi"; do
    mpv --no-config --no-video --ao=pipewire --force-media-title="${n##*:}" --audio-client-name="${n%%:*}" "$HOME/tone.mka" >/dev/null 2>&1 &
    for _ in $(seq 20); do
      id=$(pw-dump | python3 -I -c "import json,sys; print(next((o['id'] for o in json.load(sys.stdin) if o.get('info',{}).get('props',{}).get('node.name')==sys.argv[1]), ''))" "${n%%:*}")
      [[ -n $id ]] && break; sleep 0.2
    done
    n=${n#*:}; wpctl set-volume "$id" "${n%%:*}"
  done
}
streams_off() { pkill -x -P $$ mpv; pkill -x -P $$ wireplumber; pkill -x -P $$ pipewire; true; }
