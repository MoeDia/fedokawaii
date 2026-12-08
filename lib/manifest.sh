#!/usr/bin/env bash
# shellcheck disable=SC2034  # every list here is consumed by setup.sh, verify.sh or theme.sh
# lib/manifest.sh — the single source of truth.
# setup.sh installs exactly these lists; verify.sh proves exactly these lists
# are present, the FORBIDDEN ones are absent, and nothing else was added.
# Every name verified against Fedora 45's own repositories, RPM Fusion's and the vendors'
# (dnf repoquery --releasever=45, 2026-11-04). One tool per job — see PACKAGES.md.

# ── phase 1 ─────────────────────────────────────────────────────────────────
PKG_BASE=(
  dnf5-plugins          # dnf copr, dnf config-manager
  systemd-container     # systemd-nspawn: the update tries its transaction in a copy of the system first
  git jq gnupg2         # used by the scripts (clone, GitHub API, key check); zips: 7zip (apps)
  python3               # the helpers' small Python parts and the self-tests (tuned brings it
                        #   too: listed, never assumed)
  python3-pyte          # the self-tests: a terminal's screen read back as it would show (vd, fzf)
  python3-pillow        # the self-tests and the update's start check: shots measured (tools/regress)
  wlrctl                # the self-tests: a pointer in a headless desktop (wlroots' virtual pointer:
                        #   the menus answer a hover and a click from their first frame)
  diffutils man-db      # diff/cmp: the copy against the toolkit, the checks · man: the manuals
                        #   the change menu opens (both usually there; listed, never assumed)
  tar grubby            # tar: the release archives, the C helpers' builds · grubby:
                        #   kernel arguments (amdgpu, the console palette). Neither is in a
                        #   Minimal Install's @core: tar is @standard's, and the installer
                        #   adds grubby only for a UEFI boot — a BIOS install has none
  NetworkManager sudo firewalld   # in @core already: listed so they are marked as yours, and dnf's
                        # clean-up (autoremove) can never take the network, sudo or the firewall
  NetworkManager-tui    # nmtui
  bash-completion       # tab completion for every CLI below
  neovim                # the only editor
  tuned                 # the performance profile of an always-plugged desktop (configs/setup/tuned.conf)
  smartmontools         # smartd: a drive that starts to fail is said at once (s_smart); smartctl -a reads it
  fwupd                 # firmware inside the devices (SSD, motherboard, dock…) from the LVFS:
                        #   update lists what is new, fwupdmgr update applies it — when you choose
  pciutils usbutils     # lspci · lsusb: which device is which, and which driver holds it
)
PKG_REMOVE=(nano nano-default-editor vim-minimal vim-enhanced vim-default-editor   # one editor: neovim
            dracut-config-rescue                                                   # no rescue boot entry
            avahi libdaemon f2fs-tools nilfs-utils udftools ntfs-3g-system-compression   # a Server install's extras, the PC never had them (r29 g01)
            systemd-networkd passim ipset ipset-libs whois-nls mkpasswd wcurl memstrack rpm-plugin-audit
            polkit-pkla-compat python-unversioned-command python3-html2text libcap-ng-python3
            pkcs11-provider p11-kit-server fwupd-plugin-modem-manager
            systemd-oomd-defaults)                                                 # no whole-session kills (FORBIDDEN_PKGS)

# ── phase 2 ─────────────────────────────────────────────────────────────────
PKG_RELEASE=(rpmfusion-free-release rpmfusion-nonfree-release)
PKG_MEDIA=(
  ffmpeg                # RPM Fusion build, swapped in for ffmpeg-free
  mpv mpv-mpris         # player; mpv-mpris: mpv in the bar and on the media keys (MPRIS)
  yt-dlp                # downloader (mpv plays links through it); ffprobe (ffmpeg) inspects media
  nodejs24 nodejs24-bin nodejs24-npm-bin
                        # YouTube: yt-dlp answers its JavaScript challenges in Node.js (~/.config/yt-dlp/config);
                        # Node 24 by its own name ("nodejs" is 22); -bin: the plain `node`,
                        # npm-bin: the plain `npm`, which neovim's Mason installs language servers with
  libva-utils           # vainfo — used by verify.sh
  libheif-freeworld     # HEVC for HEIF: iPhone photos (.heic) open in imv, yazi and ImageMagick
  unrar                 # RAR archives and .cbr comics (nonfree): Fedora's 7-Zip reads no RAR (kawa-file, kawa-books)
)
# Vulkan: Fedora's own driver (RADV on AMD, ANV on Intel), 64-bit (the play world's games bring their
# own, 32-bit too, in their Flatpak runtime). RPM Fusion's
# freeworld build of it adds only Vulkan's own H.264/HEVC video, which nothing here uses (mpv
# decodes through VA-API: mesa-va-drivers-freeworld), and its 64- and 32-bit packages
# have clashed over a shared file (Mesa 26.1/26.2)
PKG_GPU_COMMON=(mesa-dri-drivers mesa-vulkan-drivers vulkan-loader linux-firmware)
PKG_GPU_amd=(amd-gpu-firmware mesa-va-drivers-freeworld lact
             rocm-smi)   # the ROCm SMI library: btop reads the card through it (load, memory, heat, watts)
