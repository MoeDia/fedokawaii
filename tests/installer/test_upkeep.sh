#!/usr/bin/env bash
# tests/installer/test_upkeep.sh — setup.sh's season's update and repair on a finished install
# (the fake machine): offline they say so within half a minute, not after minutes; a package
# transaction cut off half-way is tidied before it is tried again, and a failure never claims
# "nothing was changed"; a fighting service of yours that cannot be disabled (static: D-Bus
# starts it) is masked; your upkeep.conf counts with quotes too; every package change runs as
# a service of its own (a closed window cuts none in half). A machine set up earlier:
# taken out of the input group once (never again once you put yourself back), the Bluetooth
# dongle's and the shutdown's settings put back, systemd-oomd's rules taken out.
. "$(dirname "$0")/lib.sh"
TK=/usr/local/lib/fedokawaii
tk() { fkrun bash "$TK/setup.sh" "$@"; }
grubenv() { touch "$FKH/grubenv"; sed -i "/^${1%%=*}=/d" "$FKH/grubenv"; echo "$1" >>"$FKH/grubenv"; }   # grubenv KEY=VALUE — the rest kept

world built; releases
fkh mounts /run/fedokawaii/top     # (the update's top level: a real mount needs root)
keep built

case_ "update offline: said within half a minute of tries (exit 1), what to do named"
fkh net off
tk --update; eq "$RC" 1
has "$OUT" "no network — connect to one (nmtui), then run it again"
n=$(grep -c 'curl\] .*mirrors.fedoraproject.org' "$CALLS"); ((n >= 3 && n <= 7)) && _ok || _no "$n tries before giving up (wanted about 6)"
eq "$(cut -d' ' -f2 "$W/var/lib/fedokawaii/last-update")" stopped "recorded as stopped"
case_ "repair offline: about half a minute of tries, then what needs no network"
reset_calls; tk --repair
has "$OUT" "offline: only what needs no network is repaired now"
n=$(grep -c 'curl\] .*mirrors.fedoraproject.org' "$CALLS"); ((n >= 3 && n <= 7)) && _ok || _no "$n tries"
rm -f "$FKH/net"

case_ "update: packages left twice by a transaction cut off half-way — tidied before anything else, then the update goes through"
back built; echo "kernel-core-6.19.2-200.fc45.x86_64" >"$FKH/dups"; fkh pending "bash 5.2-1.fc45 5.3-1.fc45"; fkh_add installed bash
tk --update; eq "$RC" 0 "$(grep -E '✘|failed' <<<"$OUT" | head -n3 | tr '\n' '|')"
called 'dnf\] -y remove --duplicates'; eq "$(cat "$FKH/dups")" "" "no package left twice"
has "$OUT" "update done"
# (the transaction failing on the running system: tests/installer/test_update_flow.sh)

case_ "update with too little room on /: stopped before anything changes, with what to do"
back built; fkh btrfs-free $((5 * 1024 ** 3))
tk --update; eq "$RC" 1; has "$OUT" "only 5.0GB free on / — this needs 15GB: delete old snapshots"
not_called 'snapper\] -c root create'; not_called 'dnf\] .*upgrade'
case_ "…a disk full to the last byte (not even the log can be written): the same sentence, never a raw error"
back built; fkh btrfs-free 0
# (/var/log and /var/lib/fedokawaii, each a full file system of its own holding what it held)
fkrun bash -c 'for d in /var/log /var/lib/fedokawaii; do s=$1/save$RANDOM; cp -a "$d" "$s"
    mount -t tmpfs -o size=1m fkfull "$d" && cp -a "$s/." "$d/" && rm -rf "$s"; head -c 2m /dev/zero >"$d/.fill" 2>/dev/null
  done; exec bash /usr/local/lib/fedokawaii/setup.sh --update' _ "$W"
eq "$RC" 1; has "$OUT" "only 0B free on / — this needs 15GB"; lacks "$OUT" "✘ line"; lacks "$OUT" "No space left"

case_ "the snapshot count the menu shows: recorded by an update; once every snapshot is gone, only repair's own (never the old count)"
back built; printf '%s\n' "1,fedokawaii baseline" "2,pre" "3,post" >"$FKH/snaps"
tk --update; eq "$RC" 0; eq "$(cat "$W/var/lib/fedokawaii/snapshots")" "$(grep -c . "$FKH/snaps")" "the count snapper has (with the update's own)"
called '^fkuser\[rustup\] update$'; called '^fkuser\[uv\] python upgrade'   # (Rust and Python kept current, as you)
: >"$FKH/snaps"; tk --repair; eq "$(cat "$W/var/lib/fedokawaii/snapshots")" 1 "none left but the one repair takes first: 1"
grep -q ',before repair ' "$FKH/snaps" && _ok || _no "no snapshot before the repair: $(cat "$FKH/snaps")"
touch "$FKH/snapper-fail"; printf '%s\n' "1,x" "2,y" "3,z" >"$FKH/snaps"; tk --repair
eq "$(cat "$W/var/lib/fedokawaii/snapshots")" 1 "snapper not answering: the record as it was"
has "$OUT" "no snapshot before this repair"; rm -f "$FKH/snapper-fail"

case_ "repair: your dunst fighting mako — static (D-Bus starts it), so masked, not only switched off"
back built; fkh_add units "user-static dunst.service" "user-active dunst.service"
printf '%s\n' "ro rootflags=subvol=root rhgb quiet amdgpu.ppfeaturemask=0xfff7ffff" "ro rootflags=subvol=root rhgb quiet" >"$FKH/grub-args"
tk --repair
has "$OUT" "your dunst.service fights mako"
called 'systemctl\] --user mask dunst.service'
case_ "…the same repair: a boot entry without amdgpu.ppfeaturemask (verify fails it) gets it back"
eq "$(grep -c 'amdgpu.ppfeaturemask=0xfff7ffff' "$FKH/grub-args")" 2 "every entry: $(tr '\n' '|' <"$FKH/grub-args")"
case_ "repair: an enabled one is switched off (and not masked); the GPU's kernel argument in place: not added again"
back built; fkh_add units "user-enabled swaync.service" "user-active swaync.service"
tk --repair; called 'systemctl\] --user disable --now swaync.service'; not_called 'mask swaync'; not_called 'grubby\] --update-kernel=ALL --args=amdgpu'

case_ "Syncplay: an update finds it in place; repair puts back one gone (its folder, starters and pin)"
back built; reset_calls
tk --update; eq "$RC" 0; has "$OUT" "Syncplay v1.7.6 — in place"; not_called 'git\] .*clone .*Syncplay'
back built; rm -rf "$W/home/fkuser/.local/share/fedokawaii/syncplay" "$W/home/fkuser/.local/bin/syncplay" \
  "$W/home/fkuser/.local/share/fedokawaii/upstream/syncplay"
