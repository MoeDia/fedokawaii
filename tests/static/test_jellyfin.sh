#!/usr/bin/env bash
# tests/static/test_jellyfin.sh — the media server: both setup paths run s_jellyfin, which installs the
# wizard; the wizard makes user dia without a password, three libraries (no music), VAAPI, no remote access,
# Quick Connect on (S204.3: kawa-jellyfin --connect signs devices in with it), subtitles in English (S192.3b).
. "$(dirname "$0")/../lib/harness.sh"

case_ "s_jellyfin is called by the install and by the repair path"
n=$(grep -c '^  s_jellyfin\b' "$REPO/setup.sh")
[[ $n -ge 2 ]] && _ok || _no "s_jellyfin is called $n time(s) in setup.sh"

case_ "the wizard script is valid shell and makes what the owner asked"
w="$REPO/configs/setup/kawa-jellyfin-wizard"
bash -n "$w" && _ok || _no "syntax"
for k in '"Name":"dia"' 'Films:movies:films' 'Series:tvshows:series' 'Anime:tvshows:anime' vaapi 'EnableRemoteAccess":false' 'c["QuickConnectAvailable"]=True' 'SubtitleLanguagePreference"]="eng"'; do
  grep -qF -- "$k" "$w" && _ok || _no "missing: $k"
done
grep -qi 'music' "$w" && _no "a music library" || _ok
grep -q '"Password":"[^"]' "$w" && _no "a password in the wizard" || _ok

case_ "the server sees nothing of the home but ~/media (S196.3 sec1: the home's ACL let it read every world-readable file there)"
d=$(sed -n '/^s_jellyfin() {/,/^}/p' "$REPO/setup.sh")
for k in 'jellyfin.service.d/60-fedokawaii.conf' 'ProtectHome=tmpfs' 'BindReadOnlyPaths=-$TARGET_HOME/media' 'systemctl daemon-reload' 'try-restart jellyfin.service'; do
  grep -qF -- "$k" <<<"$d" && _ok || _no "s_jellyfin lacks: $k"
done
grep -qF 'ProtectHome' "$REPO/verify.sh" && _ok || _no "verify does not hold the server's view of the home"

done_
