# MemTest86+ boot entry (prepared, not installed)

Checked 8 Nov 2026: Fedora's `memtest86+` is 9.00 (`dnf info memtest86+`, updates repo; fc44),
upstream's latest release is v9.00 as well (github.com/memtest86plus/memtest86plus). Both are
newer than 7.x, so the Fedora package is the one: one source, updated by dnf.
The package ships `/usr/lib64/memtest86+/memtest86+x64.efi`, `.bin`, and a kernel-install plugin
that writes the boot-loader entry itself. Secure Boot is disabled on this PC (`mokutil --sb-state`),
so the unsigned-key question does not arise.

## Steps (the owner, or a session after his word; touches /boot)
1. `sudo dnf install memtest86+`
2. `sudo kernel-install add-all` is not needed: the plugin adds the entry on install. Check:
   `sudo bootctl list | grep -i memtest` (an entry "MemTest86+" appears).
3. Reboot, pick "MemTest86+" in the boot menu (systemd-boot/GRUB key at the menu), run at least
   4 passes, DDR5 at the current speed (5600) first, then the BIOS-lowered speed.
4. A fault shows red lines with address and bit; photograph the screen. Esc leaves; the next
   boot is the normal entry (nothing else changes).
5. Remove: `sudo dnf remove memtest86+`.

Nothing here has been run: the round forbids any boot change on this PC.
