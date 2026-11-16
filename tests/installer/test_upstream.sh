#!/usr/bin/env bash
# tests/installer/test_upstream.sh — lib/upstream.sh: the desktop's pinned tools from GitHub
# releases (satty, yazi, bluetui, lazygit, herdr), the terminal's face and the desktop's face,
# in the fake machine with fake releases. Each is fetched, checked against its pinned SHA-256
# and put in the user's home by the user; a second run finds it in place; a download that
# differs by a byte, is cut off half-way or cannot happen at all changes nothing; a library
# the binary needs is installed from whichever package provides it now. Syncplay and ble.sh
# come from their pinned commits: fetched and built by the user, put in only once they load.
# LocalSend's release is a folder, kept whole.
. "$(dirname "$0")/lib.sh"
H=/home/fkuser
LIB=/home/fkuser/fedokawaii/lib
# up CODE — bash CODE with lib/common.sh and lib/upstream.sh loaded, as setup has them (root,
# the desktop user fkuser, a private temp folder): output in $OUT, status in $RC
up() {
  fkrun bash -c 'set -u; IFS=$(printf "\n\t"); LOG_FILE=/var/log/fk-upstream.log; . "$1/common.sh"; . "$1/upstream.sh"   # (setup.sh'"'"'s IFS)
    export TARGET_USER=fkuser TARGET_HOME=/home/fkuser TARGET_UID=31000 TARGET_GID=31000 STATE_DIR=/var/lib/fedokawaii
    REPO_DIR=$1/..; make_tmp; eval "$2"' _ "$LIB" "$1"
}
satty='"${UPSTREAM[0]}"'

world fresh; releases
dl=$FKH/dl
keep start

# ── a pinned binary ──────────────────────────────────────────────────────────
case_ "install_upstream_bin: fetched, checked, put in ~/.local/bin by you, its tag recorded"
up "install_upstream_bin $satty"; eq "$RC" 0
has "$OUT" "verified: satty-x86_64-unknown-linux-gnu.tar.gz"; has "$OUT" "✔ satty v0.22.0 → ~/.local/bin (satty)"
[[ -x $W$H/.local/bin/satty ]] && _ok || _no "satty not installed"
eq "$(fk stat -c '%U %a' "$H/.local/bin/satty")" "fkuser 755"
eq "$(cat "$W$H/.local/share/fedokawaii/upstream/satty")" v0.22.0
eq "$(fk stat -c %U "$H/.local/share/fedokawaii/upstream/satty")" fkuser
case_ "a second run: in place, nothing downloaded"
reset_calls; up "install_upstream_bin $satty"; eq "$RC" 0; has "$OUT" "satty v0.22.0 — in place"; not_called 'curl'
case_ "ya (a zip with two binaries in a folder): the one it asks for, yazi itself built here (build_yazi)"
up 'install_upstream_bin "${UPSTREAM[1]}"'; eq "$RC" 0
[[ ! -e $W$H/.local/bin/yazi && -x $W$H/.local/bin/ya ]] && _ok || _no "ya missing, or the release's yazi installed"
case_ "bluetui (the release file is the binary itself, no archive): installed under the tool's name"
up 'install_upstream_bin "${UPSTREAM[2]}"'; eq "$RC" 0
has "$OUT" "verified: bluetui-x86_64-linux-musl"; has "$OUT" "✔ bluetui v0.8.2 → ~/.local/bin (bluetui)"
eq "$(fk "$H/.local/bin/bluetui" 2>&1)" "bluetui 0.8.2" "runs as ~/.local/bin/bluetui"
eq "$(cat "$W$H/.local/share/fedokawaii/upstream/bluetui")" v0.8.2

case_ "lazygit (its binary at the archive's top, beside LICENSE and README): installed alone, its tag recorded"
up 'install_upstream_bin "$(printf "%s\n" "${UPSTREAM[@]}" | grep "^lazygit|")"'; eq "$RC" 0
has "$OUT" "✔ lazygit v0.66.3 → ~/.local/bin (lazygit)"
[[ -x $W$H/.local/bin/lazygit && ! -e $W$H/.local/bin/LICENSE && ! -e $W$H/.local/bin/README.md ]] && _ok || _no "lazygit missing, or its LICENSE / README put in ~/.local/bin"
eq "$(cat "$W$H/.local/share/fedokawaii/upstream/lazygit")" v0.66.3
case_ "herdr (its release file is the binary itself, like bluetui's): installed under the tool's name"
up 'install_upstream_bin "$(printf "%s\n" "${UPSTREAM[@]}" | grep "^herdr|")"'; eq "$RC" 0
has "$OUT" "verified: herdr-linux-x86_64"; has "$OUT" "✔ herdr v0.9.5 → ~/.local/bin (herdr)"
eq "$(fk "$H/.local/bin/herdr" --version 2>&1)" "herdr 0.9.5" "runs as ~/.local/bin/herdr"
eq "$(cat "$W$H/.local/share/fedokawaii/upstream/herdr")" v0.9.5
case_ "an older tag recorded: fetched again, the new tag recorded"
echo v0.21.0 >"$W$H/.local/share/fedokawaii/upstream/satty"
reset_calls; up "install_upstream_bin $satty"; eq "$RC" 0; called 'curl.*satty-x86_64'
eq "$(cat "$W$H/.local/share/fedokawaii/upstream/satty")" v0.22.0

