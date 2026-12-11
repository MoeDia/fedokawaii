#!/usr/bin/env bash
# tests/lib/harness.sh — what every test file sources: a throw-away home with the desktop's
# configs, stand-ins ("stubs") for the programs and hardware a helper talks to, and a few
# assertions. Nothing outside the temporary folder is touched, nothing real is started.
#
#   . "$(dirname "$0")/../lib/harness.sh"
#   sandbox                          a fresh home, runtime folder and stub folder (PATH first),
#                                    with the icons, both themes (dark current) and ~/.config/fedokawaii/env;
#                                    KAWA_TOOLKIT (the toolkit the helpers read settings from) is
#                                    $TMP/toolkit — absent until a test makes it (toolkit, below)
#   toolkit [KEY=VALUE…]             $TMP/toolkit: fedokawaii.conf (those settings changed, as
#                                    fedokawaii settings saves them) and lib/common.sh
#   config REL…                      configs/home/REL (a file or a folder) into the home, rendered
#                                    as theme.sh does (@HOME@, @UID@, fedokawaii.conf's values)
#   stub NAME [BODY]                 a stand-in: logs "NAME args" to $CALLS, then runs BODY (sh);
#                                    $TMP, $STUBS and $CALLS are exported for it
#   on_exit 'CMD'                    run CMD when the file ends (also on Ctrl+C)
#   tree_files                       FILES: every file of the project as git keeps it (read from the tree, so
#                                    tests/run.sh's copy without .git has them too), checked to be the whole tree
#   Note: sandbox sets LC_ALL=C.UTF-8 — a locale bug only shows when a test sets another
#   case_ "what it checks"           names the checks that follow in the report
#   eq GOT WANT [MSG] · has TEXT PART [MSG] · lacks TEXT PART [MSG] · rc WANT CMD…
#   called PATTERN · not_called PATTERN    (grep -E on the stub log)
#   done_                            the summary line; exit 1 if anything failed
# Run them all: bash tests/run.sh   (one area: bash tests/run.sh drives)
set -u
HT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
REPO=${HT%/tests}
H_PASS=0 H_FAIL=0 H_CASE=""
# the machine's own files a careless test (or a script under test) could reach through a link:
# checked again at done_, so damage is reported at once rather than found later
host_sum() { { cat /etc/passwd /etc/group; [[ -r /etc/shadow ]] && cat /etc/shadow; } 2>/dev/null | cksum
             [[ -c /dev/null ]] || echo "/dev/null is no longer a device"; }
H_HOST=$(host_sum)
TMP="" CALLS="" STUBS=""

sandbox() {   # sandbox — every test file starts here (call again for a clean slate)
  [[ -n $TMP && -d $TMP ]] && { _h_reap; rm -rf "$TMP"; }
  TMP=$(mktemp -d "${TMPDIR:-/tmp}/kawa-test.XXXXXX")
  trap _h_cleanup EXIT; trap '_h_cleanup; exit 130' INT TERM HUP   # (a killed run leaves nothing)
  STUBS=$TMP/stubs CALLS=$TMP/calls.log
  export TMP STUBS CALLS     # (a stub's body is a shell of its own: "$TMP/x" must mean this one)
  mkdir -p "$STUBS" "$TMP/home/.local/bin" "$TMP/run" "$TMP/home/.config" "$TMP/home/.cache"
  chmod 700 "$TMP/run"; : >"$CALLS"
  export HOME=$TMP/home XDG_RUNTIME_DIR=$TMP/run XDG_CONFIG_HOME=$TMP/home/.config \
         XDG_CACHE_HOME=$TMP/home/.cache XDG_STATE_HOME=$TMP/home/.local/state \
         XDG_DATA_HOME=$TMP/home/.local/share LC_ALL=C.UTF-8 USER=${USER:-tester} \
         PYTHONDONTWRITEBYTECODE=1 KAWA_TOOLKIT=$TMP/toolkit \
         STATE_DIR=$TMP/state   # (lib/common.sh's records: never the machine's /var/lib/fedokawaii)
  # never his session: a Wayland name inside the sandbox's runtime folder (no compositor there), a
  # session bus that is not there, no X display — the runner's own session bus reached his desktop
  # through any test that sets PATH itself (2 Nov: test_report_rows' latency run put ten "timing"
  # notices on his screen through the real notify-send)
  export WAYLAND_DISPLAY=wayland-0 DBUS_SESSION_BUS_ADDRESS=unix:path=$TMP/run/bus
  # (never his lights: a script under test calling the real kawa-rgb acts on a tree that is not there)
  export KAWA_RGB_ROOT=$TMP/rgb
  unset DISPLAY WAYLAND_SOCKET
  # the scripts under test come straight from the repository; anything they call is a stub first
  export PATH="$STUBS:$REPO/bin:/usr/local/bin:/usr/bin:/bin"
  # the icon names, the menus' width helper, the text screens' grammar and the dark theme's
  # colours, as theme.sh installs them
  mkdir -p "$HOME/.config/fedokawaii"
  cp "$REPO/configs/home/.config/fedokawaii/icons.sh" "$REPO/configs/home/.config/fedokawaii/width.sh" "$REPO/configs/home/.config/fedokawaii/files.sh" \
     "$REPO/configs/home/.config/fedokawaii/screen.sh" "$REPO/configs/home/.config/fedokawaii/keytile.tsv" "$HOME/.config/fedokawaii/"
  mkdir -p "$HOME/.local/lib/fedokawaii"; cp "$REPO/configs/home/.local/lib/fedokawaii/keytile.py" "$HOME/.local/lib/fedokawaii/"
  cp -r "$REPO/configs/home/.config/fedokawaii/themes" "$HOME/.config/fedokawaii/"
  ln -s themes/dark "$HOME/.config/fedokawaii/current"
  config .config/fedokawaii/env
  # the desktop's helpers poke the bar and send notices: quiet stand-ins unless a test says more
  stub notify-send; stub kawa-dwlstatus
}

