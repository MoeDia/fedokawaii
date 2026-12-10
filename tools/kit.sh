#!/usr/bin/env bash
# tools/kit.sh — the desktop's real surfaces rendered off-screen, to be measured (tools/px.py) and
# compared: a headless dwl on the real GPU (tools/hl-dwl.sh) on a flat ground (the theme's own, no wallpaper),
# the real apps with the installed configs — but from a throw-away home: copies of what theme.sh
# installed in ~/.config (and ~/.bashrc), empty caches and state, the scripts and fonts linked.
# Nothing of the session or of the real home is written; the live theme stays as it is.
#   bash tools/kit.sh [--theme dark|light] [--fontdir DIR] [--font "NAME=FAMILY"]…
#                     [--edit "FILE:SED"]… [--out DIR] SCENE…
#     --fontdir  extra fonts (a candidate's files) seen by every app in the kit
#     --font     NAME (as the configs call it: "Sumi UI", "Sumi Term") drawn with FAMILY instead
#     --edit     sed SED applied to the kit's copy of FILE (under ~/.config, or .bashrc): sizes …
#     --themes   a trial palette's files (tools/build-themes.py --palette P --out DIR) in place
#                of the installed ones: the theme folders, foot's colours, GTK, nvim's colours
#     --tui      "COLSxROWS:FILE" — the tui scene: a floating terminal that size running the
#                script FILE (a mock screen, a screen under work), shot when it has drawn
#                (--tui-wait S: S seconds in, default 3 — a screen several keys deep, may need more)
#     --play     FILE — the play scene: FILE run inside, in the words of tools/kit-play.sh (the
#                pointer, the keys, shots by name): a menu opened by a click, hovered, used
#     --time     the longest the whole run may take, seconds (default 120: a long play needs more)
#     --bin      DIR first on the kit's PATH (the repository's bin/: its scripts tried before
#                they are applied, and configs/setup/fedokawaii as fedokawaii: Super+U in the menus'
#                size; everything else stays the installed state)
#     --dwl      the dwl binary (default tools/dwl-today.sh's: the repository's patch; the session's
#                own: /usr/local/bin/dwl)
#     --repo-art the repository's drawn files in place of the installed ones: icons.sh, the icon
#                fonts, the theme folders (what build-icons.py and build-themes.py just wrote),
#                Sumi UI (build-fonts.py's) and its air (width.sh), the pixel faces' fontconfig
#                rules, every program's own settings (waybar's, mako's, yazi's, neovim's …), notes.lua, the key sheets, the text screens' grammar (screen.sh,
#                fzf.opts), the shell's prompt
#     --wall     FILE, a picture of the screen's size, in place of the flat ground
#     --tree     DIR (tools/kit-tree.sh makes it) the tree with nothing applied: DIR/home in place
#                of the installed home, DIR/bin's dwl, mako, foot and yazi, the repository's fonts
#     SCENE      bar · notice · launcher · term · quick (Super+X) · system (Super+U, the short menu) · tui (--tui) · play (--play) · full (default: bar notice term full)
# Shots → OUT (default /dev/shm/r27/kit/THEME)/SCENE.png. Exit 0 · 1 a scene failed · 2 misuse.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
theme=dark out="" fontdir="" fonts=() edits=() scenes=() themes="" tui="" tui_wait=3 play="" limit=120 bin="" dwl_bin="" repo_art=0 tree="" wall=""
while (($#)); do
  case $1 in
    --theme) theme=$2; shift 2 ;;
    --fontdir) fontdir=$(realpath "$2"); shift 2 ;;
    --font) fonts+=("$2"); shift 2 ;;
    --edit) edits+=("$2"); shift 2 ;;
    --themes) themes=$(realpath "$2"); shift 2 ;;
    --out) out=$2; shift 2 ;;
    --tui) tui=$2; shift 2 ;;
    --tui-wait) tui_wait=$2; shift 2 ;;
    --play) play=$(realpath "$2"); shift 2 ;;
    --time) limit=$2; shift 2 ;;
    --bin) bin=$(realpath "$2"); shift 2 ;;
    --dwl) dwl_bin=$(realpath "$2"); shift 2 ;;
    --repo-art) repo_art=1; shift ;;
    --wall) wall=$(realpath "$2"); shift 2 ;;
    --tree) tree=$(realpath "$2"); bin=$tree/bin dwl_bin=$tree/bin/dwl; shift 2 ;;
    -h|--help) sed -n '2,/^set -u/{/^set -u/d;s/^# \{0,1\}//;p}' "$0"; exit 0 ;;
    -*) echo "kit: unknown option $1" >&2; exit 2 ;;
    *) scenes+=("$1"); shift ;;
  esac