case_ "a download that differs by one byte: refused, nothing installed, no tag (exit 1)"
back start; printf 'x' >>"$dl/satty-x86_64-unknown-linux-gnu.tar.gz"
up "install_upstream_bin $satty"; eq "$RC" 1
has "$OUT" "its SHA-256 is not the pinned one — refused"
[[ ! -e $W$H/.local/bin/satty && ! -e $W$H/.local/share/fedokawaii/upstream/satty ]] && _ok || _no "something was installed"
case_ "…the same with a working copy already there: it stays as it was"
back start; up "install_upstream_bin $satty"; printf 'x' >>"$dl/satty-x86_64-unknown-linux-gnu.tar.gz"
echo v0.21.0 >"$W$H/.local/share/fedokawaii/upstream/satty"; before=$(sha256sum <"$W$H/.local/bin/satty")
up "install_upstream_bin $satty"; eq "$RC" 1
eq "$(sha256sum <"$W$H/.local/bin/satty")" "$before" "the copy there untouched"
case_ "offline: three tries (the pause stubbed), then 'download failed', nothing changed (exit 1)"
back start; fkh net off
up "install_upstream_bin $satty"; eq "$RC" 1
has "$OUT" "attempt 3/3 failed"; has "$OUT" "download failed: https://github.com/gabm/Satty/releases/download/v0.22.0/"
[[ ! -e $W$H/.local/bin/satty ]] && _ok || _no "installed while offline"
case_ "a transfer cut off half-way every time: refused (never a half file installed)"
back start; fkh partial-satty-x86_64-unknown-linux-gnu.tar.gz
up "install_upstream_bin $satty"; eq "$RC" 1; [[ ! -e $W$H/.local/bin/satty ]] && _ok || _no "a half download installed"
case_ "a transfer that times out once: the second try installs it"
back start; fkh fail-curl-satty-x86_64-unknown-linux-gnu.tar.gz 1
up "install_upstream_bin $satty"; eq "$RC" 0; has "$OUT" "attempt 1/3 failed"; [[ -x $W$H/.local/bin/satty ]] && _ok || _no "not installed"
case_ "installed from the stick: the release file it brought (pinned_dir, named by its sum), nothing downloaded — offline too"
back start; fkh net off
up 'IFS="|" read -r _ _ _ _ s _ <<<"${UPSTREAM[0]}"; printf %s "$s"'; sum=$OUT
mkdir -p "$W/var/lib/fedokawaii/pinned"; cp "$dl/satty-x86_64-unknown-linux-gnu.tar.gz" "$W/var/lib/fedokawaii/pinned/$sum"
reset_calls; up "install_upstream_bin $satty"; eq "$RC" 0; not_called curl
has "$OUT" "verified: satty-x86_64-unknown-linux-gnu.tar.gz"; [[ -x $W$H/.local/bin/satty ]] && _ok || _no "not installed from the stick's copy"
case_ "…the stick's copy altered: refused (exit 1), nothing installed, and no download in its place"
back start; mkdir -p "$W/var/lib/fedokawaii/pinned"; { cat "$dl/satty-x86_64-unknown-linux-gnu.tar.gz"; printf x; } >"$W/var/lib/fedokawaii/pinned/$sum"
reset_calls; up "install_upstream_bin $satty"; eq "$RC" 1; not_called curl
has "$OUT" "its SHA-256 is not the pinned one — refused"; [[ ! -e $W$H/.local/bin/satty ]] && _ok || _no "an altered copy installed"
case_ "pinned_files: every release file fetch_pinned takes (tools/build-iso.sh puts each on the stick), a URL and a SHA-256 each"
up 'pinned_files; echo "${#UPSTREAM[@]}"'; eq "$RC" 0
n=$(tail -n1 <<<"$OUT"); eq "$(sed '$d' <<<"$OUT" | grep -cE '^https://github\.com/[^ ]+ [0-9a-f]{64}$')" "$((n + 3))" "$OUT"
eq "$(grep -c 'fetch_pinned "' "$REPO/lib/upstream.sh")" 4 "a new fetch_pinned call needs its line in pinned_files"
case_ "the release renamed its binary: said, nothing installed (exit 1)"
back start; up 'e=${UPSTREAM[0]%|*}; install_upstream_bin "$e|satty-gtk"'; eq "$RC" 1
has "$OUT" "satty-gtk not found inside the satty v0.22.0 archive"
[[ ! -e $W$H/.local/share/fedokawaii/upstream/satty ]] && _ok || _no "a tag recorded for nothing"

# ── libraries ────────────────────────────────────────────────────────────────
case_ "a library the binary needs and Fedora no longer pulls in: installed by its name, recorded for the manifest"
back start; fkh ldd-missing "satty libssl.so.3"; fkh provides "libssl.so.3()(64bit) openssl3-libs"; fkh_add available openssl3-libs
up "install_upstream_bin $satty"; eq "$RC" 0
has "$OUT" "satty needs libssl.so.3()(64bit)"; pkg_has openssl3-libs && _ok || _no "openssl3-libs not installed"
eq "$(cat "$W/var/lib/fedokawaii/upstream-libs")" openssl3-libs
fkrun bash -c '. /home/fkuser/fedokawaii/lib/manifest.sh; STATE_DIR=/var/lib/fedokawaii manifest_all amd'
has "$OUT" openssl3-libs "the manifest counts it (verify never takes it for something you added)"
case_ "…none provides it: nothing installed (exit 1)"
back start; fkh ldd-missing "satty libssl.so.3"
up "install_upstream_bin $satty"; eq "$RC" 1; has "$OUT" "satty is still missing: libssl.so.3"
[[ ! -e $W$H/.local/bin/satty ]] && _ok || _no "installed without its library"
case_ "the copy in your home lost a library since: fetched again (its fresh copy says what it needs)"
back start; up "install_upstream_bin $satty"; fkh ldd-missing "satty libgtk-4.so.1"
fkh provides "libgtk-4.so.1()(64bit) gtk4"; fkh_add available gtk4
up "install_upstream_bin $satty"; eq "$RC" 0; has "$OUT" "satty v0.22.0 lacks a library — fetching it again"; pkg_has gtk4 && _ok || _no "gtk4 not installed"