PKG_GPU_intel=(intel-media-driver)

# ── phase 3 ─────────────────────────────────────────────────────────────────
PKG_BUILD=(             # kept installed: theme.sh rebuilds dwl (config.h, patch) and builds
                        # kawa-clipkeep, kawa-saver and kawa-lockmod; update rebuilds the yazi file
                        # dialog (termfilechooser)
  gcc make pkgconf-pkg-config
  gcc-c++               # …and btop (the monitor, with src/btop/btop.patch): setup.sh's build_btop
                        #   (47 MiB, and libstdc++-devel 41 MiB with it: dnf info, Tue 08 Dec 2026)
  libasan               # AddressSanitizer's runtime: dwl built once more with it for the checks
                        #   (tools/hl-dwl.sh --asan: the selftest's crash and leak runs)
  gtk3-devel            # GTK 3's headers: kawa-lockmod, the lock screen's gtklock module
  wayland-devel wayland-protocols-devel libinput-devel libxkbcommon-devel
  pixman-devel libdrm-devel libxcb-devel xcb-util-wm-devel wlroots-devel
  meson inih-devel systemd-devel   # setup.sh builds xdg-desktop-portal-termfilechooser (the yazi
                                   #   file dialog; not packaged): meson (+ ninja-build), its INI
                                   #   parser (inih), sd-bus (libsystemd); no man page, so no scdoc
  cairo-devel pango-devel gdk-pixbuf2-devel   # …and mako (the notices, with src/mako/mako.patch):
                                              #   drawn with cairo and Pango, its icons through
                                              #   gdk-pixbuf; Wayland and sd-bus as above
  fcft-devel tllist-devel utf8proc-devel   # …and foot (the terminal, with src/foot/foot.patch): its font
                                           #   library, its list macros, grapheme clusters
  rust cargo            # …and yazi (the files, with src/yazi/yazi.patch): setup.sh's build_yazi, and bluetui (build_bluetui). Fedora's, updated with
                        #   the system; your own Rust to learn with is rustup's, apart (below)
)
# dwl's config.mk ships XWayland commented out; X11 apps need it on
# (and pixman: dwl.patch damages a window capture's output itself — capturesession; GLES 2:
# its dissolve, a shader of its own — the headers come with wlroots-devel's own requirement)
DWL_MAKE=(XWAYLAND=-DXWAYLAND "XLIBS=xcb xcb-icccm pixman-1 glesv2")
PKG_SESSION=(greetd greetd-selinux xorg-x11-server-Xwayland    # the login manager, X11 apps
  cage python3-gobject gtk3                                     # the login screen: kawa-greet (GTK) in cage, a kiosk compositor
  plymouth-plugin-script plymouth-plugin-label)                 # the boot splash (the "sumi" Plymouth theme is a script); the label: Plymouth 26's script plugin crashes without text rendering (4 Nov, F45: ply_console_viewer_hide on NULL)