tk --repair; called 'git\] .*clone .*Syncplay'; has "$OUT" "✔ Syncplay v1.7.6 (no window)"
[[ -x $W/home/fkuser/.local/bin/syncplay ]] && _ok || _no "syncplay not put back"
eq "$(cat "$W/home/fkuser/.local/share/fedokawaii/upstream/syncplay")" "$(. "$REPO/lib/upstream.sh"; syncplay_pin)"
case_ "the terminal's foot off its pin: the update builds it; in place: left alone"
back built; reset_calls; tk --update; eq "$RC" 0; not_called 'git\] .*clone .*foot'
back built; echo stale >"$W/usr/local/bin/foot.built"; reset_calls
tk --update; eq "$RC" 0 "$(grep -E '✘|failed' <<<"$OUT" | head -n3 | tr '\n' '|')"; called 'git\] .*clone .*foot'
eq "$(cat "$W/usr/local/bin/foot.built")" "$( { printf '%s\n' "$(conf_val FOOT_TAG)" "$(conf_val FOOT_COMMIT)"; cat "$REPO/src/foot/foot.patch"; } | sha256sum | cut -d' ' -f1)" "the record of the build"
case_ "the notices' mako off its pin (a toolkit with a new patch): the update builds it before the theme writes its config; in place: left alone"
back built; reset_calls; tk --update; eq "$RC" 0; not_called 'git\] .*clone .*mako'
back built; echo stale >"$W/usr/local/bin/mako.built"; reset_calls
tk --update; eq "$RC" 0 "$(grep -E '✘|failed' <<<"$OUT" | head -n3 | tr '\n' '|')"; called 'git\] .*clone .*mako'
m=$(grep -n "notices' mako" <<<"$OUT" | head -n1 | cut -d: -f1); t=$(grep -n 'update: the theme' <<<"$OUT" | head -n1 | cut -d: -f1)
[[ -n $m && -n $t ]] && ((m < t)) && _ok || _no "mako at line ${m:-none}, the theme at ${t:-none}"
eq "$(cat "$W/usr/local/bin/mako.built")" "$( { printf '%s\n' "$(conf_val MAKO_TAG)" "$(conf_val MAKO_COMMIT)"; cat "$REPO/src/mako/mako.patch"; } | sha256sum | cut -d' ' -f1)" "the record of the build"
case_ "yazi off its pin (a toolkit with a new patch): the update fetches its crates, a network that drops tried again, and builds it; in place: left alone"
YREC=$W/home/fkuser/.local/share/fedokawaii/upstream/yazi.built
back built; reset_calls; tk --update; eq "$RC" 0; not_called 'git\] .*clone .*yazi'
back built; echo stale >"$YREC"; fkh fail-cargo 1; reset_calls
tk --update; eq "$RC" 0 "$(grep -E '✘|failed' <<<"$OUT" | head -n3 | tr '\n' '|')"; called 'git\] .*clone .*yazi'
eq "$(grep -c 'cargo\] fetch --locked' "$CALLS")" 2 "the fetch tried again"; called 'cargo\] build --release --locked -p yazi-fm'
eq "$(cat "$YREC")" "$( { printf '%s\n' "$(conf_val YAZI_TAG)" "$(conf_val YAZI_COMMIT)"; cat "$REPO/src/yazi/yazi.patch"; } | sha256sum | cut -d' ' -f1)"
case_ "…a build that fails: said, its checkout gone, the yazi there stays, the update's other steps go on; the next update builds it"
back built; echo stale >"$YREC"; fkh fail-cargo-build 1; reset_calls
tk --update; has "$OUT" "the yazi build failed"; has "$OUT" "update: the theme"
[[ ! -e $W/home/fkuser/.local/src/yazi ]] && _ok || _no "the checkout left behind"
[[ -x $W/home/fkuser/.local/bin/yazi ]] && _ok || _no "the yazi there was taken away"; eq "$(cat "$YREC")" stale "not recorded as built"
reset_calls; tk --update; eq "$RC" 0 "$(grep -E '✘|failed' <<<"$OUT" | head -n3 | tr '\n' '|')"; called 'cargo\] build --release --locked -p yazi-fm'; [[ $(cat "$YREC") != stale ]] && _ok || _no "the second update did not build it"
case_ "…crates that cannot be fetched: three tries, said, no build, its checkout gone"
back built; echo stale >"$YREC"; fkh fail-cargo 3; reset_calls
tk --update; has "$OUT" "could not fetch yazi's crates"; eq "$(grep -c 'cargo\] fetch --locked' "$CALLS")" 3 "three tries"; not_called 'cargo\] build'
[[ ! -e $W/home/fkuser/.local/src/yazi ]] && _ok || _no "the checkout left behind"
case_ "…crates from the stick (pinned_dir, YAZI_CRATES_SHA256): unpacked, cargo's source replacement with them, nothing fetched; other bytes under its name refused"
mkdir -p "$TMP/cr/.cargo" "$TMP/cr/vendor/a-1.0"; echo '[source.crates-io]' >"$TMP/cr/.cargo/config.toml"; : >"$TMP/cr/vendor/a-1.0/lib.rs"
tar -C "$TMP/cr" --zstd -cf "$TMP/cr.tar.zst" .cargo/config.toml vendor; CS=$(sha256sum "$TMP/cr.tar.zst" | cut -d' ' -f1)
back built; echo stale >"$YREC"; fk_plain sed -i "s/^YAZI_CRATES_SHA256=.*/YAZI_CRATES_SHA256=$CS/" "$W$TK/lib/upstream.sh"
fk_plain install -D -m 644 "$TMP/cr.tar.zst" "$W/var/lib/fedokawaii/pinned/$CS"; reset_calls
tk --update; eq "$RC" 0 "$(grep -E '✘|failed' <<<"$OUT" | head -n3 | tr '\n' '|')"; not_called 'cargo\] fetch'; called 'cargo\] build --release --locked -p yazi-fm'
[[ $(cat "$YREC") != stale ]] && _ok || _no "not recorded as built"
back built; echo stale >"$YREC"; fk_plain sed -i "s/^YAZI_CRATES_SHA256=.*/YAZI_CRATES_SHA256=$CS/" "$W$TK/lib/upstream.sh"
echo other >"$TMP/cr.other"; fk_plain install -D -m 644 "$TMP/cr.other" "$W/var/lib/fedokawaii/pinned/$CS"; reset_calls
tk --update; has "$OUT" "is not yazi's pinned crates (sha256)"; not_called 'cargo\] '; eq "$(cat "$YREC")" stale "not recorded as built"
case_ "bluetui off its pin (a patch changed): the update builds it from its pinned tag, fetching its crates, and records it; in place: left alone"
BREC=$W/home/fkuser/.local/share/fedokawaii/upstream/bluetui.built
back built; reset_calls; tk --update; eq "$RC" 0; not_called 'git\] .*clone .*bluetui'
back built; echo stale >"$BREC"; reset_calls
tk --update; eq "$RC" 0 "$(grep -E '✘|failed' <<<"$OUT" | head -n3 | tr '\n' '|')"; called 'git\] .*clone .*bluetui'; called 'cargo\] build --release --locked -j'
eq "$(cat "$BREC")" "$( { printf '%s\n' "$(conf_val BLUETUI_TAG)" "$(conf_val BLUETUI_COMMIT)"; cat "$REPO/src/bluetui/bluetui.patch"; } | sha256sum | cut -d' ' -f1)"
[[ ! -e $W/home/fkuser/.local/src/bluetui ]] && _ok || _no "the checkout left behind"
case_ "btop off its pin (a patch changed): the update builds it from its pinned tag with src/btop/btop.patch (make, the card's library opened by name) and records it; in place: left alone"
TREC=$W/home/fkuser/.local/share/fedokawaii/upstream/btop.built
back built; reset_calls; tk --update; eq "$RC" 0; not_called 'git\] .*clone .*btop'
back built; echo stale >"$TREC"; reset_calls
tk --update; eq "$RC" 0 "$(grep -E '✘|failed' <<<"$OUT" | head -n3 | tr '\n' '|')"; called 'git\] .*clone .*btop'; called 'make\] -C .*/btop .*GPU_SUPPORT=true'
eq "$(cat "$TREC")" "$( { printf '%s\n' "$(conf_val BTOP_TAG)" "$(conf_val BTOP_COMMIT)"; cat "$REPO/src/btop/btop.patch"; } | sha256sum | cut -d' ' -f1)"
[[ ! -e $W/home/fkuser/.local/src/btop ]] && _ok || _no "the checkout left behind"
case_ "btop's patch: a memory row's value and a disk's size written whole over the divider, never trans() (F31: '7.50─GiB'); Fedora's btop forbidden (no second btop to fall back to)"
grep -qx -- '-.*: trans(humanized))' "$REPO/src/btop/btop.patch" && _ok || _no "the patch does not take trans(humanized) out"
grep -qx -- '+.*: humanized)' "$REPO/src/btop/btop.patch" && _ok || _no "the patch does not write humanized whole"
grep -qx -- '+.*+ total + Fx::ub;' "$REPO/src/btop/btop.patch" && grep -qx -- '+.*+ human_total + Fx::ub + .*' "$REPO/src/btop/btop.patch" && _ok || _no "a disk's size still through its divider"
case_ "btop's patch: its meters are the desktop's pips (S233) — U+FF00F lit, U+FF010 the unlit dots in meter_bg — and nothing else changed"
grep -qxF -- $'+\tconst string meter = "\\U000FF00F";' "$REPO/src/btop/btop.patch" && _ok || _no "the lit cell is not the pip U+FF00F"
grep -qxF -- $'+\tconst string meter_off = "\\U000FF010";' "$REPO/src/btop/btop.patch" && _ok || _no "no unlit pip U+FF010"
grep -qx -- '+.*Theme::c("meter_bg") + Symbols::meter_off \* (width + 1 - i);' "$REPO/src/btop/btop.patch" && _ok || _no "the unlit cells are not drawn with meter_off"
eq "$(grep -c '^[-+][^-+]' "$REPO/src/btop/btop.patch")" 11 "three lines for the values, five for the meter, nothing else"
( . "$REPO/lib/manifest.sh"; printf '%s\n' "${FORBIDDEN_PKGS[@]}" ) | grep -qx btop && _ok || _no "Fedora's btop is not forbidden"
case_ "a machine where lpf built Spotify's app: verify says so; the update hands lpf, the recipe and the app to dnf's clean-up, then takes lpf's account and folder"
back built; fk bash -c '. /usr/local/bin/_lib.sh; fake_lpf_era'
fkrun bash "$TK/verify.sh"; has "$OUT" "lpf and Spotify's old app are still installed"
reset_calls; tk --update; eq "$RC" 0 "$(grep -E '✘|failed' <<<"$OUT" | head -n3 | tr '\n' '|')"
called 'dnf\] -y mark dependency lpf-spotify-client'; called 'dnf\] -y mark dependency spotify-client'; called 'dnf\] -y autoremove'
for p in lpf lpf-spotify-client spotify-client; do pkg_has "$p" && _no "$p still installed" || _ok; done
grep -q '^pkg-build:' "$W/etc/passwd" "$W/etc/group" && _no "lpf's account pkg-build left" || _ok
[[ ! -e $W/var/lib/lpf && ! -e $W/etc/sudoers.d/pkg-build ]] && _ok || _no "lpf's folder or sudoers rule left"
has "$OUT" "lpf's leftovers (it built Spotify's app here once) removed: /var/lib/lpf · the user pkg-build"
has "$OUT" "✔  no lpf, nothing it left (Spotify is its web player)"; lacks "$OUT" "installed outside the manifest"
case_ "…lpf gone but its account and folder left (removed by hand): verify warns, repair takes them out"
back built; fk bash -c '. /usr/local/bin/_lib.sh; fake_lpf_era; sed -i "/^\(lpf\|lpf-spotify-client\|spotify-client\)\$/d" /var/lib/fkh/installed'
fkrun bash "$TK/verify.sh"; has "$OUT" "lpf's leftovers: the user pkg-build /var/lib/lpf"
tk --repair; [[ ! -e $W/var/lib/lpf ]] && ! grep -q '^pkg-build:' "$W/etc/passwd" && _ok || _no "repair left lpf's leftovers"
case_ "a machine from EasyEffects' time (and Calf with it), presets saved: the update hands both to dnf's clean-up, and says once where the presets stay"
back built
fk bash -c '. /usr/local/bin/_lib.sh; for p in easyeffects calf; do add installed "$p"; add orphans "$p"; done; echo "easyeffects User" >>"$FKH/userinstalled"
  mkdir -p /home/fkuser/.config/easyeffects/output; echo "{}" >/home/fkuser/.config/easyeffects/output/music.json; chown -R fkuser: /home/fkuser/.config/easyeffects'