# ── the tools the desktop no longer has ──────────────────────────────────────
case_ "retire_upstream: presenterm and spotify_player (ours: their records say so) out of ~/.local/bin, records too"
back start; up "install_upstream_bin $satty"
for t in presenterm spotify_player; do
  printf '#!/bin/sh\n' >"$W$H/.local/bin/$t"; echo v0.1.0 >"$W$H/.local/share/fedokawaii/upstream/$t"
done
printf '#!/bin/sh\n# mine\n' >"$W$H/.local/bin/presenterm-mine"
fk chown -hR fkuser:fkuser "$H/.local"
up retire_upstream; eq "$RC" 0
has "$OUT" "presenterm — no longer part of the desktop"; has "$OUT" "spotify_player — no longer part of the desktop"
[[ ! -e $W$H/.local/bin/presenterm && ! -e $W$H/.local/bin/spotify_player ]] && _ok || _no "a retired binary stayed"
[[ ! -e $W$H/.local/share/fedokawaii/upstream/presenterm && ! -e $W$H/.local/share/fedokawaii/upstream/spotify_player ]] && _ok || _no "a record stayed"
[[ -x $W$H/.local/bin/satty && -f $W$H/.local/bin/presenterm-mine ]] && _ok || _no "a current tool, or a file of yours, went too"
case_ "…a presenterm of your own (no record of ours): left alone; a second run says nothing"
printf '#!/bin/sh\n' >"$W$H/.local/bin/presenterm"; fk chown fkuser:fkuser "$H/.local/bin/presenterm"
up retire_upstream; eq "$RC" 0; lacks "$OUT" "no longer part"
[[ -e $W$H/.local/bin/presenterm ]] && _ok || _no "yours was taken"
case_ "retire_upstream: FireAlpaca's folder, its skin and its record out; its own files (your drawings' backups) stay"
fa=$H/.local/share/fedokawaii/firealpaca
fk mkdir -p "$fa/app/usr/bin" "$H/.local/lib/fedokawaii" "$H/.local/share/FireAlpaca/FireAlpaca"
fk touch "$fa/blank.mdp" "$H/.local/lib/fedokawaii/kawa-firealpaca.so" "$H/.local/share/FireAlpaca/FireAlpaca/backup.mdp"
echo 2.16.3 >"$W$H/.local/share/fedokawaii/upstream/firealpaca"; fk chown -hR fkuser:fkuser "$H/.local"
up retire_upstream; eq "$RC" 0; has "$OUT" "FireAlpaca — no longer part of the desktop"
[[ ! -e $W$fa && ! -e $W$H/.local/lib/fedokawaii/kawa-firealpaca.so && ! -e $W$H/.local/share/fedokawaii/upstream/firealpaca ]] && _ok || _no "something of it stayed"
[[ -e $W$H/.local/share/FireAlpaca/FireAlpaca/backup.mdp ]] && _ok || _no "its own files went too"
up retire_upstream; eq "$RC" 0; lacks "$OUT" "FireAlpaca"

# ── what is written into the home ────────────────────────────────────────────
case_ "record_tag: a link planted where the tag goes is replaced, never followed (root's file untouched)"
back start; mkdir -p "$W$H/.local/share/fedokawaii/upstream"; ln -s ../../../../../../etc/passwd "$W$H/.local/share/fedokawaii/upstream/satty"
fk chown -hR fkuser:fkuser "$H/.local/share/fedokawaii"; pw=$(sha256sum <"$W/etc/passwd")
up 'record_tag satty v0.22.0'; eq "$RC" 0
eq "$(sha256sum <"$W/etc/passwd")" "$pw" "/etc/passwd"
[[ -f $W$H/.local/share/fedokawaii/upstream/satty && ! -L $W$H/.local/share/fedokawaii/upstream/satty ]] && _ok || _no "the link is still there"
case_ "up_tag: a tag file of a megabyte is read as its first 200 bytes"
rm -f "$W$H/.local/share/fedokawaii/upstream/satty"      # (never written through whatever is there)
head -c 1000000 /dev/zero | tr '\0' 'v' >"$W$H/.local/share/fedokawaii/upstream/satty"
up 'printf %s "$(up_tag satty)" | wc -c'; eq "$OUT" 200

case_ "user_put: written by the user, in one step; a link planted there replaced, its target untouched"
fk bash -c 'mkdir -p /home/fkuser/d; ln -s ../../../etc/passwd /home/fkuser/d/f; chown -hR fkuser:fkuser /home/fkuser/d'
pw=$(sha256sum <"$W/etc/passwd")
fkrun bash -c 'LOG_FILE=/dev/null; . /home/fkuser/fedokawaii/lib/common.sh; export TARGET_USER=fkuser TARGET_HOME=/home/fkuser TARGET_UID=31000
  echo hello | user_put 0640 /home/fkuser/d/f; echo rc=$?; stat -c "%U %a" /home/fkuser/d/f'
