#!/usr/bin/env bash
# lib/upstream.sh — tools Fedora does not package, from their official GitHub releases.
# One table drives install (setup.sh), repair, update and the checks (verify.sh).
#
# Every one is PINNED: an exact release, and the SHA-256 of its file (measured 2026-10-15
# from the release itself). The desktop's configs are written for exactly these versions —
# yazi's theme and layout code, the fonts' pixel metrics every alignment is measured with —
# so an update never moves them: what was installed is what stays, file for file, and a
# download that differs by a single byte is refused. Downloads come straight from the
# release page (no GitHub API, so no rate limit to run into).

# shellcheck disable=SC2034  # UPSTREAM is iterated by setup.sh and verify.sh
#          name             repo                     tag        file in the release                                   sha-256                                                            binaries → ~/.local/bin
UPSTREAM=(
  "satty|gabm/Satty|v0.22.0|satty-x86_64-unknown-linux-gnu.tar.gz|eb7a028c4a5ce331c2f355add8e2b807a7d697fe4495f7e1965786a4f6bcd5b8|satty"
  # (ya, yazi's helper, from its release; yazi itself is built here with the desktop's patch: setup.sh, build_yazi)
  "yazi|sxyazi/yazi|v26.9.1|yazi-x86_64-unknown-linux-musl.zip|9b9c39decccf8cb0ff53a7d637d38f8a79d93bbd0099f4ea9c619ef6bb392f5d|ya"
  # (bluetui, Bluetooth pairing in a terminal, is built here with the desktop's patch: setup.sh, build_bluetui)
  # (0.66.3, 2026-11-07: fixes only — sha256 measured 2026-11-10, the same as the release asset digest from the GitHub API)
  "lazygit|jesseduffield/lazygit|v0.66.3|lazygit_0.66.3_linux_x86_64.tar.gz|0a23f429a95f0d09db298b3c291536d818de066aa5a85c255806f0490ff6656b|lazygit"
  # (Claude Code sessions side by side, each marked working, blocked or idle: "Agents" in the
  # launcher. Its release file is the binary itself, static — measured 2026-10-19, and the
  # same as the release's own distribution/latest.json)
  "herdr|herdrdev/herdr|v0.9.5|herdr-linux-x86_64|14d9e8bc8b4a9e0118d77c32266f76d461f09b40342eb23752960bd89f59929d|herdr"
)
# the release binaries an earlier version installed and this one no longer has: presenterm
# (slides are LibreOffice Impress's now) and spotify_player (Spotify's own app, built by lpf:
# setup.sh) — taken out of ~/.local/bin, with their records, by update and repair
UPSTREAM_RETIRED=(presenterm spotify_player)
# the terminal's face and every program's monospace — "Sumi Term" (docs/design-system.md §2):
# JetBrains Mono Nerd Font (his pick, S157.2, 16 Nov 2026): JetBrains Mono with the Nerd Font symbols, from the
# Nerd Fonts project's own release (github.com/ryanoasis/nerd-fonts v3.5.1, published 2026-08-21, read
# 17 Nov 2026 from its releases; SIL OFL 1.1), installed as it comes, called "Sumi Term" by fontconfig's
# alias (configs/setup/60-fedokawaii-pixel.conf). Japanese falls to Noto Sans CJK (lib/manifest.sh). From the
# release's own archive, checksum-pinned (GitHub's digest of it, the same), and each of its four files pinned
# too: a face in place is known by its bytes, nothing to remember.
TERM_FACE_URL=https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.tar.xz
TERM_FACE_SUM=04d5e8f903693f9dd13e16f867e994834e681eb3c72c0d337a770dcda09010cf
TERM_FACE_FILES=(
  "JetBrainsMonoNerdFont-Regular.ttf|1c680e8cde9fcf8b88a5605ce8d1fb94dd3fb15841f7ca7bf4c55664855e5611"
  "JetBrainsMonoNerdFont-Bold.ttf|e490660ad75e0b152c93b1604c2ea1a4ea675f1b8a3fe0d005b1998568f99f1f"
  "JetBrainsMonoNerdFont-Italic.ttf|71d5466cc3ab31bee38b4e2c5cc99c2b41a749c4973ed4579b814ec992b0738e"
  "JetBrainsMonoNerdFont-BoldItalic.ttf|19a2e3af8ccf99954941ea07e0a29df27574500f12016d86d6c4c059b825ffe1"
)
# the desktop's own face, Sumi UI (tools/build-fonts.py: the classic Japanese dot font
# Shinonome 14), is the repo's own file (configs/setup/fonts): installed for every account
# (/usr/local/share/fonts/fedokawaii), beside the terminal's — the login screen runs as its
# own system user. FACES_OLD: where the pixel font before them lay (Fusion Pixel)
FACES_DIR=/usr/local/share/fonts/fedokawaii
FACES_OLD=/usr/local/share/fonts/fusion-pixel
# Syncplay (watching together: kawa-together starts it) runs from its own source, held at the
# v1.7.6 tag's commit as the file dialog's is: Fedora's package would bring PySide6 and 27 Qt
# modules for a window the terminal way never opens. It is pure Python, so its syncplay/
# folder runs on Fedora's python3 and the libraries the manifest lists (Twisted with TLS,
# pyOpenSSL, certifi, pem) — Syncplay's own Makefile installs it the same way: the folder,
# and a starter that finds it. A newer Python (Fedora 45: 3.15) needs no new copy.
SYNCPLAY_REPO=https://github.com/Syncplay/syncplay.git
SYNCPLAY_TAG=v1.7.6
SYNCPLAY_COMMIT=993232ab095bb810593459bc705b3e6fc64ad161
SYNCPLAY_PYTHON=/usr/bin/python3
# Two fixes of ours to its mpv connection (a start refused now and then; a close that kept it
# open two minutes), applied to the clone before the copy is checked — its header says more
SYNCPLAY_PATCH=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/src/syncplay/syncplay.patch
# ble.sh, the Bash Line Editor (the shell's colours as you type, its suggestions and its
# completion menu: ~/.bashrc.d/fedokawaii.sh loads it), is built from its source at this
# commit (0.4.0-devel4+d81fd54, 2026-09-08). Not a release file: its tagged releases
# (v0.3.4, v0.4.0-devel3, both 2023) know nothing of bash 5.3, which Fedora ships since 43,
# and its nightly file is replaced in place, so no checksum of it could stay pinned. A
# commit fetched by its hash is the pin: git checks every file against it, and the contrib/
# part (a submodule) comes at the commit this one names. Its own build (make install: bash
# and gawk, no compiler) puts it in ~/.local/share/blesh, yours.
# LocalSend — files between this computer and a phone or another computer on the same
# network (Wi-Fi or cable): no account, no cloud. Its Linux release is a folder (the app, its
# libraries, its data), kept whole in ~/.local/share/localsend; ~/.local/bin/localsend points
# into it. Its ports (tcp: the files · udp: devices finding each other) are open in the
# firewall (configs/setup/net-allow.list). 1.18.2 (fixes: 1.17 and older devices found again, a peer's
# redirect never followed, its server restarted when it stops) — measured 2026-10-21, the same
# files and libraries as 1.18.0's
LOCALSEND_TAG=v1.18.2
LOCALSEND_ASSET=LocalSend-1.18.2-linux-x86-64.tar.gz
LOCALSEND_SHA256=287690a9a8eb6da9c83cc97b3e3030ac67daf32a7331fcf307d0939300658d16
# Stoat — the chat that replaces Discord (stoat.chat; its desktop app: github.com/stoatchat/for-desktop).
# No Fedora package, and Flatpak is Asobi's alone: its Linux release is an Electron folder,
# kept whole in ~/.local/share/stoat; ~/.local/bin/stoat points into it.
# 1.5.4 — file and SHA-256 measured 2026-11-07 (downloaded; the release's own digest agrees)
STOAT_TAG=v1.5.4
STOAT_ASSET=Stoat-linux-x64-1.5.4.zip
STOAT_SHA256=28a08289fd396568f69af47d77c26a538419258baa80fc037756694659b2f71a
# umu-launcher (S193): runs a Windows game from a prefix with a Proton of its own. Fedora 45 has no package;
# upstream's zipapp, 1.4.4 (tag of 25 Jul 2026), SHA-256 measured 21 Nov 2026 from the release file
# https://github.com/Open-Wine-Components/umu-launcher/releases/tag/1.4.4
UMU_TAG=1.4.4
UMU_ASSET=umu-launcher-1.4.4-zipapp.tar
UMU_SHA256=eb590691841f7fad3fc3ad8fd5db4ccb87849fe7948e62b28ece7a4ee48cc851
BLESH_REPO=https://github.com/akinomyoga/ble.sh.git
BLESH_COMMIT=d81fd54feb0d996fdff20dca27eaf0201f7015cc