reset_calls; tk --update; eq "$RC" 0 "$(grep -E '✘|failed' <<<"$OUT" | head -n3 | tr '\n' '|')"
called 'dnf\] -y mark dependency easyeffects'; called 'dnf\] -y autoremove'
for p in easyeffects calf; do pkg_has "$p" && _no "$p still installed" || _ok; done
has "$OUT" "EasyEffects is no longer part of the desktop: your 1 preset(s) stay in ~/.config/easyeffects"
[[ -f $W/home/fkuser/.config/easyeffects/output/music.json ]] && _ok || _no "the preset was touched"
tk --update; lacks "$OUT" "EasyEffects is no longer part" "said once"

case_ "update: presenterm and spotify_player (release binaries this desktop no longer has) leave ~/.local/bin"
back built
for t in presenterm spotify_player; do
  printf '#!/bin/sh\n' >"$W/home/fkuser/.local/bin/$t"; echo v0.1.0 >"$W/home/fkuser/.local/share/fedokawaii/upstream/$t"
done
fk_perms; tk --update; eq "$RC" 0
[[ ! -e $W/home/fkuser/.local/bin/presenterm && ! -e $W/home/fkuser/.local/bin/spotify_player ]] && _ok || _no "a retired tool stayed"
case_ "repair: the sound card napping now (snd_hda_intel power_save 1: a click at each volume change): verify says so, repair sets 0 at once"
back built; mkdir -p "$W/sys/module/snd_hda_intel/parameters"; echo 1 >"$W/sys/module/snd_hda_intel/parameters/power_save"
fkrun bash "$TK/verify.sh"; has "$OUT" "✘  the sound card never naps (no click at a volume change) — snd_hda_intel power_save is 1 now"
tk --repair; eq "$(cat "$W/sys/module/snd_hda_intel/parameters/power_save")" 0
rm -rf "$W/sys/module/snd_hda_intel"
case_ "repair: a boot entry that lost the console argument (no black-screen wait at boot) gets it back"
back built; sed -i '1 s/ systemd.tty.term.console=dumb//' "$FKH/grub-args"
tk --repair; called 'grubby\] --update-kernel=ALL --args=systemd.tty.term.console=dumb'
eq "$(grep -c systemd.tty.term.console=dumb "$FKH/grub-args")" 2 "both entries carry it again"
not_called 'grubby\] --update-kernel=ALL --args=rhgb' "rhgb is there already: grubby not run for it"
case_ "repair: entries without rhgb quiet (an install that left them out: no splash) get them"
back built; sed -i 's/ rhgb quiet//' "$FKH/grub-args"
tk --repair; called 'grubby\] --update-kernel=ALL --args=rhgb'; called 'grubby\] --update-kernel=ALL --args=quiet'
eq "$(grep -c ' rhgb' "$FKH/grub-args")" 2 "both entries"
case_ "repair: a quiet boot again — the arguments an entry lost, the consoles' cursor file, greetd's drop-in after the splash"
back built; sed -i '1 s/ vt.global_cursor_default=0//; 2 s/ systemd.show_status=false//' "$FKH/grub-args"
rm -f "$W/etc/profile.d/fedokawaii-console.sh"; sed -i '/retain-splash/d' "$W/etc/systemd/system/plymouth-quit.service.d/fedokawaii.conf"; sed -i '/^OnFailure=/d; s/^Conflicts=.*/& plymouth-quit.service/' "$W/etc/systemd/system/greetd.service.d/fedokawaii.conf"
fkrun bash "$TK/verify.sh"; eq "$RC" 3
tk --repair
called 'grubby\] --update-kernel=ALL --args=vt.global_cursor_default=0'; called 'grubby\] --update-kernel=ALL --args=systemd.show_status=false'
not_called 'grubby\] --update-kernel=ALL --args=loglevel=3' "an argument every entry has: grubby not run for it"
eq "$(grep -c 'vt.global_cursor_default=0' "$FKH/grub-args")" 2; eq "$(grep -c 'systemd.show_status=false' "$FKH/grub-args")" 2
[[ -s $W/etc/profile.d/fedokawaii-console.sh ]] && _ok || _no "the cursor file not written again"
has "$(cat "$W/etc/systemd/system/plymouth-quit.service.d/fedokawaii.conf")" "plymouth quit --retain-splash"
lacks "$(cat "$W/etc/systemd/system/greetd.service.d/fedokawaii.conf")" "plymouth-quit.service" "the old Conflicts= on plymouth-quit gone"
has "$(cat "$W/etc/systemd/system/greetd.service.d/fedokawaii.conf")" "OnFailure=fedokawaii-login-failed.service"
fkrun bash "$TK/verify.sh"; eq "$RC" 0 "$(grep '✘' <<<"$OUT" | head -n3 | tr '\n' '|')"
case_ "update: a quiet boot too (an install from before it gets the arguments with its next update)"
back built; sed -i 's/ loglevel=3//' "$FKH/grub-args"; rm -f "$W/etc/profile.d/fedokawaii-console.sh"
tk --update; eq "$RC" 0 "$(grep -E '✘|failed' <<<"$OUT" | head -n3 | tr '\n' '|')"
eq "$(grep -c 'loglevel=3' "$FKH/grub-args")" 2; [[ -s $W/etc/profile.d/fedokawaii-console.sh ]] && _ok || _no "no cursor file"
case_ "the machine an older setup left: vi a link to nvim — dracut follows it and fails (a new kernel's scriptlet: no boot image)"
back built; ln -sfn ../../bin/nvim "$W/usr/local/bin/vi"; rm -f "$W/boot/initramfs-$(uname -r).img"
fkrun dracut -f --kver "$(uname -r)"; eq "$RC" 1; has "$OUT" "could not locate dependency /usr/lib64/lua/5.1/lpeg.so"
[[ ! -e $W/boot/initramfs-$(uname -r).img ]] && _ok || _no "an image made through the link"
fkrun bash "$TK/verify.sh"; eq "$RC" 3; has "$OUT" "✘  vi → nvim (a script"; has "$OUT" "✘  kernels without a boot image"
case_ "… repair: vi a script first (nvim still opens through it), then the missing image is made; verify passes"
tk --repair
[[ ! -L $W/usr/local/bin/vi ]] && _ok || _no "vi still a link"
eq "$(cat "$W/usr/local/bin/vi")" $'#!/bin/sh\nexec nvim "$@"'
called "dracut\\] -f --kver $(uname -r)"; [[ -s $W/boot/initramfs-$(uname -r).img ]] && _ok || _no "no image made"
fkrun bash "$TK/verify.sh"; eq "$RC" 0 "$(grep '✘' <<<"$OUT" | head -n3 | tr '\n' '|')"
case_ "repair, on the owner's machine as found (19 Oct): root's file in the home (an older report's), the first-start report's unit gone — handed back, put back and enabled; verify passes"
back built
fk bash -c 'mkdir -p /home/fkuser/downloads; echo old >/home/fkuser/downloads/fedokawaii-report.txt; chown 0:0 /home/fkuser/downloads/fedokawaii-report.txt'
rm -f "$W/etc/systemd/system/fedokawaii-report.service"; sed -i '/^enabled fedokawaii-report\.service$/d' "$FKH/units"
fkrun bash "$TK/verify.sh"; eq "$RC" 3; has "$OUT" "✘  files in your home that are not yours: root ~/downloads/fedokawaii-report.txt"; has "$OUT" "✘  the health report runs once, on the first start"
tk --repair
eq "$(fk stat -c %U /home/fkuser/downloads/fedokawaii-report.txt)" fkuser "the file handed back"
has "$OUT" "your home: 1 file(s) of root's handed back to you"
has "$(cat "$W/etc/systemd/system/fedokawaii-report.service" 2>/dev/null)" "ExecStart=/usr/local/bin/fedokawaii-report --boot"
grep -qx 'enabled fedokawaii-report.service' "$FKH/units" && _ok || _no "the report's unit not enabled"
fkrun bash "$TK/verify.sh"; eq "$RC" 0 "$(grep '✘' <<<"$OUT" | head -n3 | tr '\n' '|')"
case_ "… and update mends vi before dnf brings a new kernel (whose boot image dracut makes)"
back built; ln -sfn ../../bin/nvim "$W/usr/local/bin/vi"
tk --update; eq "$RC" 0
[[ ! -L $W/usr/local/bin/vi ]] && _ok || _no "vi still a link after the update"
has "$OUT" "update: vi: a script for nvim" "said, before the packages (dnf_upgrade follows it)"
case_ "repair: Fedora's every-session boot-success timer on again (a fresh preset): off again, the desktop's stays"
back built; fkh_add units "global-enabled grub-boot-success.timer"
tk --repair; called 'systemctl\] --global disable grub-boot-success.timer'
grep -qx "global-enabled grub-boot-success.timer" "$FKH/units" && _no "still on for every session" || _ok
case_ "repair: neovim's Python tools after a new Fedora's Python (their venv's python dangles): installed anew, once"
back built; v=$W/home/fkuser/.local/share/nvim/mason/packages/debugpy/venv/bin; mkdir -p "$v"; ln -s /usr/bin/python3.0 "$v/python"; reset_calls
tk --repair; has "$OUT" "neovim's Python tools ran on an earlier Fedora's Python"; called 'nvim\] .*MasonInstall basedpyright ruff debugpy codelldb'
back built; v=$W/home/fkuser/.local/share/nvim/mason/packages/debugpy/venv/bin; mkdir -p "$v"; ln -s /bin/sh "$v/python"; reset_calls
tk --repair; lacks "$OUT" "neovim's Python tools ran on"; not_called 'MasonInstall'
case_ "repair: neovim's tools from the stick (nvim-tools.tar.zst): unpacked, the build's home made the user's, only the tools it lacks to Mason; one an update moved stays"
mkdir -p "$TMP/nt/mason/packages/taplo" "$TMP/nt/mason/packages/ruff" "$TMP/nt/site/parser" "$TMP/nt/mason/registries/github/mason-org/mason-registry"
printf 'exec "@HOME@/.local/share/nvim/mason/packages/taplo/t"\n' >"$TMP/nt/mason/packages/taplo/taplo"; echo stick >"$TMP/nt/mason/packages/ruff/ruff"; : >"$TMP/nt/site/parser/c.so"
echo '{"download_timestamp":1,"version":"x"}' >"$TMP/nt/mason/registries/github/mason-org/mason-registry/info.json"
tar -C "$TMP/nt" --zstd -cf "$TMP/nt.tar.zst" mason site
back built; fk_plain install -D -m 644 "$TMP/nt.tar.zst" "$W/var/lib/fedokawaii/pinned/nvim-tools.tar.zst"
n=$W/home/fkuser/.local/share/nvim; rm -rf "$n/mason"; mkdir -p "$n/mason/packages/ruff"; echo moved >"$n/mason/packages/ruff/ruff"; reset_calls
tk --repair; called 'nvim\] .*MasonInstall basedpyright debugpy codelldb lua-language-server \+'; not_called 'MasonInstall.*(taplo|ruff)'
eq "$(cat "$n/mason/packages/taplo/taplo")" 'exec "/home/fkuser/.local/share/nvim/mason/packages/taplo/t"' "the build's home made the user's"
eq "$(cat "$n/mason/packages/ruff/ruff")" moved "the update's ruff stays"; [[ -f $n/site/parser/c.so ]] && _ok || _no "the parsers not unpacked"
lacks "$(cat "$n/mason/registries/github/mason-org/mason-registry/info.json")" '"download_timestamp":1,' "its registry counted as fetched now"

