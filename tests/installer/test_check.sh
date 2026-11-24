#!/usr/bin/env bash
# tests/installer/test_check.sh — check.sh, the readiness check setup runs first, on a fake fresh
# Fedora 45 Server: ready as the README's installer settings leave it (exit 0) — and each
# installer choice or machine state that would stop setup hours in named as ✘ (exit 1), what
# does not block as !, and misuse as exit 2. (Its GPU, laptop, Wi-Fi and boot lines: test_hardware.sh)
. "$(dirname "$0")/lib.sh"
C=/home/fkuser/fedokawaii/check.sh
chk() { fkrun bash "$C" "$@"; }
osr() {   # osr KEY VALUE — os-release's KEY set, added when it has none (VARIANT_ID: Custom OS)
  if grep -q "^$1=" "$W/etc/os-release"; then sed -i "s/^$1=.*/$1=$2/" "$W/etc/os-release"; else echo "$1=$2" >>"$W/etc/os-release"; fi
}

world fresh
keep fresh

case_ "the machine as the README's installer settings leave it, with the shipped fedokawaii.conf: ready (exit 0)"
chk; eq "$RC" 0 "$(grep '✘' <<<"$OUT" | head -n3 | tr '\n' '|')"
has "$OUT" "✔  all values valid"; has "$OUT" "✔  Fedora 45 (supported)"; has "$OUT" "✔  Fedora's minimal base (Custom Operating System, no edition)"
has "$OUT" "✔  / is Btrfs"; has "$OUT" "✔  desktop user: fkuser"; has "$OUT" "✔  fkuser is an administrator (wheel)"
has "$OUT" "✔  reachable: codeberg.org"; has "$OUT" "✔  wlroots 0.20 in this Fedora"
has "$OUT" "✔  COPR ilyaz/LACT builds for Fedora 45"; lacks "$OUT" "dejan/lazygit" "lazygit is a release now, not a COPR"
has "$OUT" "READY for setup"; lacks "$OUT" "✘"
[[ -s $W/var/log/fedokawaii-check.log ]] && _ok || _no "no log"
not_called 'dnf\] -y|systemctl\] (enable|disable)|grubby\] --update'
case_ "misuse: an unknown option, not root (exit 2); --help (0)"
chk --frobnicate; eq "$RC" 2; has "$OUT" "unknown option"
fkrun runuser -u fkuser -- bash "$C"; eq "$RC" 2; has "$OUT" "run with sudo"
chk --help; eq "$RC" 0; has "$OUT" "is this machine ready for setup"

case_ "everything an installer or a machine can get wrong at once: each a ✘ line, not ready (exit 1)"
osr VERSION_ID 43; osr VARIANT_ID workstation
fkh_add installed gnome-shell chromium
fkh fstype-_ xfs; fkh df-free-gb 15
printf 'MemTotal:        3000000 kB\n' >"$W/proc/meminfo"
sed -i 's/^\(wheel:[^:]*:[^:]*:\).*/\1/' "$W/etc/group"
fkh selinux Permissive; fkh rc-check-upgrade 1; fkh no-route; fkh unreachable codeberg.org
fkh_del available wlroots-devel
chk; eq "$RC" 1
has "$OUT" "✘  Fedora 43 — too old — fedokawaii is made for Fedora 45"
has "$OUT" "!  edition is 'workstation'"
has "$OUT" "✘  a desktop environment is installed — gnome-shell"
has "$OUT" "✘  installed, but the desktop has its own: chromium — sudo dnf remove chromium"
has "$OUT" "✘  / is xfs, not Btrfs"; has "$OUT" "✘  15 GB free on / — needs at least 20 GB"
has "$OUT" "✘  3 GB RAM — needs 4 GB+"; has "$OUT" "✘  fkuser is an administrator (wheel)"
has "$OUT" "✘  SELinux is permissive"; has "$OUT" "✘  could not query updates"
has "$OUT" "✘  no default route"; has "$OUT" "✘  unreachable: codeberg.org"
has "$OUT" "✘  wlroots 0.20 is not in Fedora 43"
has "$OUT" "NOT READY — fix the ✘ items above"
case_ "Server's Minimal Install instead (its os-release names the Server edition): passed as well, no warning"
back fresh; sed -i 's/ (Forty Five)/ (Server Edition)/' "$W/etc/os-release"
printf '%s\n' 'VARIANT="Server Edition"' 'VARIANT_ID=server' >>"$W/etc/os-release"
chk; eq "$RC" 0
has "$OUT" "✔  Fedora Server edition (Minimal Install)"; lacks "$OUT" "!  edition is"

