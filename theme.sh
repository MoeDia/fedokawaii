#!/usr/bin/env bash
# ═════════════════════════════════════════════════════════════════════════════
#  theme.sh — every config, colour and keybinding. Independent of setup.sh:
#  run it whenever you like once the software is installed. Safe to re-run.
#
#    sudo bash fedokawaii.sh theme    the usual way (the menu passes --user)
#    bash theme.sh                    as yourself: sudo is asked for only for the system
#                                     parts (/etc/dconf, the boot menu and console font,
#                                     the kernel command line, installing dwl)
#    sudo bash theme.sh --user NAME   as root, for that user (default: USERNAME in
#                                     fedokawaii.conf, else whoever ran sudo)
#    bash theme.sh --check            list files that differ from the repo; exit 3 if any
#                                     (4: in sync, but the boot menu and console could not
#                                     be made here — the one part that runs contained)
#
#  configs/home/   mirrors $HOME   →  copied as-is (tokens @HOME@ etc. rendered; fonts
#                                     and pointers copied byte for byte; the pointers'
#                                     other names made links, from art/cursor-names.txt)
#  pointers        Sumi-dark/light →  /usr/share/icons; ~/.local/share/icons/default links to
#                                     the one of the theme in use (kawa-theme keeps it so)
#  themes          dark + light    →  ~/.config/fedokawaii/current links to the one in
#                                     use (THEME in fedokawaii.conf on a new install;
#                                     afterwards whatever kawa-theme last chose)
#  wallpaper pack                  →  fetched once, kept as it came (WALLPAPER_PACK), then
#                                     drawn ahead for the monitor (~/.cache/fedokawaii)
#  configs/system/ mirrors /       →  /etc/dconf (GTK and LibreOffice defaults, root)
#  bin/*                           →  ~/.local/bin (menus, bar helpers)
#  src/dwl/config.h + dwl.patch    →  ~/.local/src/dwl, dwl rebuilt only if it changed
#  boot + console                  →  the GRUB menu's pixel theme, the text console's 16
#                                     colours (kernel command line) and its font
#  Replaced files are backed up to ~/.local/state/fedokawaii/backup/<time>/.
# ═════════════════════════════════════════════════════════════════════════════
set -Eeuo pipefail
IFS=$'\n\t'
export LC_ALL=C.UTF-8      # every tool's output in one language and format, whatever yours is
REPO_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
CHECK=0 TARGET_USER=""
while (($#)); do
  case $1 in
    --check) CHECK=1; shift ;;
    --user)  [[ -n ${2:-} && $2 != -* ]] || { echo "--user needs a user name: --user NAME" >&2; exit 2; }
             TARGET_USER=$2; shift 2 ;;
    -h|--help) sed -n '3,/^# ═/p' "$0" | sed '$d'; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
done

if [[ $EUID -eq 0 ]]; then LOG_FILE=/var/log/fedokawaii.log
else LOG_FILE=$HOME/.cache/fedokawaii-theme.log; mkdir -p "$HOME/.cache"; fi
export LOG_FILE
source "$REPO_DIR/lib/common.sh"
source "$REPO_DIR/lib/manifest.sh"
source "$REPO_DIR/lib/hardware.sh"
load_conf "$REPO_DIR"
# whom it is for: as root, --user, else USERNAME (read as setup reads it), else whoever ran sudo
if [[ $EUID -eq 0 ]]; then
  TARGET_USER=${TARGET_USER:-${USERNAME:-${SUDO_USER:-}}}
  [[ -n $TARGET_USER && $TARGET_USER != root ]] || { echo "as root: --user NAME" >&2; exit 2; }
else
  TARGET_USER=$(id -un)
