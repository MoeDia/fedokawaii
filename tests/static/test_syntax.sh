#!/usr/bin/env bash
# tests/static/test_syntax.sh — every file of the desktop reads as what it is: the shell
# scripts (bash -n, shellcheck), the shell inside configs (waybar's clicks, dwl's keys…),
# every JSON / TOML / YAML / INI / desktop / XML / Lua file (and visidata/config.py, which is Python),
# and the configs the programs themselves can check (mako, foot) — read by those
# programs when they are here.
# The configs are read as theme.sh installs them: rendered into the throw-away home.
. "$(dirname "$0")/../lib/harness.sh"
S=$(cd "$(dirname "$0")" && pwd)
skipped() { printf '  – skipped: %s\n' "$1"; }
# a program from the machine
real() { PATH=$ORIG_PATH command -v "$1" 2>/dev/null; }
ORIG_PATH=$PATH
sandbox
config .                                         # every config, rendered (theme.sh's render())
cd "$REPO" || exit 1

# ── shell ────────────────────────────────────────────────────────────────────────────────
mapfile -t SH < <(python3 "$S/parsecheck.py" shell "$REPO")
mapfile -t SOURCED < <(python3 "$S/parsecheck.py" sourced "$REPO")
# (the Python programs — kawa-panel, kawa-greet — are compiled below instead)
PY=(); for f in bin/* configs/setup/*; do [[ -f $f && $(head -n1 "$f") =~ ^#!.*python3$ ]] && PY+=("$f"); done
case_ "the file list is whole: every script in bin/ and configs/setup/, the libraries, the session"
eq "$(printf '%s\n' "${SH[@]}" | grep -c '^bin/')" "$(( $(find bin -type f | wc -l) - $(printf '%s\n' "${PY[@]}" | grep -c '^bin/') ))" "a script in bin/ is not seen as shell"
case_ "the Python programs in bin/ and configs/setup/ compile (Python's own parser; nothing written)"
((${#PY[@]} >= 2)) && _ok || _no "only ${#PY[@]} found: ${PY[*]}"
for f in "${PY[@]}"; do
  out=$(python3 -I -c 'import sys; compile(open(sys.argv[1], encoding="utf-8").read(), sys.argv[1], "exec")' "$f" 2>&1) && _ok || _no "$f: $out"
done
has "${SH[*]}" lib/common.sh; has "${SH[*]}" configs/setup/start-dwl; has "${SH[*]}" configs/home/.config/dwl/autostart.sh
has "${SH[*]}" configs/home/.bashrc.d/fedokawaii.sh; has "${SH[*]}" setup.sh; has "${SH[*]}" configs/setup/fedokawaii-report

case_ "every shell file parses (bash -n)"
for f in "${SH[@]}" "${SOURCED[@]}"; do
  if err=$(bash -n "$f" 2>&1); then _ok; else _no "$f: ${err:0:300}"; fi
done

case_ "every shell file is clean for shellcheck -S style -x (the notes answered once: .shellcheckrc)"
if command -v shellcheck >/dev/null; then
  shellcheck -S style -x -f gcc "${SH[@]}" >"$TMP/sc" 2>&1
  for f in "${SH[@]}"; do
    if grep -q "^$f:" "$TMP/sc"; then _no "$(grep "^$f:" "$TMP/sc" | head -n 3 | tr '\n' ' ')"; else _ok; fi
  done
else _no "shellcheck is not installed (setup installs ShellCheck: required, never skipped)"; fi

case_ "the shell inside the configs parses: waybar's exec and clicks, dwl's keys, mako, the portals, Exec="
n=0
while IFS= read -r -d '' where && IFS= read -r -d '' text; do
  n=$((n + 1))
  if err=$(bash -n -c "$text" 2>&1); then _ok; else _no "$where: ${err:0:200} — in: ${text:0:120}"; fi
done < <(python3 "$S/deps.py" snippets "$REPO")
((n > 60)) && _ok || _no "only $n pieces of shell found in the configs (the reader lost some)"

case_ "every Python file is clean for ruff — its defaults and bugbear (ruff.toml); mason's ruff, the one neovim's Python extra runs"
RUFF=$(getent passwd "$(id -un)" | cut -d: -f6)/.local/share/nvim/mason/bin/ruff
if [[ -x $RUFF ]]; then
  PYALL=()   # (every .py, and every script without a suffix that starts with python3's #!)
  while IFS= read -r -d '' f; do
    if [[ $f == *.py ]]; then PYALL+=("$f")
    elif [[ ${f##*/} != *.* ]]; then first=""; read -r first <"$f" 2>/dev/null; [[ $first == '#!'*python3* ]] && PYALL+=("$f"); fi
  done < <(find bin tools tests docs configs -type f -print0)
  ((${#PYALL[@]} >= 60)) && _ok || _no "only ${#PYALL[@]} Python files found (68 on 4 Nov)"
  out=$("$RUFF" check --no-cache --force-exclude --output-format concise "${PYALL[@]}" 2>&1) && _ok || _no "${out:0:600}"
else skipped "no ruff here (mason installs it)"; fi

case_ "the shell inside the configs is clean for shellcheck (as sh, -S warning)"
if command -v shellcheck >/dev/null; then
  while IFS= read -r -d '' where && IFS= read -r -d '' text; do
    out=$(printf '%s\n' "$text" | shellcheck -s sh -S warning -f gcc - 2>&1) && _ok || _no "$where: ${out:0:200}"
  done < <(python3 "$S/deps.py" snippets "$REPO")
else _no "shellcheck is not installed (required, never skipped)"; fi

# ── data files ───────────────────────────────────────────────────────────────────────────
case_ "every JSON, TOML, YAML, INI, desktop, XML and option file reads as its format"
data=$(python3 "$S/parsecheck.py" data "$REPO" "$HOME")
while IFS= read -r ln; do
  case $ln in ok\ *) _ok ;; skip\ *) skipped "${ln#skip }" ;; *) _no "$ln" ;; esac