has "$OUT" "rc=0"; has "$OUT" "fkuser 640"; eq "$(sha256sum <"$W/etc/passwd")" "$pw" "/etc/passwd untouched"
eq "$(fk bash -c '[[ -L /home/fkuser/d/f ]] || cat /home/fkuser/d/f')" hello "a plain file now, with the content"
case_ "user_put into a folder of root's: refused (the user cannot write there), root's folder untouched"
fkrun bash -c 'LOG_FILE=/dev/null; . /home/fkuser/fedokawaii/lib/common.sh; export TARGET_USER=fkuser TARGET_HOME=/home/fkuser TARGET_UID=31000
  echo hello | user_put 0644 /etc/fk-new; echo rc=$?'
has "$OUT" "rc=1"; [[ ! -e $W/etc/fk-new ]] && _ok || _no "the user wrote into /etc"

# ── fonts ────────────────────────────────────────────────────────────────────
case_ "the terminal's face (JetBrainsMono Nerd Font): its four files from the pinned archive into the faces' folder, root's, read by all; the Nerd Font before it gone; the caches made"
back start; mkdir -p "$W$H/.local/share/fonts/JetBrainsMonoNerd" "$W$H/.local/share/fedokawaii/upstream"
: >"$W$H/.local/share/fonts/JetBrainsMonoNerd/a.ttf"; echo v3.5.1 >"$W$H/.local/share/fedokawaii/upstream/nerd-JetBrainsMono"
fk chown -R fkuser:fkuser "$H/.local"
mkdir -p "$W/usr/local/share/fonts/fedokawaii"; : >"$W/usr/local/share/fonts/fedokawaii/UDEVGothicNF-Regular.ttf"   # (the face before it)
reset_calls; up 'install_term_face'; eq "$RC" 0
has "$OUT" "JetBrains Mono Nerd Font v3.5.1"; has "$OUT" "verified: JetBrainsMono.tar.xz"
[[ ! -e $W/usr/local/share/fonts/fedokawaii/UDEVGothicNF-Regular.ttf ]] && _ok || _no "the face before it (UDEV Gothic NF) left beside it"
eq "$(cd "$W/usr/local/share/fonts/fedokawaii" && printf '%s ' JetBrainsMono*)" "JetBrainsMonoNerdFont-Bold.ttf JetBrainsMonoNerdFont-BoldItalic.ttf JetBrainsMonoNerdFont-Italic.ttf JetBrainsMonoNerdFont-Regular.ttf " \
  "the four NF files, no other variant of the archive"
for f in Regular Bold Italic BoldItalic; do
  eq "$(cat "$W/usr/local/share/fonts/fedokawaii/JetBrainsMonoNerdFont-$f.ttf")" "$(fake_face "JetBrainsMonoNerdFont-$f.ttf")" "$f"
done
eq "$(stat -c '%U %a' "$W"/usr/local/share/fonts/fedokawaii/JetBrainsMono* | sort -u)" "root 644"
[[ ! -e $W$H/.local/share/fonts/JetBrainsMonoNerd && ! -e $W$H/.local/share/fedokawaii/upstream/nerd-JetBrainsMono ]] \
  && _ok || _no "the Nerd Font before it left in the home"
called '^root\[fc-cache\] -f$'; called '^fkuser\[fc-cache\] -f$'
case_ "…a second run: in place, known by its bytes — nothing downloaded, no cache made again"
reset_calls; up 'install_term_face'; eq "$RC" 0; not_called curl; not_called 'fc-cache'
case_ "…one of the four changed on disk: fetched again and put right"
printf changed >"$W/usr/local/share/fonts/fedokawaii/JetBrainsMonoNerdFont-Bold.ttf"
reset_calls; up 'install_term_face'; eq "$RC" 0; called curl
eq "$(cat "$W/usr/local/share/fonts/fedokawaii/JetBrainsMonoNerdFont-Bold.ttf")" "$(fake_face JetBrainsMonoNerdFont-Bold.ttf)"
case_ "the download altered: refused (exit 1), nothing installed"
back start; printf 'x' >>"$dl/JetBrainsMono.tar.xz"
up 'install_term_face'; eq "$RC" 1
[[ ! -e $W/usr/local/share/fonts/fedokawaii/JetBrainsMonoNerdFont-Regular.ttf ]] && _ok || _no "an altered download installed"
case_ "a file that cannot be written (a full home; here a folder you cannot write): failed and said, no tag — also where errexit is off (repair calls these under ||)"
back start; mkdir -p "$W$H/.local/bin" "$W$H/.local/share/fonts"; fk chown -R fkuser:fkuser "$H/.local"
fk chmod 555 "$H/.local/bin" "$H/.local/share/fonts"
up "install_upstream_bin $satty || echo FAILED"; has "$OUT" "FAILED"; lacks "$OUT" "✔ satty"
[[ ! -e $W$H/.local/share/fedokawaii/upstream/satty ]] && _ok || _no "the tag recorded for a binary not written"
fk chmod 755 "$H/.local/bin" "$H/.local/share/fonts"
case_ "the face, Sumi UI: for every account (/usr/local/share/fonts/fedokawaii) from configs/setup/fonts with its licence, root's, read by all; the faces before it gone (Fusion Pixel's folder, Sumi Term's old file, the old pixel fonts of the home)"
back start; mkdir -p "$W/usr/local/share/fonts/fusion-pixel" "$W$H/.local/share/fonts/PixelMplus" "$W$H/.local/share/fonts/DepartureMonoNerd" "$W$H/.local/share/fonts/FusionPixel" "$W$H/.local/share/fedokawaii/upstream"
printf face >"$W/usr/local/share/fonts/fusion-pixel/sumi-ui.ttf"; mkdir -p "$W/usr/local/share/fonts/fedokawaii"; printf old >"$W/usr/local/share/fonts/fedokawaii/SumiTerm.ttf"
echo v3.5.1 >"$W$H/.local/share/fedokawaii/upstream/nerd-DepartureMono"; fk chown -R fkuser:fkuser "$H/.local"
reset_calls; up 'install_faces'; eq "$RC" 0
has "$OUT" "Sumi UI (the desktop's face"
eq "$(ls -A "$W/usr/local/share/fonts/fedokawaii" | tr '\n' ' ')" "LICENSE SumiUI.ttf " "Sumi Term's old file gone"
for f in SumiUI.ttf LICENSE; do
  cmp -s "$REPO/configs/setup/fonts/$f" "$W/usr/local/share/fonts/fedokawaii/$f" && _ok || _no "$f is not configs/setup/fonts' own"
