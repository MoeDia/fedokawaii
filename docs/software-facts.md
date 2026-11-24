# Software facts

Rule (CLAUDE.md): a fact about software is read from the first-party source on the day, with its URL.
Third-party pages and memory are leads only. Columns: item, ours, latest stable, source, checked on, finding.

## Pinned release downloads (lib/upstream.sh) — audited 2026-11-10

Source for every row: `git ls-remote --tags` of the project's own repository (the URL in the row) and,
where marked R, `gh api repos/<repo>/releases/latest` (the project's GitHub releases).

| Item | Ours | Latest stable | Source | Checked | Finding |
|---|---|---|---|---|---|
| lazygit | 0.66.3 | v0.66.3 (R, 2026-11-07) | https://github.com/jesseduffield/lazygit/releases | 2026-11-10 | was 0.66.2: pin, sha256, key file and guide moved to 0.66.3 (fixes only; keybinding docs unchanged per the compare view) |
| xdg-desktop-portal-termfilechooser | v1.5.0 | v1.5.0 (R, 2026-10-24) | https://github.com/hunkyburrito/xdg-desktop-portal-termfilechooser/releases | 2026-11-10 | current: bumped from 1.4.3 (1.5.0 fixes a command injection, #78, and execs the wrapper without a shell). Tag peels to ed89c164c28f353d636a8ac68c7e35ce37f882bd (git ls-remote, 2026-11-10). Plan row s48d |
| yazi | v26.9.1 | v26.9.1 (R, 2026-09-01) | https://github.com/sxyazi/yazi/releases | 2026-11-10 | current |
| bluetui | v0.8.3 | v0.8.3 (R, 2026-11-22) | https://github.com/pythops/bluetui/releases | 2026-11-23 | built from its tag (BLUETUI_COMMIT, src/bluetui/bluetui.patch) since 2026-11-25; was 0.8.2: pin, key file and guide moved to 0.8.3 (fixes and an ascii mode; keys unchanged per the compare view v0.8.2...v0.8.3). The other pins re-read the same day (R): satty, yazi, lazygit, herdr, Syncplay, LocalSend, Stoat, umu, Nerd Fonts all current (audit a03) |
| herdr (TUI) | v0.9.5 | v0.9.5 | https://github.com/herdrdev/herdr/tags | 2026-11-10 | current |
| herdr-app (native desktop app) | not installed | v0.1.14, tag only (no GitHub "latest" release: the API answers 404) | https://github.com/herdrdev/herdr-app/tags | 2026-11-10 | weighed in S47.C; its release file and checksum still to be read from herdr.dev |
| LocalSend | v1.18.2 | v1.18.2 | https://github.com/localsend/localsend/tags | 2026-11-10 | current |
| UDEV Gothic | v2.2.0 | v2.2.0 | https://github.com/yuru7/udev-gothic/tags | 2026-11-10 | current |
| Satty | v0.22.0 | v0.22.0 | https://github.com/gabm/Satty/tags | 2026-11-10 | current |
| Syncplay | v1.7.6 | v1.7.6 | https://github.com/Syncplay/syncplay/tags | 2026-11-10 | current |
| Stoat (for-desktop) | v1.5.4 | v1.5.4 | https://github.com/stoatchat/for-desktop/tags | 2026-11-10 | current |
| dwl | v0.9 | v0.9 | https://codeberg.org/dwl/dwl/tags | 2026-11-10 | current (v0.9 is the newest tag) |
| ble.sh | commit d81fd54 | v0.4.0-devel3 is the newest tag; the project's master is the maintained line | https://github.com/akinomyoga/ble.sh/tags | 2026-11-10 | by design a commit (guide §27.7) |

## Vendor and COPR packages (PACKAGES.md "V" and "C" rows) — audited 2026-11-10, re-read 2026-11-23

These float with their repository (no pin); "installed" is what `rpm -q` says on this PC, "newest" what the
vendor's repository or project says today.

| Item | Installed here | Newest stable | Source | Checked | Finding |
|---|---|---|---|---|---|
| Claude Code (V) | 2.1.311 | 2.1.323 | https://downloads.claude.ai/claude-code/rpm/stable/repodata/repomd.xml (`dnf repoquery --latest-limit=1 claude-code`: repo claude-code) | 2026-11-23 | repo is current; the PC is behind by patch releases (a plain `dnf upgrade` or Super+U brings it; system-level, not touched in round 29) |
| Firefox (F, Fedora) | 160.0-1.fc45 (the PC's build) | Fedora 45: 160.0-1.fc45 (`dnf repoquery --latest-limit=1 firefox`); Mozilla: 160.0.1 (LATEST_FIREFOX_VERSION) | https://product-details.mozilla.org/1.0/firefox_versions.json and Fedora's repositories | 2026-11-23 | the PC has Fedora's newest; Mozilla's 160.0.1 is not in Fedora yet (Super+U brings it when it is) |
| LACT (C, ilyaz/LACT) | 0.10.1-1 | v0.10.1 upstream (`gh api …/releases/latest`, 2026-08-29) = COPR 0.10.1-1 on F45 | https://github.com/ilya-zlobintsev/LACT/releases | 2026-11-23 | current |
| grub-btrfs (C, zzahkaboom24) | 4.14-1.fc45 | v4.14 upstream (2025-09-17) = COPR 4.14-1.fc45 | https://github.com/Antynea/grub-btrfs/releases | 2026-11-23 | current; `dnf repoquery --releasever=45` shows it only from the COPR, so "Fedora has no package" holds |

## "Not packaged for Fedora" claims — re-checked 2026-11-10

Source: `dnf repoquery --releasever=45 --available NAME` against Fedora 45's own repositories (Fedora 45 - x86_64, Updates).

| Claim (file) | Result |
|---|---|
| wl-clip-persist not packaged (PACKAGES.md) | true: no match |
| xdg-desktop-portal-termfilechooser not packaged (PACKAGES.md, manifest.sh) | true: no match |
| resvg not packaged (docs/fedokawaii-guide.md) | true: no match |
| ble.sh not packaged (PACKAGES.md) | true: no match for ble.sh or blesh |
| grub-btrfs has no Fedora package (manifest.sh, PACKAGES.md) | true: only the COPR answers |

## "Has no X / only does Y" claims — batch 1, re-checked 2026-11-10

| Claim (file) | Result | Source | Checked |
|---|---|---|---|
| gtklock's powerbar module is not packaged for Fedora (PACKAGES.md) | true: `dnf repoquery --releasever=45 --available 'gtklock-powerbar*'` empty; Fedora 45 has only gtklock 4.0.0-4.fc45; upstream module exists (jovanlanik/gtklock-powerbar-module, v5.0.1) | Fedora 45 repositories; https://github.com/jovanlanik/gtklock-powerbar-module | 2026-11-10 |
| fuzzel has no calculator (PACKAGES.md) | true as far as upstream says: README and CHANGELOG name no calculator or maths mode | https://codeberg.org/dnkl/fuzzel (README.md, CHANGELOG.md) | 2026-11-10 |
| ble.sh tagged releases predate bash 5.3 ("2023") (PACKAGES.md) | true: newest tag v0.4.0-devel3, 2023-04-03 | https://github.com/akinomyoga/ble.sh/releases | 2026-11-10 |
| grub-btrfs: Fedora has no package (PACKAGES.md) | true: see the table above (COPR only) | Fedora 45 repositories | 2026-11-10 |

## COPR claims — batch 2, re-checked 2026-11-10

Source: COPR API, https://copr.fedorainfracloud.org/api_3/ (project and build/list), read 2026-11-10.

| Claim (file) | Result |
|---|---|
| dejan/lazygit "description says it is no longer maintained" (PACKAGES.md) | FALSE: description and instructions contain no such words; its newest build is 0.66.2-1, ended 2026-10-17. Reworded to the build lag. |
| kylegospo/grub-btrfs "stopped at 38" (PACKAGES.md) | FALSE as written: it lists Fedora 43 to rawhide chroots but its newest builds are from 2022 (git.275). Reworded to "no build since 2022". |
| libheif cannot read iPhone HEVC (PACKAGES.md) | TRUE for the HEVC codecs: Fedora's libheif.spec (rawhide) BuildRequires only aom, dav1d, openjph, openjp2, openh264, rav1e, SvtAv1Enc: no libde265 or x265, so no HEVC plugin; libheif-ffmpeg only hands HEIF to ffmpeg-free, which the spec does not claim decodes HEVC. libde265 and x265 plugins come from libheif-freeworld (RPM Fusion). Source: https://src.fedoraproject.org/rpms/libheif/raw/rawhide/f/libheif.spec, read 2026-11-10. |

## F rows — batch 4, re-checked 2026-11-10

| Claim (file) | Result | Source |
|---|---|---|
| gpu-screen-recorder "is only in COPRs" (PACKAGES.md) | FALSE as written: not in Fedora 45 (`dnf repoquery --releasever=45 --available 'gpu-screen-recorder*'` empty), but upstream also ships a Flatpak and an AppImage. Reworded. | https://git.dec05eba.com/gpu-screen-recorder/about/ |
| gammastep, wf-recorder, wlopm are Fedora 45 packages (PACKAGES.md) | true: gammastep 2.0.11-9.fc45, wf-recorder 0.6.0-5.fc45, wlopm 1.0.0-5.fc45 | Fedora 45 repositories (dnf repoquery) |

## F rows — batch 5, re-checked 2026-11-10

| Claim (file) | Result | Source |
|---|---|---|
| fzf, zoxide, eza, bat, tldr, waybar are Fedora 45 packages (PACKAGES.md rows "Shell helpers", "Bar") | true: fzf 0.74.5-1.fc45, zoxide 0.9.8-3.fc45, eza 0.23.5-1.fc45, bat 0.26.1-4.fc45, tldr 3.4.4-3.fc45, waybar 0.15.0-6.fc45 | Fedora 45 repositories (`dnf repoquery --releasever=45 --available`) |

## F rows — batch 6, re-checked 2026-11-10

| Claim (file) | Result | Source |
|---|---|---|
| The F rows from "Notifications" to "Play world" of PACKAGES.md (mako, libnotify, gtklock, swayidle, swaybg, wlr-randr, wayland-utils, wl-clipboard, cliphist, cava, ddcutil, wtype, both portals, xdg-terminal-exec, lxqt-policykit, udiskie, udisks2, exfatprogs, dosfstools, ntfs-3g, zathura, mupdf, stockfish, qpdf, poppler-utils, ghostscript, xournalpp, tesseract, qrencode, qalculate, mpv, mpv-mpris, yt-dlp, uv, rustup, ShellCheck, btop, visidata, gdu, ripgrep, fd-find, tuned, restic, podman, flatpak, gamescope) are Fedora 45 packages | true, all 47 found: e.g. mako 1.11.0-2.fc45, gtklock 4.0.0-4.fc45, cava 0.10.2-8.fc45, mpv 0.41.0-10.fc45, uv 0.13.5-3.fc45, gamescope 3.16.29-1.fc45, flatpak 1.19.0^really1.18.4-1.fc45 | Fedora 45 repositories (`dnf repoquery --releasever=45 --available`) |

## F rows — batch 7, re-checked 2026-11-10

| Claim (file) | Result | Source |
|---|---|---|
| The last F rows of PACKAGES.md ("Office" to "Base", plus the Drivers row's F packages) are Fedora 45 packages | true for all 60 names: libreoffice 26.8.2.2-2.fc45, mpv 0.41.0-10, yt-dlp 2026.10.21-2, nodejs24 24.18.0-4, podman 6.1.3-1, gamescope 3.16.29-1, ntsync-autoload 11.20-1, gcc 16.2.1-3, NetworkManager 1.58.1-3, fwupd 2.1.9-1 and the rest | Fedora 45 repositories (`dnf repoquery -q --releasever=45 --available --latest-limit=1`), read 2026-11-10 |

| Guide: "zathura rotation has no key, because `r` reloads here"; "imv cannot edit" | true: zathura's own default is `r` rotate, `R` reload (zathura(1) 2026.07.18); our zathurarc line 24 maps `r reload`, so rotate has no key. imv 5.0.1 has rotate/flip as view commands only, no editing or saving (imv(1)) | installed man pages, `rpm -q imv zathura` (read 10 Nov 2026, on the PC's release; same upstream versions as F45 not re-checked) |

## Config comments — batch 9, re-checked 2026-11-10

| Claim (file) | Result | Source |
|---|---|---|
| "imv has no include" (themes/*/imv); "wiremix has no include" (themes/*/wiremix.toml) | true: imv(1) 5.0.1 has no include or source directive; the shipped /usr/share/doc/wiremix/wiremix.toml 0.11.0 has none either (its only "include" is about tags) | `man imv`, `rpm -q imv wiremix`, the wiremix.toml in `rpm -ql wiremix` (installed 44 builds; read 2026-11-10) |
| "Fedora's 7-Zip has no RAR" (yazi.toml, kawa-rar) | true: `7z i` on 7zip 26.04-1 (the PC's build) lists no Rar format; 7zip 26.04-1.fc45 is in the Fedora 45 repo | `7z i`, `dnf --releasever=45 repoquery --available 7zip` |
| Remaining config comments with "cannot / has no" (zathura key, udiskie, gtk.css) | own-config statements or checked earlier (zathura batch 8); no third-party claim left unchecked | grep of configs/ and bin/, 2026-11-10 |

## asobi: own games (S193), read 2026-11-20

Choice: **umu-launcher with one prefix per game and a GE-Proton or Steam Proton per game** (not Bottles: its CLI exists but it is a GUI-first Flatpak manager with its own runner store, a second tool for the same job).

| Claim | Result | Source |
|---|---|---|
| umu runs an exe in a given prefix with a given Proton | true: `WINEPREFIX=~/foo PROTONPATH=~/GE-Proton9-4 umu-run foo.exe`; `GAMEID` arbitrary (default umu-default); a prefix alone: `umu-run ""`; `PROTONPATH` takes a path, a version name or a codename, default UMU-Proton | https://github.com/Open-Wine-Components/umu-launcher and docs/umu.1.scd (no date shown on the pages) |
| umu fetches the Steam Linux Runtime by itself into `~/.local/share/umu` | true; `UMU_RUNTIME_UPDATE=0` "disables automatic updates"; whether it also blocks the FIRST download is not documented | same README and man page |
| No-fetch switch for Proton | none documented; a path in `PROTONPATH` means nothing to fetch; only the codename `GE-Proton` or an unset PROTONPATH makes umu download. So asobi always passes a full path, and a test launches with the network off | same man page |
| GE-Proton outside Steam is supported only via umu; latest GE-Proton11-12, 03 Nov (year not shown); native install into `~/.steam/steam/compatibilitytools.d` | true; the tarball name `GE-Proton11-12-x86_64.tar.gz` is inferred from the README's install script, not seen on the release page | https://github.com/GloriousEggroll/proton-ge-custom and /releases/latest |
| umu-launcher 1.4.4 (tag 25 Jul 2026): Fedora 45 has NO package (`dnf repoquery 'umu*'` and `dnf search umu` on the PC, 20 Nov: nothing). Upstream release assets: `umu-launcher-1.4.4-zipapp.tar` and rpms for two earlier releases only. So the route is the zipapp (no rpm built for 45), fetched only by Super+U update | https://github.com/Open-Wine-Components/umu-launcher/releases/latest (api read 20 Nov 2026) |
| Bottles has a CLI | true: `bottles-cli new/run/edit`, runners by name | https://docs.usebottles.com/advanced/cli.md |
| Wine's `explorer /desktop=name,WxH` | STILL NOT verified: Fedora's wine 11.21 man page (wine-common rpm, read 20 Nov) says only that `wine explorer` is a shipped executable; the option is not in it. Check by running it in the VM against the Proton's own wine (step 3), not from memory | `dnf download wine-common`, man1/wine.1 |

## Not yet audited (honest list)

Still to do, in later passes: "has no X / only does Y" sentences in the lessons and tools/ (README, guide and configs are done).