up_state_dir() { echo "$TARGET_HOME/.local/share/fedokawaii/upstream"; }
up_tag()       { as_user cat -- "$(up_state_dir)/$1" 2>/dev/null | head -c 200 || true; }   # (yours: read as you)

record_tag() {   # (every write into the home is the user's own: user_put)
  as_user mkdir -p "$(up_state_dir)"
  printf '%s\n' "$2" | user_put 0644 "$(up_state_dir)/$1"
}

# The installer stick brings every release file below (tools/build-iso.sh fetches each by its
# pinned SHA-256; iso/screens/post.sh puts them here, each named by that sum): an install from it
# reaches no GitHub, and neither does a repair or an update while the pins stay the same. (Super+U's
# update takes no newer release of these: a pin is a version measured with the desktop, and a newer
# one comes with the next toolkit — a pin the stick never brought is the one file fetched again.)
pinned_dir() { echo "${STATE_DIR:-/var/lib/fedokawaii}/pinned"; }
up_url() { echo "https://github.com/$1/releases/download/$2/$3"; }   # up_url REPO TAG FILE
# pinned_files — "URL SHA256", one a line: every file fetch_pinned takes (tools/build-iso.sh reads it)
pinned_files() {
  local e name repo tag asset sum bins
  for e in "${UPSTREAM[@]}"; do
    IFS='|' read -r name repo tag asset sum bins <<<"$e"
    echo "$(up_url "$repo" "$tag" "$asset") $sum"
  done
  echo "$TERM_FACE_URL $TERM_FACE_SUM"
  echo "$(up_url localsend/localsend "$LOCALSEND_TAG" "$LOCALSEND_ASSET") $LOCALSEND_SHA256"
  echo "$(up_url stoatchat/for-desktop "$STOAT_TAG" "$STOAT_ASSET") $STOAT_SHA256"
  echo "$(up_url Open-Wine-Components/umu-launcher "$UMU_TAG" "$UMU_ASSET") $UMU_SHA256"
}

