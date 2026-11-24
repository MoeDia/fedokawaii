# wiremix on its Playback tab: streams.sh's two mpv streams, 80 % and 55 %, on a sink with no card behind it
. "$(dirname "${BASH_SOURCE[0]}")/streams.sh"
streams || exit 1
panel; ready; nap 1
shot base
setsid -f kawa-term --float --once mixer mixer 96x29 -- wiremix >/dev/null 2>&1; nap 3
shot app-wiremix
streams_off