fi
TARGET_HOME=$(getent passwd "$TARGET_USER" | cut -d: -f6) || TARGET_HOME=""
[[ -n $TARGET_HOME ]] || die "no user $TARGET_USER on this machine"
TARGET_UID=$(id -u "$TARGET_USER"); TARGET_GID=$(id -g "$TARGET_USER")
export TARGET_USER TARGET_HOME TARGET_UID TARGET_GID
# A stop half-way is safe — every file is replaced whole and the next run compares again —
# but say where it stopped and what had already changed.
# shellcheck disable=SC2154  # rc is assigned inside the trap string
# (on stderr; inside a $(…) or <(…) it only ends that piece, silently — see setup.sh)
# (as setup.sh's: a command lib/common.sh's run or retry saw fail is named, not their return)
trap 'rc=$?; ((BASH_SUBSHELL == 0)) || exit $rc; failed_what "${FUNCNAME[0]:-main}:$LINENO"; _out "${C_RED}✘${C_RESET} line $LINENO${FUNCNAME[0]:+ in ${FUNCNAME[0]}(), called from line ${BASH_LINENO[-2]}}: ${FAILED_SHOW:0:160} (exit $rc)" >&2; exit $rc' ERR
on_exit() {                  # (explicit "return 0": a bare return in a trap handler would
  local rc=$?                # hand back the exit status and set off the ERR trap)
  ((rc == 0 || CHECK)) && return 0
  ((${#CHANGED[@]})) || return 0
  _out "  ${#CHANGED[@]} file(s) were already updated (previous versions in ${BACKUP/#$TARGET_HOME/\~});"
  _out "  fix the cause and run it again: whatever is already in sync is skipped"
}
CHANGED=()
trap on_exit EXIT
STATE=$TARGET_HOME/.local/state/fedokawaii
U() { if [[ $EUID -eq 0 ]]; then as_user "$@"; else "$@"; fi; }      # as the desktop user
R() { if [[ $EUID -eq 0 ]]; then "$@"; else sudo "$@"; fi; }         # as root
# the check reads system files too (/etc, the boot menu): without sudo they would all look
# changed, so as a user it asks for sudo once, up front
if ((CHECK)) && [[ $EUID -ne 0 ]] && ! sudo -n true 2>/dev/null; then
  echo "the check also reads system files (/etc, the boot menu) — sudo asks once:" >&2
  sudo -v || die "no sudo rights — run: sudo bash fedokawaii.sh drift"
fi
if ((CHECK == 0)); then
  U mkdir -p "$STATE"
  [[ -d $STATE && ! -L $STATE ]] || die "$STATE is not a folder"
  take_lock "$STATE"                                                  # your folder, opened read-only
fi
# dwl is the system's own, built from the desktop user's source (setup's record of who that
# is): for anyone else — a second person on the machine — the theme does their home alone,
# and their sessions run that same dwl
DESK_USER=$(head -n1 /var/lib/fedokawaii/user 2>/dev/null | tr -d '[:space:]') || DESK_USER=""
DWL_MINE=1; [[ -n $DESK_USER && $DESK_USER != "$TARGET_USER" ]] && DWL_MINE=0
# the theme styles installed software; it cannot run before setup has built dwl
[[ -x /usr/local/bin/dwl ]] && { ((DWL_MINE == 0)) || [[ -d $TARGET_HOME/.local/src/dwl ]]; } \
  || die "the software is not installed yet — run Setup first (sudo bash fedokawaii.sh setup)"

# The boot menu and the text console are always ink-dark: their colours come from the
# dark theme's generated colors.sh (tools/build-themes.py), read in a subshell so its
# THEME= line cannot touch this script's settings — and checked before anything changes.
ink() { ( . "$REPO_DIR/configs/home/.config/fedokawaii/themes/dark/colors.sh" && for v; do printf '%s ' "${!v}"; done ); }
IFS=' ' read -r -a CONSOLE_PALETTE <<<"$(ink C_ANSI)"            # (this script's IFS is \n\t)
IFS=' ' read -r INK_GROUND INK_SURFACE INK_EDGE INK_EDGE2 INK_FAINT INK_TEXT INK_STRONG INK_ACCENT \
  <<<"$(ink C_GROUND C_SURFACE C_EDGE C_EDGE2 C_FAINT C_TEXT C_STRONG C_ACCENT)"
((${#CONSOLE_PALETTE[@]} == 16)) && [[ -n ${INK_ACCENT:-} ]] \
  || die "the dark theme's colors.sh is incomplete (run tools/build-themes.py)"
CONSOLE_PALETTE[0]=$INK_GROUND                 # colour 0 is the console's background

# mpv's scaling: its high-quality profile (ewa_lanczossharp, debanding) wants a discrete
# GPU — written for an AMD card with memory of its own (2 GiB or more: not the shared
# memory of an APU); anywhere else mpv's own defaults, which integrated graphics keep up with
# (lib/hardware.sh, hw_discrete_amd)
MPV_SCALING="# scaling: mpv's own defaults (profile=high-quality is written with a discrete AMD GPU)"
hw_discrete_amd && MPV_SCALING="profile=high-quality              # ewa_lanczossharp scaling and debanding (discrete AMD GPU)"

# the pointer of every list (the fzf options file): the icon font's chevron
CHEVRON=$(. "$REPO_DIR/configs/home/.config/fedokawaii/icons.sh" && printf '%s' "$ICON_CHEVRON_RIGHT")
BAND_EDGE=$(. "$REPO_DIR/configs/home/.config/fedokawaii/icons.sh" && printf '%s' "$ICON_BAND_EDGE")

# btop's box for the discrete AMD card: its number in ROCm SMI's order (lib/hardware.sh,
# hw_btop_gpu) — and no card's box at all without one
BTOP_GPU=$(hw_btop_gpu); BTOP_BOXES="cpu ${BTOP_GPU:+$BTOP_GPU }mem proc"

render() {      # render SRC → stdout, with fedokawaii.conf values (and the chevron) filled in
  sed -e "s|@HOME@|$TARGET_HOME|g" -e "s|@MONITOR_HZ@|$MONITOR_HZ|g" \
      -e "s|@WEATHER_CITY@|$WEATHER_CITY|g" -e "s|@NIGHT_LIGHT@|$NIGHT_LIGHT|g" \
      -e "s|@ICON_CHEVRON_RIGHT@|$CHEVRON|g" -e "s|@ICON_BAND_EDGE@|$BAND_EDGE|g" -e "s|^@MPV_SCALING@\$|$MPV_SCALING|" -e "s|@UID@|$TARGET_UID|g" \
      -e "s|@BTOP_BOXES@|$BTOP_BOXES|g" -e "s|@BTOP_GPU@|${BTOP_GPU:-gpu0}|g" "$1"
}

BACKUP="$TARGET_HOME/.local/state/fedokawaii/backup/$(date +%Y%m%d-%H%M%S)"
DRIFT=() TOTAL=0
changed() { local f; for f in "${CHANGED[@]}"; do [[ $f == *"$1"* ]] && return 0; done; return 1; }

# uinstall MODE SRC DEST — a file of the user's, written by the user, folders too (root
# never writes into the home: a link planted there could steer its write elsewhere)
uinstall() {
  U mkdir -p "$(dirname "$3")"
  U bash -c "$USER_PUT_SH" _ "$1" "$3" <"$2"
}

# the local AI fixer's kept edits (lib/update/fixer.sh), over what was just rendered: a theme run never
# undoes one, and "in sync" stays true with one in place
fix_kept() {
  [[ -n $(compgen -G '/var/lib/fedokawaii/update/fixes/*.json') && -x /usr/local/sbin/kawa-fixer ]] || return 0
  /usr/local/sbin/kawa-fixer rendered --fixes /var/lib/fedokawaii/update/fixes --home "$TARGET_HOME" --file "$1" --text "$2" || log "the fixer's kept edits could not be laid over $1"
}
# place SRC DEST user|root — install only when the rendered content differs.
# Mode comes from content, not repo permission bits (web uploads drop them).
place() {
  local src=$1 dst=$2 who=$3 tmp mode=0644
  TOTAL=$((TOTAL + 1))
  tmp=$(mktemp)
  case ${src#"$REPO_DIR/"} in      # (the path inside the repo: wherever the repo itself lives)
    *.ttf|*.otf|*.png|*.six|*/cursors/*) cp "$src" "$tmp" ;;   # binary: byte for byte, never through sed
    *) render "$src" >"$tmp"
       fix_kept "$dst" "$tmp"
       [[ $(head -c2 "$src") == '#!' ]] && mode=0755 ;;
  esac
  if [[ -f $dst ]] && cmp -s "$tmp" "$dst" && [[ $(stat -c %a "$dst") == "${mode#0}" ]]; then rm -f "$tmp"; return 0; fi
  if ((CHECK)); then DRIFT+=("$dst"); rm -f "$tmp"; return 0; fi
  # the old version kept, copied by the user (-P: a link stays a link, never read through)
  if [[ -e $dst || -L $dst ]]; then
    U mkdir -p "$(dirname "$BACKUP${dst#"$TARGET_HOME"}")"
    U cp -P -- "$dst" "$BACKUP${dst#"$TARGET_HOME"}" 2>/dev/null || log "could not keep a copy of $dst"
  fi
  if [[ $who == root ]]; then R install -D -m "$mode" -o root -g root "$tmp" "$dst"
  else uinstall "$mode" "$tmp" "$dst"; fi
  rm -f "$tmp"; CHANGED+=("$dst")
}

# ── 1. home tree ─────────────────────────────────────────────────────────────
while IFS= read -r -d '' f; do
  rel=${f#"$REPO_DIR/configs/home/"}
  set_aside "$rel" "$f" && continue        # repair took it out (it broke something): until it changes
  place "$f" "$TARGET_HOME/$rel" user
done < <(find "$REPO_DIR/configs/home" -type f -print0 | sort -z)
# the user units among them (the session target, the reminder): systemd --user reads them again
((CHECK)) || U systemctl --user daemon-reload 2>/dev/null || true

# ── 2. helpers ───────────────────────────────────────────────────────────────
for f in "$REPO_DIR"/bin/*; do   # (files only: a stray folder there, a __pycache__, is no helper)
  [[ -f $f ]] || continue
  place "$f" "$TARGET_HOME/.local/bin/${f##*/}" user
done

# ── 2b. the theme link, and the configs that are links into it ───────────────
# ~/.config/fedokawaii/current → themes/dark or themes/light. It is created once (from
# THEME in fedokawaii.conf) and then belongs to kawa-theme: re-running this script
# keeps whichever theme you switched to. Three apps have no include mechanism, so their
# whole config file is a link into the current theme; btop reads a colour theme only by
# name from its own themes folder, so "fedokawaii" there is a link too.
CUR=$TARGET_HOME/.config/fedokawaii/current
TOTAL=$((TOTAL + 1))
if [[ ! -L $CUR || ! -d $CUR ]]; then                     # missing or broken: start in $THEME
  if ((CHECK)); then DRIFT+=("$CUR (no theme chosen)")
  else
    # a real folder in its place (a backup or sync tool copied the link as a folder; the
    # handbook's "current is a folder, not a link"): kept in the backup first, like any file
    # replaced — whatever was edited inside it is yours
    if [[ -d $CUR && ! -L $CUR ]]; then
      U mkdir -p "$(dirname "$BACKUP${CUR#"$TARGET_HOME"}")"
      U cp -a -- "$CUR" "$BACKUP${CUR#"$TARGET_HOME"}" 2>/dev/null || log "could not keep a copy of $CUR"
      log "${CUR/#$TARGET_HOME/\~} was a folder, not a link — kept in the backup; the link to themes/$THEME is in its place"
    fi
    U rm -rf -- "$CUR"; U ln -sfn "themes/$THEME" "$CUR"; CHANGED+=("$CUR → themes/$THEME")
  fi
fi
LINKS=("../fedokawaii/current/qt6ct.conf:.config/qt6ct/qt6ct.conf"
       "../fedokawaii/current/imv:.config/imv/config"
       "../fedokawaii/current/wiremix.toml:.config/wiremix/wiremix.toml"
       "../fedokawaii/current/gdu.yaml:.config/gdu/gdu.yaml"
       "../../fedokawaii/current/btop.theme:.config/btop/themes/fedokawaii.theme")
for l in "${LINKS[@]}"; do
  target=${l%%:*} link=$TARGET_HOME/${l#*:}
  TOTAL=$((TOTAL + 1))
  [[ $(readlink "$link" 2>/dev/null) == "$target" ]] && continue
  if ((CHECK)); then DRIFT+=("$link (not a link to $target)"); continue; fi
  if [[ -f $link && ! -L $link ]]; then      # (kept, then taken away — by you: never root through your links)
    U mkdir -p "$(dirname "$BACKUP${link#"$TARGET_HOME"}")"
    U cp -P -- "$link" "$BACKUP${link#"$TARGET_HOME"}" 2>/dev/null || log "could not keep a copy of $link"
  fi
  U rm -f -- "$link"
  U mkdir -p "$(dirname "$link")"
  U ln -sfn "$target" "$link"
  CHANGED+=("$link → $target")
done

# files an earlier version installed that would now get in the way, or that belong to programs
# the desktop no longer has: moved to the backup (their folder too, once empty), but only
# while they are still ours — a file's content says so, or a link's target
retire() {   # retire FILE PATTERN
  local f=$TARGET_HOME/$1
  if [[ -L $f ]]; then [[ $(readlink "$f") == *"$2"* ]] || return 0
  else [[ -f $f ]] && grep -q -- "$2" "$f" || return 0; fi
  TOTAL=$((TOTAL + 1))
  if ((CHECK)); then DRIFT+=("$f (no longer used)"); return 0; fi
  U mkdir -p "$(dirname "$BACKUP/$1")"
  U cp -P -- "$f" "$BACKUP/$1" && U rm -f -- "$f"
  U rmdir --ignore-fail-on-non-empty -- "$(dirname "$f")"
  CHANGED+=("$f (retired)")
}
#   ~/.config/gtk-3.0/gtk.css — GTK 3 colours now live in the Fedokawaii themes; the old
#   file would pin one palette over both
retire .config/gtk-3.0/gtk.css 'current/gtk3.css'
#   the lesson's page in the browser (S63: learning is the terminal's alone): its sheet and fonts
retire .local/share/fedokawaii/learn/lesson.css 'the calm lesson page'
retire .local/share/fedokawaii/learn/fonts/AtkinsonHyperlegibleNext.woff2 'wOF2'
retire .local/share/fedokawaii/learn/fonts/DotGothic16.woff2 'wOF2'
retire .local/share/fedokawaii/learn/fonts/IosevkaTerm.woff2 'wOF2'
retire .local/share/fedokawaii/learn/fonts/OFL-Atkinson.txt 'Atkinson Hyperlegible'
retire .local/share/fedokawaii/learn/fonts/OFL-DotGothic16.txt 'DotGothic16'
retire .local/share/fedokawaii/learn/fonts/OFL-Iosevka.txt 'Belleve Invis'
#   LazyVim's starter, which setup no longer fetches: the desktop ships its own init.lua
retire .config/nvim/.gitignore 'tt\.\*'
retire .config/nvim/.neoconf.json 'neodev'
retire .config/nvim/LICENSE 'Apache License'
retire .config/nvim/README.md 'A starter template for'
retire .config/nvim/stylua.toml 'column_width = 120'
retire .config/nvim/lua/plugins/example.lua 'just an example spec'
#   LazyVim itself: the config is his own now, these files would ask for what is gone
retire .config/nvim/lua/plugins/dev.lua 'LazyVim'
retire .config/nvim/lua/plugins/lean.lua 'LazyVim'
retire .config/nvim/lua/plugins/look.lua 'LazyVim'
retire .config/nvim/after/ftplugin/sh.lua 'LazyVim'
retire .config/nvim/lazyvim.json 'extras'
#   ~/.local/share/applications/calf.desktop — hid Calf's JACK host, which came with EasyEffects
#   (both retired: PipeWire's own modules do their job)
retire .local/share/applications/calf.desktop "Calf's JACK host"
#   ~/.config/pipewire/pipewire.conf.d/60-clean-mic.conf — the clean mic (WebRTC noise
#   suppression on the microphone): taken out at the owner's word (2026-10-27)
retire .config/pipewire/pipewire.conf.d/60-clean-mic.conf 'libpipewire-module-echo-cancel'
#   ~/.config/pipewire/pipewire.conf.d/60-share.conf — the "Share" output, one more loopback running
#   all the time: kawa-sharesound links what a share needs for just as long (a PipeWire that read it
#   keeps the node until its next start, which the desktop's lists never show)
retire .config/pipewire/pipewire.conf.d/60-share.conf 'share_sink'
#   ~/.config/fedokawaii/cava.conf — the bar's music meter went (S225.18: the now-playing tile is
#   still, nothing animates); cava is no longer installed or run
retire .config/fedokawaii/cava.conf 'the bar.s music meter'
#   ~/.bashrc.d/scriptorium.sh — this project's old name: a second prompt and its aliases
retire .bashrc.d/scriptorium.sh 'scriptorium'
#   ~/.local/bin/kawa-audio — the old fuzzel sound menu: the sound panel (kawa-panel --sound)
#   took its place, and a copy left in ~/.local/bin would still answer to its name
retire .local/bin/kawa-audio 'kawa-audio — the sound menu'
#   Sketch — FireAlpaca and the tablet's pen: taken out at the owner's word (2026-11-06), he sketches on
#   paper. What was installed for it goes; ~/.local/share/FireAlpaca (its own files, its backups of
#   your drawings) and your drawings stay yours
retire .local/bin/kawa-sketch 'FireAlpaca'
retire .local/share/applications/kawa-sketch.desktop 'kawa-sketch'
retire .config/fedokawaii/keys/sketch.txt 'FireAlpaca'
#   ~/.local/bin/kawa-veil — the old theme and wallpaper transitions: kawa-wash (dwl draws it) is the
#   one transition now (design-system §11)
retire .local/bin/kawa-veil 'usage: kawa-veil'
retire .local/state/fedokawaii/kawa-veil.sha256 ''
#   ~/.local/bin/fetch — the system summary with a pixel picture: taken out at the owner's word (S234.1,
#   2026-12-10), nothing replaces it; a copy of another make is left alone
retire .local/bin/fetch 'a small, cute system summary'
#   presenterm, sc-im and spotify_player — slides, sheets and Spotify are LibreOffice's and
#   Spotify's web player now: presenterm's link into the theme, the others' settings
retire .config/presenterm/config.yaml 'fedokawaii/current/'
retire .config/sc-im/scimrc 'sc-im'
retire .config/spotify-player/app.toml 'spotify_player'
retire .config/spotify-player/theme.toml 'spotify_player'
#   ~/.local/share/fedokawaii/icons/ — yazi's and herdr's logos, the launcher's Files and
#   Agents once: the desktop's own seals (current/apps) took their place
retire .local/share/fedokawaii/icons/yazi.png ''
retire .local/share/fedokawaii/icons/herdr.png ''
#   ~/.local/share/icons/default/index.theme — made the old pointers (Fedokawaii) the default;
#   the folder is now a link to the Sumi pointers of the theme in use (2c)
retire .local/share/icons/default/index.theme 'Inherits=Fedokawaii'
#   ~/.inputrc and ~/.visidatarc — now ~/.config/readline/inputrc (INPUTRC) and
#   ~/.config/visidata/config.py: nothing of the desktop's at the top of your home
retire .inputrc 'readline for bash'
retire .visidatarc 'VisiData (vd, the Tables window)'
#   ~/.local/share/applications/lpf*.desktop — lpf's entries, hidden while lpf built Spotify's
#   app here (Spotify is its web player now, and lpf is gone: setup.sh)
for LPF_ENTRY in lpf lpf-gui lpf-notify lpf-spotify-client; do retire ".local/share/applications/$LPF_ENTRY.desktop" 'lpf-spotify-client'; done
retire .local/share/applications/whatsapp.desktop 'web.whatsapp.com'
#   fuzzel — the launcher and every menu are kawa-panel's now (its sums worked out as you type):
#   fuzzel's settings, its colours and the launcher's pictures of each theme (the app seals,
#   which the panel draws itself; the heading's colour fonts); and the bar's pictures of
#   earlier designs (stitch.png, hem.png, seam-end.png, the patch*.png, clock.png and washi.png:
#   the bar is kami's washi tiles now, kami-*.png)
retire .config/fuzzel/fuzzel.ini 'fedokawaii/current/fuzzel.ini'
retire .local/share/fonts/SumiSealInk.ttf ''
retire .local/share/fonts/SumiSealPaper.ttf ''
retire .local/share/fonts/SumiIconsBar.ttf ''   # (the bar's face and signs are Sumi Bar: the design of 16 Nov 2026)
for _m in dark light; do   # (the tiles, the seal, the scroll and the lantern of the bar before it)
  for _p in kami-tile kami-red kami-red-lit kakejiku kakejiku-lit lantern lantern-lit kami-fibre kami-seal kami-seal-thump kami-scroll; do
    retire ".config/fedokawaii/themes/$_m/$_p.png" ''
  done
done
for _m in dark light; do   # (the screensaver's whole-pixel pictures: it shows the lock's painting now)
  retire ".local/share/fedokawaii/$_m/saver-scene.ppm" ''
  retire ".local/share/fedokawaii/$_m/saver-flame.ppm" ''
  retire ".local/share/fedokawaii/$_m/saver-flame.png" ''   # (the old painting's torches: the saver is the lock LK-2 asleep, S114.11)
done
for _m in dark light; do   # (the lock LK-2's parts and its sleep: the lock is the night and the sun, design v9, 17 Nov 2026)
  for _p in lock-flame0.png lock-flame1.png lock-glass.png lock-lamp.png lock-layout.png lock-marks.png lock-moon.png \
      lock-pine0.png lock-pine1.png lock-pool0.png lock-pool1.png lock-says.png lock-stars.png lock-tanuki.png lock-tanuki.txt \
      lock-walk.png saver-flame0.png saver-flame1.png saver-lids.png saver-moon.png saver-pine0.png saver-pine1.png \
      saver-pool0.png saver-pool1.png saver-seal.png saver-stars.png; do
    retire ".local/share/fedokawaii/$_m/$_p" ''
  done
done
for _m in dark light; do   # (the lock of design v9, replaced by LOCK4: ground, box, flower, caret)
  for _p in lock-lantern.png lock-opens.png lock-scene.png lock-scene.txt lock-typed.png saver-ember.png; do
    retire ".local/share/fedokawaii/$_m/$_p" ''
  done
done
retire .local/share/fedokawaii/light/lock-opens.png ''   # (LK-2's doors: the day's lock has no strip of that name)
for OLD_THEME in dark light; do
  retire ".config/fedokawaii/themes/$OLD_THEME/fuzzel.ini" ''
  for OLD_PIC in stitch hem seam-end patch patch-beni patch-asagi clock washi; do
    retire ".config/fedokawaii/themes/$OLD_THEME/$OLD_PIC.png" ''
  done
  for OLD_APP in agents backup bluetooth books calc clipboard disk editor file files git mixer monitor network notes \
                 prowlarr spotify tables terminal torrents wallpaper whatsapp; do
    retire ".config/fedokawaii/themes/$OLD_THEME/apps/$OLD_APP.png" ''
  done
done

# ── 3. system tree (/etc, /usr/share/icons) ──────────────────────────────────
while IFS= read -r -d '' f; do
  place "$f" "/${f#"$REPO_DIR/configs/system/"}" root
done < <(find "$REPO_DIR/configs/system" -type f -print0 | sort -z)
# the dconf defaults of this project's old name (Scriptorium): another GTK theme and a close
# button in every title bar, compiled in after ours — out (setup.sh takes out the rest)
OLD_DCONF=/etc/dconf/db/local.d/00-scriptorium
if [[ -e $OLD_DCONF ]]; then
  TOTAL=$((TOTAL + 1))
  if ((CHECK)); then DRIFT+=("$OLD_DCONF (the old name's GTK defaults)")
  else R rm -f "$OLD_DCONF"; CHANGED+=("$OLD_DCONF (removed: the old name's GTK defaults)"); fi
fi

# ── 3a. the pointers ─────────────────────────────────────────────────────────
# Two pointer themes, Sumi-dark and Sumi-light (/usr/share/icons, for every account and the
# login screen; tools/build-cursors.py), each drawing every shape once under its standard
# name — placed with the system tree above. The other names programs ask by (left_ptr,
# hand2, xterm…) are links beside it, made here from art/cursor-names.txt (the toolkit holds
# only plain files).
while IFS=" " read -r name shape <&3; do
  [[ -z $name || $name == \#* ]] && continue
  for v in dark light; do
    link=/usr/share/icons/Sumi-$v/cursors/$name
    TOTAL=$((TOTAL + 1))
    [[ $(readlink "$link" 2>/dev/null) == "$shape" ]] && continue
    if ((CHECK)); then DRIFT+=("$link (not a link to $shape)"); continue; fi
    R ln -sfn "$shape" "$link"; CHANGED+=("$link → $shape")
  done
done 3<"$REPO_DIR/art/cursor-names.txt"
# ~/.local/share/icons/default → /usr/share/icons/Sumi-dark or Sumi-light: the pointers of
# whatever asks for "the default" theme — dwl itself, XWayland, and every program
# start-dwl's XCURSOR_THEME=default sends there. It wears the theme in use (the theme link,
# made above); kawa-theme re-points it with every switch.
MODE=$(readlink "$CUR" 2>/dev/null) || MODE=themes/$THEME
MODE=${MODE%/}; MODE=${MODE##*/}; [[ $MODE == light ]] || MODE=dark
DEFAULT=$TARGET_HOME/.local/share/icons/default
TOTAL=$((TOTAL + 1))
if [[ $(readlink "$DEFAULT" 2>/dev/null) != "/usr/share/icons/Sumi-$MODE" ]]; then
  if ((CHECK)); then DRIFT+=("$DEFAULT (not a link to /usr/share/icons/Sumi-$MODE)")
  else
    # a folder in its place (an earlier version's, its index.theme retired above): kept in
    # the backup first, should anything of yours be left in it
    if [[ -d $DEFAULT && ! -L $DEFAULT && -n $(ls -A -- "$DEFAULT") ]]; then
      U mkdir -p "$(dirname "$BACKUP${DEFAULT#"$TARGET_HOME"}")"
      U cp -a -- "$DEFAULT" "$BACKUP${DEFAULT#"$TARGET_HOME"}" 2>/dev/null || log "could not keep a copy of $DEFAULT"
    fi
    U mkdir -p "${DEFAULT%/*}"
    U rm -rf -- "$DEFAULT"; U ln -sfn "/usr/share/icons/Sumi-$MODE" "$DEFAULT"; CHANGED+=("$DEFAULT → /usr/share/icons/Sumi-$MODE")
  fi
fi
# The fedokawaii icon (the logo, art/logo.txt): ~/.local/share/icons/hicolor/<N>x<N>/apps/fedokawaii.png
# and scalable/apps/fedokawaii.svg, links to the pictures of the theme in use (share/fedokawaii/
# dark|light/logo); kawa-theme re-points them with every switch. Windows and desktop entries
# say Icon=fedokawaii.
for LOGO_FILE in 16 32 48 64 128 256 svg; do
  if [[ $LOGO_FILE == svg ]]; then
    LOGO_LINK=$TARGET_HOME/.local/share/icons/hicolor/scalable/apps/fedokawaii.svg
    LOGO_TO=$TARGET_HOME/.local/share/fedokawaii/$MODE/logo/fedokawaii.svg
  else
    LOGO_LINK=$TARGET_HOME/.local/share/icons/hicolor/${LOGO_FILE}x${LOGO_FILE}/apps/fedokawaii.png
    LOGO_TO=$TARGET_HOME/.local/share/fedokawaii/$MODE/logo/fedokawaii-$LOGO_FILE.png
  fi
  TOTAL=$((TOTAL + 1))
  LOGO_NOW=$(readlink "$LOGO_LINK" 2>/dev/null) || LOGO_NOW=""
  # (either mood's picture is right: kawa-theme keeps it with the mood in use)
  [[ $LOGO_NOW == "$LOGO_TO" || $LOGO_NOW == "${LOGO_TO/\/$MODE\//\/$([[ $MODE == dark ]] && echo light || echo dark)\/}" ]] && continue
  if ((CHECK)); then DRIFT+=("$LOGO_LINK (not a link to $LOGO_TO)"); continue; fi
  U mkdir -p "${LOGO_LINK%/*}"; U ln -sfn "$LOGO_TO" "$LOGO_LINK"; CHANGED+=("$LOGO_LINK → $LOGO_TO")
done
# the pointers before Sumi (~/.local/share/icons/Fedokawaii, while its index.theme still
# says so): replaced whole, so they go
OLD_POINTERS=$TARGET_HOME/.local/share/icons/Fedokawaii
if [[ -d $OLD_POINTERS && ! -L $OLD_POINTERS ]] && grep -qx 'Name=Fedokawaii' "$OLD_POINTERS/index.theme" 2>/dev/null; then
  TOTAL=$((TOTAL + 1))
  if ((CHECK)); then DRIFT+=("$OLD_POINTERS (the pointers before Sumi)")
  else U rm -rf -- "$OLD_POINTERS"; CHANGED+=("$OLD_POINTERS (removed: the pointers before Sumi)"); fi
fi


# ── 3b + 3c. boot menu, console palette and font ─────────────────────────────
# The one part of the theme that leans on tools Fedora may change around it (grubby, GRUB,
# ImageMagick, kbd's fonts), so it runs contained, last: if it fails, that is reported and
# shows up in --check, and everything else is themed all the same. (run_boot, after 6.)
boot_and_console() {
  # ── 3b. console palette ──────────────────────────────────────────────────────
  # The text console (login screen, Ctrl+Alt+F2…F6) takes its 16 colours from the kernel
  # parameters vt.default_{red,grn,blu}. Same order as foot's regular0-7 / bright0-7,
  # except colour 0, which is the console background: sumi ink instead of black.
  # grubby writes them to every boot entry and to /etc/default/grub, so new kernels
  # inherit them. They take effect at the next boot.
  # (the 16 colours: CONSOLE_PALETTE, read from the dark theme at the start)
  VT_ARGS=()
  for ch in red:0 grn:2 blu:4; do        # channel name : offset of its two hex digits
    vals=()
    for c in "${CONSOLE_PALETTE[@]}"; do vals+=("$((16#${c:${ch#*:}:2}))"); done
    VT_ARGS+=("vt.default_${ch%%:*}=$(IFS=,; echo "${vals[*]}")")
  done
  vt_in_sync() {          # every boot entry carries all three, with exactly these values
    local entries line v a n=0
    entries=$(R grubby --info=ALL) || return 1
    while IFS= read -r line; do
      [[ $line == args=* ]] || continue
      v=${line#args=}; v=${v#\"}; v=${v%\"}; n=$((n + 1))
      for a in "${VT_ARGS[@]}"; do [[ " $v " == *" $a "* ]] || return 1; done
    done <<<"$entries"
    ((n > 0))
  }
  TOTAL=$((TOTAL + 1))
  if ! vt_in_sync; then
    if ((CHECK)); then DRIFT+=("kernel command line: console palette (vt.default_*)")
    else
      R grubby --update-kernel=ALL --args="$(IFS=' '; echo "${VT_ARGS[*]}")"
      boot_sync
      vt_in_sync || die "grubby did not record the console palette"
      CHANGED+=("kernel command line: console palette (next boot)")
    fi
  fi

  # ── 3c. boot menu (GRUB) and text-console font ───────────────────────────────
  # GRUB gets a pixel theme in the desktop's own language, at the monitor's native
  # resolution: plain sumi ink with a hem of seigaiha waves along the bottom edge, fading
  # upwards in an ordered dither (the grain of the desktop's transitions); the logo above
  # a quiet box of boot entries in Sumi UI (2×, 3× or 4× its pixel grid: 28, 42 or
  # 56 px), the chosen entry filled whole in vermilion — the desktop's one sign of what is
  # active — and a thin vermilion line counting down. Once an entry is chosen, nothing: the
  # box GRUB keeps for its own messages while it loads the system is drawn invisible (Fedora
  # prints none), so the screen stays plain until the boot splash takes over.
  # BOOT_MENU_SECONDS=0 hides the menu at every start (menu_auto_hide=2: even after a short or failed one), shown by holding
  # Shift or pressing Esc or F8 as the machine starts.
  # The text console (login, Ctrl+Alt+F2…F6) gets Terminus bold, larger from 1440p up.
  # Both take effect at the next boot.
  GRUB_THEME_DIR=/boot/grub2/themes/sumi
  native_mode() {   # the first connected monitor's preferred mode (listed first), or 1920x1080
    local s m
    for s in /sys/class/drm/card*-*/status; do
      [[ -r $s && $(<"$s") == connected ]] || continue
      m=$(head -n1 "${s%/status}/modes" 2>/dev/null)
      [[ $m =~ ^[0-9]+x[0-9]+$ ]] && { echo "$m"; return 0; }
    done
    echo 1920x1080
  }
  MODE=$(native_mode); MH=${MODE#*x}
  GS=$((MH / 720)); ((GS < 2)) && GS=2; ((GS > 4)) && GS=4   # pixel scale: 1080p/1440p ×2, 4K ×3, 5K ×4
  FS=$((14 * GS))                            # Sumi UI on a whole multiple of its 14 px grid
  GT=$(mktemp -d)
  # same pixels → same bytes on every run; PNG24/PNG32 below because GRUB reads only 8-bit
  # channels (ImageMagick would otherwise write tiny 1- or 2-bit palette files it rejects)
  PNG=(-strip -define "png:exclude-chunks=date,time")
  # the hem: five rows of the 48×24 wave tile in a quiet line colour, masked by a gradient
  # turned into an 8×8 ordered dither, enlarged ×GS and laid along the bottom
  HW=$(( ${MODE%x*} / GS + 1 )) HH=$((24 * 5))
  python3 -B "$REPO_DIR/tools/grub-scene.py" "$GT/scene.png" "$((${MODE%x*} / GS))" "$((MH / GS))" \
    "$INK_GROUND" "$INK_SURFACE" "$INK_EDGE" "$INK_EDGE2" "$INK_ACCENT"
  magick "$GT/scene.png" -scale "$((GS * 100))%" \
    \( -size "${HW}x$HH" "tile:$REPO_DIR/art/grub/pattern.xpm" \
       -colorspace gray -auto-level -colorspace sRGB +level-colors "#$INK_GROUND,#$INK_EDGE2" \
       \( -size "${HW}x$HH" gradient:black-white -ordered-dither o8x8 \) \
       -alpha off -compose CopyOpacity -composite -scale "$((GS * 100))%" \) \
    -gravity south -compose over -composite "${PNG[@]}" "PNG24:$GT/background.png"
  magick "$REPO_DIR/art/grub/logo.xpm" -scale "$((GS * 400))%" "${PNG[@]}" "PNG32:$GT/logo.png"
  for px in "menu_c:$INK_SURFACE" {menu_n,menu_s,menu_e,menu_w,menu_nw,menu_ne,menu_sw,menu_se}":$INK_EDGE" \
            "select_c:$INK_ACCENT"; do
    magick -size 1x1 "xc:#${px#*:}" "${PNG[@]}" "PNG24:$GT/${px%%:*}.png"
  done
  # the chosen entry's fill reaches 4·GS px past its words either side (GRUB draws a pixmap's
  # west and east parts outside the entry), as a menu's row does around its text
  for px in select_w select_e; do magick -size "$((4 * GS))x1" "xc:#$INK_ACCENT" "${PNG[@]}" "PNG24:$GT/$px.png"; done
  # the countdown, a thin trough under the menu (a 1 px edge round GS px of ground) that the
  # vermilion fills. GRUB 2.12 makes a progress bar at least 28 px tall, so it is drawn with
  # pixmaps as tall as its box (14·GS), clear but for the trough at their top
  PH=$((14 * GS))
  magick -size "1x$PH" xc:none -fill "#$INK_EDGE" -draw "point 0,0" -draw "point 0,$((GS + 1))" \
    -fill "#$INK_SURFACE" -draw "rectangle 0,1 0,$GS" "${PNG[@]}" "PNG32:$GT/bar_c.png"
  magick -size "1x$PH" xc:none -fill "#$INK_EDGE" -draw "rectangle 0,0 0,$((GS + 1))" "${PNG[@]}" "PNG32:$GT/bar_w.png"
  cp "$GT/bar_w.png" "$GT/bar_e.png"
  magick -size "1x$PH" xc:none -fill "#$INK_ACCENT" -draw "rectangle 0,1 0,$GS" "${PNG[@]}" "PNG32:$GT/hl_c.png"
  for px in term_c term_n term_s term_e term_w term_nw term_ne term_sw term_se; do   # the invisible box
    magick -size 1x1 xc:none "${PNG[@]}" "PNG32:$GT/$px.png"
  done
  # Sumi UI in GRUB's own bitmap format, made once with the same GRUB version as Fedora's
  # (grub-mkfont 2.12 --no-hinting -s N -n Sumi -r 0x20-0x7E,0xA0-0xFF,0x2010-0x2026, from
  # configs/setup/fonts/SumiUI.ttf); GRUB names it "Sumi Regular N"
  cp "$REPO_DIR/art/grub/sumi-$FS.pf2" "$GT/sumi.pf2"
  BW=$((560 * GS)) BH=$((112 * GS + 2))      # the menu box: room for Fedora's entry names (68 letters;
                                             # setup keeps no rescue entry) and four rows of 24 (two kernels
                                             # while an update runs, the snapshots, the firmware's settings)
                                             # between 8·GS of air and the 1 px border, both ends
  {
    printf '# /boot/grub2/themes/sumi/theme.txt — written by theme.sh for a %s screen;\n' "$MODE"
    printf '# re-run theme.sh after changing monitors.\n'
    printf 'desktop-image: "background.png"\ndesktop-color: "#%s"\ntitle-text: ""\n' "$INK_GROUND"
    # (the terminal GRUB shows once an entry is picked: the whole screen, no border — its default is a black box
    # of 70 % over the menu, the "black box" of S114.15; GRUB manual, Theme file format: terminal-left, -top,
    # -width, -height, -border, gnu.org/software/grub/manual/grub/html_node/Theme-file-format.html, read 16 Nov 2026)
    printf 'terminal-font: "Sumi Regular %d"\nterminal-box: "term_*.png"\n' "$FS"
    printf 'terminal-left: "0"\nterminal-top: "0"\nterminal-width: "100%%"\nterminal-height: "100%%"\nterminal-border: "0"\n\n'
    printf '+ image {\n    left = 50%%-%d top = 50%%-%d\n    file = "logo.png"\n}\n' \
      $((26 * GS)) $((BH / 2 + 60 * GS))   # (52 × 44·GS: 13 × 11 pixels × 4·GS; 16·GS above the box)
    printf '+ boot_menu {\n    left = 50%%-%d top = 50%%-%d width = %d height = %d\n' $((BW / 2)) $((BH / 2)) "$BW" "$BH"
    printf '    menu_pixmap_style = "menu_*.png"\n    selected_item_pixmap_style = "select_*.png"\n'
    printf '    item_font = "Sumi Regular %d"\n    selected_item_font = "Sumi Regular %d"\n' "$FS" "$FS"
    printf '    item_color = "#%s"\n    selected_item_color = "#%s"\n' "$INK_TEXT" "$INK_STRONG"   # (paper on the vermilion)
    printf '    item_height = %d item_padding = %d item_spacing = 0\n' $((24 * GS)) $((8 * GS))
    printf '    item_icon_space = 0 icon_width = 0 icon_height = 0\n    scrollbar = false\n}\n'
    printf '+ progress_bar {\n    id = "__timeout__"\n    left = 50%%-%d top = 50%%+%d width = %d height = %d\n' \
      $((BW / 2)) $((BH / 2 + 4 * GS)) "$BW" "$PH"
    printf '    bar_style = "bar_*.png" highlight_style = "hl_*.png"\n}\n'
    # (below the bar's box; GS/2 px right: GRUB centres the words' advance, and the last e's
    # GS px of air after its ink would put the ink left of the middle)
    printf '+ label {\n    left = %d top = 50%%+%d width = 100%% align = "center"\n' $((GS / 2)) $((BH / 2 + 18 * GS))
    printf '    font = "Sumi Regular %d" color = "#%s"\n' "$FS" "$INK_FAINT"
    printf '    text = "enter  boot     e  edit     c  console"\n}\n'
  } >"$GT/theme.txt"
  BOOT_CHANGED=0
  same() {   # same NEW INSTALLED — byte for byte; pictures pixel for pixel (an ImageMagick or
    local a b       # zlib update may encode the same picture differently): their pixel signatures
    R cmp -s "$1" "$2" && return 0
    [[ $1 == *.png ]] && R test -f "$2" || return 1
    a=$(R magick "$1" -format '%#' info: 2>/dev/null) b=$(R magick "$2" -format '%#' info: 2>/dev/null)
    [[ -n $a && $a == "$b" ]]
  }
  for f in "$GT"/*; do
    TOTAL=$((TOTAL + 1))
    same "$f" "$GRUB_THEME_DIR/${f##*/}" && continue
    if ((CHECK)); then DRIFT+=("$GRUB_THEME_DIR/${f##*/}"); continue; fi
    R install -D -m 0644 -o root -g root "$f" "$GRUB_THEME_DIR/${f##*/}"
    CHANGED+=("$GRUB_THEME_DIR/${f##*/}"); BOOT_CHANGED=1
  done
  # what an earlier theme put there and this one no longer makes goes (GRUB would still read
  # it: a select_n.png left over would draw over the chosen entry)
  while IFS= read -r f <&3; do
    [[ -e $GT/$f ]] && continue
    TOTAL=$((TOTAL + 1))
    if ((CHECK)); then DRIFT+=("$GRUB_THEME_DIR/$f: left over"); continue; fi
    R rm -f "$GRUB_THEME_DIR/$f"; CHANGED+=("$GRUB_THEME_DIR/$f removed"); BOOT_CHANGED=1
  done 3< <(R find "$GRUB_THEME_DIR" -maxdepth 1 -type f -printf '%f\n' 2>/dev/null)
  rm -rf "$GT"

  # the boot splash (Plymouth's script plugin, configs/setup/plymouth/sumi): after the menu, the same
  # ink, the bloody head and our name over a slim line, and the lock screen's box should a disk ask
  # for its password. It lives in the boot images, so a change remakes them (dracut, ~1 min) —
  # last of all, below: should dracut fail, the menu, the console and the rest are in place
  SPLASH_DIR=/usr/share/plymouth/themes/sumi SPLASH_CHANGED=0
  for f in "$REPO_DIR"/configs/setup/plymouth/sumi/*; do
    TOTAL=$((TOTAL + 1))
    same "$f" "$SPLASH_DIR/${f##*/}" && continue
    if ((CHECK)); then DRIFT+=("$SPLASH_DIR/${f##*/}"); continue; fi
    R install -D -m 0644 -o root -g root "$f" "$SPLASH_DIR/${f##*/}"
    CHANGED+=("$SPLASH_DIR/${f##*/}"); SPLASH_CHANGED=1
  done
  while IFS= read -r f <&3; do                      # (left overs go, as the menu's)
    [[ -e $REPO_DIR/configs/setup/plymouth/sumi/$f ]] && continue
    TOTAL=$((TOTAL + 1))
    if ((CHECK)); then DRIFT+=("$SPLASH_DIR/$f: left over"); continue; fi
    R rm -f "$SPLASH_DIR/$f"; CHANGED+=("$SPLASH_DIR/$f removed"); SPLASH_CHANGED=1
  done 3< <(R find "$SPLASH_DIR" -maxdepth 1 -type f -printf '%f\n' 2>/dev/null)
  # plymouthd.conf — the theme, shown at once (ShowDelay=0: never a wait over a black screen
  # first; its first frame comes once amdgpu loads — early: the driver is in the boot image —
  # and on amdgpu alone: one mode change, no flick). The whole file is written, never edited
  # line by line: plymouth-set-default-theme (and dracut, which asks it) finds the theme only
  # as the first key of [Daemon] — a ShowDelay put above it (a sed after [Daemon] did) made it
  # read "text", and dracut left the splash out of every boot image. Afterwards Plymouth's own tool
  # must name the theme, or this part fails (whatever a Plymouth update changes in its parser)
  PLY_CONF=/etc/plymouth/plymouthd.conf
  ply_want=$'# Administrator customizations go in this file\n# (fedokawaii: the sumi splash, shown at once — theme.sh writes this file)\n[Daemon]\nTheme=sumi\nShowDelay=0'
  TOTAL=$((TOTAL + 1))
  if [[ $(R cat "$PLY_CONF" 2>/dev/null) != "$ply_want" || $(R plymouth-set-default-theme 2>/dev/null) != sumi ]]; then
    if ((CHECK)); then DRIFT+=("$PLY_CONF: the sumi theme, shown at once")
    else
      printf '%s\n' "$ply_want" | R install -D -m 0644 -o root -g root /dev/stdin "$PLY_CONF"
      [[ $(R plymouth-set-default-theme 2>/dev/null) == sumi ]] \
        || die "Plymouth does not read the sumi theme from $PLY_CONF (plymouth-set-default-theme names \"$(R plymouth-set-default-theme 2>&1)\")"
      CHANGED+=("$PLY_CONF: the sumi theme, shown at once"); SPLASH_CHANGED=1
    fi
  fi
  # every kernel's boot image holds it (an image made before, or by a dracut that failed —
  # the installer's, a kernel update's — has Plymouth's text themes only: no splash). grep
  # reads lsinitrd's whole listing: `lsinitrd | grep -q` under pipefail failed whenever grep
  # stopped at its match (lsinitrd's SIGPIPE) — a splash that was there read as missing
  TOTAL=$((TOTAL + 1)) SPLASH_IMAGES=()
  for f in /boot/vmlinuz-*; do
    [[ -e $f && $f != */vmlinuz-0-rescue-* ]] || continue
    grep -q "usr/share/plymouth/themes/sumi/sumi.script" < <(R lsinitrd "/boot/initramfs-${f#/boot/vmlinuz-}.img" 2>/dev/null) \
      || SPLASH_IMAGES+=("/boot/initramfs-${f#/boot/vmlinuz-}.img")
  done
  if ((${#SPLASH_IMAGES[@]})); then
    if ((CHECK)); then DRIFT+=("boot images without the splash: ${SPLASH_IMAGES[*]}"); else SPLASH_CHANGED=1; fi
  fi

  # /etc/default/grub: the graphical menu with this theme, at the native mode
  grub_set() {   # grub_set KEY VALUE — one KEY=VALUE line, replaced or appended
    local cur
    TOTAL=$((TOTAL + 1))
    cur=$(R grep -m1 "^$1=" /etc/default/grub || true)
    [[ $cur == "$1=$2" ]] && return 0
    if ((CHECK)); then DRIFT+=("/etc/default/grub: $1=$2"); return 0; fi
    if [[ -n $cur ]]; then R sed -i "s|^$1=.*|$1=$2|" /etc/default/grub
    else printf '%s=%s\n' "$1" "$2" | R tee -a /etc/default/grub >/dev/null; fi
    CHANGED+=("/etc/default/grub: $1=$2"); BOOT_CHANGED=1
  }
  grub_set GRUB_THEME "\"$GRUB_THEME_DIR/theme.txt\""
  # gfxterm's own background, the theme's picture: once an entry is chosen GRUB leaves the menu
  # for its terminal, which it fills with black by default (the black box over the picture
  # while the system loads); with the same picture behind it, the screen does not change
  grub_set GRUB_BACKGROUND "\"$GRUB_THEME_DIR/background.png\""
  grub_set GRUB_TERMINAL_OUTPUT '"gfxterm"'
  # GRUB_TERMINAL sets the input and the output at once and wins over GRUB_TERMINAL_OUTPUT: an
  # install made over a serial console (Anaconda writes GRUB_TERMINAL="serial console") keeps
  # the menu in text, and grub2-mkconfig then leaves the theme out of grub.cfg every time.
  # It goes; the keyboard stays GRUB's default input (console)
  TOTAL=$((TOTAL + 1))
  if R grep -q '^GRUB_TERMINAL=' /etc/default/grub; then
    if ((CHECK)); then DRIFT+=("/etc/default/grub: GRUB_TERMINAL (it keeps the menu in text)")
    else R sed -i '/^GRUB_TERMINAL=/d' /etc/default/grub; CHANGED+=("/etc/default/grub: GRUB_TERMINAL removed (the graphical menu)"); BOOT_CHANGED=1; fi
  fi
  grub_set GRUB_GFXMODE "\"$MODE,auto\""
  grub_set GRUB_TIMEOUT "$((BOOT_MENU_SECONDS > 0 ? BOOT_MENU_SECONDS : 5))"
  # Fedora hides the menu unless the last boot failed (menu_auto_hide in grubenv)
  TOTAL=$((TOTAL + 1))
  autohide=$(R grub2-editenv - list | grep -c '^menu_auto_hide=' || true)   # (=1 hides it too, after a good boot)
  if ((BOOT_MENU_SECONDS > 0 && autohide > 0)); then
    if ((CHECK)); then DRIFT+=("grubenv: menu_auto_hide is set (the menu stays hidden)")
    else R grub2-editenv - unset menu_auto_hide; CHANGED+=("boot menu: shown for $BOOT_MENU_SECONDS s"); fi
  elif ((BOOT_MENU_SECONDS == 0 && autohide == 0)) && ! R test -s /var/lib/fedokawaii/other-os; then   # (beside another system: shown)
    if ((CHECK)); then DRIFT+=("grubenv: menu_auto_hide is not set")
    else R grub2-editenv - set menu_auto_hide=2; CHANGED+=("boot menu: hidden (Fedora's default)"); fi
  fi
  TOTAL=$((TOTAL + 1))
  # (grub.cfg names the theme as GRUB reaches it: ($root)/grub2/themes/… when /boot is a
  # partition of its own — the installer's Btrfs layout — and /boot/grub2/themes/… otherwise)
  if ((BOOT_CHANGED)) || ! R grep -q "${GRUB_THEME_DIR#/boot/}/theme.txt" /boot/grub2/grub.cfg; then
    if ((CHECK)); then DRIFT+=("/boot/grub2/grub.cfg (not regenerated with the theme)")
    else
      R grub2-mkconfig -o /boot/grub2/grub.cfg >>"$LOG_FILE" 2>&1 || die "grub2-mkconfig failed — see $LOG_FILE"
      boot_sync
      # (made, it must name the theme: a setting in /etc/default/grub or a script in
      # /etc/grub.d that keeps it out is said now, never left as drift every run)
      R grep -q "${GRUB_THEME_DIR#/boot/}/theme.txt" /boot/grub2/grub.cfg \
        || die "grub2-mkconfig made /boot/grub2/grub.cfg without the theme — /etc/default/grub (GRUB_TERMINAL_OUTPUT, GRUB_THEME) or /etc/grub.d keeps it out"
      CHANGED+=("/boot/grub2/grub.cfg (boot menu theme; next boot)")
    fi
  fi

  # text console: Terminus bold at the size of Fedora's own console font — 8×16 (240 × 67 at
  # 1080p); from 2160p up, where 8×16 is too small to read, 16×32
  CFONT=ter-v16b; ((MH >= 2160)) && CFONT=ter-v32b
  TOTAL=$((TOTAL + 1))
  if ! grep -qx "FONT=\"$CFONT\"" /etc/vconsole.conf 2>/dev/null; then
    if ((CHECK)); then DRIFT+=("/etc/vconsole.conf: FONT=\"$CFONT\"")
    else
      [[ -f /usr/lib/kbd/consolefonts/$CFONT.psf.gz ]] || die "console font $CFONT missing — run Update (it installs what the manifest gained)"
      if grep -q '^FONT=' /etc/vconsole.conf 2>/dev/null; then R sed -i "s|^FONT=.*|FONT=\"$CFONT\"|" /etc/vconsole.conf
      else printf 'FONT="%s"\n' "$CFONT" | R tee -a /etc/vconsole.conf >/dev/null; fi
      CHANGED+=("/etc/vconsole.conf: console font $CFONT (next boot)")
    fi
  fi

  # the boot images with the splash, last (above: why): a failure is still this part's ✘
  if ((SPLASH_CHANGED)); then
    log "the boot images: made again with the splash (dracut, about a minute)"
    R dracut -f --regenerate-all >>"$LOG_FILE" 2>&1 || die "dracut could not remake the boot images with the splash (see $LOG_FILE) — the boot menu and the console are in place; repair tries again"
    CHANGED+=("boot images remade with the splash (next boot)")
  fi
}
BOOT_FAILED=0
# a theme run that could not make the boot menu or console marks what it failed on (root's,
# beside dwl's mark): --check counts that part as optional until one of these changes
BOOT_MARK=/var/lib/fedokawaii/boot.failed
boot_sum() {
  { cat "$REPO_DIR/theme.sh" "$REPO_DIR/tools/grub-scene.py" "$REPO_DIR"/art/grub/* "$REPO_DIR"/configs/setup/plymouth/sumi/* "$REPO_DIR/configs/home/.config/fedokawaii/themes/dark/colors.sh"
    printf '%s\n' "$BOOT_MENU_SECONDS"; } 2>/dev/null | sha256sum | cut -d' ' -f1
}
run_boot() {   # boot_and_console in a subshell with errexit on; what it changed or found comes back
  local out saved rc t
  out=$(mktemp); saved=$(trap -p ERR)
  trap - ERR; set +e
  # shellcheck disable=SC2154  # rc is assigned inside the trap string
  # shellcheck disable=SC2034  # lvl is read inside the trap string
  ( set -e; lvl=$BASH_SUBSHELL
    trap 'rc=$?; ((BASH_SUBSHELL == lvl)) || exit $rc; failed_what "${FUNCNAME[0]:-main}:$LINENO"; _out "${C_RED}✘${C_RESET} boot menu / console: line $LINENO${FUNCNAME[0]:+ in ${FUNCNAME[0]}()}: ${FAILED_SHOW:0:160} (exit $rc)" >&2; exit $rc' ERR
    n=${#CHANGED[@]} d=${#DRIFT[@]}
    trap 'rm -rf "${GT:-}"; { echo "T$TOTAL"; for x in "${CHANGED[@]:n}"; do echo "C$x"; done; for x in "${DRIFT[@]:d}"; do echo "D$x"; done; } >"$out"' EXIT
    boot_and_console )
  rc=$?
  set -e; eval "$saved"
  while IFS= read -r t; do
    case $t in T*) TOTAL=${t#T} ;; C*) CHANGED+=("${t#C}") ;; D*) DRIFT+=("${t#D}") ;; esac
  done <"$out"
  rm -f "$out"
  if ((rc)); then
    BOOT_FAILED=1
    log "the boot menu and console were not themed (why: above, or $LOG_FILE) — the rest of the theme is in place"
  fi
  return 0
}

# ── 4. dwl keybindings + colours ─────────────────────────────────────────────
SRC=$TARGET_HOME/.local/src/dwl
if ((DWL_MINE)); then
  [[ -d $SRC ]] || die "dwl source missing at $SRC — run setup.sh first"
  place "$REPO_DIR/src/dwl/config.h" "$SRC/config.h" user
fi
# the source must be the pinned commit, whole (setup and update put it there: never three of
# its files moved by hand, which would build a mix of two versions) …
if ((DWL_MINE)) && [[ $(U git -C "$SRC" rev-parse HEAD 2>/dev/null) != "$DWL_COMMIT" ]]; then
  if ((CHECK)); then DRIFT+=("$SRC (not at DWL_COMMIT $DWL_COMMIT)")
  else die "dwl's source in $SRC is not at DWL_COMMIT ($DWL_TAG) — fedokawaii repair fetches it"; fi
fi
# … and carry the current src/dwl/dwl.patch: a newer repo may extend it (setup applied the
# version it had). Restore dwl's own files and apply this one.
TOTAL=$((TOTAL + 1))
if ((DWL_MINE)) && ! U git -C "$SRC" apply --reverse --check - <"$REPO_DIR/src/dwl/dwl.patch" >/dev/null 2>&1; then
  if ((CHECK)); then DRIFT+=("$SRC (src/dwl/dwl.patch not applied as it is now)")
  else
    U git -C "$SRC" checkout --quiet "$DWL_COMMIT" -- dwl.c client.h config.def.h
    U git -C "$SRC" apply - <"$REPO_DIR/src/dwl/dwl.patch" || die "src/dwl/dwl.patch does not apply to $DWL_COMMIT"
    CHANGED+=("$SRC: src/dwl/dwl.patch re-applied")
  fi
fi
# what /usr/local/bin/dwl was built from (repo config.h + patch, the pinned commit, the make
# options): stamped after a successful install, so a build that failed half-way, or one
# from older sources, is redone on the next run however the file times look
DWL_MARK=/var/lib/fedokawaii/dwl.sha256              # (root's: nothing of yours decides a rebuild)
DWL_SUM=$({ cat "$REPO_DIR/src/dwl/config.h" "$REPO_DIR/src/dwl/dwl.patch"; printf '%s\n' "$DWL_COMMIT" "${DWL_MAKE[@]}" "$(wlr_home)"; } | sha256sum)
DWL_SUM=${DWL_SUM%% *}
dwl_current() { [[ -x /usr/local/bin/dwl && $(cat "$DWL_MARK" 2>/dev/null) == "$DWL_SUM" ]]; }
TOTAL=$((TOTAL + 1))

# ── 4a. The browser: Firefox through kawa-browser ────────────────────────────
# Links go through Firefox's launcher entry, so it is copied to ~/.local/share/applications with
# its Exec lines pointing at ~/.local/bin/kawa-browser — made again whenever Firefox's own entry
# changes. (Its settings are the policy file, /etc/firefox/policies: configs/system, placed above.)
BROWSER_SYS_DESKTOP=/usr/share/applications/org.mozilla.firefox.desktop
BROWSER_USR_DESKTOP=$TARGET_HOME/.local/share/applications/org.mozilla.firefox.desktop
if [[ -r $BROWSER_SYS_DESKTOP ]]; then
  TOTAL=$((TOTAL + 1))
  BT=$(mktemp)
  sed -E "s#^Exec=firefox( |\$)#Exec=$TARGET_HOME/.local/bin/kawa-browser\1#" "$BROWSER_SYS_DESKTOP" >"$BT"
  if cmp -s "$BT" "$BROWSER_USR_DESKTOP"; then :
  elif ((CHECK)); then DRIFT+=("$BROWSER_USR_DESKTOP (the browser's launcher entry)")
  else
    uinstall 0644 "$BT" "$BROWSER_USR_DESKTOP"
    CHANGED+=("$BROWSER_USR_DESKTOP (the browser starts through kawa-browser)")
  fi
  rm -f "$BT"
fi
# ── 4b. Firefox's colours (S183) ───────────────────────────────────────────────
# Firefox keeps its own layout and font; its colours come from firefox/userChrome.css (built from the
# palette, both modes in one file: the system's color-scheme picks, as kawa-theme sets it), linked into
# the profile Firefox opens: its install's own (profiles.ini's [Install…] Default=, which Firefox makes
# and keeps for itself; a profile beside it is never opened), under ~/.mozilla/firefox while that folder
# exists, else ~/.config/mozilla/firefox (Firefox 147+, bugzilla.mozilla.org/259356 comment 228, read
# 23 Nov 2026). With no profile yet Firefox makes it: one start with no window, its add-ons in with it, then the link.
FX_SRC=$TARGET_HOME/.config/fedokawaii/firefox/userChrome.css
FX_CONTENT=$TARGET_HOME/.config/fedokawaii/firefox/userContent.css
FX_DIR=$TARGET_HOME/.mozilla/firefox
[[ -d $FX_DIR ]] || FX_DIR=$TARGET_HOME/.config/mozilla/firefox
fx_profile() {   # the folder of the profile Firefox opens, or nothing
  local p=
  [[ -f $FX_DIR/profiles.ini ]] && p=$(sed -n '/^\[Install/,/^$/{/^Default=/{s///p;q}}' "$FX_DIR/profiles.ini")
  if [[ -n $p && -d $FX_DIR/$p ]]; then printf '%s' "$p"; fi
}
TOTAL=$((TOTAL + 1))
FX_PROFILE=$(fx_profile)
if [[ -z $FX_PROFILE ]] && command -v firefox >/dev/null && ! ((CHECK)); then
  # (it runs until the policy's add-ons are in, a minute at most: an add-on opens its welcome page once, the moment
  # it is installed — here, where nobody sees it, so that his first window is one blank tab: S119.4)
  # shellcheck disable=SC2016   # (the user's shell expands it)
  U timeout 90 bash -c 'firefox --headless --no-remote about:blank & p=$!
    for ((i = 0; i < 120; i++)); do
      kill -0 $p 2>/dev/null || break
      x=("$HOME"/.mozilla/firefox/*/extensions/*.xpi "$HOME"/.config/mozilla/firefox/*/extensions/*.xpi)
      n=0; for f in "${x[@]}"; do [[ -e $f ]] && ((++n)); done
      ((n >= $1)) && { sleep "${FK_FX_WAIT:-5}"; break; }
      sleep 0.5
    done
    kill -TERM $p 2>/dev/null; wait $p' fx "$(grep -c '"force_installed"' /etc/firefox/policies/policies.json 2>/dev/null || true)" >>"$LOG_FILE" 2>&1 || true
  FX_DIR=$TARGET_HOME/.mozilla/firefox; [[ -d $FX_DIR ]] || FX_DIR=$TARGET_HOME/.config/mozilla/firefox
  FX_PROFILE=$(fx_profile)
  [[ -n $FX_PROFILE ]] && CHANGED+=("$FX_DIR/$FX_PROFILE (Firefox's profile, made by Firefox)")
fi
if [[ -n $FX_PROFILE ]]; then
  if [[ $(readlink "$FX_DIR/$FX_PROFILE/chrome/userChrome.css" 2>/dev/null) != "$FX_SRC" ]]; then
    if ((CHECK)); then DRIFT+=("$FX_DIR/$FX_PROFILE/chrome/userChrome.css (Firefox's colours)")
    else U mkdir -p "$FX_DIR/$FX_PROFILE/chrome"; U ln -sfn "$FX_SRC" "$FX_DIR/$FX_PROFILE/chrome/userChrome.css"
      CHANGED+=("$FX_DIR/$FX_PROFILE/chrome/userChrome.css → the palette")
    fi
  fi
  if [[ $(readlink "$FX_DIR/$FX_PROFILE/chrome/userContent.css" 2>/dev/null) != "$FX_CONTENT" ]]; then
    if ((CHECK)); then DRIFT+=("$FX_DIR/$FX_PROFILE/chrome/userContent.css (about:blank's paper)")
    else U mkdir -p "$FX_DIR/$FX_PROFILE/chrome"; U ln -sfn "$FX_CONTENT" "$FX_DIR/$FX_PROFILE/chrome/userContent.css"
      CHANGED+=("$FX_DIR/$FX_PROFILE/chrome/userContent.css → the palette")
    fi
  fi
  FX_USER='user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);'
  if ! grep -qF "$FX_USER" "$FX_DIR/$FX_PROFILE/user.js" 2>/dev/null; then
    if ((CHECK)); then DRIFT+=("$FX_DIR/$FX_PROFILE/user.js (the stylesheet switch)")
    else printf '%s\n' "$FX_USER" | U tee -a "$FX_DIR/$FX_PROFILE/user.js" >/dev/null; CHANGED+=("$FX_DIR/$FX_PROFILE/user.js")
    fi
  fi
elif ((CHECK)) && command -v firefox >/dev/null; then
  DRIFT+=("Firefox's profile (not made: its colours wait for it)")
fi
retire .local/share/applications/helium.desktop 'Helium'
retire .local/bin/brave-origin 'Brave Origin'
# (the night the browser changed, stale names led to it until this ran: a link, nothing else)
if [[ -L /usr/bin/brave-origin-stable ]]; then R rm -f /usr/bin/brave-origin-stable || true; fi
retire .local/share/applications/brave-origin.desktop 'brave'
retire .local/share/applications/com.brave.Origin.desktop 'brave'

# ── 4d. Syncplay: watching together ──────────────────────────────────────────
# ~/.config/syncplay.ini is Syncplay's own: it writes the whole file again whenever you change
# something (a room given with -r, its window's settings). So only what is missing or empty
# is filled in here: Syncplay's public server (syncplay.pl, port 8999, its default), your
# login name (no room: you type the one your friends type, each time — the form keeps the
# last one you typed), mpv as the player, ~/downloads to find the room's file in by its name, and no
# update checks (dnf brings new versions), and its words on the film (chat, "connected to…")
# in mpv's own on-screen font — Syncplay's default, sans-serif, counts as unset, so they never
# change font a second after the film opens (mpv's script-opts/syncplayintf.conf sets the same
# for the moment before Syncplay has told mpv). Every other value already there stays as it is.
SYNCPLAY_INI=$TARGET_HOME/.config/syncplay.ini
TOTAL=$((TOTAL + 1))
if [[ -L $SYNCPLAY_INI ]]; then
  log "$SYNCPLAY_INI is a link — Syncplay's settings left as they are"
elif SP=$(U python3 -I - "$SYNCPLAY_INI" "$TARGET_USER" "$TARGET_HOME" "$CHECK" <<'PY'
import configparser, os, sys
path, user, home, check = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4] == "1"
want = {("server_data", "host"): "syncplay.pl", ("server_data", "port"): "8999",
        ("client_settings", "name"): user, ("client_settings", "playerpath"): "/usr/bin/mpv",
        ("client_settings", "mediasearchdirectories"): repr([home + "/downloads"]),
        ("general", "checkforupdatesautomatically"): "False",
        ("gui", "chatinputfontfamily"): "JetBrainsMono Nerd Font", ("gui", "chatoutputfontfamily"): "JetBrainsMono Nerd Font"}
cfg = configparser.RawConfigParser(strict=False)        # (as Syncplay reads it: a doubled %% stays)
try:
    with open(path, encoding="utf-8-sig") as f:
        cfg.read_file(f)
except FileNotFoundError:
    pass
except (configparser.Error, UnicodeError):
    sys.exit(4)
unset = ("", "None", "{}", "[]")
# (the gui's fonts: Syncplay's sans-serif, and the face the terminal had before JetBrains Mono Nerd Font — ours, gone)
gaps = [k for k in want if cfg.get(*k, fallback="").strip() in unset + (("sans-serif", "UDEV Gothic NF") if k[0] == "gui" else ())]
print(", ".join(k[1] for k in gaps))
if check or not gaps:
    sys.exit(3 if gaps else 0)
for sec, key in gaps:
    if not cfg.has_section(sec):
        cfg.add_section(sec)
    cfg.set(sec, key, want[sec, key].replace("%", "%%"))
tmp = path + ".kawa"
with open(os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), "w", encoding="utf-8") as f:
    cfg.write(f)                                         # (600: a server password may join it)
if os.path.exists(path):
    os.chmod(tmp, os.stat(path).st_mode & 0o777)
os.replace(tmp, path)
PY
); then
  [[ -n $SP ]] && CHANGED+=("$SYNCPLAY_INI (Syncplay: $SP)")
else
  case $? in
    3) DRIFT+=("$SYNCPLAY_INI (Syncplay: $SP not set)") ;;
    *) log "$SYNCPLAY_INI does not read as Syncplay's settings — left as it is" ;;
  esac
fi

# ── 4b. the desktop's own C helpers (src/, built with the tools that build dwl) ──
#   kawa-clipkeep  keeps a copy on the clipboard after the app it came from is closed
#   kawa-saver     the screensaver (and the lock behind it: away 15 minutes, kawa-idle)
#   kawa-lockmod   the lock screen's keys and wake guard (a gtklock module, GTK 3's headers)
#   kawa-rgb       every light, one steady red: a service of the system's (root takes the built file)
# Built as you whenever their sources change; the hash of what each was built from is
# kept beside the state, so a re-run knows without rebuilding. Parts of the desktop like
# dwl: one that does not build stops the theme run.
TOOLS=(kawa-clipkeep kawa-saver kawa-lockmod)
((DWL_MINE == 0)) || TOOLS+=(kawa-rgb)        # (the system's own, as dwl: the desktop user's to build)
tool_dest() { case $1 in kawa-lockmod) echo "$TARGET_HOME/.local/lib/fedokawaii/$1.so" ;; kawa-rgb) echo /usr/local/bin/kawa-rgb ;; *) echo "$TARGET_HOME/.local/bin/$1" ;; esac; }
tool_sum() { local s x f=() d=$REPO_DIR/src/$1
  for x in "$d/Makefile" "$d"/*.c "$d"/*.h "$d"/*.xml; do [[ -f $x ]] && f+=("$x"); done
  s=$(cat "${f[@]}" | sha256sum); printf '%s' "${s%% *}"; }
tool_current() { [[ -f $(tool_dest "$1") && $(cat "$STATE/$1.sha256" 2>/dev/null) == "$(tool_sum "$1")" ]]; }
TOTAL=$((TOTAL + ${#TOOLS[@]}))
if ((CHECK)); then
  # the boot menu and console, the part the theme run carries on without (it says so): one it
  # could not make is a warning, not drift — else verify's final check would stop setup on it
  # for good. (Only while what it failed on is unchanged: changed, the theme run tries again.)
  OPTIONAL=() d0=${#DRIFT[@]}
  run_boot
  if ((BOOT_FAILED)); then OPTIONAL+=("boot menu / console: could not be compared (theme.sh --check says why)")
  elif ((${#DRIFT[@]} > d0)) && [[ $(cat "$BOOT_MARK" 2>/dev/null) == "$(boot_sum)" ]]; then
    for x in "${DRIFT[@]:d0}"; do OPTIONAL+=("$x — the theme run could not make it (its log says why)"); done
    DRIFT=("${DRIFT[@]:0:d0}")
  fi
  for t in "${TOOLS[@]}"; do
    tool_current "$t" || DRIFT+=("$(tool_dest "$t") (not built from src/$t)")
  done
  [[ $(U /usr/local/bin/dwl -v 2>&1) == *"${DWL_TAG#v}"* ]] || DRIFT+=("/usr/local/bin/dwl (not $DWL_TAG)")
  ((DWL_MINE == 0)) || dwl_current || DRIFT+=("/usr/local/bin/dwl (not built from src/dwl as it is now)")
  # (the wallpaper pack depends on the network: verify.sh reports it as a warning instead)
  if ((${#DRIFT[@]})); then
    printf '%s✘%s %d of %d files differ from the repo:\n' "$C_RED" "$C_RESET" "${#DRIFT[@]}" "$TOTAL"
    printf '  %s\n' "${DRIFT[@]}"
  else
    printf '%s✔ theme in sync — %d files match the repo%s\n' "$C_OK" "$TOTAL" "$C_RESET"
  fi
  if ((${#OPTIONAL[@]})); then
    printf '%s! %snot made here (repair, or the next theme run, tries again):%s\n' "$C_GOLD" "${DRIFT[*]:+and }" "$C_RESET"
    printf '  %s\n' "${OPTIONAL[@]}"
  fi
  ((${#DRIFT[@]} == 0)) || exit 3            # (3: it ran, and things differ — 1 is an error)
  ((${#OPTIONAL[@]} == 0)) || exit 4         # (4: in sync but for the boot menu and console)
  exit 0
fi

hdr "Fedokawaii theme → $TARGET_USER"
if ((DWL_MINE)) && ! dwl_current; then
  # against dwl's own copy of wlroots (lib/common.sh), made now if setup predates it
  wlr_kept || R bash -c '. "$1/lib/common.sh"; DWL_WLROOTS=$2; wlr_keep' _ "$REPO_DIR" "$DWL_WLROOTS" \
    || die "dwl cannot be built: no copy of wlroots $DWL_WLROOTS, and this Fedora no longer ships it — the dwl you have stays"
  mapfile -t DWL_ARGS < <(dwl_make_args)
  # built by you, from clean (make does not notice a changed WLR_LIBS), and only the one
  # file taken in by root (take_built): root runs nothing in your folders
  U make -C "$SRC" clean >>"$LOG_FILE" 2>&1
  U make -C "$SRC" -j"$(nproc)" "${DWL_ARGS[@]}" >>"$LOG_FILE" 2>&1 || die "dwl failed to build with src/dwl/config.h — see $LOG_FILE"
  # (as root: run as yourself, theme.sh gets there through sudo — R)
  R env TARGET_USER="$TARGET_USER" TARGET_HOME="$TARGET_HOME" TARGET_UID="$TARGET_UID" \
    bash -c '. "$1/lib/common.sh"; take_built "$2" /usr/local/bin/dwl 0755' _ "$REPO_DIR" "$SRC/dwl" \
    || die "dwl failed to install — see $LOG_FILE"
  printf '%s\n' "$DWL_SUM" | R bash -c '. "$1/lib/common.sh"; write_file "$2" 0644' _ "$REPO_DIR" "$DWL_MARK"
  CHANGED+=("/usr/local/bin/dwl (rebuilt)")
  ok "dwl rebuilt with src/dwl/config.h (takes effect at next login)"
fi
for t in "${TOOLS[@]}"; do
  tool_current "$t" && continue
  VB=$(U mktemp -d)
  tar -C "$REPO_DIR/src/$t" -cf - . | U tar -C "$VB" -xf - --no-same-owner   # (unpacked by you)
  # (what root hands on goes through a pipe, never through a file in your folder)
  U make -s -C "$VB" O="$VB" >>"$LOG_FILE" 2>&1 || { U rm -rf "$VB"; die "$t failed to build from src/$t — see $LOG_FILE"; }
  if [[ $(tool_dest "$t") == /usr/local/bin/* ]]; then
    # (a service of the system's: root takes the one file in, as it does dwl)
    R env TARGET_USER="$TARGET_USER" TARGET_HOME="$TARGET_HOME" TARGET_UID="$TARGET_UID" \
      bash -c '. "$1/lib/common.sh"; take_built "$2" "$3" 0755' _ "$REPO_DIR" "$VB/$t" "$(tool_dest "$t")" \
      || die "$t failed to install — see $LOG_FILE"
  else
    U cat -- "$VB/$t" | uinstall 0755 /dev/stdin "$(tool_dest "$t")"
  fi
  tool_sum "$t" | uinstall 0644 /dev/stdin "$STATE/$t.sha256"
  CHANGED+=("$(tool_dest "$t") (built)")
  U rm -rf "$VB"
done

# ── 5. derived state ─────────────────────────────────────────────────────────
if changed /etc/dconf/; then R dconf update; ok "dconf defaults compiled"; fi
# the lights: the tool, its units, its colours changed, or the service not enabled (it was, once)
if changed kawa-rgb || changed /etc/fedokawaii/rgb.conf || ! R systemctl is-enabled --quiet kawa-rgb.service; then
  R systemctl daemon-reload
  R systemctl enable --quiet kawa-rgb.service kawa-rgb-sleep.service
  R systemctl restart kawa-rgb.service
  ok "the lights: one steady red (kawa-rgb)"
fi
# new rules or the icon font: its folder touched first — a font rewritten in place leaves the
# folder's mtime as it was, and fontconfig would go on serving the cache of the old one
if changed /.local/share/fonts/; then U touch "$TARGET_HOME/.local/share/fonts"; fi
if changed /fontconfig/ || changed /.local/share/fonts/; then U fc-cache -f; fi
# (a face replaced under the running bar and notices: they start again — session_fonts_reload)
if changed /.local/share/fonts/; then session_fonts_reload; fi
# neovim's plugins when their list or their lock changed: each at the lock's commit, what is off
# the list gone (the lock is this toolkit's: tested together, setup.sh nvim_restore)
if { changed /nvim/lua/plugins/ || changed /nvim/lazy-lock.json; } && [[ -f $TARGET_HOME/.config/nvim/init.lua ]]; then
  U timeout 900 nvim --headless '+Lazy! restore' '+Lazy! clean' '+Lazy! load nvim-treesitter' '+lua require("config.prefetch").sync()' +qa >>"$LOG_FILE" 2>&1 \
    && ok "neovim's plugins at their lock's commits, its parsers as listed"
fi
# API keys live only here, read into the environment by the shell: yours alone (600)
SECRETS=$TARGET_HOME/.config/fedokawaii/secrets.sh
if [[ ! -f $SECRETS ]]; then uinstall 0600 /dev/null "$SECRETS"
elif [[ $(stat -c %a "$SECRETS") != 600 ]]; then
  U chmod 600 "$SECRETS"; CHANGED+=("$SECRETS (made private again: chmod 600)")
fi
# the terminal's see-through ground (foot.ini's last include): made once, on — then the
# setting is yours (Super+Shift+U → transparency, kawa-glass), never written here again
GLASS=$STATE/foot-glass.ini
[[ -f $GLASS ]] || uinstall 0644 <(printf '%s\n' "# ~/.local/state/fedokawaii/foot-glass.ini — the terminal's see-through ground (kawa-glass;" \
  "# Super+Shift+U → transparency). 1 is opaque. Read by foot.ini's last include." \
  "[colors-dark]" "alpha=0.99" "[colors-light]" "alpha=0.99") "$GLASS"
# (~/dojo: where your projects go — and where Agents, herdr, opens: its launcher entry
# starts there, and a window cannot start in a folder that is not)
U mkdir -p "$TARGET_HOME/.local/share/fedokawaii/wallpapers" "${HOME_DIRS[@]/#/$TARGET_HOME/}"
# the drawn wallpaper and the old lock's picture, from before (the wallpapers are the pack's
# and your own, at full quality; the lock draws its own): their files go
U rm -f "$TARGET_HOME"/.local/share/fedokawaii/{dark,light}/{pattern,scene,lock}.{xpm,png} \
  "$TARGET_HOME"/.local/share/fedokawaii/{dark,light}/{padlock,seal-[1-7]}.png \
  "$TARGET_HOME"/.cache/fedokawaii/lock-{dark,light}.png{,.src}   # (the lock before its scene: its pictures, the wallpaper shaded)
# the wallpaper cache from before (~/.cache/kawa-wallpaper: now ~/.cache/fedokawaii's
# wallpaper-screens and wallpaper-previews)
U rm -rf "$TARGET_HOME/.cache/kawa-wallpaper"
# the wallpaper pack: fetched once (pictures already here are skipped), then drawn ahead for
# the monitor — each picture at the screen's exact size, and as the picker's preview — all
# cores at once, its progress in the log as it goes: the first login has nothing left to draw
if [[ $WALLPAPER_PACK == yes ]]; then
  if wp=$(U kawa-wallpaper --pack 2>&1 | tee -a "$LOG_FILE"; exit "${PIPESTATUS[0]}"); then
    ok "wallpaper pack ready ($(grep '^wallpaper pack:' <<<"$wp"))"
  else log "wallpaper pack: some pictures could not be fetched or drawn — re-run theme.sh later (details: $LOG_FILE)"; fi
  if wp=$(grep -E '^wallpaper cache: ([0-9]+ pictures drawn|no monitor)' <<<"$wp"); then log "$wp"; fi
fi
# GTK, libadwaita and the portal take the theme from your dconf settings, not a file
U kawa-theme settings || log "GTK settings follow the theme at your next login (no user D-Bus now)"
# the prompt and aliases come from ~/.bashrc.d, which Fedora's ~/.bashrc reads; one
# that does not (replaced by hand, or by a dotfiles tool) gets Fedora's few lines added
if ! grep -qs 'bashrc.d' "$TARGET_HOME/.bashrc"; then
  U tee -a "$TARGET_HOME/.bashrc" >/dev/null <<'RC' || die "could not add ~/.bashrc.d to ~/.bashrc"

# ~/.bashrc.d — added by Fedokawaii's theme.sh (the lines of Fedora's /etc/skel/.bashrc)
if [ -d ~/.bashrc.d ]; then
    for rc in ~/.bashrc.d/*; do
        if [ -f "$rc" ]; then
            . "$rc"
        fi
    done
fi
unset rc
RC
  # shellcheck disable=SC2088  # literal ~ in a message
  log "~/.bashrc did not read ~/.bashrc.d — Fedora's lines for that are added at its end"
fi
# root (sudo -i, su -) gets the same prompt: its ~/.bashrc reads the owner's prompt file in
# place (that file finds its icons and corner by BASH_SOURCE; EUID gives it the #). Only as
# root (or into FEDOKAWAII_ROOT_HOME, which the tests use): a user run has no sudo to write /root
ROOT_HOME=${FEDOKAWAII_ROOT_HOME:-}
[[ -z $ROOT_HOME && $EUID -eq 0 ]] && ROOT_HOME=$(getent passwd root | cut -d: -f6)
if ((CHECK == 0)) && [[ -n $ROOT_HOME && -d $ROOT_HOME && $TARGET_HOME != "$ROOT_HOME" ]]; then
  rb=$ROOT_HOME/.bashrc
  want=$(printf '%s\n' '# >>> fedokawaii prompt (theme.sh; removed with this block)' \
    "[ -r $TARGET_HOME/.bashrc.d/fedokawaii.sh ] && . $TARGET_HOME/.bashrc.d/fedokawaii.sh" \
    '# <<< fedokawaii prompt')
  have=$(sed -n '/^# >>> fedokawaii prompt/,/^# <<< fedokawaii prompt/p' "$rb" 2>/dev/null) || have=''   # (no ~/.bashrc there yet: made below)
  if [[ $have != "$want" ]]; then
    sed -i '/^# >>> fedokawaii prompt/,/^# <<< fedokawaii prompt/d' "$rb" 2>/dev/null || true
    printf '\n%s\n' "$want" >>"$rb" || die "could not add the prompt to $rb"
    log "root's $rb reads the owner's prompt"
  fi
fi

# ── 6. live session: reload what can reload ─────────────────────────────────
if pgrep -u "$TARGET_UID" -x dwl >/dev/null; then
  RT=/run/user/$TARGET_UID
  # (a glob, not find: root cannot read the document portal's FUSE mount in $RT, and find's
  # "Permission denied" on it ended the whole theme run there, before the boot part)
  WD=""; for s in "$RT"/wayland-*; do [[ -S $s ]] || continue; WD=${s##*/}; break; done
  # (each in a scope of your own service manager: what it starts for the session — the wallpaper's
  # swaybg — lives in your tree, never in the sudo session this run came in by)
  live() { U env WAYLAND_DISPLAY="$WD" systemd-run --user --scope --quiet --collect -- "$@" >/dev/null 2>&1 || true; }
  live kawa-display
  live kawa-theme apply                    # terminals, bar, notifications, GTK, Qt, wallpaper
  log "reloaded the theme in the running session (new fonts, foot settings and dwl apply at next login)"
fi
# ── 6b. the clean mic, out of a sound server that started with it ────────────
# 60-clean-mic.conf is retired above, but a PipeWire that read it at its start keeps the node
# until it restarts — and a default input named clean_mic would then be no microphone. So the
# default goes back to the raw microphone it listened to, and the sound server restarts to let
# the node go — only while no program holds a sound stream, playing or paused (a call, a song,
# a video paused in the browser would lose its sound); else the session's next start restarts
# it before anything plays (~/.local/state/fedokawaii/sound-restart, autostart.sh). A program's
# stream names its program (application.name); the desktop's own — the clean mic's two, Share's —
# do not
if CM=$(U timeout 10 pw-dump 2>/dev/null) \
   && jq -e 'any(.[]; .type == "PipeWire:Interface:Node" and .info.props["node.name"] == "clean_mic")' >/dev/null <<<"$CM"; then
  CM_RAW=$(jq -r '[.[] | select(.type == "PipeWire:Interface:Node")] as $n
    | ([.[] | select(.type == "PipeWire:Interface:Metadata" and .props["metadata.name"] == "default")
        | .metadata[]? | select(.key == "default.audio.source") | .value.name] | .[0] // "") as $src
    | ($n | map(select(.info.props["node.name"] == "clean_mic.capture")) | .[0].id // -1) as $cap
    | ([.[] | select(.type == "PipeWire:Interface:Link") | .info
        | select(.["input-node-id"] == $cap) | .["output-node-id"]] | .[0]) as $heard
    | select($src == "clean_mic")
    | $heard // ($n | map(select(.info.props["media.class"] == "Audio/Source" and .info.props["node.name"] != "clean_mic")
                          ) | sort_by(-(.info.props["priority.session"] // 0)) | .[0].id) // empty' <<<"$CM") || CM_RAW=""
  if [[ $CM_RAW =~ ^[0-9]+$ ]]; then U wpctl set-default "$CM_RAW" || true; fi
  if jq -e 'any(.[]; .type == "PipeWire:Interface:Node" and .info.props["application.name"] != null
        and ((.info.props["media.class"] // "") | startswith("Stream/")))' >/dev/null <<<"$CM"; then
    U mkdir -p "$TARGET_HOME/.local/state/fedokawaii" && U touch "$TARGET_HOME/.local/state/fedokawaii/sound-restart"
    log "the clean mic goes at your next login (a program holds a sound stream now: the sound server is left running)"
  elif U systemctl --user restart pipewire.socket pipewire.service wireplumber.service; then
    ok "the clean mic is out of the sound server (restarted: no program held a sound stream)"
  else
    U mkdir -p "$TARGET_HOME/.local/state/fedokawaii" && U touch "$TARGET_HOME/.local/state/fedokawaii/sound-restart"
    log "the clean mic goes at your next login (the sound server did not restart now)"
  fi
fi
run_boot                                   # 3b + 3c, contained (see above): they apply at the next boot
if ((BOOT_FAILED)); then
  boot_sum | R bash -c '. "$1/lib/common.sh"; write_file "$2" 0644' _ "$REPO_DIR" "$BOOT_MARK" || true
elif [[ -e $BOOT_MARK ]]; then R rm -f -- "$BOOT_MARK"; fi

if ((${#CHANGED[@]})); then
  ok "${#CHANGED[@]} of $TOTAL files updated:"; printf '    %s\n' "${CHANGED[@]/#$TARGET_HOME/\~}" | tee -a "$LOG_FILE"
  [[ -d $BACKUP ]] && log "previous versions: ${BACKUP/#$TARGET_HOME/\~}"
else
  ok "all $TOTAL files already in sync"
fi
# the backups: the newest ten runs kept (each folder holds only what that run replaced)
prune_theme_backups U >/dev/null
# (the fixer's kept edits on what setup, not this run, writes: /etc's files — lib/update/fixer.sh)
if [[ -n $(compgen -G '/var/lib/fedokawaii/update/fixes/*.json') && -x /usr/local/sbin/kawa-fixer ]]; then
  R /usr/local/sbin/kawa-fixer reapply --fixes /var/lib/fedokawaii/update/fixes --home "$TARGET_HOME" --root / >>"$LOG_FILE" 2>&1 || log "the fixer's kept edits could not be laid over /etc's files"
fi
T=$(mktemp); date '+%F %T' >"$T"; uinstall 0644 "$T" "$STATE/theme-applied"; rm -f "$T"