# The git sources setup builds from GitHub come on the stick as well: one git bundle each (its pinned
# ref and the history behind it; a shallow copy cannot be bundled), in pinned_dir's -git twin. No sum
# pins a bundle: the commit does — every one is checked out by its 40-character hash or a tag that
# must resolve to it, and git checks every object it reads from the bundle against that hash.
TFC_REPO=https://github.com/hunkyburrito/xdg-desktop-portal-termfilechooser.git
MAKO_REPO=https://github.com/emersion/mako.git
YAZI_REPO=https://github.com/sxyazi/yazi.git
BLUETUI_REPO=https://github.com/pythops/bluetui.git
# yazi's crates, crates.io's and its ratatui fork's on GitHub: one tar.zst of `cargo vendor --locked
# --versioned-dirs` at YAZI_COMMIT and its .cargo/config.toml (tools/build-iso.sh makes it, the same
# bytes each time, and refuses any other sum), in pinned_dir by this sum; a new YAZI_COMMIT, a new sum
YAZI_CRATES_SHA256=436f47e690c4c486dbbe673437023bceff7c690553fcd092d0e0d07000e7c904
# bluetui's crates, the same way (its own: one tar.zst of `cargo vendor --locked --versioned-dirs` at BLUETUI_COMMIT)
BLUETUI_CRATES_SHA256=7eb8a4290ca10e8baee9ebbb30905c11f2612d18c673cb6186a143cc181034d4
BLESH_CONTRIB_REPO=https://github.com/akinomyoga/blesh-contrib.git
# pinned_repos — "NAME URL REF", one a line: every bundle pinned_git reads (tools/build-iso.sh makes
# each: a tag, or the commit for ble.sh, whose contrib/ submodule comes at the commit ble.sh names)
pinned_repos() {
  echo "syncplay $SYNCPLAY_REPO refs/tags/$SYNCPLAY_TAG"
  echo "termfilechooser $TFC_REPO refs/tags/$TFC_TAG"
  echo "mako $MAKO_REPO refs/tags/$MAKO_TAG"
  echo "yazi $YAZI_REPO refs/tags/$YAZI_TAG"
  echo "bluetui $BLUETUI_REPO refs/tags/$BLUETUI_TAG"
  echo "blesh $BLESH_REPO $BLESH_COMMIT"
  echo "blesh-contrib $BLESH_CONTRIB_REPO $BLESH_COMMIT:contrib@blesh"
  nvim_pins | while IFS=" " read -r name url commit branch; do echo "nvim-$name $url $commit"; done
}
# nvim_pins — "NAME URL COMMIT BRANCH", one a line: lazy.nvim and every plugin of the desktop's own
# lazy-lock.json at its locked commit (the repository from the plugin's spec in lua/plugins/, which
# names it "owner/NAME"; lazy.nvim's own is folke's). On the stick as bundles nvim-NAME: setup puts
# each in neovim's lazy/ folder before lazy.nvim starts, so neither its first start nor
# `Lazy! restore` reaches GitHub (a commit the stick's bundle has is never fetched)
nvim_pins() {
  local nv name commit branch slug
  nv="$(cd "${BASH_SOURCE[0]%/*}/.." && pwd)/configs/home/.config/nvim"
  while IFS=" " read -r name branch commit; do
    if [[ $name == lazy.nvim ]]; then slug=folke/lazy.nvim
    else slug=$(grep -rhoE "\"[A-Za-z0-9_.-]+/${name//./\\.}\"" "$nv/lua/plugins" | sed -n '1s/"//gp'); fi
    echo "$name https://github.com/$slug.git $commit $branch"
  done < <(sed -n 's/^ *"\([^"]*\)": *{ *"branch": *"\([^"]*\)", *"commit": *"\([0-9a-f]\{40\}\)".*/\1 \2 \3/p' "$nv/lazy-lock.json")
}
# NVIM_GH_TOOLS — Mason's tools that come from GitHub's releases: tools/build-iso.sh installs them
# (and treesitter's parsers, config/prefetch.lua) in a scratch home and puts mason/ and site/ on the
# stick as nvim-tools.tar.zst, the build's home in their files written @HOME@; setup unpacks it
# (nvim_tools_unpack). basedpyright and debugpy are PyPI's: their venvs are made at install, on the
# new system's own python3 (a venv names its Python's version and its home's path)
NVIM_GH_TOOLS="codelldb lua-language-server ruff taplo"
# NVIM_TOOLS_SHA256 — that nvim-tools.tar.zst's sum: Mason's are the day's builds, so one is kept
# (tools/build-iso.sh's cache) and every ISO carries the same bytes (S42); this one is s66c2 run 9's
NVIM_TOOLS_SHA256=96a054507272850d849a7b5bb28814b790a1caa1fb9ae5f06294b56c7a31c4b0
# pinned_git NAME URL → GIT_FROM: the stick's bundle of NAME, or else URL; GIT_DEPTH: --depth 1
# for GitHub, nothing for a bundle (it has no shallow form)
pinned_git() {
  GIT_FROM="$(pinned_dir)-git/$1.bundle" GIT_DEPTH=()
  [[ -f $GIT_FROM ]] || GIT_FROM=$2 GIT_DEPTH=(--depth 1)
}

# pinned_all_here — the stick brought every pinned file and every bundle: setup needs no GitHub
# (check.sh asks before it calls GitHub's hosts a reason to stop)
pinned_all_here() {
  local url sum name rest
  while IFS=" " read -r url sum; do [[ -f $(pinned_dir)/$sum ]] || return 1; done < <(pinned_files)
  while IFS=" " read -r name rest; do [[ -f $(pinned_dir)-git/$name.bundle ]] || return 1; done < <(pinned_repos)
  [[ -f $(pinned_dir)/$YAZI_CRATES_SHA256 ]] || return 1   # (its ratatui comes from GitHub too)
  [[ -f $(pinned_dir)/$BLUETUI_CRATES_SHA256 ]] || return 1
  [[ -f $(pinned_dir)/nvim-tools.tar.zst ]]   # (Mason's GitHub tools and treesitter's parsers)
}

# fetch_pinned URL SHA256 [NAME] → the stick's copy (pinned_dir) or else downloaded, checked,
# unpacked into a fresh dir; sets REL_DIR. A release file that is no archive (herdr's is the
# binary itself) is put there as NAME. Returns 1 (nothing installed) when the download fails or
# its checksum is not the pinned one.
fetch_pinned() {
  local url=$1 want=$2 file copy
  REL_DIR=$(mktemp -d "$KAWA_TMP/rel.XXXXXX"); file="$REL_DIR/${url##*/}"
  copy=$(pinned_dir)/$want
  if [[ -f $copy ]]; then
    cp -- "$copy" "$file" || { log "could not read ${copy}"; return 1; }
  else
    retry 3 10 "${CURL[@]}" -o "$file" "$url" || { log "download failed: $url"; return 1; }
  fi
  [[ $(sha256sum "$file" | cut -d' ' -f1) == "$want" ]] \
    || { log "${file##*/}: its SHA-256 is not the pinned one — refused"; return 1; }
  log "verified: ${file##*/}"
  mkdir -p "$REL_DIR/x"
  case $file in
    *.zip)    7z x -y -bso0 -bsp0 -o"$REL_DIR/x" "$file" ;;
    *.tar.gz) tar -xzf "$file" -C "$REL_DIR/x" --no-same-owner ;;
    *.tar.xz) tar -xJf "$file" -C "$REL_DIR/x" --no-same-owner ;;
    *)        cp -- "$file" "$REL_DIR/x/${3:-${file##*/}}" ;;
  esac
}