done
[[ $theme == @(dark|light) ]] || { echo "kit: --theme dark|light" >&2; exit 2; }
((${#scenes[@]})) || scenes=(bar notice term full)
# (the repository's dwl found here, under the real home: hl-dwl.sh runs with the kit's HOME, where
# dwl-today.sh finds no ~/.local/src/dwl)
[[ -n $dwl_bin ]] || dwl_bin=$(bash "$here/dwl-today.sh") || exit 2
out=$(realpath -m -- "${out:-/dev/shm/r27/kit/$theme}")   # (absolute: the kit runs in its own home)
mkdir -p "$out"
K=$(mktemp -d /tmp/kit.XXXXXX)
trap 'rm -rf "$K"' EXIT
h=$K/home
mkdir -p "$h/.config" "$h/.cache" "$h/.local/state" "$h/.local/share"
home_from_tree() {
  cp -a "$tree/home/." "$h/"
  grep -rlIZ /home/fkuser "$h" | xargs -0 -r sed -i "s|/home/fkuser|$h|g"
  # (the home's ~/.local/bin/yazi is the installer world's stand-in, a version line and out: a
  # shell that puts ~/.local/bin first — a dialog's terminal — ran it, and the file picker shut at once)
  local b
  for b in "$tree"/bin/*; do
    [[ $b != *.built && -e $h/.local/bin/${b##*/} ]] && ln -sfn "$b" "$h/.local/bin/${b##*/}"
  done
  # (the stand-ins the tree builds nothing for — lazygit, bluetui, satty: a #!/bin/sh that only echoes
  # a version — become the installed program, else lazygit's window shut at once)
  for b in "$h"/.local/bin/*; do
    [[ -f $b && ! -L $b && $(stat -c %s "$b") -lt 200 && -x $HOME/.local/bin/${b##*/} ]] || continue
    [[ $(sed -n 1p "$b") == '#!/bin/sh' ]] && ! grep -qv -e '^#!/bin/sh$' -e '^echo ' "$b" \
      && ln -sfn "$HOME/.local/bin/${b##*/}" "$b"
  done
  # (the tree's home has its own empty nvim folder from theme.sh: a link beside it reached nothing,
  # and the editor had neovim's default colours)
  [[ -d $HOME/.local/share/nvim ]] && rm -rf "$h/.local/share/nvim" && ln -s "$HOME/.local/share/nvim" "$h/.local/share/nvim"
}
home_from_install() {
# what theme.sh put in ~/.config (the repo names it), and the shell's own files
for f in "$repo"/configs/home/.config/*; do
  f=${f##*/}
  [[ -e $HOME/.config/$f ]] && cp -a "$HOME/.config/$f" "$h/.config/"
