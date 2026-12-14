#!/usr/bin/env bash
# tests/status/test_configs.sh — the configs behind the bar's sound: the music meter gone (S225.18:
# no cava, its cava.conf not shipped, theme.sh retiring the one an earlier install left), the old
# "Share" output gone (kawa-sharesound's nodes only while a share runs), its file retired;
# then PipeWire's 50-quality.conf (rates, period, resampler) and WirePlumber's
# 50-bluetooth-quality.conf (the headphones' codecs); and the clean mic, gone: its file not
# shipped, theme.sh retiring the one an earlier install left.
. "$(dirname "$0")/lib.sh"
box

case_ "the music meter is gone: cava.conf not shipped, theme.sh retiring the one an earlier install left"
[[ ! -e $REPO/configs/home/.config/fedokawaii/cava.conf ]] && _ok || _no "cava.conf still shipped"
has "$(cat "$REPO/theme.sh")" "retire .config/fedokawaii/cava.conf"

case_ "no loopback running all the time for a share: 60-share.conf not shipped, theme.sh retiring the one an earlier install left; the portal starts kawa-sharesound"
[[ ! -e $REPO/configs/home/.config/pipewire/pipewire.conf.d/60-share.conf ]] && _ok || _no "60-share.conf still shipped"
has "$(cat "$REPO/theme.sh")" "retire .config/pipewire/pipewire.conf.d/60-share.conf 'share_sink'"
has "$(grep '^exec_before=' "$REPO/configs/home/.config/xdg-desktop-portal-wlr/config")" '@HOME@/.local/bin/kawa-sharesound portal'
has "$(grep -o 'node.name"\] != "[a-z_]*"' "$REPO/bin/kawa-quick")" '"kawa_share_mix"'

# ── what you hear ────────────────────────────────────────────────────────────
PW=$REPO/configs/home/.config/pipewire
nc() { sed -e 's/#.*//' "$1"; }
case_ "every PipeWire file: braces and brackets balanced (setup sets aside one PipeWire will not start with)"
for f in "$PW"/*.conf.d/*.conf; do
  eq "$(nc "$f" | tr -cd '{' | wc -c) $(nc "$f" | tr -cd '[' | wc -c)" "$(nc "$f" | tr -cd '}' | wc -c) $(nc "$f" | tr -cd ']' | wc -c)" "${f#"$PW"/}"
done
case_ "50-quality.conf: 48 kHz, the music's own rate when it plays alone (44.1 / 88.2 / 96 / 176.4 / 192 kHz), 1024 samples a period, never below 256 nor above 2048"
Q=$(nc "$PW/pipewire.conf.d/50-quality.conf")
has "$Q" 'default.clock.rate          = 48000'
has "$Q" 'default.clock.allowed-rates = [ 44100 48000 88200 96000 176400 192000 ]'
has "$Q" 'default.clock.quantum       = 1024'
has "$Q" 'default.clock.min-quantum   = 256'
has "$Q" 'default.clock.max-quantum   = 2048'
case_ "the resampler at quality 14 (the best there is) wherever streams are made: PipeWire's own, Pulse programs (Firefox), PipeWire programs (mpv) — in stream.properties, nothing else set there"
for f in pipewire.conf.d pipewire-pulse.conf.d client.conf.d; do
  eq "$(nc "$PW/$f/50-quality.conf" | grep -c 'resample.quality = 14')" 1 "$f"
  eq "$(nc "$PW/$f/50-quality.conf" | grep -c 'resample.quality')" 1 "$f: one quality"
  has "$(nc "$PW/$f/50-quality.conf" | tr -s ' \n' ' ')" "stream.properties = { resample.quality = 14 }" "$f"
done
case_ "50-bluetooth-quality.conf (WirePlumber 0.5): the codecs best first down to plain SBC, SBC-XQ and mSBC on, hardware volume, LDAC at its highest rate on every Bluetooth card"
B=$(nc "$REPO/configs/home/.config/wireplumber/wireplumber.conf.d/50-bluetooth-quality.conf")
has "$B" 'bluez5.codecs = [ ldac aptx_hd aptx aac sbc_xq sbc ]'
has "$B" 'bluez5.enable-sbc-xq = true'; has "$B" 'bluez5.enable-msbc = true'; has "$B" 'bluez5.enable-hw-volume = true'
has "$(grep -A8 'monitor.bluez.rules' <<<"$B")" 'device.name = "~bluez_card.*"'
has "$(grep -A8 'monitor.bluez.rules' <<<"$B")" 'bluez5.a2dp.ldac.quality = "hq"'
eq "$(tr -cd '{' <<<"$B" | wc -c) $(tr -cd '[' <<<"$B" | wc -c)" "$(tr -cd '}' <<<"$B" | wc -c) $(tr -cd ']' <<<"$B" | wc -c)" "its brackets balanced"

# ── the clean mic: gone ──────────────────────────────────────────────────────
case_ "the clean mic is taken out: no echo-cancel module in any PipeWire file shipped, 60-clean-mic.conf not among them"
[[ ! -e $PW/pipewire.conf.d/60-clean-mic.conf ]] && _ok || _no "60-clean-mic.conf is still shipped"
eq "$(grep -rl 'libpipewire-module-echo-cancel' "$PW" 2>/dev/null)" "" "an echo-cancel module in: $(grep -rl 'libpipewire-module-echo-cancel' "$PW" 2>/dev/null)"
case_ "theme.sh retires the one an earlier install left (while it is still ours: its echo-cancel module says so)"
has "$(cat "$REPO/theme.sh")" "retire .config/pipewire/pipewire.conf.d/60-clean-mic.conf 'libpipewire-module-echo-cancel'"

done_