done <<<"$data"
for k in jsonc toml desktop xml mimeapps systemd ini ini-top mpv mako python; do
  has "$data" "ok $k " "no $k file was read at all"
done

case_ "the bar lists only modules that exist and are configured"
eq "$(python3 "$S/parsecheck.py" waybar "$HOME/.config/waybar/config.jsonc")" ""

case_ "every Lua file compiles (yazi's plugins and frame, mpv's scripts, neovim's, the notes)"
mapfile -t LUA < <(find configs -name '*.lua' | sort)
((${#LUA[@]} >= 9)) && _ok || _no "only ${#LUA[@]} Lua files found"
lua=$(python3 "$S/parsecheck.py" lua "${LUA[@]}")
if [[ $lua == skip* ]]; then skipped "${lua#skip }"
else
  while IFS= read -r ln; do [[ $ln == ok\ * ]] && _ok || _no "$ln"; done <<<"$lua"
  eq "$(grep -c '^ok' <<<"$lua")" "${#LUA[@]}" "every Lua file read"
fi

# ── the programs' own readers ────────────────────────────────────────────────────────────
# (no display and no session bus: each reads its config, then stops where it would connect)
quiet() {   # quiet PROGRAM ARG… — with no display and no session bus
  local e=(env -u WAYLAND_DISPLAY -u DISPLAY -u DBUS_SESSION_BUS_ADDRESS "XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR")
  "${e[@]}" timeout 20 "$@"
}

case_ "the desktop's mako (src/mako/mako.patch: setup.sh builds it) reads its config with both themes (makoctl reload would take it) — Fedora's would refuse its options"
# (a mako built from today's patch: setup's build tree when its changes are the patch's and nothing in it is
# newer than its binary; one built from an older patch refuses a newer option, which says nothing of the configs)
src=$(getent passwd "$(id -un)" | cut -d: -f6)/.local/src/mako m=""
if [[ -x $src/build/mako ]] && cmp -s <(git -C "$src" diff 2>/dev/null) <(sed -n '/^diff --git/,$p' "$REPO/src/mako/mako.patch") \
    && [[ -z $(find "$src" -path "$src/build" -prune -o \( -name '*.[ch]' -newer "$src/build/mako" \) -print -quit) ]]; then
  m=$src/build/mako
fi
if [[ -n $m ]]; then
  for t in dark light; do
    ln -sfn "themes/$t" "$HOME/.config/fedokawaii/current"
    out=$(quiet "$m" -c "$HOME/.config/mako/config" 2>&1)
    lacks "$out" "Failed to parse" "$t: $out"
    lacks "$out" "nvalid" "$t: $out"
  done
  ln -sfn themes/dark "$HOME/.config/fedokawaii/current"
  # (and the reader is a real one: a bad line is caught)
  cp "$HOME/.config/mako/config" "$TMP/mako.bad"; echo 'bogus-key=1' >>"$TMP/mako.bad"
  out=$(quiet "$m" -c "$TMP/mako.bad" 2>&1)
  has "$out" "Failed to parse" "mako did not notice a bad key: $out"
else skipped "the desktop's mako is not built here (setup.sh: build_mako)"; fi

case_ "GTK 3 reads the bar's style (waybar's style.css with each theme's colours) without one error — waybar drops the whole sheet over a single bad property, and the bar with it"
for t in dark light; do
  out=$({ cat "$REPO/configs/home/.config/fedokawaii/themes/$t/waybar.css"; grep -v '^@import' "$REPO/configs/home/.config/waybar/style.css"; } \
        | python3 -I -c 'import sys, gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk
p = Gtk.CssProvider(); bad = []
p.connect("parsing-error", lambda prov, sec, e: bad.append(f"line {sec.get_start_line() + 1}: {e.message}"))
try: p.load_from_data(sys.stdin.buffer.read())
except Exception: pass
print("; ".join(bad))' 2>&1)
  eq "$out" "" "$t: GTK's word on style.css"
done

case_ "setup.sh's IFS has no space: a read of two or more words in it and its libraries names its own IFS"
eq "$(cd "$REPO" && grep -nE "(^|[^=[:alnum:]_'])read -r [A-Za-z_]+ [A-Za-z_]+" setup.sh lib/*.sh lib/*/*.sh | grep -v 'IFS=')" ""

case_ "foot reads its config with both themes (foot --check-config), the see-through ground on and off"
if f=$(real foot); then
  # (its last include: the file theme.sh makes once and kawa-glass rewrites)
  mkdir -p "$HOME/.local/state/fedokawaii"
  for t in dark light dark; do
    a=0.92; [[ $t == light ]] || a=1
    printf '[colors-dark]\nalpha=%s\n[colors-light]\nalpha=%s\n' "$a" "$a" >"$HOME/.local/state/fedokawaii/foot-glass.ini"
    ln -sfn "themes/$t" "$HOME/.config/fedokawaii/current"
    out=$(quiet "$f" --check-config -c "$HOME/.config/foot/foot.ini" 2>&1) \
      && _ok || _no "$t: $out"
    lacks "$out" "err:" "$t: $out"
  done
  ln -sfn themes/dark "$HOME/.config/fedokawaii/current"
else skipped "foot is not installed"; fi

case_ "the launcher entries pass desktop-file-validate"
if v=$(real desktop-file-validate); then
  for f in "$HOME"/.local/share/applications/*.desktop; do
    out=$("$v" "$f" 2>&1) && _ok || _no "${f##*/}: $out"
  done
else skipped "desktop-file-validate is not installed (the spec's rules above still ran)"; fi

case_ "the mixer's marks (wiremix's one-cell slots) are one cell in the terminal's face (Sumi Term: JetBrains Mono Nerd Font, 9.6 px at 16: foot's 10 px cell) — or a half block foot draws itself"
f=$(fc-match -f '%{file}' 'Sumi Term' 2>/dev/null)
if [[ $f == *JetBrainsMonoNerdFont* ]]; then
  for m in dark light; do
    t=$REPO/configs/home/.config/fedokawaii/themes/$m/wiremix.toml
    grep -q '^char_set = "fedokawaii"$' "$t" && _ok || _no "$m: no char_set of ours"
    out=$(python3 -I - "$f" "$t" <<'PY'
import re, sys
from PIL import ImageFont
F = ImageFont.truetype(sys.argv[1], 16)
for k, v in re.findall(r'^(default_device|default_stream|list_more|dropdown_more|help_more) = "(.*)"$', open(sys.argv[2]).read(), re.M):
    for ch in v:
        if not 0x2580 <= ord(ch) <= 0x259F and abs(F.getlength(ch) - 9.6) > 0.05:
            print(k, ch, F.getlength(ch))
PY
)
    eq "$out" "" "$m: every mark one cell"
  done
else skipped "the terminal's face is not installed here (fc-match 'Sumi Term': ${f:-none}) — fedokawaii repair puts it in"; fi
case_ "Sumi Term (JetBrains Mono Nerd Font, installed as it comes): what a terminal gives one cell is drawn in one cell (9.6 px at 16: foot's 10 px cell)"
if [[ $f == *JetBrainsMonoNerdFont* ]]; then
  out=$(python3 -I - "$f" <<'PY'
import sys
from PIL import ImageFont
F = ImageFont.truetype(sys.argv[1], 16)
for ch, w in (("a", 9.6), ("@", 9.6), ("↑", 9.6), ("▼", 9.6), ("—", 9.6), ("─", 9.6), ("·", 9.6)):
    if abs(F.getlength(ch) - w) > 0.05:
        print(ch, F.getlength(ch))
PY
)
  eq "$out" ""
else skipped "the terminal's face is not installed here — fedokawaii repair puts it in"; fi

# ── a feature taken out stays out ────────────────────────────────────────────────────────
# The clean mic (WebRTC noise suppression on the microphone, the node clean_mic) left the
# desktop at the owner's word (2026-10-27): nothing of it in the scripts, configs, library,
# report or handbook. Only where an earlier install's leftover is taken out is it named:
# theme.sh (its retire line, which takes the file out, and its step 6b, which lets a sound
# server that started with it go) and the one RETIRED line of kawa-state (a kept setting).
case_ "the clean mic is gone: no script, config, library, report or handbook names it — but theme.sh's retirement and kawa-state's RETIRED list"
GONE='clean.?mic|clean_mic|60-clean-mic'
left=$(cd "$REPO" && grep -rIniE "$GONE" bin configs/setup configs lib setup.sh verify.sh docs/*.md PACKAGES.md 2>/dev/null \
       | grep -v '^bin/kawa-state:[0-9]*:RETIRED=(cleanmic ' || true)
eq "$left" "" "still named in: ${left:0:300}"
left=$(sed -e '/^# ── 6b\./,/^run_boot/d' -e '/60-clean-mic\.conf/d' "$REPO/theme.sh" | grep -niE "$GONE" || true)
eq "$left" "" "theme.sh names it outside its retirement: ${left:0:300}"
has "$(cat "$REPO/theme.sh")" "retire .config/pipewire/pipewire.conf.d/60-clean-mic.conf 'libpipewire-module-echo-cancel'" "…and it does retire the file"

done_