done
eq "$(stat -c '%U %a' "$W"/usr/local/share/fonts/fedokawaii/* | sort -u)" "root 644"
[[ ! -e $W/usr/local/share/fonts/fusion-pixel ]] && _ok || _no "Fusion Pixel's folder left"
[[ ! -e $W$H/.local/share/fonts/PixelMplus && ! -e $W$H/.local/share/fonts/DepartureMonoNerd && ! -e $W$H/.local/share/fonts/FusionPixel && ! -e $W$H/.local/share/fedokawaii/upstream/nerd-DepartureMono ]] \
  && _ok || _no "an old pixel font left in the home"
called '^root\[fc-cache\] -f$'; called '^fkuser\[fc-cache\] -f$'
case_ "…a second run: in place — nothing written, no cache made again"
reset_calls; up 'install_faces'; eq "$RC" 0; not_called 'fc-cache'
case_ "…one face changed in the repository (an update): that one written, the caches made again"
printf changed >"$W/usr/local/share/fonts/fedokawaii/SumiUI.ttf"
reset_calls; up 'install_faces'; eq "$RC" 0; called '^root\[fc-cache\] -f$'
cmp -s "$REPO/configs/setup/fonts/SumiUI.ttf" "$W/usr/local/share/fonts/fedokawaii/SumiUI.ttf" && _ok || _no "the changed face not put back"