done
rm -f "$h/.config/fedokawaii/secrets.sh"     # (keys never leave their file: no render needs one)
cp -a "$HOME/.config/dconf" "$HOME/.config/gtk-3.0" "$h/.config/" 2>/dev/null
# (the session's small settings the configs include or read: foot's glass, night, saver, theme …;
# never the big ones — a backup tarball, logs, for-you's notes)
mkdir -p "$h/.local/state/fedokawaii"
find "$HOME/.local/state/fedokawaii" -maxdepth 1 -type f -size -4k ! -name '*.lock' -exec cp -a {} "$h/.local/state/fedokawaii/" \;
rm -rf "$h/.local/state/fedokawaii/for-you"
cp -a "$HOME/.bashrc" "$h/" 2>/dev/null
[[ -d $HOME/.bashrc.d ]] && cp -a "$HOME/.bashrc.d" "$h/"
if [[ -n $bin ]]; then   # (--bin: first for a login shell too: ~/.bashrc puts ~/.local/bin first; never writes through to the real one)
  mkdir -p "$h/.local/bin"
  for f in "$HOME"/.local/bin/* "$bin"/*; do ln -sf "$f" "$h/.local/bin/"; done
  # (the repository's own menu too: Super+U's popup is configs/setup/fedokawaii, not a kawa-* script)
  [[ -f $bin/../configs/setup/fedokawaii ]] && ln -sf "$(realpath "$bin/../configs/setup/fedokawaii")" "$h/.local/bin/fedokawaii"
else   # (a folder of its own, never a link to the real one: the stand-ins below were written through it into
  # his ~/.local/bin, 8 Dec 23:04, and his systemctl, reboot and kawa-rgb were the kit's until S225's sitting found them)
  mkdir -p "$h/.local/bin"
  for f in "$HOME"/.local/bin/*; do ln -sf "$f" "$h/.local/bin/"; done
fi
# (the launcher's entries as the session has them — the theme's overrides hide Foot, Foot Server
# and the rest: without them the kit's launcher listed what the live one never shows)
[[ -d $HOME/.local/share/applications ]] && cp -a "$HOME/.local/share/applications" "$h/.local/share/"
# (the GTK themes as installed: GTK 3 programs and the portal's dialogs paint from them)
[[ -d $HOME/.local/share/themes ]] && cp -a "$HOME/.local/share/themes" "$h/.local/share/"
# nvim's plugins, linked (702 MB: no copy in /tmp's memory): read, never written — lazy.nvim's
# checker is off and every plugin is there, so nothing installs; its state and shada go to the
# kit's own XDG_STATE_HOME. Without them the notes and the editor fell back to nvim's default
# colours: not what the session shows
[[ -d $HOME/.local/share/nvim ]] && ln -s "$HOME/.local/share/nvim" "$h/.local/share/nvim"
if ((repo_art)); then
  # (the installed fonts but the icons and the signs' faces, which are the repository's; its icons.sh and themes)
  mkdir -p "$h/.local/share/fonts"
  for f in "$HOME/.local/share/fonts"/*; do [[ ${f##*/} == Sumi@(Icons|UI16|Face|Bar)* ]] || ln -s "$f" "$h/.local/share/fonts/"; done
  cp "$repo"/configs/home/.local/share/fonts/Sumi{Icons,UI16,Face,Bar}*.ttf "$h/.local/share/fonts/"
  cp "$repo/configs/home/.config/fedokawaii/icons.sh" "$h/.config/fedokawaii/icons.sh"
  cp "$repo/configs/home/.config/fedokawaii/screen.sh" "$repo/configs/home/.config/fedokawaii/width.sh" "$repo/configs/home/.config/fedokawaii/panel-art.txt" "$h/.config/fedokawaii/"
  mkdir -p "$h/.bashrc.d" && cp "$repo/configs/home/.bashrc.d/fedokawaii.sh" "$h/.bashrc.d/"
  # (fzf.opts as theme.sh writes it: its prompt's chevron filled in)
  sed -e "s|@ICON_CHEVRON_RIGHT@|$(. "$repo/configs/home/.config/fedokawaii/icons.sh"; printf '%s' "$ICON_CHEVRON_RIGHT")|g" \
      -e "s|@ICON_BAND_EDGE@|$(. "$repo/configs/home/.config/fedokawaii/icons.sh"; printf '%s' "$ICON_BAND_EDGE")|g" \
    "$repo/configs/home/.config/fedokawaii/fzf.opts" >"$h/.config/fedokawaii/fzf.opts"
  cp -a "$repo/configs/home/.config/fedokawaii/themes/." "$h/.config/fedokawaii/themes/"
  rm -rf "$h/.config/waybar" "$h/.config/mako" "$h/.config/yazi"
  cp -a "$repo/configs/home/.config/waybar" "$repo/configs/home/.config/mako" "$repo/configs/home/.config/yazi" "$h/.config/"
  # (every program's own settings that theme.sh copies as they are: the editor's scheme, fontconfig's rules, GTK's
  # colours …; btop's and mpv's hold @…@ words theme.sh fills in: the installed ones)
  for f in bat blesh bluetui fontconfig foot gtk-4.0 herdr lazygit nvim readline satty visidata yt-dlp zathura; do   # (gdu: theme.sh's link, below)
    mkdir -p "$h/.config/$f" && cp -a "$repo/configs/home/.config/$f/." "$h/.config/$f/"
  done
  cp "$repo/configs/home/.config/fedokawaii/notes.lua" "$h/.config/fedokawaii/"   # (the notes page's inks and rules)
  cp "$repo/configs/home/.config/fedokawaii/keybinds.txt" "$h/.config/fedokawaii/"   # (the key sheets: Super+/ is theirs)
  rm -rf "$h/.config/fedokawaii/keys"; cp -r "$repo/configs/home/.config/fedokawaii/keys" "$h/.config/fedokawaii/"
  # (foot.ini: the repository's, whole — theme.sh installs it as it is: its colours, a text screen's band and
  # inks, and its settings, selection-target=both since 6 Nov)
  cp "$repo/configs/home/.config/foot/foot.ini" "$h/.config/foot/foot.ini" || exit 2
  # (the GTK themes, which GTK 3 programs and the portal's dialogs paint from)
  rm -rf "$h/.local/share/themes"
  mkdir -p "$h/.local/share/fedokawaii"
  cp -a "$repo/configs/home/.local/share/themes" "$h/.local/share/"