PKG_DESKTOP=(
  pipewire wireplumber pipewire-pulseaudio pipewire-alsa  # audio (Pulse API for Firefox; ALSA for programs
                                                          #   that open it directly)
  pipewire-utils                                          # pw-dump: the audio popup lists outputs/inputs from it
  wiremix playerctl cava                                  # per-app mixer (a terminal window), media keys, the bar's music meter
                                                          #   (sound processing, an equaliser: PipeWire's own modules — no package)
  waybar mako foot                                        # bar, notifications, terminal (the launcher and menus: kawa-panel)
  gtk-layer-shell                                         # quick settings: kawa-panel (GTK 3 and Python's
                                                          #   GObject with cairo come with the login screen)
  swaybg swayidle gtklock wlr-randr wlopm                 # wallpaper, idle, lock, output modes, screens off
  wayland-utils                                           # wayland-info: what the compositor offers (the health report)
  dbus-daemon                                             # dbus-run-session: the self-tests' own bus (tools/hl-dwl.sh, selftest --sandbox, regress); Fedora runs dbus-broker
  ddcutil wtype                                           # monitor brightness over DDC/CI · bar clicks → Super+1…9
  wl-clipboard cliphist grim slurp gammastep libnotify    # clipboard, screenshots, night light, notify-send
  xdg-desktop-portal-wlr xdg-desktop-portal-gtk           # screencast/screenshot + settings (dark/light), print, open with
  xdg-utils xdg-user-dirs udiskie lxqt-policykit          # xdg-open, ~/captures…, USB automount, auth dialogs
  udisks2                                                 # what udiskie asks to mount (only a weak dependency brings it otherwise)
  exfatprogs dosfstools ntfs-3g                           # drives: check, repair and name exFAT and FAT sticks and
                                                          #   SD cards; NTFS opens whatever NTFS driver the kernel has
  xdg-terminal-exec                                       # a terminal (foot) for apps that ask for one
  bluez                                                   # Bluetooth controller dongle (pairing: bluetui, lib/upstream.sh)
  dconf                                                   # persists GTK settings (dark mode for GTK4/libadwaita)
  glib2 fontconfig                                        # gsettings, gio · fc-cache, fc-match: the helpers call them
                                                          #   (NetworkManager and foot bring them too: listed, never assumed)
  gtk4 libadwaita                                         # runtime for satty (upstream binary)
)
PKG_LOOK=(
  adw-gtk3-theme qt6ct            # (icons: each app's own, under GTK's Adwaita — no icon pack)
  liberation-fonts-all            # metric-compatible Arial/Times/Courier for office documents
  google-noto-sans-fonts          # UI sans
  google-noto-naskh-arabic-fonts amiri-fonts   # Arabic sans / serif
  google-noto-kufi-arabic-fonts                # Arabic in the pixel UI (bar, menus, notices): square, even strokes
  google-noto-color-emoji-fonts   # emoji
  google-noto-sans-cjk-vf-fonts   # Japanese, Chinese, Korean in apps, web pages and subtitles
  terminus-fonts-console          # the text console's font (Terminus bold, theme.sh)
)
PKG_APPS=(
  stockfish             # chess: the opponent and the reviewer of kawa-chess (Super+U → chess), its net inside the binary
  firefox claude-code                               # browser (Fedora's own package: policies in /etc/firefox/policies), AI (vendor repo)
  gh                                                # GitHub from the terminal: sign in once (gh auth login),
                                                    #   then clone, pull requests, issues, releases
  libreoffice-writer libreoffice-calc libreoffice-impress
                                                    # office: Word, Excel and PowerPoint files (and
                                                    #   OpenDocument), opened and edited — only these three
  libreoffice-gtk3                                  #   LibreOffice drawn by GTK 3: it follows the desktop's
                                                    #   GTK theme, dark and light (its other toolkits: not here)
  hunspell-en hunspell-ar                           # spelling dictionaries, English and Arabic (LibreOffice;
                                                    #   Arabic is its language for right-to-left text: theme.sh)
  zathura zathura-pdf-mupdf zathura-cb              # PDF / EPUB / comic book reader (the books window's
                                                    #   covers and page counts: 7z, below)
  qpdf poppler-utils xournalpp                      # PDF tools, annotation and signing
  ghostscript                                       #   PDF compression (`gs`)
  tesseract tesseract-langpack-eng tesseract-langpack-ara   # text from scans and pictures (OCR)
  imv ImageMagick ImageMagick-heic qalculate        # images, conversions (phone HEIC photos too), `qalc`
  python3-twisted python3-twisted+tls python3-pyOpenSSL python3-certifi python3-pem
                                                    # what Syncplay needs (watching together, kawa-together): lib/upstream.sh
                                                    #   runs its pinned source on Fedora's python3 — Twisted with its TLS
                                                    #   extra (+tls brings service-identity, idna), certifi (Fedora's CA
                                                    #   list), pem. Not the syncplay package: PySide6 and 27 Qt modules with it
  qrencode wf-recorder                              # QR codes · screen recordings
  bat ripgrep fd-find                               # pager; rg/fd also power neovim's finder (btop: setup.sh's build_btop)
  git-delta                                         # lazygit's diffs: syntax-coloured, line-numbered (delta)
  visidata                                          # tables in the terminal: vd opens CSV, TSV, JSON and
                                                    #   SQLite (sort, sum, filter, group — Excel files are
                                                    #   LibreOffice Calc's)
  gdu                                               # what fills the disk (gdu ~), folder by folder
  fzf file 7zip                                    # the clipboard and wallpaper windows' lists, the shell's
                                                    #   Ctrl+R / Ctrl+T / Alt+C, yazi's z; file types; archives
  zstd                                              # .tar.zst archives (kawa-file, through tar -I)
  eza zoxide tldr                                   # the shell: ls with git status and trees · a cd that
                                                    #   learns your folders (yazi's Z too) · tldr examples
  tree-sitter-cli                                   # parser builder required by nvim-treesitter
                                                    #   (lazygit, the git TUI: lib/upstream.sh)
  ShellCheck                                        # explains what is wrong in a shell script: fedokawaii apply
                                                    #   reads the ones you changed (and neovim's bash server, §17.15)
  snapper libdnf5-plugin-actions                    # snapshots; actions = pre/post snapshot around every dnf run
  grub-btrfs                                        # the snapshots in the boot menu (its COPR: no Fedora package)
  restic fuse3                                      # backups to another disk (kawa-backup); fuse3: a backup
                                                    #   opened read-only to pick files from (restic mount)
  lua                                               # Lua to learn with: the lessons' `lua file.lua` (Fedora 45: lua 5.5.1)
  uv rustup                                         # Python and Rust to learn with: uv installs a current
                                                    #   CPython and its packages, rustup-init the stable Rust
                                                    #   (+ rust-analyzer, clippy, rustfmt) — both in your home (setup.sh: s_dev)
  podman                                            # the dojo (bin/dojo, rootless) and Prowlarr's container
  rb_libtorrent-python3                             # torrents: the engine of kawa-torrents, on Fedora's python3
  acl                                               # setfacl: the media server reads ~/media, the rest of the home stays closed (setup.sh: s_jellyfin)
  jellyfin                                          # media server for the TV, phone and Mac (LAN only, 8096). Source: RPM Fusion free, the way
                                                    #   jellyfin.org/docs/general/installation/advanced/community names for Fedora (read 2026-11-20)
)
PKG_VIRT=(              # virtual machines: the games VM (Windows with the graphics card passed
                        #   through: libvirt + QEMU/KVM, OVMF's UEFI and Secure Boot, swtpm's TPM 2.0
                        #   for Windows 11) and the test VMs every installer change is proven in
                        #   (tools/vm-*.sh: session VMs, passt networking); socket-activated —
                        #   nothing runs until a VM is started
  libvirt-daemon-kvm virt-install edk2-ovmf passt swtpm swtpm-tools qemu-img
)
PKG_ASOBI=(flatpak                # the world's programs, per user, in its own home: Steam, Bottles (lib/asobi.sh)
           kbd                    # chvt: the screen back on the desktop when the world ends
           xprop                  # FreeSync held on in gamescope (GAMESCOPE_VRR_ENABLED, kawa-asobi-world)
           gamescope              # its compositor, on the card itself (the card at full clocks: kawa-asobi-root)
           ntsync-autoload        # /dev/ntsync at boot: Proton's faster Windows synchronisation
           steam-devices)         # Valve's own rules for controllers (ValveSoftware/steam-devices, Fedora's
                                  #   package): Steam in its Flatpak cannot install them, the host must