case_ "nano and vim, the rescue image, ffmpeg-free: setup takes those out itself — never a ✘"
back fresh; fkh_add installed ffmpeg-free vim-enhanced
chk; eq "$RC" 0; has "$OUT" "✔  nothing installed that the desktop replaces"

case_ "what does not block: a newer Fedora, 30 GB free, 6 GB RAM, the clock not synced, updates pending, a newer kernel, over SSH, no Bluetooth, Open-Meteo down"
back fresh; osr VERSION_ID 46; fkh df-free-gb 30
printf 'MemTotal:        6000000 kB\n' >"$W/proc/meminfo"
fkh ntp no; fkh rc-check-upgrade 100; fkh newest-kernel 6.19.9-200.fc45.x86_64
rm -rf "$W/sys/class/bluetooth"; fkh unreachable api.open-meteo.com
fkrun env SSH_CONNECTION="10.0.0.2 5000 10.0.0.1 22" bash "$C"; eq "$RC" 0 "$(grep '✘' <<<"$OUT" | head -n3 | tr '\n' '|')"
has "$OUT" "!  Fedora 46 — newer than tested"; has "$OUT" "!  30 GB free on /"; has "$OUT" "!  6 GB RAM"
has "$OUT" "!  clock not synchronised"; has "$OUT" "2 package updates pending"
has "$OUT" "!  a newer kernel (6.19.9-200.fc45.x86_64) is installed but not running"
has "$OUT" "!  running over SSH"; has "$OUT" "!  no Bluetooth adapter seen"; has "$OUT" "!  unreachable: api.open-meteo.com"
has "$OUT" "READY for setup"

case_ "a 4 GB machine (the kernel shows about 3.7 GiB): enough, with a note"
back fresh; printf 'MemTotal:        3880000 kB\n' >"$W/proc/meminfo"
chk; has "$OUT" "!  4 GB RAM — works; 8 GB+ recommended"

case_ "SELinux off; root logged in directly (no sudo, no USERNAME): each a ✘ saying what to do"
back fresh; fkh selinux Disabled
fkrun env -u SUDO_USER bash "$C"; eq "$RC" 1
has "$OUT" "✘  SELinux is Disabled — turn it back on"; has "$OUT" "✘  run through sudo from your own user"
case_ "a user whose ~/.bashrc does not read ~/.bashrc.d: a warning (theme.sh needs it)"
back fresh; echo "# mine" >"$W/home/fkuser/.bashrc"
chk; eq "$RC" 0; has "$OUT" "!  ~/.bashrc does not load ~/.bashrc.d"

case_ "offline: the repositories cannot be asked — every host ✘, the wlroots question a warning"
back fresh; fkh net off
chk; eq "$RC" 1; has "$OUT" "✘  unreachable: mirrors.fedoraproject.org"; has "$OUT" "!  could not ask the repositories for wlroots 0.20"
case_ "GitHub blocked: ✘ — unless the stick brought every pinned file and bundle (then a note, ready)"
back fresh; fkh unreachable api.github.com github.com release-assets.githubusercontent.com raw.githubusercontent.com
chk; eq "$RC" 1; has "$OUT" "✘  unreachable: github.com"
( source "$W/home/fkuser/fedokawaii/lib/common.sh"; source "$W/home/fkuser/fedokawaii/lib/upstream.sh"; read_conf "$W/home/fkuser/fedokawaii/fedokawaii.conf"; STATE_DIR=$W/var/lib/fedokawaii
  d=$(pinned_dir); mkdir -p "$d" "$d-git"
  pinned_files | while IFS=" " read -r u s; do : >"$d/$s"; done; pinned_repos | while IFS=" " read -r n r; do : >"$d-git/$n.bundle"; done; : >"$d/$YAZI_CRATES_SHA256"; : >"$d/$BLUETUI_CRATES_SHA256"; : >"$d/nvim-tools.tar.zst" )
