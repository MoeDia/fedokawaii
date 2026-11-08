#!/usr/bin/env bash
# tools/surfaces.sh — every surface a restart must bring back exactly as it was, one line each, no
# line that differs by boot (no time, no boot id). Run on the machine itself (a VM: piped over ssh by
# tools/vm-restart.sh, tools/vm-iso-test.sh restart); two runs are compared with diff.
#   bash tools/surfaces.sh
# Mood and theme: the theme link, the mood file, the login screen's pointer and wallpaper; the boot:
# the menu (grubenv, /etc/default/grub), the kernel, the default entry, the root subvolume; the
# splash; the units that must be enabled. (Not the session: the login is the owner's, and boot
# bookkeeping — boot_success, boot_indeterminate — differs by design.) Needs no root (sudo only where a file needs it).
set -u
c=$HOME/.config/fedokawaii
s() { sudo -n "$@" 2>/dev/null; }
row() { printf '%-22s %s\n' "$1" "$(cat 2>/dev/null | tr '\n' ' ' | sed 's/ *$//')"; }
readlink "$c/current"                 | row theme-link
cat "$c/dark/mood" 2>/dev/null        | row mood-file
{ find "$c/current/" -mindepth 1 -maxdepth 1 -printf '%f\n' 2>/dev/null | sort | tr '\n' ' '; } | row theme-files
cat "$c/current/colors.sh" "$c/current/palette" 2>/dev/null | sha256sum | cut -c1-16 | row theme-colours
grep -E '^(THEME|MOOD|BOOT_MENU_SECONDS|GPU)=' /etc/fedokawaii.conf "$HOME/fedokawaii/fedokawaii.conf" 2>/dev/null | row conf
sha256sum "$c"/screen.sh "$c"/env 2>/dev/null | cut -c1-16 | row screen-env
tr ' ' '\n' </proc/cmdline | grep -v -E '^(BOOT_IMAGE|root=UUID|initrd)' | row cmdline
s grubby --default-kernel             | row default-kernel
s grub2-editenv list | grep -Ev '^(saved_entry|boot_success|boot_indeterminate)' | row grubenv
s grep -E '^GRUB_(TIMEOUT|TIMEOUT_STYLE|THEME|DEFAULT|DISABLE_)' /etc/default/grub | row etc-default-grub
s sha256sum /boot/grub2/grub.cfg | cut -c1-16 | row grub-cfg
{ s ls /boot/loader/entries | sed 's/^[0-9a-f]*-//'; } | row bls-entries
{ findmnt -no SOURCE,OPTIONS / | sed 's/,seclabel//;s/subvolid=[0-9]*,//'; } | row root-mount
s btrfs subvolume get-default / | row subvol-default
s plymouth-set-default-theme | row splash
sudo -n sha256sum /etc/greetd/fedokawaii.toml 2>/dev/null | cut -c1-16 | row greetd-conf
for u in greetd fedokawaii-resume grub-btrfsd; do printf '%s=%s ' "$u" "$(systemctl is-enabled "$u" 2>/dev/null)"; done | row units-enabled
systemctl --failed --no-legend --plain 2>/dev/null | cut -d' ' -f1 | row failed-units
