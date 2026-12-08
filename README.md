<p align="center"><img src="configs/home/.local/share/fedokawaii/dark/logo/fedokawaii-128.png" width="128" height="128" alt="the fedokawaii logo" style="image-rendering: pixelated"></p>

# FK 1.0 · Fedokawaii

*Fedora + kawaii (かわいい, "cute").* A complete desktop for one PC, made from a minimal Fedora 45:
the dwl window manager, patched, with retro-Japanese pixel art drawn by hand, in a dark and a
light mood (**Super+Shift+W** switches). Fast, keyboard-first, one program for each job.

![the desktop in the dark mood](docs/figures/desktop-dark.png)
![the desktop in the light mood](docs/figures/desktop-light.png)

## Install

1. Download `FK-1.0.iso` and its `.sha256` from the [release](https://github.com/MoeDia/FK1.0/releases), and check it:
   `sha256sum -c FK-1.0.iso.sha256`
2. Write it to a USB stick (`lsblk` shows which `sdX` the stick is):
   `sudo dd if=FK-1.0.iso of=/dev/sdX bs=4M oflag=direct status=progress`
3. Start the PC from the stick, answer one page (your name, the disk, your city) and confirm
   the disk. Nothing else is asked until the login screen.

It needs UEFI with Secure Boot off, 4 GB of memory, a 60 GB disk, a wired network, and AMD or
Intel graphics. If one is missing, one screen says so.

## Update

Nothing updates by itself: a notice says when the next update is due (every 90 days). **Super+U → update**
does everything in one go, tried in a copy of the system first, after taking a snapshot.

## Undo

**Super+U → undo last update**: pick the line from before the change, type `yes`, restart. If the
desktop does not start, the same list is in the boot menu under **snapshots: the system as it
was**. Your home is never touched by it.

## Learn

**Super+U → learn** holds the daily lessons, the system's and coding's; chess and typing are rows beside it.

## Licence

MIT, © 2026 Mohamed Eldoush (`LICENSE`). The programs it installs and the upstream patches keep their own licences.

What FK 1.0 holds and what changed: `docs/RELEASES.md`. Everything else is in the handbook (`docs/fedokawaii-guide.md`) and, for the code,
`tools/README-tools.md`.