else
  ln -s "$HOME/.local/share/fonts" "$h/.local/share/fonts"
fi
}
if [[ -n $tree ]]; then home_from_tree; else home_from_install; fi
if [[ -n $themes ]]; then
  [[ -d $themes/.config/fedokawaii/themes ]] || { echo "kit: --themes: no build-themes tree at $themes" >&2; exit 2; }
  cp -a "$themes/.config/fedokawaii/themes/." "$h/.config/fedokawaii/themes/"
  cp -a "$themes/.config/gtk-4.0/gtk.css" "$h/.config/gtk-4.0/gtk.css"
  cp -a "$themes/.config/nvim/lua/plugins/colorscheme.lua" "$h/.config/nvim/lua/plugins/colorscheme.lua"
  mkdir -p "$h/.local/share/themes" && cp -a "$themes/.local/share/themes/." "$h/.local/share/themes/"
  # (foot's colours: the trial's block in place of the installed one)
  python3 -I -c 'import re, sys
new = re.search(r"# >>> colours.*?# <<< colours", open(sys.argv[1]).read(), re.S).group(0)
t = open(sys.argv[2]).read()
open(sys.argv[2], "w").write(re.sub(r"# >>> colours.*?# <<< colours", lambda _: new, t, flags=re.S))' \
    "$themes/.config/foot/foot.ini" "$h/.config/foot/foot.ini" || exit 2
fi
ln -sfn "themes/$theme" "$h/.config/fedokawaii/current"
# (the links theme.sh makes into it, its LINKS: without them wiremix, imv and btop drew their own colours)
while IFS=: read -r l f; do mkdir -p "$(dirname "$h/$f")" && ln -sfn "$l" "$h/$f"; done < <(
  sed -n '/^LINKS=(/,/)$/s/^[^"]*"\([^"]*\)".*/\1/p' "$repo/theme.sh")