chk; eq "$RC" 0 "$(grep '✘' <<<"$OUT" | head -n3 | tr '\n' '|')"; has "$OUT" "·  unreachable: github.com — the stick brings every file setup takes from it"; lacks "$OUT" "✘"
rm -f "$W/var/lib/fedokawaii/pinned-git/mako.bundle"
chk; eq "$RC" 1 "one bundle missing: GitHub needed again"; has "$OUT" "✘  unreachable: github.com"
case_ "a wrong clock: every site's certificate refused — the clock named, not DNS or a firewall"
back fresh; fkh clock wrong
chk; eq "$RC" 1; has "$OUT" "✘  unreachable: mirrors.fedoraproject.org — its certificate is refused: the clock is wrong?"
has "$OUT" "timedatectl set-ntp true"; lacks "$OUT" "DNS, firewall or proxy?"
case_ "setup already started: said"
back fresh; echo 2 >"$W/var/lib/fedokawaii/phase"
chk; has "$OUT" "setup already started: phase 2"

case_ "a fresh Fedora 45 Server: supported, ready (exit 0)"
back fresh; fedora_release 45
chk; eq "$RC" 0 "$(grep '✘' <<<"$OUT" | head -n3 | tr '\n' '|')"
has "$OUT" "✔  Fedora 45 (supported)"; has "$OUT" "READY for setup"
case_ "where it runs: sudo's own pseudo-terminal is looked past (SUDO_TTY) — the console says nothing, SSH or a window warns"
fkrun env SUDO_TTY=/dev/pts/0 kmscon bash "$C"; eq "$RC" 0
lacks "$OUT" "running over SSH" "Fedora 45's console is kmscon's pseudo-terminal: the machine's own screen"
fkrun env SUDO_TTY=/dev/pts/3 bash "$C"; has "$OUT" "!  running over SSH or in a terminal window (/dev/pts/3)"
back fresh; fkrun env SUDO_TTY=/dev/tty1 bash "$C"; lacks "$OUT" "running over SSH" "the kernel's console, /dev/tty1"
case_ "Rawhide: named as Fedora's development branch — a warning, not a stop"
back fresh; osr VERSION_ID 46; echo REDHAT_BUGZILLA_PRODUCT_VERSION=rawhide >>"$W/etc/os-release"
fkh copr-without "ilyaz/LACT fedora-46-x86_64"       # (until 46 branches off, COPR builds it as fedora-rawhide)
chk; eq "$RC" 0; has "$OUT" "!  Fedora Rawhide (46) — Fedora's development branch"
has "$OUT" "✔  COPR ilyaz/LACT builds for Fedora 46" "Rawhide's COPR builds are fedora-rawhide"
case_ "a COPR not built for this release yet (a new Fedora's first days): a warning — setup leaves LACT out and adds it later"
back fresh; fedora_release 45; fkh copr-without "ilyaz/LACT fedora-45-x86_64"
chk; eq "$RC" 0 "a COPR that waits never stops the check"
has "$OUT" "!  COPR ilyaz/LACT has nothing for Fedora 45 yet — setup leaves lact out; update or repair add it once it is built"
lacks "$OUT" "✘ COPR"
case_ "… COPR not answering: a warning, setup finds out itself"
back fresh; fkh unreachable copr.fedorainfracloud.org
chk; has "$OUT" "!  could not ask COPR whether ilyaz/LACT builds for Fedora 45"

done_