# ── dropped from the manifest: Update hands them back to dnf as dependencies, so they
#    are no longer "yours" and dnf autoremove clears them when nothing needs them. Move a
#    package here when you take it out of the lists above ───────────────────────────────
RETIRED_PKGS=(unzip mediainfo    # unzip: 7zip opens zips too · mediainfo: ffprobe does its job
              openrgb               # the lights are kawa-rgb's (src/kawa-rgb); its rule gave the session every I2C bus
              pavucontrol blueman   # the mixer and the pairing window are terminal programs now: wiremix, bluetui
              lazygit               # its COPR is no longer kept: lazygit comes from its release (lib/upstream.sh)
              solaar liquidctl      # nothing here to drive: a mouse on a receiver needs no app; no liquid cooler
              abiword gnumeric sc-im   # office is LibreOffice now: Writer, Calc (and VisiData for CSV)
              papirus-icon-theme       # every app shows its own icon now (hicolor), not an icon pack's
              fontawesome-7-free-fonts fontawesome-7-brands-fonts   # Sumi Icons are the only icon font
              bsdtar                   # the books window's comics: 7z lists and opens them (one archive tool)
              steam mangohud           # gaming moved into the play world (its own Flatpak); no overlay
              gamemode                 # the card's clocks: kawa-asobi-root sets them as root, no pkexec (r28 s67d4)
              easyeffects calf      # one sound-processing stack, PipeWire's own: an equaliser if you want
                                    #   one (filter-chain's param_eq) — handbook §15.6
              python3-fonttools     # the faces are the repo's own files now (configs/setup/fonts): nothing to build
              fuzzel                # the launcher and every menu are kawa-panel's (its sums worked out as you type)
              pipx python3.13       # (for torrra, gone: kawa-torrents runs on Fedora's python3 and libtorrent)
              nss                   # it came for FireAlpaca's web view (gone, r28 d2): Fedora's own deps keep it
              lpf-spotify-client lpf spotify-client)   # Spotify is its web player in a Firefox window
                                                       #   now; lpf's account and folder: setup.sh, lpf_leftovers_out