# (the browser's profile as theme.sh links it: Firefox's own install profile under ~/.config/mozilla (no
# ~/.mozilla in the kit), the palette's userChrome.css — the repository's with --repo-art — and the switch
# that lets Firefox read it; the install's id from the session's profiles.ini, read, never written)
fxi=$(grep -ho '^\[Install[0-9A-F]*\]' "$HOME/.mozilla/firefox/profiles.ini" "$HOME/.config/mozilla/firefox/profiles.ini" 2>/dev/null | head -1)
if [[ -n $fxi ]]; then
  fx=$h/.config/mozilla/firefox
  mkdir -p "$fx/kit.default-release/chrome" "$h/.config/fedokawaii/firefox"
  printf '%s\nDefault=kit.default-release\nLocked=1\n\n[Profile0]\nName=default-release\nIsRelative=1\nPath=kit.default-release\nDefault=1\n\n[General]\nStartWithLastProfile=1\nVersion=2\n' "$fxi" >"$fx/profiles.ini"
  printf '[%s]\nDefault=kit.default-release\nLocked=1\n' "${fxi:8:-1}" >"$fx/installs.ini"
  ((repo_art)) && cp "$repo/configs/home/.config/fedokawaii/firefox/userChrome.css" "$h/.config/fedokawaii/firefox/"
  ln -sfn "$h/.config/fedokawaii/firefox/userChrome.css" "$fx/kit.default-release/chrome/userChrome.css"
  echo 'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);' >"$fx/kit.default-release/user.js"
fi
for e in "${edits[@]}"; do
  f=${e%%:*} x=${e#*:}
  t=$h/.config/$f; [[ $f == .bashrc ]] && t=$h/.bashrc
  [[ -f $t ]] || { echo "kit: --edit: no $f in the kit" >&2; exit 2; }
  sed -i -e "$x" "$t" || exit 2
done
{
  echo '<?xml version="1.0"?><!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd"><fontconfig>'
  echo '<include ignore_missing="yes">/etc/fonts/fonts.conf</include>'
  [[ -n $fontdir ]] && echo "<dir>$fontdir</dir>"
  if ((repo_art)) || [[ -n $tree ]]; then   # (the repository's Sumi UI, the installed one left out)
    echo "<selectfont><rejectfont><glob>/usr/local/share/fonts/fedokawaii/SumiUI.ttf</glob></rejectfont></selectfont>"
    echo "<dir>$repo/configs/setup/fonts</dir>"
  fi
  ((repo_art)) || [[ -n $tree ]] && echo "<include>$repo/configs/setup/60-fedokawaii-pixel.conf</include>"
  echo "<cachedir>$K/fc-cache</cachedir>"
  for f in "${fonts[@]}"; do
    printf '<match target="pattern"><test name="family"><string>%s</string></test><edit name="family" mode="prepend_first" binding="strong"><string>%s</string></edit></match>\n' "${f%%=*}" "${f#*=}"
  done
  echo '</fontconfig>'
} >"$K/fonts.conf"
# (--font: first in the list, before what an alias put there: plain prepend lands behind the system's
# Sumi Term alias, today's face drawn without a word. So each one is asked of fontconfig as the apps will)
kit_fc() { HOME=$h XDG_CONFIG_HOME=$h/.config XDG_CACHE_HOME=$h/.cache XDG_DATA_HOME=$h/.local/share FONTCONFIG_FILE=$K/fonts.conf "$@"; }
for f in "${fonts[@]}"; do
  [[ -n $(kit_fc fc-list "${f#*=}" family) ]] || { echo "kit: --font $f: no such family in the kit" >&2; exit 2; }
  [[ $(kit_fc fc-match -f '%{file}' "${f%%=*}") == "$(kit_fc fc-match -f '%{file}' "${f#*=}")" ]] \
    || { echo "kit: --font $f: ${f%%=*} is still drawn with $(kit_fc fc-match -f '%{family}' "${f%%=*}")" >&2; exit 2; }
done

# (his monitor is never the kit's: a scene that moves the brightness ran the real ddcutil on its I2C bus, cp1,
# 5 Dec. A stand-in answers as one monitor, its level kept in the kit; any other control is "not supported")
mkdir -p "$h/.local/bin"
rm -f "$h/.local/bin/ddcutil"; cat >"$h/.local/bin/ddcutil" <<EOF
#!/bin/bash
v=$K/ddc.level
case " \$* " in
  *" detect "*) printf 'Display 1\n   I2C bus:  /dev/i2c-90\n' ;;
  *" getvcp 10 "*) read -r l 2>/dev/null <"\$v"; echo "VCP 10 C \${l:-70} 100" ;;
  *" setvcp 10 "*) a=(\$*); for i in "\${!a[@]}"; do [[ \${a[i]} == setvcp ]] && echo "\${a[i+2]}" >"\$v"; done ;;
  *) exit 1 ;;