case_ "repair: a new kernel (waiting for its restart) without its boot image gets one (dracut --kver), and verify passes after"
back built; fkh kernels "99.1.1-200.fc45.x86_64" "$(uname -r)"; echo vmlinuz >"$W/boot/vmlinuz-99.1.1-200.fc45.x86_64"
mkdir -p "$W/etc/dracut.conf.d"; echo 'force_drivers+=" xfs vfat "' >"$W/etc/dracut.conf.d/fedokawaii.conf"   # (the images' drivers in place: no rebuild of all)
tk --repair; has "$OUT" "kernel 99.1.1-200.fc45.x86_64 has no boot image (initramfs) — dracut makes it now"
called 'dracut\] -f --kver 99.1.1-200.fc45.x86_64'
[[ -s $W/boot/initramfs-99.1.1-200.fc45.x86_64.img ]] && _ok || _no "no image made"
has "$OUT" "problem(s) before, 0 now"
case_ "update: the same, counted among the parts that failed when dracut cannot"
back built; fkh kernels "99.1.1-200.fc45.x86_64" "$(uname -r)"; echo vmlinuz >"$W/boot/vmlinuz-99.1.1-200.fc45.x86_64"; fkh rc-dracut 1
tk --update; has "$OUT" "dracut could not make the boot image for 99.1.1-200.fc45.x86_64"
has "$OUT" "not updated this time"; has "$OUT" "the kernels' boot images (dracut)"; rm -f "$FKH/rc-dracut"
case_ "repair: /boot not mounted (no vmlinuz either): said, nothing written into the empty folder"
back built; fkh kernels "99.1.1-200.fc45.x86_64" "$(uname -r)"
tk --repair; has "$OUT" "no /boot/vmlinuz-99.1.1-200.fc45.x86_64 — is /boot mounted?"
not_called 'dracut\] -f --kver'; [[ ! -e $W/boot/initramfs-99.1.1-200.fc45.x86_64.img ]] && _ok || _no "an image written beside a missing kernel"