# config REL… — as theme.sh's render(): the values are fedokawaii.conf's defaults
config() {
  local rel src f
  for rel; do
    src=$REPO/configs/home/$rel
    [[ -e $src ]] || { printf 'harness: no configs/home/%s\n' "$rel" >&2; return 1; }
    while IFS= read -r -d '' f; do
      mkdir -p "$(dirname "$HOME/${f#"$REPO/configs/home/"}")"
      case $f in
        *.ttf|*.otf|*.png) cp "$f" "$HOME/${f#"$REPO/configs/home/"}" ;;
        *) sed -e "s|@HOME@|$HOME|g" -e "s|@MONITOR_HZ@|144|g" -e "s|@WEATHER_CITY@|Sharjah|g" \
               -e "s|@NIGHT_LIGHT@|25.35:55.40|g" -e "s|@ICON_CHEVRON_RIGHT@|>|g" -e "s|@ICON_BAND_EDGE@|>|g" \
               -e "s|^@MPV_SCALING@\$|# scaling: mpv's own defaults|" -e "s|@UID@|$UID|g" \
               -e "s|@BTOP_BOXES@|cpu gpu0 mem proc|g" -e "s|@BTOP_GPU@|gpu0|g" \
               "$f" >"$HOME/${f#"$REPO/configs/home/"}"
           [[ -x $f ]] && chmod +x "$HOME/${f#"$REPO/configs/home/"}" ;;
      esac
    done < <(find "$src" -type f -print0)
  done
  return 0
}

# toolkit [KEY=VALUE…] — the toolkit's settings as the helpers read them (never the machine's own)
toolkit() {
  local kv
  mkdir -p "$KAWA_TOOLKIT/lib"
  cp "$REPO/lib/common.sh" "$KAWA_TOOLKIT/lib/"
  cp "$REPO/fedokawaii.conf" "$KAWA_TOOLKIT/"
  for kv; do conf_set "${kv%%=*}" "${kv#*=}" "$KAWA_TOOLKIT/fedokawaii.conf"; done
}
conf_set() {  # conf_set KEY VALUE FILE — that setting's line, KEY="VALUE" (its comment kept)
  python3 -I - "$@" <<'PY'
import re, sys
k, v, f = sys.argv[1:]
t = open(f, encoding="utf-8").read()
t, n = re.subn(r'(?m)^%s=("[^"]*"|\S*)' % re.escape(k), lambda m: '%s="%s"' % (k, v), t)
if n != 1: sys.exit("conf_set: no %s line in %s" % (k, f))
open(f, "w", encoding="utf-8").write(t)
PY
}