# ── never present after setup (removed, replaced, or out of scope) ─────────
FORBIDDEN_PKGS=(
  nano nano-default-editor vim-minimal vim-enhanced vim-default-editor emacs   # editors: neovim only
  chromium brave-browser brave-origin brave-keyring helium-bin                 # browsers: Firefox only
  alacritty kitty xterm konsole gnome-terminal                                 # terminals: foot only
  rofi wofi wmenu bemenu                                                       # launchers: kawa-panel's only
  tuigreet gtkgreet wlogout fastfetch neofetch                                 # replaced: kawa-greet, kawa-panel menus, own fetch
  swaylock                                                                     # the lock: gtklock only
  pavucontrol blueman                                                          # replaced: wiremix, bluetui (terminal windows)
  btop                                                                         # replaced: the desktop's btop (setup.sh, build_btop)
  abiword gnumeric sc-im                                                       # replaced: LibreOffice Writer and Calc
  polkit-gnome hyprpolkitagent network-manager-applet                          # one polkit agent, no tray NM
  dunst SwayNotificationCenter                                                 # notifications: mako only (swaync's package)
  power-profiles-daemon                                                        # power: tuned only (both would set the CPU)
  systemd-oomd-defaults                                                        # oomd's rules: under memory pressure it ends a whole cgroup —
                                                                               #   the session's holds every program you run (the kernel's OOM killer stays)
  gdm sddm lightdm lxdm                                                        # logins: greetd only
  snapd PackageKit gnome-software                                              # dnf only (the play world's Flatpaks are its own user's)
  dracut-config-rescue                                                         # no rescue image
  ffmpeg-free                                                                  # RPM Fusion ffmpeg only
  mesa-vulkan-drivers-freeworld                                                # Vulkan: Fedora's own (PKG_GPU_COMMON)
  avahi libdaemon f2fs-tools nilfs-utils udftools ntfs-3g-system-compression   # not a desktop's: PKG_REMOVE
  systemd-networkd passim ipset ipset-libs whois-nls mkpasswd wcurl memstrack rpm-plugin-audit
  polkit-pkla-compat python-unversioned-command python3-html2text libcap-ng-python3
  pkcs11-provider p11-kit-server fwupd-plugin-modem-manager
)
FORBIDDEN_amd=(mesa-va-drivers)                                                 # VA-API: the freeworld build only

