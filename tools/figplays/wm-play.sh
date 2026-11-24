# wiremix on its Playback tab: a pipewire of the kit's own (its runtime folder, never his) with two mpv streams, 80 % and 55 %
echo "rt=$XDG_RUNTIME_DIR"; case $XDG_RUNTIME_DIR in /run/user/*) echo "refusing his runtime folder"; exit 1;; esac
setsid -f pipewire >/dev/null 2>&1; nap 1; setsid -f wireplumber >/dev/null 2>&1; nap 2
V=/dev/shm/a-fig/wm.mka; [ -s $V ] || ffmpeg -loglevel error -f lavfi -i "sine=f=330:d=600" -f lavfi -i "sine=f=440:d=600" -filter_complex amix -y $V
setsid -f mpv --no-video --volume=80 --force-media-title="Hokusai radio" --audio-client-name=radio $V >/dev/null 2>&1
setsid -f mpv --no-video --volume=55 --force-media-title="Kuniyoshi lofi" --audio-client-name=lofi $V >/dev/null 2>&1
nap 2
for n in radio:0.80 lofi:0.55; do
  id=$(pw-dump | python3 -c "import json,sys; n='${n%:*}'; print(next(o['id'] for o in json.load(sys.stdin) if o.get('info',{}).get('props',{}).get('application.name')==n or o.get('info',{}).get('props',{}).get('node.name')==n))")
  wpctl set-volume "$id" "${n#*:}"
done
panel; ready; nap 1
shot base
kawa-term --float --once mixer mixer 96x29 -- wiremix >/dev/null 2>&1 & nap 3
shot app-wiremix