# ── Syncplay, from its pinned source ─────────────────────────────────────────
sp=$W$H/.local/share/fedokawaii/syncplay spt=$W$H/.local/share/fedokawaii/upstream/syncplay
PIN=$(. "$REPO/lib/upstream.sh"; syncplay_pin)   # (the commit, + the patch's SHA-256, 12 characters)
as_fk() { fkrun runuser -u fkuser -- env -i HOME=$H PATH=/usr/bin:/bin "$@"; }
case_ "install_syncplay: the tag fetched by you, checked against the pinned commit, our patch applied; its folder and two starters put in by you; the pin recorded"
back start; reset_calls
up 'install_syncplay'; eq "$RC" 0
has "$OUT" "✔ Syncplay v1.7.6 (no window) → ~/.local/bin (syncplay, syncplay-server)"
called '^fkuser\[git\] -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=60 -c advice.detachedHead=false clone --quiet --depth 1 --branch v1.7.6 https://github.com/Syncplay/syncplay.git '
eq "$(fk stat -c '%U %a' "$H/.local/bin/syncplay")" "fkuser 755"; eq "$(fk stat -c '%U %a' "$H/.local/bin/syncplay-server")" "fkuser 755"
eq "$(fk stat -c %U "$H/.local/share/fedokawaii/syncplay/syncplay/__init__.py")" fkuser
called '^fkuser\[git\] -C /tmp/.*/s apply -$'
has "$(cat "$sp/syncplay/vendor/python_mpv_jsonipc/python_mpv_jsonipc.py" 2>/dev/null)" "# applied: src/syncplay/syncplay.patch" "the copy put in carries the patch"
[[ $PIN =~ ^993232ab095bb810593459bc705b3e6fc64ad161\+[0-9a-f]{12}$ ]] && _ok || _no "the pin: $PIN"
eq "$(cat "$spt")" "$PIN"
case_ "…its starter: Fedora's python3, isolated (-I), unbuffered (-u), always without the window (--no-gui)"
s=$(cat "$W$H/.local/bin/syncplay")
has "$s" "py=/usr/bin/python3 dir=$H/.local/share/fedokawaii/syncplay"; has "$s" 'exec "$py" -I -u -c'
as_fk "$H/.local/bin/syncplay" --version; has "$OUT" "You're using Syncplay version 1.7.6 (Yoitsu)"
as_fk "$H/.local/bin/syncplay" --room 'film night'; eq "$OUT" "syncplay (fake): --no-gui --room film night"
as_fk "$H/.local/bin/syncplay-server"; eq "$OUT" "syncplay-server (fake)"
case_ "a second run: in place, nothing fetched"
reset_calls; up 'install_syncplay'; eq "$RC" 0; has "$OUT" "Syncplay v1.7.6 — in place"; not_called 'git.* clone'
keep syncplay
case_ "the tag no longer the pinned commit: refused, the copy there untouched (exit 1)"
fkh tag-v1.7.6 0123456789012345678901234567890123456789; echo 1111111111111111111111111111111111111111 >"$spt"
before=$(cat "$W$H/.local/bin/syncplay"; cat "$sp/syncplay/__init__.py")
up 'install_syncplay'; eq "$RC" 1; has "$OUT" "Syncplay's tag v1.7.6 is not the pinned commit 993232ab095bb810593459bc705b3e6fc64ad161 — refused"
eq "$(cat "$W$H/.local/bin/syncplay"; cat "$sp/syncplay/__init__.py")" "$before"; eq "$(cat "$spt")" 1111111111111111111111111111111111111111
case_ "another commit recorded (the pin moved on): fetched again, the pin recorded"
back syncplay; echo 1111111111111111111111111111111111111111 >"$spt"; reset_calls
up 'install_syncplay'; eq "$RC" 0; called 'git.* clone .*Syncplay'; eq "$(cat "$spt")" "$PIN"
case_ "the pinned commit recorded without our patch (an install from before it): fetched again, with it"
back syncplay; echo 993232ab095bb810593459bc705b3e6fc64ad161 >"$spt"; reset_calls
up 'install_syncplay'; eq "$RC" 0; called 'git.* clone .*Syncplay'; called 'git\] -C .* apply -$'; eq "$(cat "$spt")" "$PIN"
case_ "the patch does not apply: refused, the copy there untouched (exit 1)"
back syncplay; echo 1111111111111111111111111111111111111111 >"$spt"; fkh rc-git-apply 1
before=$(cat "$W$H/.local/bin/syncplay"; cat "$sp/syncplay/__init__.py")
up 'install_syncplay'; eq "$RC" 1; has "$OUT" "src/syncplay/syncplay.patch does not apply to Syncplay v1.7.6 — refused"
eq "$(cat "$W$H/.local/bin/syncplay"; cat "$sp/syncplay/__init__.py")" "$before"; eq "$(cat "$spt")" 1111111111111111111111111111111111111111
rm -f "$FKH/rc-git-apply"
case_ "a starter gone, or one an older toolkit wrote: written again, nothing fetched"
back syncplay; rm -f "$W$H/.local/bin/syncplay-server"; sed -i 's/ -I -u -c / -I -c /' "$W$H/.local/bin/syncplay"; reset_calls
up 'install_syncplay'; eq "$RC" 0; has "$OUT" "Syncplay v1.7.6 — in place"; not_called 'git.* clone'
[[ -x $W$H/.local/bin/syncplay-server ]] && _ok || _no "syncplay-server not put back"
case_ "Syncplay from the stick (pinned_git): its bundle cloned whole (a bundle has no shallow form), nothing fetched — offline too"
back start; fkh net off; mkdir -p "$W/var/lib/fedokawaii/pinned-git"; : >"$W/var/lib/fedokawaii/pinned-git/syncplay.bundle"; reset_calls
up 'install_syncplay'; eq "$RC" 0; eq "$(cat "$spt")" "$PIN"
called '^fkuser\[git\] -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=60 -c advice.detachedHead=false clone --quiet --branch v1.7.6 /var/lib/fedokawaii/pinned-git/syncplay.bundle '
rm -rf "$W/var/lib/fedokawaii/pinned-git"; rm -f "$FKH/net"
has "$(cat "$W$H/.local/bin/syncplay")" 'exec "$py" -I -u -c' "the older starter not written again"
case_ "Fedora's Twisted missing: said what the manifest installs, the copy there stays (exit 1)"
back syncplay; mv "$FK_PYLIBS/twisted" "$TMP/twisted.away"; echo 1111111111111111111111111111111111111111 >"$spt"
echo twisted >"$FKH/py-hide"   # (and this machine's own Twisted: the stand-ins only add to it)
up 'install_syncplay'; eq "$RC" 1
has "$OUT" "does not load with /usr/bin/python3 — are the manifest's python3-twisted+tls"
[[ -f $sp/syncplay/client.py && -x $W$H/.local/bin/syncplay ]] && _ok || _no "the copy there was taken away"
mv "$TMP/twisted.away" "$FK_PYLIBS/twisted"; rm -f "$FKH/py-hide"
case_ "a copy whose libraries went since: not 'in place' (fetched again, and said when it still does not load)"
back syncplay; mv "$FK_PYLIBS/twisted" "$TMP/twisted.away"; echo twisted >"$FKH/py-hide"
up 'install_syncplay'; eq "$RC" 1; lacks "$OUT" "in place"
mv "$TMP/twisted.away" "$FK_PYLIBS/twisted"; rm -f "$FKH/py-hide"
case_ "offline: three tries (the pause stubbed), then said; nothing installed (exit 1)"
back start; fkh net off
up 'install_syncplay'; eq "$RC" 1; has "$OUT" "attempt 3/3 failed"; has "$OUT" "could not fetch Syncplay v1.7.6"
[[ ! -e $W$H/.local/bin/syncplay && ! -e $sp && ! -e $spt ]] && _ok || _no "something installed while offline"