# on_exit 'COMMAND' — run at the end, before the throw-away folder goes (sandbox sets the traps)
H_CLEANUP=()
on_exit() { H_CLEANUP+=("$1"); }
_h_cleanup() { local c; for c in "${H_CLEANUP[@]}"; do eval "$c"; done; [[ -n $TMP ]] && { _h_reap; rm -rf "$TMP"; }; }
# _h_reap — every process the sandbox started and left (its environment names this TMP, which
# nothing else on the machine has: a player, a window's loop, one that went off on its own with
# setsid) killed before its folder goes: one still running wrote on into the folder and kept it
# (39 left in /tmp in two days, 2 Nov). Bash alone, ~15 ms (the file's own shell never carries it:
# TMP came after it started)
_h_reap() {
  local p e IFS=$'\n'
  for p in /proc/[0-9]*; do
    [[ ${p#/proc/} == @("$$"|"$BASHPID") ]] && continue
    mapfile -d '' -t e 2>/dev/null <"$p/environ" || continue
    [[ $'\n'"${e[*]}"$'\n' == *$'\n'"TMP=$TMP"$'\n'* ]] && kill -KILL "${p#/proc/}" 2>/dev/null
  done
  return 0
}

stub() {      # stub NAME [BODY] — BODY is sh, run with the stub's arguments ("$@"). Its exit
  local f=$STUBS/$1   # status is BODY's own "exit N", else 0 (exit 0 follows BODY)
  rm -f -- "$f"       # (never write through a link a test left there: it could point into the repo)
  { printf '#!/bin/sh\nprintf "%%s\\n" "%s $*" >>"%s"\n' "$1" "$CALLS"
    [[ -n ${2:-} ]] && printf '%s\n' "$2"; printf 'exit 0\n'; } >"$f"
  chmod 755 "$f"
}

# tree_files — FILES: the project's files as git keeps them, one path a line from the top, read from the tree:
# tests/run.sh's copy has no .git, and a sweep over `git ls-files` there read nothing and passed (O39). Left out:
# .claude's notes (history) and what the .gitignore files leave out. It checks it saw the whole tree (a case of
# its own), so a list that comes back empty or cut fails.
tree_files() {
  FILES=$(cd "$REPO" && find . \( -path ./.git -o -path ./.claude -o -name __pycache__ -o -path './docs/projects/*/target' \
    -o -path './docs/projects/*/build' -o -path './docs/projects/*/.venv' -o -path './docs/projects/*/*.egg-info' \) -prune \
    -o -type f ! -path ./docs/projects/dupefind/Cargo.lock ! -path ./docs/projects/snake/snake ! -path ./docs/projects/snake/test-run \
    -print | sed 's,^\./,,' | sort)
  local was=$H_CASE n; n=$(wc -l <<<"$FILES")
  case_ "the sweep's file list is the whole tree"
  ((n > 1000)) && grep -qxF lib/common.sh <<<"$FILES" && grep -qxF setup.sh <<<"$FILES" && _ok \
    || _no "only $n files under $REPO, or no lib/common.sh and setup.sh: not the whole tree"
  H_CASE=$was
}
case_() { H_CASE=$1; }
_ok()  { H_PASS=$((H_PASS + 1)); }
_no()  { H_FAIL=$((H_FAIL + 1)); printf '  ✘ %s — %s\n' "${H_CASE:-?}" "$1"; }
eq()    { [[ $1 == "$2" ]] && _ok || _no "${3:-expected [$2], got [$1]}"; }
has()   { [[ $1 == *"$2"* ]] && _ok || _no "${3:-[$2] not in: ${1:0:300}}"; }
lacks() { [[ $1 != *"$2"* ]] && _ok || _no "${3:-[$2] should not be in: ${1:0:300}}"; }
# heading_ok LINE [W] [MSG] — LINE is a text screen's heading (docs/design-system.md §7,
# ~/.config/fedokawaii/screen.sh): its mark in muted (foot's colour 21, S233 canon 8) — a pixel icon,
# or a kanji where a screen has not yet moved to icons (T16) — two spaces, the name in strong
# (23), lower case, a space, then only the rule in edge2 (colour 19) to the end: beads (U+FF00E)
# every other column, the last on the last column, at least two columns (screen.sh screen_rule,
# S229.4) — W columns in the terminal in all, when W is given
heading_ok() {
  local why
  why=$(python3 -I -c '
import re, sys, unicodedata
line, w = sys.argv[1], sys.argv[2]
m = re.fullmatch(r"\x1b\[38;5;21m(.)\x1b\[0m  \x1b\[38;5;23m([^\x1b]*[^ \x1b])\x1b\[0m \x1b\[38;5;19m((?: ?\U000FF00E)(?: \U000FF00E)*)\x1b\[0m", line)
if not m or len(m.group(3)) < 2:
    sys.exit("not a mark (muted) + two spaces + the name (strong) + a space + the rule (edge2, beads every other column): %r" % line)
k, name, st = m.groups()
icon = 0xFE000 <= ord(k) <= 0xFEFFF                     # (Sumi Icons: the pixel icons, one column)
if not icon and (unicodedata.east_asian_width(k) != "W" or not unicodedata.name(k, "").startswith("CJK")):
    sys.exit("the mark is neither a pixel icon nor a kanji: %r" % k)
if re.search(r"[A-Z]", name):
    sys.exit("the name is not lower case: %r" % name)
cols = sum(2 if unicodedata.east_asian_width(c) in "WF" else 1 for c in k + "  " + name + " " + st)
if w and cols != int(w):
    sys.exit("%d columns, not %s: %r" % (cols, w, line))
' "$1" "${2:-}" 2>&1) && _ok || _no "${3:+$3: }$why"
}
rc()    { local want=$1 got; shift; "$@" >/dev/null 2>&1; got=$?; [[ $got == "$want" ]] && _ok || _no "exit $got, wanted $want: $*"; }
called()     { grep -Eq -- "$1" "$CALLS" && _ok || _no "no call matching [$1] — calls: $(tail -n 5 "$CALLS" | tr '\n' '|')"; }
not_called() { grep -Eq -- "$1" "$CALLS" && _no "unexpected call matching [$1]" || _ok; }
reset_calls() { : >"$CALLS"; }

done_() {
  [[ $(host_sum) == "$H_HOST" ]] || { H_CASE="the machine itself"
    _no "/etc/passwd, /etc/group, /etc/shadow or /dev/null changed while this file ran — check them now"; }
  printf '%s: %d passed, %d failed\n' "$(basename "$0" .sh)" "$H_PASS" "$H_FAIL"
  ((H_FAIL == 0))
}