case_ "repair: each package change a service of its own (closing the window cuts none in half); what only asks dnf stays in the window"
back built; fkh_del installed bat; fkh_add installed systemd-oomd-defaults; reset_calls
tk --repair; pkg_has bat && _ok || _no "bat not put back"
called 'systemd-run\] .*-p RemainAfterExit=yes .* /usr/bin/dnf -y install bat$'
called 'systemd-run\] .*-p RemainAfterExit=yes .* /usr/bin/dnf -y remove .*systemd-oomd-defaults'
not_called 'systemd-run\] .* /usr/bin/dnf .*repoquery'; called '^root\[dnf\] -q (--setopt=[^ ]*\.skip_if_unavailable=0 )+repoquery --available --whatprovides bat$'
has "$OUT" "(as fedokawaii-dnf-"
case_ "update: the manifest's install after the upgrade is detached too"
back built; fkh_del installed bat; fkh pending "bash 5.2-1.fc45 5.3-1.fc45"; fkh_add installed bash; reset_calls
tk --update; called 'systemd-run\] .* /usr/bin/dnf -y -C replay /var/lib/fedokawaii/update/tx'; not_called 'systemd-run\] .*stdbuf'; called 'systemd-run\] .* /usr/bin/dnf -y install bat$'
case_ "update: dnf's unit never waited for through the bus (systemd's own scriptlets reload it mid-transaction: a lost signal waited for ever) — its end read by asking, then the unit cleared"
back built; fkh_del installed bat; fkh pending "bash 5.2-1.fc45 5.3-1.fc45"; fkh_add installed bash; reset_calls
tk --update; eq "$RC" 0 "$(tail -n3 <<<"$OUT")"; not_called 'systemd-run\] .*--wait'; not_called 'systemd-run\] .*--collect'
called 'systemctl\] show -p ActiveState -p SubState -p ExecMainCode -p ExecMainStatus fedokawaii-dnf-[0-9]+-[0-9]+\.service$'
called 'systemctl\] reset-failed fedokawaii-dnf-'; grep -q '^ended fedokawaii-dnf-' "$FKH/units" && _no "an ended unit left: $(grep '^ended' "$FKH/units")" || _ok
case_ "…a dnf killed by a signal (TERM): its status 128+15, the install said as not done, tried again next time"
back built; fkh_del installed bat; fkh dnf-killed 15; reset_calls
tk --repair; pkg_has bat && _no "bat in, from a killed dnf" || _ok; has "$OUT" "could not be installed now: bat"; rm -f "$FKH/dnf-killed"
case_ "…systemd itself crashed while dnf ran (PID 1 answers nothing, its journal says it froze): said once, plainly — the whole run ends there (no new try, no step after it, never a wait for ever)"
back built; fkh_del installed bat; reset_calls; fkh systemctl-fail 'show -p (MainPID|ActiveState)'; fkh journal-pid1 'Caught <ABRT>, from our own process.' 'Freezing execution.'
tk --repair; eq "$RC" 125 "$(tail -n3 <<<"$OUT")"; eq "$(grep -c "systemd, the system's own manager, crashed while dnf ran" <<<"$OUT")" 1 "said once"; has "$OUT" "restart the PC"
lacks "$OUT" "dnf attempt"; lacks "$OUT" "could not install"; eq "$(grep -c 'systemd-run\]' "$CALLS")" 1 "one dnf started"
rm -f "$FKH/systemctl-fail" "$FKH/journal-pid1"
case_ "…systemd crashed BEFORE a transaction (an earlier one's): systemd-run gets no answer and the journal says PID 1 froze — the same halt, said once, nothing tried again"
back built; fkh_del installed bat; reset_calls; fkh run-fail; fkh journal-pid1 'Caught <ABRT>, from our own process.' 'Freezing execution.'
tk --repair; eq "$RC" 125 "$(tail -n3 <<<"$OUT")"; eq "$(grep -c "✘.*systemd, the system's own manager, crashed while dnf ran" <<<"$OUT")" 1 "said once"
lacks "$OUT" "dnf attempt"; eq "$(grep -c 'systemd-run\]' "$CALLS")" 1 "one systemd-run"
rm -f "$FKH/journal-pid1"; reset_calls
tk --repair; lacks "$OUT" "crashed while dnf ran" "systemd-run refused, no freeze in the journal: no crash said"
rm -f "$FKH/run-fail"
case_ "…PID 1 not answering for a while (a reload), nothing in its journal: asked again until it answers — never taken for a crash"
back built; fkh_del installed bat; reset_calls; fkh fail-show-silent 3
tk --repair; lacks "$OUT" "crashed while dnf ran"; pkg_has bat && _ok || _no "bat not put back"; eq "$(cat "$FKH/fail-show-silent")" 0 "every silence used up"
case_ "…ended units a cut run left (nobody read their status): cleared first by the next run, never mistaken for one still going"
back built; fkh_add units "ended fedokawaii-dnf-1-1.service 0" "ended fedokawaii-dnf-2-2.service 1"; fkh_del installed bat; reset_calls
tk --repair; called 'systemctl\] stop fedokawaii-dnf-1-1.service'; called 'systemctl\] reset-failed fedokawaii-dnf-2-2.service'
lacks "$OUT" "is still going"; grep -q '^ended fedokawaii-dnf-[12]-' "$FKH/units" && _no "left: $(grep '^ended' "$FKH/units")" || _ok; pkg_has bat && _ok || _no "bat not put back"
# ── a machine set up before these: the user in input, no record of it; no Bluetooth or
#    shutdown setting; systemd-oomd-defaults brought by something ───────────────────────
earlier() { fk usermod -aG input fkuser; rm -f "$W/var/lib/fedokawaii/input-group-out" \
              "$W/etc/modprobe.d/fedokawaii-btusb.conf" "$W/etc/systemd/system/user@.service.d/fedokawaii.conf"; }
case_ "repair on a machine set up earlier: out of the input group (said), the two settings back, oomd's rules out"
back built; earlier; fkh_add installed systemd-oomd-defaults
tk --repair
called 'gpasswd\] -d fkuser input'; lacks " $(fk id -nG fkuser) " " input "
has "$OUT" "fkuser is out of the input group (in it, any program could read every key pressed)"; has "$OUT" "handbook §21.1"
[[ -s $W/var/lib/fedokawaii/input-group-out ]] && _ok || _no "not recorded"
eq "$(grep -v '^#' "$W/etc/modprobe.d/fedokawaii-btusb.conf" 2>/dev/null)" "options btusb enable_autosuspend=0"
has "$(cat "$W/etc/systemd/system/user@.service.d/fedokawaii.conf" 2>/dev/null)" "TimeoutStopSec=30s"
called 'dnf\] -y remove .*systemd-oomd-defaults'; pkg_has systemd-oomd-defaults && _no "oomd's rules still there" || _ok
has "$OUT" "problem(s) before, 0 now"
case_ "…you put yourself back in it (a controller no game sees): the next repair leaves it so"
reset_calls; fk usermod -aG input fkuser
tk --repair; not_called 'gpasswd'; has " $(fk id -nG fkuser) " " input "
case_ "update on a machine set up earlier: out of the input group once, the two settings back"
back built; earlier
tk --update; eq "$RC" 0 "$(grep -E '✘|failed' <<<"$OUT" | head -n3 | tr '\n' '|')"
called 'gpasswd\] -d fkuser input'; lacks " $(fk id -nG fkuser) " " input "; has "$OUT" "fkuser is out of the input group"
[[ -s $W/etc/modprobe.d/fedokawaii-btusb.conf && -s $W/etc/systemd/system/user@.service.d/fedokawaii.conf ]] && _ok || _no "a setting not put back"
lacks "$OUT" "not updated this time"