# ── ble.sh, from its pinned commit ───────────────────────────────────────────
bd=$W$H/.local/share/blesh bt=$W$H/.local/share/fedokawaii/upstream/blesh
BLESH=$(. "$REPO/lib/upstream.sh"; echo "$BLESH_COMMIT")
case_ "install_blesh: the pinned commit fetched by its hash, by you, with its contrib/ part; built by you into a new folder; that copy put in and the commit recorded"
back start; reset_calls
up 'install_blesh'; eq "$RC" 0
has "$OUT" "✔ ble.sh ${BLESH:0:7} (the shell's colours, suggestions and menus) → ~/.local/share/blesh"
called "^fkuser\[git\] init -q /tmp/[^ ]*/s$"
called "^fkuser\[git\] -C /tmp/[^ ]*/s remote add origin https://github.com/akinomyoga/ble.sh.git$"
called "^fkuser\[git\] -C /tmp/[^ ]*/s -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=60 fetch -q --depth 1 origin $BLESH$"
called "^fkuser\[git\] -C /tmp/[^ ]*/s -c advice.detachedHead=false checkout -q FETCH_HEAD$"
called "^fkuser\[git\] -C /tmp/[^ ]*/s submodule init -q$"
called "^fkuser\[git\] -C /tmp/[^ ]*/s config submodule.contrib.url https://github.com/akinomyoga/blesh-contrib.git$"
called "^fkuser\[git\] -C /tmp/[^ ]*/s -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=60 -c protocol.file.allow=always submodule update -q --depth 1$"
called "^fkuser\[make\] -C /tmp/[^ ]*/s install INSDIR=/tmp/[^ ]*/new$"
eq "$(fk stat -c %U "$H/.local/share/blesh/ble.sh")" fkuser
eq "$(cat "$bt")" "$BLESH"
as_fk bash "$H/.local/share/blesh/ble.sh" --version; eq "$OUT" "ble.sh (Bash Line Editor), version 0.4.0-devel4+${BLESH:0:7}"
eq "$(cat "$W$H/.cache/blesh/warmed")" $'foot\nlinux' "loaded by you on a terminal for foot and the console: the first window says no 'updating tput cache'"
eq "$(fk stat -c %U "$H/.cache/blesh/warmed")" fkuser
case_ "a second run: in place, nothing fetched"
reset_calls; up 'install_blesh'; eq "$RC" 0; has "$OUT" "ble.sh ${BLESH:0:7} — in place"; not_called '\[git\]'; not_called '\[make\]'
keep blesh
case_ "another commit recorded (the pin moved on), or a copy that is another commit: fetched and built again"
echo 1111111111111111111111111111111111111111 >"$bt"; reset_calls
up 'install_blesh'; eq "$RC" 0; called "git\] .* fetch -q --depth 1 origin $BLESH$"; eq "$(cat "$bt")" "$BLESH"
back blesh; sed -i "s/+${BLESH:0:7}/+0123456/" "$bd/ble.sh"; reset_calls
up 'install_blesh'; eq "$RC" 0; called 'make\] -C'; has "$(cat "$bd/ble.sh")" "+${BLESH:0:7}"
case_ "the build fails, or builds a copy that is not the pinned commit: refused, the copy there untouched (exit 1)"
back blesh; echo 1111111111111111111111111111111111111111 >"$bt"; before=$(cat "$bd/ble.sh"); fkh rc-make-blesh 2
up 'install_blesh'; eq "$RC" 1; has "$OUT" "ble.sh ${BLESH:0:7} did not build"
eq "$(cat "$bd/ble.sh")" "$before"; eq "$(cat "$bt")" 1111111111111111111111111111111111111111
rm -f "$FKH/rc-make-blesh"; fkh blesh-version 0.4.0-devel4+0123456
up 'install_blesh'; eq "$RC" 1; has "$OUT" "the ble.sh just built does not load as ${BLESH:0:7} — refused"
eq "$(cat "$bd/ble.sh")" "$before"; rm -f "$FKH/blesh-version"
case_ "its contrib/ part cut off once: tried again, put in"
back start; fkh fail-git-submodule 1
up 'install_blesh'; eq "$RC" 0; has "$OUT" "attempt 1/3 failed"; eq "$(cat "$bt")" "$BLESH"
case_ "offline: three tries (the pause stubbed), then said; nothing installed (exit 1)"
back start; fkh net off
up 'install_blesh'; eq "$RC" 1; has "$OUT" "attempt 3/3 failed"; has "$OUT" "could not fetch ble.sh ${BLESH:0:7}"
[[ ! -e $bd && ! -e $bt ]] && _ok || _no "something installed while offline"
case_ "from the stick (pinned_git): ble.sh and its contrib/ part from the bundles it brought, nothing fetched — offline too"
back start; fkh net off; pg=$W/var/lib/fedokawaii/pinned-git; mkdir -p "$pg"; : >"$pg/blesh.bundle"; : >"$pg/blesh-contrib.bundle"; reset_calls
up 'install_blesh'; eq "$RC" 0; eq "$(cat "$bt")" "$BLESH"
called "^fkuser\[git\] -C /tmp/[^ ]*/s remote add origin /var/lib/fedokawaii/pinned-git/blesh.bundle$"
called "^fkuser\[git\] -C /tmp/[^ ]*/s -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=60 fetch -q origin $BLESH$"
called "^fkuser\[git\] -C /tmp/[^ ]*/s config submodule.contrib.url /var/lib/fedokawaii/pinned-git/blesh-contrib.bundle$"
not_called 'github\.com'
rm -rf "$pg"; rm -f "$FKH/net"