# ── services ────────────────────────────────────────────────────────────────
SVC_SYSTEM=(greetd.service bluetooth.service snapper-timeline.timer snapper-cleanup.timer fstrim.timer)
SVC_SYSTEM_amd=(lactd.service)
# Timers that update, refresh or fetch by themselves: masked (setup.sh s_dnf), whether installed
# yet or not. All updates are one click in Super+U, once in three months (his rule, S47.B).
NO_AUTO_TIMERS=(dnf-automatic.timer dnf-automatic-download.timer dnf-automatic-install.timer dnf-automatic-notifyonly.timer
                dnf5-automatic.timer fwupd-refresh.timer podman-auto-update.timer flatpak-update.timer)
# Masked whether installed yet or not: avahi (mDNS, .local names) arrives with whatever the install
# brings (cups, nvme-stas …); nothing on this desktop uses it, and a running daemon is RAM and a
# listener on UDP 5353 for nothing. Masked, its "No NSS support for mDNS" warning never appears.
NO_MDNS_UNITS=(avahi-daemon.service avahi-daemon.socket)
SVC_USER_GLOBAL=(pipewire.socket pipewire-pulse.socket wireplumber.service)   # (Fedora's presets enable them; verify checks)

# ── vendor repositories ────────────────────────────────────────────────────
CLAUDE_REPO_BASEURL="https://downloads.claude.ai/claude-code/rpm/stable"
CLAUDE_KEY_URL="https://downloads.claude.ai/keys/claude-code.asc"
CLAUDE_KEY_FPR="31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE"
# RPM Fusion's signing keys, free and nonfree: one each since 2020, for every Fedora from 33 on
# (Fedora 45's release packages name the same for 45 to 47 and Rawhide). setup.sh checks the release packages it fetches against them before installing
RPMFUSION_FREE_FPR="E9A491A3DE247814E7E067EAE06F8ECDD651FF2E"
RPMFUSION_NONFREE_FPR="79BDB88F9BBF73910FD4095B6A2AF96194843C65"
# (grub-btrfs: zzahkaboom24's COPR builds 4.14 for Fedora 45 — kylegospo's stopped at 38)
COPRS=(ilyaz/LACT zzahkaboom24/grub-btrfs)
copr_pkgs() { case $1 in ilyaz/LACT) echo lact ;; zzahkaboom24/grub-btrfs) echo grub-btrfs ;; esac; }   # what each COPR brings

# waiting PART → what waits for a repository to catch up with this Fedora, one name per line
# (setup.sh records it; update and repair try again and clear it): "rpmfusion" — RPM Fusion's
# builds made for another version of the Fedora package they go with (the freeworld drivers,
# libheif-freeworld); "copr" — a COPR with no build for this release yet
waiting() { cat "${STATE_DIR:-/var/lib/fedokawaii}/pending-$1" 2>/dev/null || true; }
waiting_pkgs() {   # → every package left out for now: RPM Fusion's, and the waiting COPRs'
  local c
  waiting rpmfusion
  while IFS= read -r c; do [[ -n $c ]] && copr_pkgs "$c"; done < <(waiting copr)
  return 0
}

# manifest_all GPU → every package setup.sh installs on purpose, one per line
manifest_all() {
  local gpu_pkgs="PKG_GPU_$1[@]"
  printf '%s\n' "${PKG_BASE[@]}" "${PKG_RELEASE[@]}" "${PKG_MEDIA[@]}" \
    "${PKG_GPU_COMMON[@]}" "${!gpu_pkgs}" "${PKG_BUILD[@]}" "${PKG_SESSION[@]}" \
    "${PKG_DESKTOP[@]}" "${PKG_LOOK[@]}" "${PKG_APPS[@]}" "${PKG_VIRT[@]}"
  printf '%s\n' "${PKG_ASOBI[@]}"
  # libraries a release binary needed that Fedora stopped pulling in by itself (say
  # openssl3-libs, once Fedora 45 moved to OpenSSL 4): installed and recorded by lib/upstream.sh
  cat "${STATE_DIR:-/var/lib/fedokawaii}/upstream-libs" 2>/dev/null || true
  # what this machine's own hardware needs — its firmware, the CPU's microcode, the Wi-Fi's
  # plumbing (lib/hardware.sh): found and recorded by setup, update and repair
  cat "${STATE_DIR:-/var/lib/fedokawaii}/hardware-pkgs" 2>/dev/null || true
  return 0
}