esac
EOF
chmod +x "$h/.local/bin/ddcutil"
# (nor is anything else of his machine: a play that pressed quick settings' bluetooth row switched his real adapter
# off and on, cp1p, 8 Dec 00:50. Every tool a row or a menu changes the machine with is a stand-in here: what only
# reads goes to the real one, anything else is written to $K/system.log and answered as done)
standin() {   # standin NAME 'CASE PATTERNS THAT ONLY READ' — the real NAME from /usr/bin or /usr/local/bin
  local real
  real=$(PATH=/usr/local/bin:/usr/bin command -v "$1") || real=/bin/false
  rm -f "$h/.local/bin/$1"   # (a link to his own file is replaced, never written through)
  cat >"$h/.local/bin/$1" <<EOS
#!/bin/bash
case " \$* " in
  $2) exec $real "\$@" ;;
esac
echo "\${0##*/} \$*" >>$K/system.log
exit 0
EOS
  chmod +x "$h/.local/bin/$1"
}
standin bluetoothctl '*" show "*|*" devices "*|*" info "*|*" list "*'
standin nmcli '*" radio "*|*" up "*|*" down "*|*" connect "*|*" disconnect "*|*" delete "*|*" modify "*|*" add "*|*" networking "*) ;; *'
standin rfkill '"  "|*" list "*'
standin systemctl '*" is-active "*|*" is-enabled "*|*" is-failed "*|*" show "*|*" status "*|*" list-units "*|*" list-timers "*|*" cat "*'
standin loginctl '*" show-session "*|*" list-sessions "*|*" show-user "*'
standin udisksctl '*" status "*|*" info "*|*" dump "*'
standin kawa-rgb '*" state "*'
standin busctl '*" get-property "*|*" introspect "*|*" list "*|*" status "*|*" tree "*'
for n in poweroff reboot shutdown pkexec; do standin "$n" '"(never)"'; done

