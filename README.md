# FK 1.0

a hand-drawn, keyboard-first fedora 45 desktop on a patched dwl, in a dark and a light mood.

![the desktop in the dark mood](docs/figures/desktop-dark.png)

## Install

1. download `FK-1.0.iso` and its `.sha256` from the [release](https://github.com/MoeDia/FK1.0/releases), then `sha256sum -c FK-1.0.iso.sha256`.
2. write it to a usb stick: `sudo dd if=FK-1.0.iso of=/dev/sdX bs=4M oflag=direct status=progress` (`lsblk` names the stick).
3. boot the pc from the stick and answer the one page: your name, the disk, your city.

it needs uefi with secure boot off, 4 GB of memory, a 60 GB disk, a wired network and amd or intel graphics.

## Use

- **Super+U** updates the system, and undoes the last update.
- **Super+/** shows every key.
- the guide (`docs/fedokawaii-guide.md`) and what changed (`docs/RELEASES.md`) are in `docs/`.

## Licence

MIT, © 2026 Mohamed Eldoush (`LICENSE`); the programs it installs keep their own.