# ── Widevine: Google's module, by way of Mozilla's update service ───────────────────────────
wv=$W/usr/local/lib/fedokawaii-widevine
case_ "install_widevine: Google's module, the three files in their places, not one more (a .crx3 is a zip behind a header)"
back start; rm -rf "$wv"; widevine_release 4.10.1 "$dl"; reset_calls; up "install_widevine"; eq "$RC" 0 "$OUT"
has "$OUT" "✔ Widevine 4.10.1 → /usr/local/lib/fedokawaii-widevine"
called 'curl.*aus5.mozilla.org/update/3/GMP/999.0/.*update.xml'; called 'curl.*edgedl.me.gvt1.com/.*w-4.10.1.crx3'
eq "$(cd "$wv" && find . -type f | sort | tr '\n' ' ')" "./LICENSE ./_platform_specific/linux_x64/libwidevinecdm.so ./manifest.json "
eq "$(jq -r .version "$wv/manifest.json")" 4.10.1
[[ ! -e $W/usr/local/lib/outside && ! -e $wv.new ]] && _ok || _no "a stray beside it"
case_ "…the version already there: nothing downloaded"
reset_calls; up "install_widevine"; eq "$RC" 0; has "$OUT" "Widevine 4.10.1 — in place"; not_called 'edgedl.me.gvt1.com'
case_ "…a newer one: put in its place, whole"
widevine_release 4.10.2 "$dl"; up "install_widevine"; eq "$RC" 0; eq "$(jq -r .version "$wv/manifest.json")" 4.10.2
has "$(cat "$wv/_platform_specific/linux_x64/libwidevinecdm.so")" "cdm 4.10.2"
case_ "…a package that is not the one announced: refused, the one there kept"
widevine_release 4.10.3 "$dl"; printf x >>"$dl/w-4.10.3.crx3"; up "install_widevine"; eq "$RC" 1; has "$OUT" "SHA-512 is not the one announced — refused"
eq "$(jq -r .version "$wv/manifest.json")" 4.10.2
case_ "…an answer naming another server, or none: refused"
widevine_release 4.10.3 "$dl"; sed -i 's#https://edgedl.me.gvt1.com#https://evil.example#' "$dl/update.xml"; up "install_widevine"; eq "$RC" 1
has "$OUT" "names no module of Google's"
echo '<updates/>' >"$dl/update.xml"; up "install_widevine"; eq "$RC" 1; has "$OUT" "names no module of Google's"
case_ "…no network: said, the one there kept; setup goes on (s_widevine: never a reason to stop)"
widevine_release 4.10.2 "$dl"; fkh net off; up "install_widevine"; eq "$RC" 1; has "$OUT" "does not answer"; eq "$(jq -r .version "$wv/manifest.json")" 4.10.2
up 'eval "$(sed -n "/^contained() {/,/^}/p;/^s_widevine() {/,/^}/p" "$REPO_DIR/setup.sh")"; s_widevine'; eq "$RC" 0; has "$OUT" "Widevine is not installed yet"; rm -f "$FKH/net"

# ── Stoat: an Electron folder, kept whole ──────────────────────────────────────────────
case_ "install_stoat: the folder whole in ~/.local/share/stoat, yours; stoat points into it; its tag recorded"
back start; up "install_stoat"; eq "$RC" 0 "$OUT"
has "$OUT" "✔ Stoat v1.5.4 → ~/.local/share/stoat (stoat)"
[[ -x $W$H/.local/share/stoat/stoat-desktop && -f $W$H/.local/share/stoat/resources.pak && -f $W$H/.local/share/stoat/resources/app.asar ]] \
  && _ok || _no "the folder is not whole: $(cd "$W$H/.local/share/stoat" 2>/dev/null && find . | tr '\n' ' ')"
eq "$(readlink "$W$H/.local/bin/stoat")" ../share/stoat/stoat-desktop
eq "$(fk stat -c %U "$H/.local/share/stoat/stoat-desktop")" fkuser
eq "$(cat "$W$H/.local/share/fedokawaii/upstream/stoat")" v1.5.4
reset_calls; up "install_stoat"; eq "$RC" 0; has "$OUT" "Stoat v1.5.4 — in place"; not_called 'curl'

# ── LocalSend: a release that is a whole folder ─────────────────────────────────────────
case_ "install_localsend: the folder whole in ~/.local/share/localsend, yours; localsend points into it; its tag recorded"
back start; up "install_localsend"; eq "$RC" 0 "$OUT"
has "$OUT" "verified: LocalSend-1.18.2-linux-x86-64.tar.gz"; has "$OUT" "✔ LocalSend v1.18.2 → ~/.local/share/localsend (localsend)"
[[ -x $W$H/.local/share/localsend/localsend_app && -f $W$H/.local/share/localsend/lib/libapp.so && -f $W$H/.local/share/localsend/data/flutter_assets/assets/img/logo-512.png ]] \
  && _ok || _no "the folder is not whole: $(cd "$W$H/.local/share/localsend" 2>/dev/null && find . | tr '\n' ' ')"
eq "$(readlink "$W$H/.local/bin/localsend")" ../share/localsend/localsend_app
eq "$(fk "$H/.local/bin/localsend" 2>&1)" "localsend_app 1.18.2" "runs through the link"
eq "$(fk stat -c %U "$H/.local/share/localsend/localsend_app")" fkuser
eq "$(cat "$W$H/.local/share/fedokawaii/upstream/localsend")" v1.18.2
case_ "…a second run: in place, nothing downloaded"
reset_calls; up "install_localsend"; eq "$RC" 0; has "$OUT" "LocalSend v1.18.2 — in place"; not_called 'curl'
case_ "…an older release there: replaced whole (no file of the old one left), the new tag recorded"
echo v1.17.0 >"$W$H/.local/share/fedokawaii/upstream/localsend"; echo old >"$W$H/.local/share/localsend/lib/libold.so"
up "install_localsend"; eq "$RC" 0
[[ ! -e $W$H/.local/share/localsend/lib/libold.so && ! -e $W$H/.local/share/localsend.new ]] && _ok || _no "the old release's file stayed"
eq "$(cat "$W$H/.local/share/fedokawaii/upstream/localsend")" v1.18.2
case_ "…a download that differs by one byte: refused, the copy there untouched (exit 1)"
printf 'x' >>"$dl/LocalSend-1.18.2-linux-x86-64.tar.gz"; echo v1.17.0 >"$W$H/.local/share/fedokawaii/upstream/localsend"
up "install_localsend"; eq "$RC" 1; has "$OUT" "its SHA-256 is not the pinned one — refused"
[[ -x $W$H/.local/share/localsend/localsend_app ]] && _ok || _no "the working copy was touched"
eq "$(cat "$W$H/.local/share/fedokawaii/upstream/localsend")" v1.17.0

done_