# libs_for FILE — every shared library FILE needs is present; one Fedora no longer pulls in
# by itself (libssl.so.3 once Fedora 45 moved to OpenSSL 4, say) is installed by its soname,
# whichever package provides it now. Returns 1 when one still cannot be found. (ldd runs as
# you: it must never run as root on a file you could have shaped — your tools, or dwl, built
# from your folder. Only a fresh download in root's own private folder, already checked
# against its pinned SHA-256, is looked at by root, which alone can read it there.)
# What gets installed is chosen only by files root can vouch for: that fresh download, or
# root's copy of Fedora's own wlroots. A file in your home is only checked — whatever it
# names never decides what root installs (the tool is fetched again instead).
missing_libs() {   # (a file ldd cannot read, or a static one, needs nothing it can name)
  { if [[ -n ${KAWA_TMP:-} && $1 == "$KAWA_TMP"/* ]]; then ldd "$1"; else as_user ldd "$1"; fi || true; } 2>/dev/null \
    | awk '/=> not found/ { print $1 }' | sort -u
}
libs_for() {
  local miss
  case $1 in
    "${KAWA_TMP:-//}"/* | "$(wlr_home)"/lib/*) ;;
    *) miss=$(missing_libs "$1")
       [[ -z $miss ]] || { log "${1##*/} is missing: $(tr '\n' ' ' <<<"$miss")"; return 1; }
       return 0 ;;
  esac
  # (a soname and nothing else: lib….so with its version, one per line)
  miss=$(missing_libs "$1" | grep -E '^lib[A-Za-z0-9._+-]+\.so(\.[0-9]+)*$' | sed 's/$/()(64bit)/') || true
  [[ -z $miss ]] && return 0
  log "${1##*/} needs $(tr '\n' ' ' <<<"$miss")— installing what provides it"
  # shellcheck disable=SC2086  # one soname per word
  dnf -y -q install $miss >>"$LOG_FILE" 2>&1 || true
  # the packages that gave them belong to the desktop from now on: the manifest lists them
  # (lib/manifest.sh, manifest_all), so verify never takes them for something you added
  # shellcheck disable=SC2086  # (the missing names split into words on purpose: one rpm argument each)
  { cat "$STATE_DIR/upstream-libs" 2>/dev/null; rpm -q --qf '%{name}\n' --whatprovides $miss 2>/dev/null | grep -v ' '; } \
    | sort -u | grep . | write_file "$STATE_DIR/upstream-libs" 0644 || true
  miss=$(missing_libs "$1")
  [[ -z $miss ]] || { log "${1##*/} is still missing: $(tr '\n' ' ' <<<"$miss")"; return 1; }
}

# install_upstream_bin "name|repo|tag|file|sha256|bin1 bin2" — a no-op when that tag is in
# place and runs. Returns 1, having changed nothing, when it cannot be installed.
install_upstream_bin() {
  local name repo tag asset sum bins b have=1 list src
  IFS='|' read -r name repo tag asset sum bins <<<"$1"
  IFS=' ' read -r -a list <<<"$bins"
  for b in "${list[@]}"; do [[ -x $TARGET_HOME/.local/bin/$b ]] || have=0; done
  if ((have)) && [[ $(up_tag "$name") == "$tag" ]]; then
    # it still finds every library? Else fetched again: the checked copy says what it needs
    for b in "${list[@]}"; do [[ -z $(missing_libs "$TARGET_HOME/.local/bin/$b") ]] || have=0; done
    if ((have)); then log "$name $tag — in place"; return 0; fi
    log "$name $tag lacks a library — fetching it again"
  fi
  fetch_pinned "$(up_url "$repo" "$tag" "$asset")" "$sum" "${list[0]}" || return 1
  for b in "${list[@]}"; do
    src=$(find "$REL_DIR/x" -type f -name "$b" -print -quit)
    [[ -n $src ]] || { log "$b not found inside the $name $tag archive"; return 1; }
    libs_for "$src" || return 1
  done
  as_user mkdir -p "$TARGET_HOME/.local/bin"
  # (each write checked, the tag recorded only after all of them: repair calls this where
  # errexit is off)
  for b in "${list[@]}"; do
    user_put 0755 "$TARGET_HOME/.local/bin/$b" <"$(find "$REL_DIR/x" -type f -name "$b" -print -quit)" \
      || { log "could not write ~/.local/bin/$b (is the disk full?)"; return 1; }
  done
  record_tag "$name" "$tag"; rm -rf "$REL_DIR"
  ok "$name $tag → ~/.local/bin ($(IFS=' '; echo "${list[*]}"))"
}

localsend_dir() { echo "$TARGET_HOME/.local/share/localsend"; }
install_localsend() {   # the pinned release, whole, into ~/.local/share/localsend (yours)
  local dir; dir=$(localsend_dir)
  if [[ $(up_tag localsend) == "$LOCALSEND_TAG" && -x $dir/localsend_app && -L $TARGET_HOME/.local/bin/localsend ]] \
     && [[ -z $(missing_libs "$dir/localsend_app") ]]; then
    log "LocalSend $LOCALSEND_TAG — in place"; return 0
  fi
  fetch_pinned "$(up_url localsend/localsend "$LOCALSEND_TAG" "$LOCALSEND_ASSET")" "$LOCALSEND_SHA256" || return 1
  [[ -f $REL_DIR/x/localsend_app ]] || { log "localsend_app not found inside the LocalSend $LOCALSEND_TAG archive"; return 1; }
  libs_for "$REL_DIR/x/localsend_app" || return 1      # (its tray: libayatana-appindicator)
  # the new folder made beside the old one, then put in its place: never half of each
  as_user rm -rf -- "$dir.new" && as_user mkdir -p -- "$dir.new" || return 1
  (cd "$REL_DIR/x" && tar -cf - .) | as_user tar -xf - -C "$dir.new" --no-same-owner \
    || { as_user rm -rf -- "$dir.new"; log "could not write ${dir/#$TARGET_HOME/\~} (is the disk full?)"; return 1; }
  as_user rm -rf -- "$dir" && as_user mv -T -- "$dir.new" "$dir" || return 1
  as_user mkdir -p "$TARGET_HOME/.local/bin"
  as_user ln -sfn ../share/localsend/localsend_app "$TARGET_HOME/.local/bin/localsend" || return 1
  record_tag localsend "$LOCALSEND_TAG"; rm -rf "$REL_DIR"
  ok "LocalSend $LOCALSEND_TAG → ~/.local/share/localsend (localsend)"
}
localsend_current() { [[ $(up_tag localsend) == "$LOCALSEND_TAG" && -x $(localsend_dir)/localsend_app ]]; }

stoat_dir() { echo "$TARGET_HOME/.local/share/stoat"; }
install_stoat() {   # the pinned release, whole, into ~/.local/share/stoat (yours)
  local dir bin=stoat-desktop src; dir=$(stoat_dir)
  if [[ $(up_tag stoat) == "$STOAT_TAG" && -x $dir/$bin && -L $TARGET_HOME/.local/bin/stoat ]] \
     && [[ -z $(missing_libs "$dir/$bin") ]]; then
    log "Stoat $STOAT_TAG — in place"; return 0
  fi
  fetch_pinned "$(up_url stoatchat/for-desktop "$STOAT_TAG" "$STOAT_ASSET")" "$STOAT_SHA256" || return 1
  src=$(find "$REL_DIR/x" -type f -name "$bin" -print -quit)
  [[ -n $src ]] || { log "$bin not found inside the Stoat $STOAT_TAG archive"; return 1; }
  libs_for "$src" || return 1
  as_user rm -rf -- "$dir.new" && as_user mkdir -p -- "$dir.new" || return 1
  (cd "${src%/*}" && tar -cf - .) | as_user tar -xf - -C "$dir.new" --no-same-owner \
    || { as_user rm -rf -- "$dir.new"; log "could not write ${dir/#$TARGET_HOME/\~} (is the disk full?)"; return 1; }
  as_user chmod 0755 "$dir.new/$bin" || { as_user rm -rf -- "$dir.new"; return 1; }
  as_user rm -rf -- "$dir" && as_user mv -T -- "$dir.new" "$dir" || return 1
  as_user mkdir -p "$TARGET_HOME/.local/bin"
  as_user ln -sfn "../share/stoat/$bin" "$TARGET_HOME/.local/bin/stoat" || return 1
  record_tag stoat "$STOAT_TAG"; rm -rf "$REL_DIR"
  ok "Stoat $STOAT_TAG → ~/.local/share/stoat (stoat)"
}
umu_dir() { echo "$TARGET_HOME/.local/share/umu"; }
install_umu() {   # the pinned zipapp → ~/.local/share/umu/umu-run (yours; the runtime umu itself keeps there stays)
  local dir; dir=$(umu_dir)
  if [[ $(up_tag umu) == "$UMU_TAG" && -x $dir/umu-run ]]; then log "umu $UMU_TAG — in place"; return 0; fi
  fetch_pinned "$(up_url Open-Wine-Components/umu-launcher "$UMU_TAG" "$UMU_ASSET")" "$UMU_SHA256" || return 1
  as_user mkdir -p -- "$dir" || return 1
  tar -xf "$REL_DIR/$UMU_ASSET" -C "$REL_DIR/x" --no-same-owner 2>/dev/null || { log "umu archive unreadable"; return 1; }
  [[ -f $REL_DIR/x/umu/umu-run ]] || { log "umu-run not found inside the umu $UMU_TAG archive"; return 1; }
  user_put 0755 "$dir/umu-run" <"$REL_DIR/x/umu/umu-run" || return 1   # (root reads its private copy, you write)
  record_tag umu "$UMU_TAG"; rm -rf "$REL_DIR"
  ok "umu $UMU_TAG → ~/.local/share/umu (umu-run)"
}
# GE-Proton (S195): the newest release, added beside the ones there — never replacing or removing one (a game
# may be set to it). Not pinned: it is what the owner updates for; the release's own .sha512sum checks it.
GE_REPO=GloriousEggroll/proton-ge-custom
ge_dir() { echo "$TARGET_HOME/.local/share/Steam/compatibilitytools.d"; }
install_ge_proton() {
  local tag url dir tmp asset
  tag=$("${CURL[@]}" -o /dev/null -w '%{url_effective}' -I -L "https://github.com/$GE_REPO/releases/latest" 2>/dev/null) || tag=
  tag=${tag##*/}; [[ $tag == GE-Proton* ]] || { log "the newest GE-Proton could not be read"; return 1; }
  dir=$(ge_dir)
  if [[ -x $dir/$tag/proton ]]; then log "$tag — in place"; return 0; fi
  # the assets are named TAG-x86_64.tar.gz / .sha512sum (api.github.com/repos/$GE_REPO/releases/latest, read 2026-11-21)
  tmp=$(mktemp -d "$KAWA_TMP/ge.XXXXXX"); url=https://github.com/$GE_REPO/releases/download/$tag; asset=$tag-x86_64
  retry 3 10 "${CURL[@]}" -o "$tmp/$asset.tar.gz" "$url/$asset.tar.gz" && "${CURL[@]}" -o "$tmp/$asset.sha512sum" "$url/$asset.sha512sum" \
    || { rm -rf "$tmp"; log "download failed: $url"; return 1; }
  (cd "$tmp" && sha512sum -c --status "$asset.sha512sum") || { rm -rf "$tmp"; log "$tag: its SHA-512 is not the release's — refused"; return 1; }
  as_user mkdir -p -- "$dir" || return 1
  as_user tar -xzf - -C "$dir" --no-same-owner <"$tmp/$asset.tar.gz" || { rm -rf "$tmp"; log "could not write ${dir/#$TARGET_HOME/\~}"; return 1; }
  rm -rf "$tmp"; ok "$tag → ~/.local/share/Steam/compatibilitytools.d"
}
# umu's own runtime (steamrt4) is fetched by umu on its first launch (VM run 21 Nov: "Downloading steamrt4"), so
# the update does that first launch, once, with a throw-away prefix; asobi's launches then find it in place (S195).
install_umu_runtime() {
  local dir newest p; dir=$(umu_dir)
  compgen -G "$dir/steamrt4/steamrt4_platform_*" >/dev/null && { log "umu runtime — in place"; return 0; }
  p=$(printf '%s\n' "$(ge_dir)"/GE-Proton*/ | sort -V | tail -n1); p=${p%/}
  [[ -x $p/proton ]] || { log "umu runtime: no GE-Proton to fetch it with"; return 1; }
  newest=$(as_user mktemp -d) || return 1
  as_user env WINEPREFIX="$newest/prefix" PROTONPATH="$p" GAMEID=umu-default "$dir/umu-run" "" >/dev/null 2>&1
  as_user rm -rf -- "$newest"
  compgen -G "$dir/steamrt4/steamrt4_platform_*" >/dev/null || { log "umu runtime could not be fetched"; return 1; }
  ok "umu runtime (steamrt4) → ~/.local/share/umu"
}
stoat_current() { [[ $(up_tag stoat) == "$STOAT_TAG" && -x $(stoat_dir)/stoat-desktop ]]; }

retire_upstream() {   # UPSTREAM_RETIRED out: each binary (only one its record says we put there) and its record
  local n
  for n in "${UPSTREAM_RETIRED[@]}"; do
    [[ -n $(up_tag "$n") ]] || continue
    as_user rm -f -- "$TARGET_HOME/.local/bin/$n" "$(up_state_dir)/$n" || return 1
    log "$n — no longer part of the desktop: taken out of ~/.local/bin"
  done
  # FireAlpaca (Sketch, out at the owner's word, 2026-11-06): the program's whole folder and its skin
  [[ -n $(up_tag firealpaca) ]] || return 0
  as_user rm -rf -- "$TARGET_HOME/.local/share/fedokawaii/firealpaca" || return 1
  as_user rm -f -- "$TARGET_HOME/.local/lib/fedokawaii/kawa-firealpaca.so" "$(up_state_dir)/firealpaca" || return 1
  log "FireAlpaca — no longer part of the desktop: its folder and its skin taken out"
}

install_term_face() {   # JetBrains Mono Nerd Font → FACES_DIR, its four files as pinned; the face before it gone
  local e f sum src ok=1 ch=0
  for e in "${TERM_FACE_FILES[@]}"; do
    IFS='|' read -r f sum <<<"$e"
    [[ -f $FACES_DIR/$f && $(sha256sum "$FACES_DIR/$f" | cut -d' ' -f1) == "$sum" ]] || ok=0
  done
  if ((ok == 0)); then
    install -d -m 0755 "$FACES_DIR" || { log "could not make $FACES_DIR"; return 1; }
    fetch_pinned "$TERM_FACE_URL" "$TERM_FACE_SUM" || return 1
    for e in "${TERM_FACE_FILES[@]}"; do
      IFS='|' read -r f sum <<<"$e"
      src=$(find "$REL_DIR/x" -type f -name "$f" -print -quit)
      if [[ -z $src || $(sha256sum "$src" | cut -d' ' -f1) != "$sum" ]]; then
        log "$f: not in the archive as pinned — refused"; rm -rf "$REL_DIR"; return 1
      fi
      install -m 0644 "$src" "$FACES_DIR/$f" \
        || { log "could not write $FACES_DIR/$f (is the disk full?)"; rm -rf "$REL_DIR"; return 1; }
    done
    rm -rf "$REL_DIR"; ch=1
  fi
  # the face before it (UDEV Gothic NF, until 17 Nov 2026): one coding face, never two
  for f in "$FACES_DIR"/UDEVGothicNF-*.ttf; do [[ -e $f ]] && { rm -f -- "$f"; ch=1; }; done
  # an older Nerd Font still (JetBrains Mono, in the home)
  if [[ -e $TARGET_HOME/.local/share/fonts/JetBrainsMonoNerd ]]; then
    as_user rm -rf "$TARGET_HOME/.local/share/fonts/JetBrainsMonoNerd"; ch=1
  fi
  as_user rm -f "$(up_state_dir)/nerd-JetBrainsMono"
  if ((ch)); then touch "$FACES_DIR"; fc-cache -f >/dev/null; as_user fc-cache -f >/dev/null; session_fonts_reload; fi
  ok "JetBrains Mono Nerd Font v3.5.1 (the terminal's face: Sumi Term)"
}

install_faces() {   # configs/setup/fonts → FACES_DIR (only what changed), the faces before them gone
  local f ch=0
  install -d -m 0755 "$FACES_DIR" || { log "could not make $FACES_DIR"; return 1; }
  for f in SumiUI.ttf LICENSE; do
    cmp -s "$REPO_DIR/configs/setup/fonts/$f" "$FACES_DIR/$f" && continue
    install -m 0644 "$REPO_DIR/configs/setup/fonts/$f" "$FACES_DIR/" \
      || { log "could not write $FACES_DIR/$f (is the disk full?)"; return 1; }
    ch=1
  done
  if [[ -d $FACES_OLD ]]; then rm -rf "$FACES_OLD"; ch=1; fi
  # Sumi Term's own file from before (Kappa 20: the terminal's face is JetBrainsMono Nerd Font now)
  if [[ -e $FACES_DIR/SumiTerm.ttf ]]; then rm -f "$FACES_DIR/SumiTerm.ttf"; ch=1; fi
  # the pixel fonts before them in the home (Fusion Pixel's era and the one before it): never
  # a second dot font beside the faces — Pango's fallback would take one for a letter
  for f in PixelMplus DepartureMonoNerd FusionPixel; do
    [[ -e $TARGET_HOME/.local/share/fonts/$f ]] && { as_user rm -rf "$TARGET_HOME/.local/share/fonts/$f"; ch=1; }
  done
  as_user rm -f "$(up_state_dir)/nerd-DepartureMono"
  # the folder touched first: a face rewritten in place leaves its mtime as it was, and
  # fontconfig would go on serving the cache it made of the old one
  if ((ch)); then touch "$FACES_DIR"; fc-cache -f >/dev/null; as_user fc-cache -f >/dev/null; session_fonts_reload; fi
  ok "Sumi UI (the desktop's face: Shinonome 14)"
}

# swap_in NEW DIR NAME — the folder NEW (built, and found to work) in DIR's place, the old one
# kept aside until it is: a move that fails puts the old one back (returns 1, said)
swap_in() {
  local new=$1 d=$2
  as_user mkdir -p "$(dirname "$d")"
  as_user rm -rf "$d.old"; if [[ -d $d ]]; then as_user mv -T "$d" "$d.old"; fi
  if ! as_user mv -T "$new" "$d"; then
    [[ -d $d.old ]] && as_user mv -T "$d.old" "$d"
    log "could not put $3 in $d"; return 1
  fi
  as_user rm -rf "$d.old"
}

# ── Syncplay ──────────────────────────────────────────────────────────────────
# (kawa-together reads Syncplay's public servers and its port from this folder: keep the two
# in step)
syncplay_dir() { echo "$TARGET_HOME/.local/share/fedokawaii/syncplay"; }

# syncplay_starter NAME MODULE DIR [ARG…] — the small script ~/.local/bin/NAME: Syncplay's
# MODULE from DIR, run by Fedora's python3, isolated (-I: nothing of yours on its path) and
# unbuffered (-u: its lines reach a pipe or a log as they happen, as they reach a terminal)
syncplay_starter() {
  local name=$1 module=$2 dir=$3; shift 3
  printf '#!/bin/sh\n# %s — Syncplay %s without its window, from its folder; lib/upstream.sh writes it\n' "$name" "$SYNCPLAY_TAG"
  printf '# (setup, update and repair keep it)\npy=%q dir=%q\n' "$SYNCPLAY_PYTHON" "$dir"
  printf 'exec "$py" -I -u -c '"'"'import sys; sys.argv[0] = "%s"; sys.path.insert(0, sys.argv.pop(1)); from syncplay.%s import main; main()'"'"' "$dir"%s "$@"\n' \
    "$name" "$module" "${*:+ $*}"
}

# syncplay_runs [DIR] — that folder loads with Fedora's python3: the client and server and,
# for the secure connection, Twisted's TLS, certifi and pem (a missing one would turn TLS off
# without a word); its version is the pinned one
syncplay_runs() {
  as_user "$SYNCPLAY_PYTHON" -I -c 'import sys; sys.path.insert(0, sys.argv[1])
import syncplay, syncplay.client, syncplay.server, certifi, pem
from twisted.internet.ssl import optionsForClientTLS
sys.exit(syncplay.version != sys.argv[2])' "${1:-$(syncplay_dir)}" "${SYNCPLAY_TAG#v}" >/dev/null 2>&1
}
# syncplay_starters [--check] — the two starters as this toolkit writes them (written again
# when they differ: a newer toolkit's, or one gone); --check only says whether they do
syncplay_starters() {
  local e name module want f
  for e in "syncplay ep_client --no-gui" "syncplay-server ep_server"; do
    IFS=' ' read -r name module want <<<"$e"
    want=$(syncplay_starter "$name" "$module" "$(syncplay_dir)" ${want:+"$want"}); f=$TARGET_HOME/.local/bin/$name
    [[ -x $f && $(as_user cat -- "$f" 2>/dev/null) == "$want" ]] && continue
    [[ ${1:-} == --check ]] && return 1
    as_user mkdir -p "$TARGET_HOME/.local/bin"
    printf '%s\n' "$want" | user_put 0755 "$f" || return 1
  done
}
# syncplay_pin — what the record holds: the pinned commit, and which patch of ours it carries
# (a changed patch is a new pin: update puts in a copy with it)
syncplay_pin() {
  local s; s=$(sha256sum <"$SYNCPLAY_PATCH" 2>/dev/null) || s=missing
  printf '%s+%.12s\n' "$SYNCPLAY_COMMIT" "$s"
}
syncplay_current() {
  [[ $(up_tag syncplay) == "$(syncplay_pin)" ]] && syncplay_starters --check && syncplay_runs
}

# install_syncplay — a no-op when the pinned commit is in place, with our patch, and loads.
# Else its tag is fetched (as you, into a folder of yours that goes again), must be the pinned
# commit, takes the patch, and the new folder must load before it replaces the old one; then
# the two starters. Returns 1, having changed nothing, when any of that fails.
install_syncplay() {
  local d src from
  d=$(syncplay_dir)
  if [[ $(up_tag syncplay) == "$(syncplay_pin)" ]] && syncplay_runs; then
    syncplay_starters || return 1
    log "Syncplay $SYNCPLAY_TAG — in place"; return 0
  fi
  src=$(as_user mktemp -d) || return 1
  pinned_git syncplay "$SYNCPLAY_REPO"; from=$GIT_FROM   # (the stick's bundle, or GitHub)
  if ! retry 3 10 as_user git "${GIT_NET[@]}" -c advice.detachedHead=false clone --quiet "${GIT_DEPTH[@]}" --branch "$SYNCPLAY_TAG" "$from" "$src/s"; then
    log "could not fetch Syncplay $SYNCPLAY_TAG ($from)"; as_user rm -rf "$src"; return 1
  fi
  if [[ $(as_user git -C "$src/s" rev-parse "$SYNCPLAY_TAG^{commit}") != "$SYNCPLAY_COMMIT" ]]; then
    log "Syncplay's tag $SYNCPLAY_TAG is not the pinned commit $SYNCPLAY_COMMIT — refused"; as_user rm -rf "$src"; return 1
  fi
  if ! as_user git -C "$src/s" apply - <"$SYNCPLAY_PATCH"; then
    log "src/syncplay/syncplay.patch does not apply to Syncplay $SYNCPLAY_TAG — refused"; as_user rm -rf "$src"; return 1
  fi
  as_user mkdir -p "$src/new" && as_user cp -R "$src/s/syncplay" "$src/new/" || { as_user rm -rf "$src"; return 1; }
  if ! syncplay_runs "$src/new"; then
    log "Syncplay $SYNCPLAY_TAG does not load with $SYNCPLAY_PYTHON — are the manifest's python3-twisted+tls, python3-certifi and python3-pem installed?"
    as_user rm -rf "$src"; return 1
  fi
  swap_in "$src/new" "$d" Syncplay || { as_user rm -rf "$src"; return 1; }
  as_user rm -rf "$src"
  syncplay_starters || return 1
  record_tag syncplay "$(syncplay_pin)"
  syncplay_current || { log "Syncplay $SYNCPLAY_TAG was put in place but does not start"; return 1; }
  ok "Syncplay $SYNCPLAY_TAG (no window) → ~/.local/bin (syncplay, syncplay-server)"
}

# ── ble.sh ────────────────────────────────────────────────────────────────────
blesh_dir() { echo "$TARGET_HOME/.local/share/blesh"; }
# blesh_runs [DIR] — that copy loads and is the pinned commit (its version names it)
blesh_runs() {
  [[ $(as_user bash "${1:-$(blesh_dir)}/ble.sh" --version 2>/dev/null) == *"+${BLESH_COMMIT:0:7}" ]]
}
blesh_current() { [[ $(up_tag blesh) == "$BLESH_COMMIT" ]] && blesh_runs; }

# blesh_warm — ble.sh's descriptions of foot and the console cached now, by you: it writes them
# on its first load in an interactive shell on a terminal, saying "updating tput cache for
# TERM=foot… done" in that first window otherwise. (Python's pty; the shell's rc file is ble.sh
# alone — nothing else of yours is read.)
blesh_warm() {
  local t
  for t in foot linux; do
    as_user env TERM="$t" timeout 20 python3 -I -c 'import os, pty, sys, tempfile
os.makedirs(os.environ.get("XDG_CACHE_HOME") or os.path.expanduser("~/.cache"), exist_ok=True)
with tempfile.NamedTemporaryFile("w") as rc:
    rc.write(f"source {sys.argv[1]} --attach=none --norc\nexit 0\n"); rc.flush()
    pty.spawn(["bash", "--rcfile", rc.name, "-i"])' "$(blesh_dir)/ble.sh" </dev/null >/dev/null 2>&1
  done
  return 0
}

# install_blesh — a no-op when the pinned commit is in place and loads. Else that commit is
# fetched by its hash (as you, into a folder of yours that goes again) with its contrib/
# part, built into a new folder, and that folder must load before it replaces the old one
# (its terminal caches then warmed: blesh_warm). Returns 1, having changed nothing, when any
# of that fails.
install_blesh() {
  local d src from sub
  d=$(blesh_dir)
  if blesh_current; then log "ble.sh ${BLESH_COMMIT:0:7} — in place"; return 0; fi
  src=$(as_user mktemp -d) || return 1
  pinned_git blesh-contrib "$BLESH_CONTRIB_REPO"; sub=$GIT_FROM   # (the stick's bundles, or GitHub: contrib/'s
  pinned_git blesh "$BLESH_REPO"; from=$GIT_FROM                   # own URL is relative to ble.sh's, hence named)
  as_user git init -q "$src/s" && as_user git -C "$src/s" remote add origin "$from" \
    || { as_user rm -rf "$src"; return 1; }
  if ! retry 3 10 as_user git -C "$src/s" "${GIT_NET[@]}" fetch -q "${GIT_DEPTH[@]}" origin "$BLESH_COMMIT" \
     || ! as_user git -C "$src/s" -c advice.detachedHead=false checkout -q FETCH_HEAD \
     || ! as_user git -C "$src/s" submodule init -q \
     || ! as_user git -C "$src/s" config submodule.contrib.url "$sub" \
     || ! retry 3 10 as_user git -C "$src/s" "${GIT_NET[@]}" -c protocol.file.allow=always submodule update -q "${GIT_DEPTH[@]}"; then
    log "could not fetch ble.sh ${BLESH_COMMIT:0:7} ($from)"; as_user rm -rf "$src"; return 1
  fi
  if ! as_user make -C "$src/s" install INSDIR="$src/new" >>"$LOG_FILE" 2>&1; then
    log "ble.sh ${BLESH_COMMIT:0:7} did not build ($LOG_FILE says why)"; as_user rm -rf "$src"; return 1
  fi
  if ! blesh_runs "$src/new"; then
    log "the ble.sh just built does not load as ${BLESH_COMMIT:0:7} — refused"; as_user rm -rf "$src"; return 1
  fi
  swap_in "$src/new" "$d" ble.sh || { as_user rm -rf "$src"; return 1; }
  as_user rm -rf "$src"
  blesh_warm
  record_tag blesh "$BLESH_COMMIT"
  ok "ble.sh ${BLESH_COMMIT:0:7} (the shell's colours, suggestions and menus) → ~/.local/share/blesh"
}