# inside the headless dwl: the kit's environment, then each scene and its shot
cat >"$K/inside.sh" <<EOF
export HOME=$h XDG_CONFIG_HOME=$h/.config XDG_CACHE_HOME=$h/.cache XDG_STATE_HOME=$h/.local/state
export XDG_DATA_HOME=$h/.local/share FONTCONFIG_FILE=$K/fonts.conf PATH=${bin:+$bin:}$h/.local/bin:/usr/local/bin:/usr/bin:/bin
export XDG_CURRENT_DESKTOP=wlroots XDG_SESSION_TYPE=wayland
cd "\$HOME"
# (the kit's theme to GTK and the browser as kawa-theme tells them: the scheme and the GTK theme, in the
# kit's copy of dconf — without it every GTK window and Firefox's frame followed the session's mode)
gsettings set org.gnome.desktop.interface color-scheme prefer-$theme
gsettings set org.gnome.desktop.interface gtk-theme Fedokawaii$([[ $theme == dark ]] && echo -dark)
kawa-dwlstatus <&0 >/dev/null 2>&1 &
# (the desk's own solid colour under everything, as kawa-wallpaper's default paints it (S206.1, O75.1): a panel's
# frame stands off it as on his screen, not off the windows' ground)
. "\$HOME/.config/fedokawaii/current/colors.sh" && swaybg ${wall:+-i "$wall" -m fill} -c "#\$C_DESK" >/dev/null 2>&1 &
mako >/dev/null 2>&1 &
# (newt's palette, as autostart.sh exports it before its foot server: nmtui and every newt dialog inherit it)
eval "\$(grep -m1 '^export NEWT_COLORS=' "\$HOME/.config/dwl/autostart.sh")"
foot --server --log-no-syslog >/dev/null 2>&1 &   # (never in his journal: dwl going first leaves foot "Broken pipe")
waybar >"$K/waybar.log" 2>&1 &
# (the bar drawn before a scene looks: 3 s on a free machine; a busy card can hold its first frame a minute)
sleep 3
for _ in \$(seq 240); do grep -q 'Bar configured' "$K/waybar.log" 2>/dev/null && break; sleep 0.25; done
sleep 0.5
fail=0
for s in ${scenes[*]}; do
  case \$s in
    bar) grim -g "0,0 1920x40" "$out/bar.png" ;;
    notice)
      notify-send -a desktop -- "a notice" "the words of a notice, on two lines when they are long enough to wrap"
      notify-send -a desktop -u critical -- "a critical one" "it stays until read"
      sleep 1.2; grim -g "1380,30 540x330" "$out/notice.png"; makoctl dismiss -a ;;
    launcher) kawa-menu --launcher >/dev/null 2>&1 & sleep 1.5; grim "$out/launcher.png"; wtype -k Escape; sleep 0.5 ;;
    term)
      footclient -W 100x24 -- bash -i >/dev/null 2>&1 &
      sleep 2; wtype -s 1200 -d 30 "ls --color=always /usr/share | head -5"; wtype -k Return; sleep 1.5
      grim "$out/term.png" ;;
    quick)    # quick settings (Super+X: kawa-quick → kawa-panel), its whole window — shot once its first
      # state read is in (kawa-quick --state waits up to 3 s on kawa-brightness --level: a shot at 2 s
      # drew the panel's empty first state, no lights or share-sound row, the network "offline")
      kawa-quick >/dev/null 2>&1 & sleep 4.5; grim "$out/quick.png"; wtype -k Escape; sleep 0.5 ;;
    tui)      # --tui's script in a floating terminal of its size
      footclient -a float -T tui -W "${tui%%:*}" -- bash "${tui#*:}" >/dev/null 2>&1 &
      sleep "$tui_wait"; grim "$out/tui.png"; wtype -k Escape; sleep 0.5 ;;
    play)     # --play's FILE, in kit-play.sh's words
      export KIT_OUT="$out"; : >"$out/play.log"
      ( . "$here/kit-play.sh"; . "$play" ) || fail=1 ;;
    system)   # Super+U: kawa-system, the short menu (a kawa-menu of its own, like the launcher)
      kawa-system >/dev/null 2>&1 & sleep 1.5; grim "$out/system.png"; wtype -k Escape; sleep 0.5 ;;
    full) grim "$out/full.png" ;;
    *) echo "kit: no scene \$s" >&2; fail=1 ;;
  esac || fail=1
done
exit \$fail
EOF
# (dwl itself in the kit's home and PATH, and started in that home: what it starts — a key's program,
# a warm window, yazi — is the kit's too, never the real home's, never the folder the kit was run from)
cd "$h" || exit 2
HOME=$h XDG_CONFIG_HOME=$h/.config XDG_CACHE_HOME=$h/.cache XDG_STATE_HOME=$h/.local/state \
  XDG_DATA_HOME=$h/.local/share FONTCONFIG_FILE=$K/fonts.conf \
  PATH=${bin:+$bin:}$h/.local/bin:/usr/local/bin:/usr/bin:/bin \
  bash "$here/hl-dwl.sh" "$K/inside.sh" --dwl "$dwl_bin" --time "$limit" --keep "$K/logs"
rc=$?
for s in "${scenes[@]}"; do [[ -f $out/$s.png ]] && echo "$out/$s.png"; done
((rc == 0)) || { echo "kit: a scene failed (exit $rc) — waybar: $(tail -n 3 "$K/waybar.log" 2>/dev/null)" >&2; exit 1; }
