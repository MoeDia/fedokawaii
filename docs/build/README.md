# docs/build — what the Guide's figures borrow

`tools/figures.py` and the plays in `tools/figplays/` make the Guide's pictures from the desktop's own
programs. A few of those pictures need a stand-in or a screen the kit cannot show itself; they live here.

| File | What it does |
|---|---|
| `render/grub.sh` | the boot menu, drawn by GRUB 2.12 itself: the installed theme on a rescue CD booted in QEMU with UEFI firmware, with Fedora's entries; `figures.py grub` halves its output |
| `render/grub-theme.sh` | the boot menu's theme as theme.sh makes it (its own lines, 1920x1080), into a directory without root, for `GRUB_THEME_DIR=DIR render/grub.sh` (on Fedora with `GRUB_MKRESCUE=grub2-mkrescue GRUB_MODULES=` the unpacked grub2-efi-x64-modules) |
| `render/lib/fakebluez.py` | answers as BlueZ on a private bus for bluetui (`tools/figplays/bluez.sh`) |
| `render/lib/clip-sample.png` | the picture `tools/figplays/cliphist-stub` hands the clipboard history |
| `render/stubs/lsblk`, `udiskie-mount`, `udiskie-umount` | the drives' dropdown (`figures.py menu-drives`): a disk list and mount commands for a machine with no extra drive |