case_ "upkeep.conf: EVERY=\"30\" (quoted) counts as 30 days, as the menu reads it"
back built; mkdir -p "$W/home/fkuser/.config/fedokawaii"
printf 'EVERY="30"     # days\nWAIT=\x2745\x27\n' >"$W/home/fkuser/.config/fedokawaii/upkeep.conf"; fk chown -R fkuser:fkuser /home/fkuser/.config
tk --update; has "$OUT" "the next one in 30 days"
printf 'EVERY=400\n' >"$W/home/fkuser/.config/fedokawaii/upkeep.conf"
tk --update; has "$OUT" "the next one in 90 days" "out of bounds: the default"

case_ "repair: dnf's metadata timer on again (static, as Fedora 45 ships it) — masked again, never a bare disable"
back built; sed -i 's/^masked dnf5-makecache.timer$/static dnf5-makecache.timer/' "$FKH/units"
reset_calls; tk --repair
called 'systemctl\] mask dnf5-makecache.timer'; not_called 'disable --now dnf5-makecache'
grep -qx "masked dnf5-makecache.timer" "$FKH/units" && _ok || _no "not masked"
has "$OUT" "problem(s) before, 0 now"
case_ "… the timers not installed yet (a minimal install: a later package brings dnf5's): masked ahead all the same, verify passes them"
back built; sed -i '/makecache.timer$/d' "$FKH/units"
reset_calls; tk --repair
called 'systemctl\] mask dnf5-makecache.timer'; called 'systemctl\] mask dnf-makecache.timer'
grep -qx "masked dnf-makecache.timer" "$FKH/units" && _ok || _no "dnf4's timer not masked ahead"
case_ "the first start on the flat layout: /home's snapper config made by the unit, its limits set, before the first report"
back built; rm -f "$W/etc/snapper/configs/home"; sed -i '/^home$/d' "$FKH/snapper-configs"
reset_calls; tk --home-snapshots; eq "$?" 0
called 'snapper\] --no-dbus -c home create-config /home'; called 'snapper\] --no-dbus -c home set-config'
[[ -f $W/etc/snapper/configs/home ]] && _ok || _no "no config for /home"
u=$(<"$REPO/setup.sh")   # (the unit as setup writes it: this fake machine is flat already, s_layout's step has nothing to arm)
has "$u" 'ConditionPathIsMountPoint=/home'; has "$u" 'ConditionPathExists=!/etc/snapper/configs/home'; has "$u" 'Before=fedokawaii-report.service'
case_ "repair before setup's own end made the snapshot configs: the missing one made (/home too), an existing one never again"
back built; rm -f "$W/etc/snapper/configs/home"; sed -i '/^home$/d' "$FKH/snapper-configs"
reset_calls; tk --repair
called 'snapper\] --no-dbus -c home create-config /home'; not_called 'create-config /$'
called 'snapper\] --no-dbus -c home set-config'; called 'systemctl\] try-restart snapperd.service'
not_called 'snapper\] -c [a-z]* (create-config|set-config)'
[[ -f $W/etc/snapper/configs/home ]] && _ok || _no "no config for /home"
lacks "$OUT" "config already exists"

# ── one kernel ───────────────────────────────────────────────────────────────
case_ "repair from the rescue screen (the newest kernel runs, its desktop never started: no boot_success): the one before stays, the way back"
back built; fkh kernels "6.18.1-200.fc45.x86_64" "$(uname -r)"; grubenv boot_success=0
echo vmlinuz >"$W/boot/vmlinuz-6.18.1-200.fc45.x86_64"; : >"$W/boot/initramfs-6.18.1-200.fc45.x86_64.img"
reset_calls; tk --repair; not_called 'remove kernel'
has "$OUT" "the kernel before $(uname -r) stays as the way back"
reset_calls; tk --update; not_called 'remove kernel' "nor does an update"
case_ "repair: the kernel before the running newest — removed (all its packages), no repository asked; the start-up timer in place"
back built; fkh kernels "6.18.1-200.fc45.x86_64" "$(uname -r)"; rm -f "$W/etc/systemd/system/fedokawaii-kernels.timer"
grubenv boot_success=1                 # (this start has reached the desktop)
echo vmlinuz >"$W/boot/vmlinuz-6.18.1-200.fc45.x86_64"; : >"$W/boot/initramfs-6.18.1-200.fc45.x86_64.img"
reset_calls; tk --repair
called "dnf\] -y --disable-repo=\* remove kernel-6.18.1-200.fc45.x86_64 kernel-core-6.18.1-200.fc45.x86_64 kernel-modules-6.18.1-200.fc45.x86_64 kernel-modules-core-6.18.1-200.fc45.x86_64$"
eq "$(cat "$FKH/kernels")" "$(uname -r)" "one kernel left"
[[ -f $W/etc/systemd/system/fedokawaii-kernels.timer ]] && _ok || _no "no start-up timer"
grep -qx "enabled fedokawaii-kernels.timer" "$FKH/units" && _ok || _no "timer not enabled"
has "$OUT" "problem(s) before, 0 now"
case_ "repair: a boot menu left shown (no theme, no other system) — hidden again, as setup left it"
back built; sed -i '/^menu_auto_hide=/d' "$FKH/grubenv"
fkrun bash "$TK/verify.sh"; has "$OUT" "✘  GRUB menu hidden"
tk --repair; grep -qx menu_auto_hide=2 "$FKH/grubenv" && _ok || _no "the menu still shown"
has "$OUT" "problem(s) before, 0 now"
case_ "repair: a COPR whose enable was lost (grub-btrfs on his machine) — enabled again, its package never listed as gone"
back built; sed -i '/grub-btrfs/d' "$FKH/coprs"
tk --repair; called 'dnf\] -y copr enable zzahkaboom24/grub-btrfs'; grep -q zzahkaboom24:grub-btrfs "$FKH/coprs" && _ok || _no "the COPR not enabled again"
lacks "$OUT" "not in this Fedora's repositories"; [[ ! -e $W/var/lib/fedokawaii/unavailable ]] && _ok || _no "grub-btrfs recorded as gone"
case_ "repair: an fstab whose Btrfs lines lack noatime — written with it (findmnt checks a real file, never a pipe it cannot read)"
back built; printf 'UUID=7ea4 / btrfs subvol=root,compress=zstd:1,relatime 0 0\nUUID=AB12 /boot ext4 defaults 1 2\n' >"$W/etc/fstab"
tk --repair; has "$(cat "$W/etc/fstab")" $'subvol=root,compress=zstd:1,noatime'; lacks "$OUT" "does not verify"
case_ "repair or update with a new kernel not yet running: both kept, said — nothing removed"
back built; fkh kernels "$(uname -r)" "99.1.1-200.fc45.x86_64"; echo vmlinuz >"$W/boot/vmlinuz-99.1.1-200.fc45.x86_64"; : >"$W/boot/initramfs-99.1.1-200.fc45.x86_64.img"
reset_calls; tk --repair; not_called 'remove kernel'
has "$OUT" "kernel 99.1.1-200.fc45.x86_64 is installed and waits for a restart"
called 'dracut\] -f --regenerate-all'   # (the boot images made again once: /boot's drivers new in them)
reset_calls; tk --update; not_called 'remove kernel'; not_called 'dracut\] -f --regenerate-all'
case_ "…and what they write for the kernels: the start-up unit never in a boot-menu snapshot; every boot image mounts /boot and the ESP itself (xfs, vfat: dracut)"
grep -q '^ConditionKernelCommandLine=!systemd.volatile$' "$W/etc/systemd/system/fedokawaii-kernels.service" && _ok || _no "the unit runs in a snapshot boot too"
grep -q '^force_drivers+=" xfs vfat "$' "$W/etc/dracut.conf.d/fedokawaii.conf" && _ok || _no "no dracut drivers: $(cat "$W/etc/dracut.conf.d/fedokawaii.conf" 2>&1)"
case_ "the start-up run (a quarter of an hour in): only once this start reached the desktop (boot_success=1) — then the one before goes"
back built; fkh kernels "6.18.1-200.fc45.x86_64" "$(uname -r)"; grubenv boot_success=0
reset_calls; tk --kernels; eq "$RC" 0; not_called 'remove kernel'
has "$OUT" "this start has not reached the desktop for two minutes"
grubenv boot_success=1; tk --kernels; eq "$RC" 0
called 'remove kernel-6.18.1-200.fc45.x86_64'; eq "$(cat "$FKH/kernels")" "$(uname -r)"
case_ "the start-up run: kernels a restore left in /boot without modules go (kernel-install remove) — once this start reached the desktop"
back built; fkh kernels "$(uname -r)"; mkdir -p "$W/boot/loader/entries"
printf 'title Fedora\nversion 5.0.1-100.fc45.x86_64\n' >"$W/boot/loader/entries/x-5.0.1-100.fc45.x86_64.conf"
printf 'title Fedora\nversion %s\n' "$(uname -r)" >"$W/boot/loader/entries/x-$(uname -r).conf"
grubenv boot_success=0; reset_calls; tk --kernels; eq "$RC" 0; not_called 'kernel-install\] remove'
grubenv boot_success=1; reset_calls; tk --kernels; eq "$RC" 0
called 'kernel-install\] remove 5.0.1-100.fc45.x86_64'; not_called "kernel-install\\] remove $(uname -r)"
has "$OUT" "has no modules in this system"; [[ -f $W/boot/loader/entries/x-$(uname -r).conf ]] && _ok || _no "the running kernel's entry went"
case_ "the start-up run in a snapshot started from the boot menu (/ a snapshot, or systemd.volatile=overlay): no kernel rule runs — the system's own kernels stay in /boot"
back built; fkh kernels "6.18.1-200.fc45.x86_64" "$(uname -r)"; grubenv boot_success=1; mkdir -p "$W/boot/loader/entries"
printf 'title Fedora\nversion 5.0.1-100.fc45.x86_64\n' >"$W/boot/loader/entries/x-5.0.1-100.fc45.x86_64.conf"
fkh fsroot-_ /root/.snapshots/41/snapshot; reset_calls; tk --kernels; eq "$RC" 0
not_called 'remove kernel'; not_called 'kernel-install\] remove'; not_called 'grubby\] --set-default'
rm -f "$FKH/fsroot-_"; c=$(cat "$W/proc/cmdline"); echo "$c systemd.volatile=overlay" >"$W/proc/cmdline"
reset_calls; tk --kernels; eq "$RC" 0; not_called 'remove kernel'; not_called 'kernel-install\] remove'
echo "$c" >"$W/proc/cmdline"
case_ "the start-up run under a kernel the system has no modules for (a restore cut in its instant): the newest whole kernel that has them made the default, said"
back built; k=$(uname -r); fkh kernels "$k"; echo vmlinuz >"$W/boot/vmlinuz-$k"; echo img >"$W/boot/initramfs-$k.img"
mkdir -p "$W/boot/loader/entries"; printf 'title Fedora\nversion %s\n' "$k" >"$W/boot/loader/entries/x-$k.conf"
printf '#!/bin/sh\n[ "$1" = -r ] && { echo 9.9.9-1.fc45.x86_64; exit 0; }\nexec /usr/bin/uname "$@"\n' >"$W/usr/local/bin/uname"; chmod 755 "$W/usr/local/bin/uname"
reset_calls; tk --kernels; eq "$RC" 0
called "grubby\] --set-default /boot/vmlinuz-$k"; has "$OUT" "kernel 9.9.9-1.fc45.x86_64 has no modules in this system — $k is the default again"
rm -f "$W/usr/local/bin/uname"
case_ "the start-up run while another run holds the lock, or before setup has finished: nothing, quietly"
back built; fkh kernels "6.18.1-200.fc45.x86_64" "$(uname -r)"; grubenv boot_success=1
echo 3 >"$W/var/lib/fedokawaii/phase"; reset_calls; tk --kernels; eq "$RC" 0; not_called 'remove kernel'

