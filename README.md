<p align="center"><img src="configs/home/.local/share/fedokawaii/dark/logo/fedokawaii-128.png" width="128" height="128" alt="the fedokawaii logo" style="image-rendering: pixelated"></p>

# Fedokawaii

*Fedora + kawaii (かわいい, "cute").* A complete desktop for one PC, made from a minimal Fedora 45
Server: the dwl window manager, patched, with retro-Japanese pixel art drawn by hand. It has two
moods, a demon's dark and an angel's light, and its own fonts, icons, cursors and boot screen. It
is fast and keyboard-first, uses terminal programs where it can, has one program for each job,
and checks itself.

| Dark (sumi ink) | Light (washi paper) |
|---|---|
| ![the desktop in the dark mood](docs/figures/desktop-dark.png) | ![the desktop in the light mood](docs/figures/desktop-light.png) |

**Super+Shift+W** switches between them. The whole screen changes at once, terminals and
everything in them included.

## Install from the ISO

1. Take the ISO, `fedokawaii-DATE-COMMIT.iso`, and its `.sha256` from the machine that built it.
   The ISO is never published online. Each [release](https://github.com/MoeDia/fedokawaii/releases)
   lists its sha256, so check your copy: `sha256sum -c fedokawaii-DATE-COMMIT.iso.sha256`.
2. Write it to a USB stick (`lsblk` shows which `sdX` the stick is):
   `sudo dd if=fedokawaii-DATE-COMMIT.iso of=/dev/sdX bs=4M oflag=direct status=progress`.
3. Start the PC from the stick. Answer one page of questions (your name, the disk, your city)
   and confirm the disk it names. Nothing else is asked until the login screen.

It needs UEFI, 4 GB of memory, a 60 GB disk inside the PC, a wired network, and AMD or Intel
graphics. If any of these is missing, one screen says so. Turn Secure Boot off in the firmware first.

The ISO is Fedora's own network installer with fedokawaii's screens on top.
`bash tools/build-iso.sh` builds the same bytes again from the inputs pinned in `iso/inputs.sh`.

## Updates

Nothing updates by itself. **Super+U** opens the system's control. It shows the date of the
last update and when the next one is due: every 90 days. When the day comes there is one quiet
notice. **Update** updates everything in one go: Fedora's packages, the pinned tools, fonts,
Neovim's plugins, the toolchains, firmware, and a new Fedora release when one has settled.

Before each update it takes a snapshot. It runs the update in a copy of the system first, then on
the real one, and checks the result. If the copy fails, it finds the package that broke it and
holds that package back. If the real system fails, the next start brings back the system as it
was before. Before the due date the button asks you to confirm, because early updates are meant
for emergencies.

| Command | Does |
|---|---|
| `fedokawaii update` | everything above, in one run |
| `fedokawaii verify` | checks the machine against the manifest: nothing missing, nothing extra |
| `fedokawaii repair` | verify, fix what it can by itself, verify again |
| `fedokawaii report` | a health report in `~/fedokawaii-report.txt` |
| `fedokawaii backup` | your home to the drive named in `fedokawaii.conf` (restic) |

To change the desktop itself, `fedokawaii copy` makes a working copy in `~/repos/fedokawaii`.
**Super+Shift+U** opens every part of it by name, and `fedokawaii apply` installs what you
changed. Updates keep your changes.

## Learning

**Lessons** in the launcher, or Super+U → *learning*, opens one learning program, planned for
about 18 months. It covers this system and Linux, programming, chess and typing. You choose
nothing: press Start, and it decides what comes next, in what order and for how long, from how
you did before. It never reminds you and never sends notifications. When you finish the last
session of a week, it shows a short report: how you are doing, what changed, and what comes next.

Everything runs in the terminal. You type into the terminal next to a lesson, and each lesson
ends with a check. The program's rules come from research on how people learn, and the sources
are in `docs/research/`.

## Where things live

```
fedokawaii.sh    the menu and the `fedokawaii` command: setup, theme, update, verify, repair
check.sh         is this machine ready? read-only (setup runs it first)
setup.sh         the software, in three phases that resume after each restart
theme.sh         every config, colour and key; run it again any time
verify.sh        proves the machine matches the manifest
fedokawaii.conf  your settings: graphics, refresh rate, keyboard, city, theme
PACKAGES.md      every package: where it comes from and why it is here
lib/             shared shell: common values, the manifest, pinned releases, hardware
bin/             the kawa-* programs: bar parts, menus, lock, notes, books, backups, learning
src/             what is compiled or patched here: dwl (patch and config.h), small C helpers
configs/         what theme installs: home/ mirrors $HOME, system/ mirrors /etc, setup/
art/             the pixel art as text: icons, hand-drawn signs, cursors, the boot menu
tools/           the builders of fonts, icons, themes, cursors and the ISO (tools/README-tools.md)
iso/             what goes into the ISO
docs/            the design system, the handbook, the lessons and their research
tests/           the self-tests: bash tests/run.sh (one area: bash tests/run.sh drives)
```

The tests run every script in a throw-away home, with stand-ins for the hardware, the network and
dnf. They need no root, display or network. A failed check prints what it expected and what
came instead.
