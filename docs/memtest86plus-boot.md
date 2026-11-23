# MemTest86+ boot entry (prepared, not run)

Source: Fedora 45's own package `memtest86+` 9.00-1.fc45, upstream https://www.memtest.org/
(`dnf info memtest86+`, `dnf repoquery -l`, `rpm -qp --scripts`, read Tue 24 Nov 2026).

- The package carries `memtest86+x64.efi` (UEFI) and `memtest86+x64.bin` under `/usr/lib64/memtest86+/`.
- Its post-install script runs `kernel-install add 9.00` with the package's own plugin, picking the `.efi`
  when `/sys/firmware/efi` exists. That adds a Boot Loader Spec entry: no hand-written GRUB file.
- Its pre-uninstall script removes the entry again (`kernel-install remove 9.00`).

To use it (never done unasked, it takes the PC down for a memory pass; DDR5 needs a full pass of hours):
`sudo dnf install memtest86+`, reboot, pick "memtest86+" in the boot menu, leave it for a full pass, then
reboot. Remove with `sudo dnf remove memtest86+`.

Not run on this PC: the package is not installed, and no boot menu entry was seen.
