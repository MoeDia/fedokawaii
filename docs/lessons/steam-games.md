---
id: steam-games
title: Steam, a plain app
part: 1
minutes: 14
needs: [launcher, updates]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which chord opens the launcher?
a: Super+Space
q: What does an update take first, before any package changes?
a: a snapshot
```

## example
Steam starts like any other program. Then one Windows game is told which Proton to run in.

```keys
Super+Space                 the launcher opens
steam, Enter                Steam's window opens on your library
a game, Properties          the game's own settings
Compatibility               a page with one box to tick
tick, the newest Proton     that game will run in that version
```
```output
Play: the Windows game starts, under the Proton you chose
```

## idea
Steam is not part of the system here. It is an app like Firefox, fetched from Flathub and kept in your own home.

```term Flatpak
a way to install an app with its own copy of what it needs, apart from the system's packages
```
```term Flathub
the main shop window of Flatpak apps; Steam's id there is com.valvesoftware.Steam
```

Setup installs it for you alone, with flatpak --user. The command fedokawaii update brings it to its newest version, with everything else.

Most games on Steam are made for Windows. Valve's Proton runs them on Linux. Steam ships several versions, and you can choose one per game.

```term Proton
Valve's tool that runs a Windows game on Linux, inside Steam; it is built on Wine
```

Two pieces live outside the app, in the system itself. A Flatpak cannot install them, so setup does.

- steam-devices: Valve's rules that let a gamepad be used by whoever sits at the PC.
- ntsync: a part of the kernel, loaded at every start. Proton uses it to wait for things the way Windows does, quickly.

```term kernel module
a piece of the kernel kept in its own file, loaded when it is needed or at every start
```

## exercise
Warm-up: Predict first. Steam is installed with flatpak --user. Does dnf list it among the system's packages? Write yes or no, and why.

Real: Press [[Super+Return]]: a terminal opens. Type flatpak --user list --app and press [[Enter]]. With Steam installed, a row says Steam and com.valvesoftware.Steam. With nothing installed yet, nothing prints at all. Next type rpm -q steam-devices and press [[Enter]]: the package's name and version print. Then type ls -l /dev/ntsync and press [[Enter]]: one line, the device the ntsync module made at the start. These two checks work even before Steam is installed.

If Steam is installed: press [[Super+Space]], type steam and press [[Enter]]. In your library, open a Windows game's Properties, then its Compatibility page. Look at the box and leave it as it is. Close the window with [[Super+Q]].

Stretch: Choose and say why. A friend's controller works on his PC but not in your Steam. Which of the three checks above would you run first?

```hint
dnf only knows what Fedora's packages put in the system. Think about where a Flatpak keeps its files.
```
```hint
The warm-up is no: Steam lives in your home, under ~/.local/share/flatpak. In the stretch, the gamepad rules are the package steam-devices, so rpm -q steam-devices first.
```

## check
```check
ask: Steam's Flatpak cannot install the gamepad rules. Which Fedora package brings them?
answer: steam-devices
proof: grep -q '^ *steam-devices) ' lib/manifest.sh
```

## behind
The launcher only lists apps whose files it can find. A Flatpak keeps its launcher entry in its own folder. So the session, when it starts, adds that folder to the list the launcher reads. Then Steam shows up beside every other program, with its own icon.

A Windows game asks Windows for things. Proton answers in Linux's words. When the game waits on many things at once, the ntsync module does that waiting inside the kernel.

```picture
<svg viewBox="0 0 456 90" role="img" aria-label="a Windows game asks Proton; Proton asks the Linux kernel, where ntsync answers its waits">
<g data-step="1"><rect class="line" x="8" y="14" width="104" height="30" rx="2"/><text class="ink" x="60" y="34" text-anchor="middle">game</text><text class="soft" x="8" y="66">for Windows</text></g>
<g data-step="2"><path class="line" d="M112 29 H164"/><rect class="line" x="164" y="14" width="104" height="30" rx="2"/><text class="ink" x="216" y="34" text-anchor="middle">Proton</text><text class="soft" x="164" y="66">in Steam</text></g>
<g data-step="3"><path class="line" d="M268 29 H320"/><rect class="mark" x="320" y="14" width="128" height="30" rx="2"/><text class="mark" x="384" y="34" text-anchor="middle">kernel</text><text class="soft" x="320" y="66">ntsync waits</text></g>
</svg>
```

Peek: the folders the launcher reads, Flatpak's first.

```peek
tr ':' '\n' <<<"$XDG_DATA_DIRS"
```

## mistakes
- Looking for Steam with dnf: it is a Flatpak, so flatpak --user list shows it.
- Installing Steam a second way, with dnf: two Steams, two libraries, two sets of updates.
- Changing Proton for every game: most run on the default, so choose one only for a game that fails.

## quiz
```quiz
q: Where does Steam come from on this desktop?
a: Flathub
q: Which command keeps Steam at its newest?
a: fedokawaii update
q: Where do you pick a Proton version for one game?
a: the game's Properties, Compatibility
```

## next
Next: the lights in the case and the cooler's little display.

## checked
- The fedokawaii Guide §21.1 and setup.sh s_steam, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
- Flathub, Steam (com.valvesoftware.Steam; community package, not verified by Valve; read 2026-12-09), 1.0.0.87: https://flathub.org/apps/com.valvesoftware.Steam
- Steam Support, Steam Deck software and troubleshooting (Properties, Compatibility; read 2026-12-09), 2025-05: https://help.steampowered.com/en/faqs/view/7DD4-C618-182E-0E49
- Proton README (read 2026-12-09), proton-11.0-3: https://github.com/ValveSoftware/Proton
- Valve's steam-devices (udev rules; Fedora 45 package, read 2026-12-09), 1.0.0.101: https://github.com/ValveSoftware/steam-devices
- The Linux kernel, NT synchronization primitive driver (read 2026-12-09), 7.4-rc6: https://docs.kernel.org/userspace-api/ntsync.html