# ── run from a folder of yours: it becomes the toolkit, then goes ──────────────────────────
H=/home/fkuser
clone_at() {   # clone_at DIR — a fresh copy of the project there (as unpacked from a download), yours:
  # unzip gives the folder the commit's time (days back), its change time is the unpacking
  mkdir -p "$W$1"; cp -a "$W$TK/." "$W$1/"; touch -d '3 days ago' "$W$1"; chown -R "$FK_UID:$FK_UID" "$W$(dirname "$1")"
}
older() { touch -d '1 hour ago' "$@"; }   # older FILE… — downloaded before the folder was unpacked
case_ "repair started from a download unpacked in ~/src: the folder, its .zip beside it and the empty ~/src go at the very end"
back built; clone_at $H/src/fedokawaii-main; : >"$W$H/src/fedokawaii-main.zip"; older "$W$H/src/fedokawaii-main.zip"; chown "$FK_UID:$FK_UID" "$W$H/src/fedokawaii-main.zip"
fkrun bash $H/src/fedokawaii-main/setup.sh --repair
has "$OUT" "~/src/fedokawaii-main removed: the toolkit has all of it (a terminal still inside it: cd ~)"
has "$OUT" "~/src/fedokawaii-main.zip removed: the download it came from"; has "$OUT" "~/src removed: empty once it was gone"
[[ ! -e $W$H/src && -x $W$TK/setup.sh ]] && _ok || _no "left: $(ls -A "$W$H/src" 2>&1)"
r=$(grep -n 'removed: the toolkit' <<<"$OUT" | cut -d: -f1); l=$(grep -n 'sound (PipeWire' <<<"$OUT" | head -n1 | cut -d: -f1)   # (its own line; the summary after names it again)
[[ -n $r && -n $l ]] && ((r > l)) && _ok || _no "removed at line [$r], the last repair (sound) at [$l]"
case_ "update started from a clone in your home: gone at its end too; ~/downloads, where its zip was, stays"
back built; clone_at $H/fedokawaii; mkdir -p "$W$H/downloads"; : >"$W$H/downloads/fedokawaii.zip"; older "$W$H/downloads/fedokawaii.zip"; chown -R "$FK_UID:$FK_UID" "$W$H/downloads"
fkrun bash $H/fedokawaii/setup.sh --update
[[ ! -e $W$H/fedokawaii && ! -e $W$H/downloads/fedokawaii.zip && -d $W$H/downloads && -d $W$H ]] && _ok || _no "the clone or its zip left (or downloads, your home gone)"
has "$OUT" "~/fedokawaii removed"
case_ "…a newer download of it in ~/downloads (fetched since): it stays"
back built; clone_at $H/fedokawaii; mkdir -p "$W$H/downloads"; : >"$W$H/downloads/fedokawaii.zip"; touch -d '1 hour' "$W$H/downloads/fedokawaii.zip"; chown -R "$FK_UID:$FK_UID" "$W$H/downloads"
fkrun bash $H/fedokawaii/setup.sh --repair
[[ ! -e $W$H/fedokawaii && -f $W$H/downloads/fedokawaii.zip ]] && _ok || _no "the newer download went (or the clone stayed)"
case_ "fedokawaii apply from your own git clone (--toolkit, the copy kept elsewhere): the clone is never removed"
back built; clone_at $H/code/fedokawaii
mkdir -p "$W$H/code/fedokawaii/tools/__pycache__"; : >"$W$H/code/fedokawaii/tools/__pycache__/x.cpython-314.pyc"
fkrun bash $H/code/fedokawaii/setup.sh --toolkit; eq "$RC" 0
[[ -f $W$H/code/fedokawaii/setup.sh ]] && _ok || _no "your working clone was removed"
[[ -d $W$TK/tools && ! -e $W$TK/tools/__pycache__ ]] && _ok || _no "Python's byte-code cache was copied into the toolkit"
lacks "$OUT" "removed: the toolkit has all of it"
# (a real git repository: a pushed main, and work of yours git alone holds)
gitrepo() {   # gitrepo DIR — DIR a git repository with everything committed and pushed to a bare "origin"
  local g=(git -c safe.directory='*' -c user.name=t -c user.email=t@t -c init.defaultBranch=main -C "$W$1")
  "${g[@]}" init -q && "${g[@]}" add -A && "${g[@]}" commit -qm base \
    && git init -q --bare "$W$H/origin.git" && "${g[@]}" remote add origin "$W$H/origin.git" && "${g[@]}" push -q origin main
  chown -R "$FK_UID:$FK_UID" "$W$1" "$W$H/origin.git"; fkh real-git
}
case_ "repair from a clone of GitHub's, with no clone in ~/dojo yet: moved there whole (its history, a branch of yours) — the one clone fedokawaii pull updates"
back built; clone_at $H/fedokawaii; gitrepo $H/fedokawaii
g=(git -c safe.directory='*' -c user.name=t -c user.email=t@t -C "$W$H/fedokawaii")
"${g[@]}" branch mine; chown -R "$FK_UID:$FK_UID" "$W$H/fedokawaii"
fkrun bash $H/fedokawaii/setup.sh --repair
has "$OUT" "~/fedokawaii moved to ~/dojo/fedokawaii"
[[ ! -e $W$H/fedokawaii && -f $W$H/dojo/fedokawaii/setup.sh ]] && _ok || _no "not moved into place"
git -c safe.directory='*' -C "$W$H/dojo/fedokawaii" rev-parse -q --verify mine >/dev/null && _ok || _no "the branch did not move with it"
lacks "$OUT" "removed: the toolkit has all of it"
case_ "repair from a second clone, ~/dojo/fedokawaii a clone already: a branch of yours not pushed — packed first, then removed"
back built; clone_at $H/fedokawaii; gitrepo $H/fedokawaii
# (the clone already in ~/dojo: a copy of this one as pushed — copied, not cloned: git out here
# refuses to read the fake user's origin.git, an owner it does not know)
mkdir -p "$W$H/dojo"; cp -a "$W$H/fedokawaii" "$W$H/dojo/fedokawaii"; chown -R "$FK_UID:$FK_UID" "$W$H/dojo"
grep -q '^\[remote "origin"\]' "$W$H/dojo/fedokawaii/.git/config" && _ok || _no "the fixture's clone in ~/dojo has no origin"
g=(git -c safe.directory='*' -c user.name=t -c user.email=t@t -C "$W$H/fedokawaii")
"${g[@]}" checkout -qb mine && echo idea >"$W$H/fedokawaii/idea.txt" && "${g[@]}" add idea.txt && "${g[@]}" commit -qm idea && "${g[@]}" checkout -q main
rm -f "$W$H/fedokawaii/idea.txt"; chown -R "$FK_UID:$FK_UID" "$W$H/fedokawaii"
fkrun bash $H/fedokawaii/setup.sh --repair
has "$OUT" "~/fedokawaii: git has commits or tags not on GitHub — the whole folder is kept, packed"
lacks "$OUT" "it differs from the toolkit"
a=$(ls "$W"/home/fkuser/.local/state/fedokawaii/started-from-*.tar.gz 2>/dev/null | tail -n1)
l=$(tar -tzf "$a"); grep -q 'fedokawaii/.git/refs/heads/mine' <<<"$l" && _ok || _no "the branch is not in the pack"   # (the whole list first: grep -q leaving the pipe early made tar say 'stdout: write error')
[[ ! -e $W$H/fedokawaii ]] && _ok || _no "the clone is still there"
case_ "…a clone with a second git worktree: kept"
back built; clone_at $H/fedokawaii; gitrepo $H/fedokawaii
git -c safe.directory='*' -C "$W$H/fedokawaii" worktree add -q "$W$H/fk-other"; chown -R "$FK_UID:$FK_UID" "$W$H/fedokawaii" "$W$H/fk-other"
fkrun bash $H/fedokawaii/setup.sh --repair
[[ -d $W$H/fedokawaii ]] && _ok || _no "removed despite its other worktree"; has "$OUT" "~/fedokawaii kept: git has other worktrees of it"
rm -f "$FKH/real-git"
case_ "an update that stopped half-way leaves no record: a later update from the toolkit removes nothing"
back built; clone_at $H/fk; fkh net off
fkrun bash $H/fk/setup.sh --update; eq "$RC" 1; rm -f "$FKH/net"
tk --update; [[ -d $W$H/fk ]] && _ok || _no "a folder an earlier, stopped run started from was removed"
case_ "the project unpacked straight into a folder of other things: only the project's files go, yours stay"
back built; clone_at $H/stuff; echo mine >"$W$H/stuff/my-notes.txt"; chown "$FK_UID:$FK_UID" "$W$H/stuff/my-notes.txt"
fkrun bash $H/stuff/setup.sh --repair
[[ -f $W$H/stuff/my-notes.txt && ! -e $W$H/stuff/setup.sh && ! -e $W$H/stuff/lib ]] && _ok || _no "in it now: $(ls "$W$H/stuff" | tr '\n' ' ')"
has "$OUT" "~/stuff: the project's files removed; the rest is yours and stays (my-notes.txt)"
case_ "the project unpacked straight into ~/downloads (a standard folder): nothing removed, said"
back built; clone_at $H/downloads
fkrun bash $H/downloads/setup.sh --repair
[[ -f $W$H/downloads/setup.sh ]] && _ok || _no "removed from ~/downloads"; has "$OUT" "~/downloads kept: it is one of your standard folders"
case_ "repair on Fedora's one-subvolume layout: a snapshot first, then the split armed for the next start (the link itself: test_split and the VM — this fake machine's / is not its own)"
back built; touch "$FKH/nested"; reset_calls; tk --repair
called "snapper\] -c root create -t single .*before the disk's new layout"; has "$OUT" "/usr/local/sbin/fedokawaii-split arm"
[[ -L $W/etc/systemd/system/system-update.target.wants/fedokawaii-split.service ]] && _ok || _no "the offline unit not wanted by system-update.target"
case_ "…a split put back before (its reason kept with this program's checksum): not armed again, said as nothing to do — and repair goes on past it"
back built; touch "$FKH/nested"; printf '2026-11-01 08:00:00 the copy of /var/log differs from it\n%s\n' "$(sha256sum <"$REPO/configs/setup/fedokawaii-split")" >"$W/var/lib/fedokawaii/split.failed"
reset_calls; tk --repair; [[ ! -e $W/system-update ]] && _ok || _no "armed again"
has "$OUT" "nothing to do: the next toolkit tries again"; called 'tuned-adm\] profile fedokawaii'   # (r_system's last step ran)
case_ "the start-up run removes the old copies the new mounts hide — only once this start was good (boot_success=1)"
back built; install -m 0755 "$REPO/configs/setup/fedokawaii-split" "$W/usr/local/sbin/fedokawaii-split"
grubenv boot_success=0; reset_calls; tk --kernels; eq "$RC" 0; not_called 'mount\] -o subvolid=5'
grubenv boot_success=1; reset_calls; tk --kernels; eq "$RC" 0; called 'mount\] -o subvolid=5'
case_ "a snapshot before an update or repair refused while fstab names /.snapshots on its subvolume and it is not mounted there (snapper would write inside the system)"
back built; touch "$FKH/nested"; echo "rw,noatime,subvol=snapshots" >"$FKH/mountopts-_.snapshots"
reset_calls; tk --repair; has "$OUT" "/.snapshots is not mounted from its subvolume — no snapshot before repair"; not_called 'snapper\] -c root create -t single'
rm -f "$FKH/mountopts-_.snapshots"

case_ "repair run from the toolkit itself: nothing of yours touched"
back built; clone_at $H/fedokawaii; tk --repair
[[ -d $W$H/fedokawaii ]] && _ok || _no "a folder this run was not started from was removed"

done_
