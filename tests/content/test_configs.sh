#!/usr/bin/env bash
# tests/content/test_configs.sh — the content helpers' configs, read as their programs read
# them: zathura's (and each theme's colours it includes), bat's, btop's (and each theme's
# colours), VisiData's (terminal colours only, so it follows the theme through foot; run by the
# real vd when this machine has it) and gdu's (one per mood, the band where no name reaches), the fzf options
# every list of the desktop shares — and the clipboard window's own fzf command
# lines, parsed by the real fzf when this machine has it.
. "$(dirname "$0")/lib.sh"
sandbox
TH=$REPO/configs/home/.config/fedokawaii/themes

# ── zathura ──────────────────────────────────────────────────────────────────
config .config/zathura/zathurarc
Z=$HOME/.config/zathura/zathurarc
# zathurarc(5), 0.5 to 2026.x (window-icon-document, gone in 2026.02, is not among them)
ZOPTS=" abort-clear-search adjust-open advance-pages-per-row completion-bg completion-fg
completion-group-bg completion-group-fg completion-highlight-bg completion-highlight-fg
database dbus-service default-bg default-fg double-click-follow exec-command filemonitor
first-page-column font guioptions highlight-active-color highlight-color highlight-fg
highlight-transparency incremental-search index-active-bg index-active-fg index-bg index-fg
inputbar-bg inputbar-fg link-hadjust link-zoom n-completion-items notification-bg
notification-error-bg notification-error-fg notification-fg notification-warning-bg
notification-warning-fg page-cache-size page-padding page-right-to-left page-thumbnail-size
pages-per-row recolor recolor-darkcolor recolor-keephue recolor-lightcolor recolor-reverse-video
render-loading render-loading-bg render-loading-fg sandbox scroll-full-overlap scroll-hstep
scroll-page-aware scroll-step scroll-wrap search-hadjust selection-clipboard
selection-notification show-directories show-hidden show-recent statusbar-basename
statusbar-bg statusbar-fg statusbar-h-padding statusbar-home-tilde statusbar-page-percent
statusbar-v-padding synctex synctex-editor-command vertical-center window-height window-icon
window-title-basename window-title-home-tilde window-title-page window-width zoom-center
zoom-max zoom-min zoom-step "
zcheck() {   # zcheck FILE — every line a comment, a known set, a known map or an include
  local f=$1 line n=0 k v
  while IFS= read -r line; do
    n=$((n + 1)); [[ -z ${line//[[:space:]]/} || $line == \#* ]] && continue
    read -r k v rest <<<"$line"
    case $k in
      set) [[ $ZOPTS == *[[:space:]]"$v"[[:space:]]* ]] && _ok || _no "${f##*/}:$n: unknown option $v" ;;
      map) [[ ${rest%% *} =~ ^(recolor|reload|print|toggle_statusbar|toggle_inputbar|toggle_index|zoom|scroll|navigate|quit)$ ]] \
             && _ok || _no "${f##*/}:$n: unknown function ${rest%% *}" ;;
      include) [[ -r $(dirname "$f")/$v ]] && _ok || _no "${f##*/}:$n: $v does not resolve" ;;
      *) _no "${f##*/}:$n: $line" ;;
    esac
  done <"$f"
}
case_ "letters in greys of their one ink, no LCD fringe anywhere: fontconfig's rule for every font, GTK's setting (a kana in nvim, Firefox's words had blue and orange edges)"
xmllint --noout "$REPO/configs/home/.config/fontconfig/fonts.conf" 2>/dev/null && _ok || _no "fonts.conf is no XML"
bad=$(grep -rnE '<const>(rgb|bgr|vrgb|vbgr)</const>|lcdfilter|font-antialiasing=.rgba' "$REPO/configs")
[[ -z $bad ]] && _ok || _no "$bad"

case_ "zathurarc: every setting known to zathura, its include found (dark and light)"
mkdir -p "$HOME/.config/fedokawaii"
zcheck "$Z"
ln -sfn themes/light "$HOME/.config/fedokawaii/current"; zcheck "$Z"
ln -sfn themes/dark "$HOME/.config/fedokawaii/current"
case_ "the themes' zathurarc: colours only, each a colour zathura reads"
for t in dark light; do
  zcheck "$TH/$t/zathurarc"
  bad=$(grep -E '^set ' "$TH/$t/zathurarc" | grep -vE '^set +[a-z-]+ +"(#[0-9a-f]{6}|rgba\([0-9]+,[0-9]+,[0-9]+,[01]\.[0-9]+\))"$')
  eq "$bad" "" "$t: a value zathura would not read"
done
case_ "zathurarc: r reloads (the guide's §16.1), Ctrl+r recolours, the font is the terminal's (Sumi Term, 16 px — the legibility floor is 14: 10 pt was 13.3 px, a password typed in a corner)"
has "$(cat "$Z")" $'map r reload'; has "$(cat "$Z")" $'map <C-r> recolor'
has "$(cat "$Z")" 'set font "Sumi Term 12"'
has "$(cat "$REPO/configs/home/.config/fontconfig/fonts.conf")" "<family>JetBrainsMono Nerd Font</family>"
if command -v zathura >/dev/null; then
  case_ "zathurarc: every option it sets is one this zathura knows (its binary, and girara's for the window's)"
  zbin=("$(command -v zathura)"); while read -r l; do zbin+=("$l"); done < <(ldd "${zbin[0]}" 2>/dev/null | grep -o '/[^ ]*girara[^ ]*')
  for o in $(grep -hoE '^set +[a-z-]+' "$Z" "$TH"/*/zathurarc | awk '{print $2}' | sort -u); do
    cat "${zbin[@]}" | grep -aqF -- "$o" && _ok || _no "this zathura has no $o"
  done
fi

# ── bat ──────────────────────────────────────────────────────────────────────
case_ "bat: the terminal's 16 colours (follows the theme), the guide's decorations, nothing else"
config .config/bat/config
eq "$(grep -vE '^(#|$)' "$HOME/.config/bat/config")" "--theme=ansi
--style=numbers,changes,header"
if command -v bat >/dev/null; then
  BAT_CONFIG_PATH=$HOME/.config/bat/config bat --color=always "$Z" >/dev/null 2>"$TMP/err"; r=$?
  eq "$r" 0; eq "$(cat "$TMP/err")" "" "bat's complaint about its config"
fi

# ── btop ─────────────────────────────────────────────────────────────────────
config .config/btop/btop.conf
# btop 1.4.6+ (Fedora 45: 1.4.7) — its config names (btop_config.cpp)
BOPTS=" color_theme theme_background truecolor force_tty presets vim_keys rounded_corners
terminal_sync graph_symbol graph_symbol_cpu graph_symbol_gpu graph_symbol_mem graph_symbol_net
graph_symbol_proc shown_boxes update_ms proc_sorting proc_reversed proc_tree proc_colors
proc_gradient proc_per_core proc_mem_bytes proc_cpu_graphs proc_info_smaps proc_left
proc_filter_kernel proc_aggregate cpu_graph_upper cpu_graph_lower show_gpu_info cpu_invert_lower
cpu_single_graph cpu_bottom show_uptime check_temp cpu_sensor show_coretemp cpu_core_map
temp_scale base_10_sizes show_cpu_freq clock_format background_update custom_cpu_name
disks_filter mem_graphs mem_below_net zfs_arc_cached show_swap swap_disk show_disks
only_physical use_fstab zfs_hide_datasets disk_free_priv show_io_stat io_mode io_graph_combined
io_graph_speeds net_download net_upload net_auto net_sync net_iface base_10_bitrate
show_battery selected_battery show_battery_watts log_level save_config_on_exit
nvml_measure_pcie_speeds rsmi_measure_pcie_speeds gpu_mirror_graph shown_gpus custom_gpu_name0 "
case_ "btop.conf: every name btop's, every value of its kind"
while IFS= read -r line; do
  [[ -z $line || $line == \#* ]] && continue
  k=${line%% =*} v=${line#*= }
  [[ $BOPTS == *[[:space:]]"$k"[[:space:]]* ]] && _ok || _no "unknown name $k"
  case $k in
    graph_symbol) [[ $v =~ ^\"(braille|block|tty)\"$ ]] && _ok || _no "$k = $v" ;;
    color_theme) [[ $v =~ ^\"[^\"/]+\"$ ]] && _ok || _no "$k = $v" ;;
    show_gpu_info) [[ $v =~ ^\"(Auto|On|Off)\"$ ]] && _ok || _no "$k = $v" ;;
    clock_format) [[ $v =~ ^\"[^\"]*\"$ ]] && _ok || _no "$k = $v" ;;   # ("": no clock in the CPU box)
    presets) [[ $v =~ ^\"((cpu|mem|net|proc|gpu[0-5]):[01]:(default|braille|block|tty)[, ]?)+\"$ ]] && _ok || _no "$k = $v" ;;
    update_ms) [[ $v =~ ^[0-9]+$ ]] && ((v >= 100)) && _ok || _no "$k = $v" ;;
    shown_boxes) [[ $v =~ ^\"((cpu|mem|net|proc|gpu[0-5]) ?)+\"$ ]] && _ok || _no "$k = $v" ;;
    *) [[ $v == True || $v == False ]] && _ok || _no "$k = $v (True or False)" ;;
  esac
done <"$HOME/.config/btop/btop.conf"
case_ "btop.conf: kept as written (btop rewrites a config whose first line lacks its version unless told not to)"
has "$(cat "$HOME/.config/btop/btop.conf")" "save_config_on_exit = False"
case_ "btop.conf: four boxes, easy to read (the owner, 4 Nov: \"better spaced, easier to understand\"): processor, card, memory, processes, the network a key away (the guide's §26.5)"
has "$(cat "$HOME/.config/btop/btop.conf")" 'shown_boxes = "cpu gpu0 mem proc"'
has "$(cat "$HOME/.config/btop/btop.conf")" 'show_gpu_info = "Off"'
case_ "btop's theme, both: a file of that name for color_theme, every key btop's, every value a colour"
name=$(sed -n 's/^color_theme = "\(.*\)"/\1/p' "$HOME/.config/btop/btop.conf"); eq "$name" fedokawaii
BKEYS=" main_bg main_fg title hi_fg selected_bg selected_fg inactive_fg graph_text meter_bg proc_misc
cpu_box mem_box net_box proc_box div_line temp_start temp_mid temp_end cpu_start cpu_mid cpu_end
free_start free_mid free_end cached_start cached_mid cached_end available_start available_mid
available_end used_start used_mid used_end download_start download_mid download_end upload_start
upload_mid upload_end process_start process_mid process_end proc_pause_bg "
for t in dark light; do
  [[ -r $TH/$t/btop.theme ]] && _ok || _no "$t: no btop.theme"
  while IFS= read -r line; do
    [[ -z $line || $line == \#* ]] && continue
    [[ $line =~ ^theme\[([a-z_]+)\]=\"#[0-9a-f]{6}\"$ ]] && [[ $BKEYS == *[[:space:]]"${BASH_REMATCH[1]}"[[:space:]]* ]] \
      && _ok || _no "$t: $line"
  done <"$TH/$t/btop.theme"
done
case_ "btop's dividers in their boxes' ink, both themes (row cp4: btop draws a divider's junction cells, ├ and ┤, in the box's ink; a div_line of another ink drew every dark divider two-tone, 6 px of edge2 at each end of a line of edge)"
for t in dark light; do
  box=$(sed -n 's/^theme\[cpu_box\]="\(.*\)"/\1/p' "$TH/$t/btop.theme"); div=$(sed -n 's/^theme\[div_line\]="\(.*\)"/\1/p' "$TH/$t/btop.theme")
  [[ -n $box && $div == "$box" ]] && _ok || _no "$t: div_line $div, the boxes $box"
done
case_ "btop's boxes and dividers are a text screen's rule, edge2, in both moods (§7; cp4's reviewer: light btop alone drew its lines in edge, 1.22:1 beside every other light rule's 1.41:1)"
for t in dark light; do
  e2=$(sed -n 's/^edge2=\([0-9a-f]\{6\}\).*/\1/p' "$TH/$t/panel.conf"); box=$(sed -n 's/^theme\[cpu_box\]="#\(.*\)"/\1/p' "$TH/$t/btop.theme")
  [[ -n $e2 && $box == "$e2" ]] && _ok || _no "$t: btop's boxes $box, edge2 $e2"
done

# ── visidata ─────────────────────────────────────────────────────────────────
# (vd on this machine: the one on PATH — Fedora's visidata, or a venv's — else the live checks
# are skipped; the file itself is checked all the same)
config .config/visidata/config.py
VRC=$HOME/.config/visidata/config.py
case_ "visidata/config.py: every colour one of the terminal's 16 (a number 0-15 or a curses name), or the desktop's own 16 and 17 (foot.ini: the selection's fill and words), and attributes — never the rest of the 256-colour cube; every option set once"
out=$(python3 -I - "$VRC" <<'EOF'
import ast, re, sys
src = open(sys.argv[1]).read()
names = {"black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"}
attrs = {"bold", "underline", "reverse", "italic", "dim", "normal", "blink", "standout", "on", "fg", "bg"}
seen, bad = {}, []
# (and the two lines that keep vd's own statuses box to what it opened: its default message of the day, a sponsors
# link shown even with motd_url '' (visidata/motd.py), and its version line, posted before this file is read)
ALLOWED = {"VisiData.domotd = lambda vd: None", "vd.statuses.clear()"}
# (and the one selection arrow, S234.9: vd has no option for a cursor mark, so its row draw is wrapped — the wrap and its two
# lines, nothing else)
ARROW = {"_fk_draw_row = TableSheet.drawRow", "TableSheet.drawRow = _fk_draw_row_arrow"}
for node in ast.parse(src).body:
    if ast.unparse(node) in ALLOWED | ARROW: continue
    if isinstance(node, ast.FunctionDef) and node.name == "_fk_draw_row_arrow":
        for w in re.findall(r"get_color\('([^']*)'\)", ast.unparse(node)):
            if not all(x in attrs or (x.isdigit() and int(x) <= 25) for x in w.split()):
                bad.append(f"line {node.lineno}: the arrow's colour {w!r} is not the desktop's")
        continue
    if not (isinstance(node, ast.Assign) and len(node.targets) == 1 and isinstance(node.targets[0], ast.Attribute)
            and isinstance(node.targets[0].value, ast.Name) and node.targets[0].value.id == "options"):
        bad.append(f"line {node.lineno}: not an options.NAME = VALUE line"); continue
    k, v = node.targets[0].attr, node.value
    if k in seen: bad.append(f"line {node.lineno}: {k} set again (line {seen[k]})")
    seen[k] = node.lineno
    if k.startswith("color_") or k == "plot_colors":
        if not isinstance(v, ast.Constant) or not isinstance(v.value, str):
            bad.append(f"line {node.lineno}: {k} is not a string"); continue
        for w in v.value.split():
            if w in names or w in attrs or (w.isdigit() and 0 <= int(w) <= 25): continue
            bad.append(f"line {node.lineno}: {k}: {w!r} is not one of the terminal's colours (0-15, the desktop's 16-25)")
print("\n".join(bad))
EOF
)
eq "$out" ""
case_ "visidata: the one selection arrow (S234.9): U+FF011 in the cursor's row, first cell; it moves with the cursor; no traceback"
if command -v vd >/dev/null; then
  printf 'a,b\n1,2\n3,4\n' >"$TMP/vd.csv"
  out=$(XDG_CONFIG_HOME=$HOME/.config python3 -I - "$TMP/vd.csv" <<'EOF'
import os, pty, re, select, struct, fcntl, sys, termios, time
pid, fd = pty.fork()
if pid == 0:
    os.environ["TERM"] = "xterm-256color"
    os.execvp("vd", ["vd", sys.argv[1]])
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 20, 60, 0, 0))
out = b""
def pump(t):
    global out
    end = time.time() + t
    while time.time() < end:
        if select.select([fd], [], [], 0.1)[0]:
            try: out += os.read(fd, 65536)
            except OSError: return
pump(2.5); a = out.decode("utf8", "replace")
os.write(fd, b"j"); pump(1); b = out.decode("utf8", "replace")[len(a):]
os.write(fd, b"gq"); pump(1)
at = lambda s: re.findall(r"(?:\x1b\[(\d+);1H|\r\x1b\[(\d+)d)(?:\x1b\[[0-9;]*m)*\U000FF011", s)     # (curses: CUP, or CR and VPA)
print(bool(at(a)), bool(at(b)) and at(b)[-1:] != at(a)[-1:], "Traceback" in out.decode("utf8", "replace"))
EOF
)
  eq "$out" "True True False"
else
  _ok
fi
case_ "visidata/config.py: the defaults vd takes from the 256-colour cube are all overridden (the ones its 3.3 options list has)"
for k in color_default_hdr color_current_col color_key_col color_selected_row color_note_type color_note_row color_edit_cell \
         color_edit_unfocused color_status color_active_status color_keystrokes color_aggregator color_code color_error \
         color_warning color_working color_menu color_menu_active color_menu_spec color_menu_help color_cmdpalette color_sidebar \
         color_longname_guide color_guide_unwritten color_graph_hidden plot_colors; do
  grep -q "^options\.$k = " "$VRC" && _ok || _no "$k is left at vd's default"
done
case_ "visidata/config.py: what vd draws together stays readable in both palettes (foot.ini's dark and light) — the cursor's column name, each part of the status line: 3:1 or more"
out=$(python3 -I - "$VRC" "$REPO/configs/home/.config/foot/foot.ini" 2>&1 <<'EOF'
import ast, re, sys
opts = {n.targets[0].attr: n.value.value for n in ast.parse(open(sys.argv[1]).read()).body
        if isinstance(n, ast.Assign) and isinstance(n.targets[0], ast.Attribute) and isinstance(n.targets[0].value, ast.Name)
        and n.targets[0].value.id == "options"}
NAMES = "black red green yellow blue magenta cyan white".split()
def spec(name, default=""):        # "bold 0 on 9" → (0, 9): None where it sets no colour
    fg = bg = None; on = False
    for w in opts.get(name, default).split():
        if w == "on": on = True; continue
        n = int(w) if w.isdigit() else NAMES.index(w) if w in NAMES else None
        if n is None: continue
        if on and bg is None: bg = n
        elif not on and fg is None: fg = n
    return fg, bg
def first(*xs): return next((x for x in xs if x is not None), None)
ini = open(sys.argv[2]).read()
def lum(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    c = [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
bad = []
for theme in ("dark", "light"):
    sec = re.search(r"^\[colors-%s\]\n(.*?)(?=^\[|\Z)" % theme, ini, re.M | re.S).group(1)
    kv = dict(re.findall(r"^(\w+)=([0-9a-fA-F]{6})", sec, re.M))
    pal = {i: kv["regular%d" % i] for i in range(8)} | {8 + i: kv["bright%d" % i] for i in range(8)} \
        | {int(k): v for k, v in kv.items() if k.isdigit()}   # (the desktop's own, 16-25: the lacquer 24, its words 25)
    FG, BG = kv["foreground"], kv["background"]
    col = lambda n, d: pal[n] if n is not None else d
    # VisiData 3.3 (update_attr): a colour fills what is not set yet, and replaces what is
    # set only at a higher precedence — the header's two are equal, a status markup is higher
    dflt, hdr, cur = spec("color_default"), spec("color_default_hdr"), spec("color_current_hdr")
    pairs = {"the cursor's column name": (first(hdr[0], dflt[0], cur[0]), first(hdr[1], dflt[1], cur[1]))}
    st = spec("color_active_status")
    pairs["the status line"] = st
    for part, d in (("color_longname_status", "white"), ("color_keystrokes", ""), ("color_working", "")):
        f, b = spec(part, d)
        pairs["the status line's " + part[6:]] = (first(f, st[0]), first(b, st[1]))
    for what, (f, b) in pairs.items():
        lf, lb = lum(col(f, FG)), lum(col(b, BG))
        r = (max(lf, lb) + 0.05) / (min(lf, lb) + 0.05)
        if r < 3: bad.append(f"{theme}: {what}: colour {f} on {b} — {r:.1f}:1")
print("\n".join(bad))
EOF
)
eq "$out" ""
case_ "visidata/config.py: q asks before dropping unsaved changes (quitguard)"
has "$(cat "$VRC")" "options.quitguard = True"
case_ "visidata/config.py: vd fetches nothing at start (its message of the day from visidata.org is off)"
has "$(cat "$VRC")" "options.motd_url = ''"
if [[ -n $REAL_VD ]]; then
  mkdir -p "$HOME/t"; cd "$HOME/t" || exit 1
  printf 'city,temp,day\nSharjah,41,Mon\nDubai,40,Tue\n\xd8\xa7\xd9\x84\xd8\xb9\xd9\x8a\xd9\x86,38,Wed\n\xe6\x9d\xb1\xe4\xba\xac,24,Thu\n' >"trip to Japan.csv"
  case_ "vd reads ~/.config/visidata/config.py without a complaint (batch mode: no screen), and loads a CSV with spaces in its name and Arabic and Japanese cells"
  "$REAL_VD" -b -o out.csv -- "trip to Japan.csv" >"$TMP/vd.out" 2>&1; r=$?
  eq "$r" 0 "$(tail -n 3 "$TMP/vd.out" | tr '\n' '|')"
  lacks "$(cat "$TMP/vd.out")" "unknown option"; lacks "$(cat "$TMP/vd.out")" "Traceback"; lacks "$(cat "$TMP/vd.out")" "rror"
  eq "$(wc -l <out.csv)" 5; has "$(cat out.csv)" $'\xd8\xa7\xd9\x84\xd8\xb9\xd9\x8a\xd9\x86,38,Wed'; has "$(cat out.csv)" $'\xe6\x9d\xb1\xe4\xba\xac,24,Thu'
  case_ "vd sorts a column as a number and saves (a replayed command log: # then [ on temp — the guide's example)"
  printf '%s\n' '{"sheet":"trip to Japan","col":"temp","row":"","longname":"type-int","input":"","keystrokes":"#"}' \
                '{"sheet":"trip to Japan","col":"temp","row":"","longname":"sort-asc","input":"","keystrokes":"["}' >sort.vdj
  "$REAL_VD" -b -p sort.vdj -o sorted.csv -- "trip to Japan.csv" >"$TMP/vd.out" 2>&1; r=$?
  eq "$r" 0 "$(tail -n 3 "$TMP/vd.out" | tr '\n' '|')"
  eq "$(cut -d, -f2 sorted.csv | tr '\n' ' ')" "temp 24 38 40 41 "
  case_ "an empty file, and a broken one (a quote never closed): vd opens them and says so, never a traceback"
  : >empty.csv; printf 'a,b\n1,"open\n' >broken.csv
  "$REAL_VD" -b -o e.tsv -- empty.csv >"$TMP/vd.out" 2>&1; r=$?; eq "$r" 0 "$(tail -n 2 "$TMP/vd.out" | tr '\n' '|')"
  lacks "$(cat "$TMP/vd.out")" "Traceback"
  "$REAL_VD" -b -o b.tsv -- broken.csv >"$TMP/vd.out" 2>&1; r=$?; eq "$r" 0 "$(tail -n 2 "$TMP/vd.out" | tr '\n' '|')"
  lacks "$(cat "$TMP/vd.out")" "Traceback"
  case_ "a large CSV (200,000 rows): loaded and saved in one piece, well within a minute"
  python3 -I -c 'cities = "Sharjah Dubai Ajman".split()
with open("big.csv", "w") as f:
    f.write("id,city,amount\n")
    for i in range(200000): f.write(f"{i},{cities[i % 3]},{i % 997}\n")'
  SECONDS=0; "$REAL_VD" -b -o big.tsv -- big.csv >"$TMP/vd.out" 2>&1; r=$?
  eq "$r" 0 "$(tail -n 2 "$TMP/vd.out" | tr '\n' '|')"; eq "$(wc -l <big.tsv)" 200001
  ((SECONDS < 60)) && _ok || _no "took ${SECONDS}s"
  case_ "vd on the terminal (a pseudo-terminal of its own) with this file: the column names and the status line, then q quits"
  out=$(python3 -I "$REPO/tests/lib/pty_run.py" --cols 100 --rows 30 --timeout 30 --send 4 'q' -- "$REAL_VD" -- "trip to Japan.csv" 2>/dev/null | sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g')
  has "$out" "city"; has "$out" "temp"; has "$out" "Sharjah"; lacks "$out" "Traceback"
  cd / || exit 1
else skip "vd is not installed (dnf install visidata) — its config.py is checked, vd itself is not run"; fi

# ── gdu ──────────────────────────────────────────────────────────────────────
config .config/fedokawaii/themes/dark/gdu.yaml .config/fedokawaii/themes/light/gdu.yaml
for m in dark light; do
GDU=$HOME/.config/fedokawaii/themes/$m/gdu.yaml
case_ "$m: gdu.yaml: a style block only, every key gdu 5.32's (configuration.md), every colour one of tcell's 16 terminal names, the terminal's own (default), or — the row under the cursor, S233 — the mood's band and text_on_select (panel.conf)"
out=$(python3 -I - "$GDU" "$TH/$m/panel.conf" 2>&1 <<'EOF'
import re, sys
keys = {"style": {"header": {"text-color", "background-color", "hidden"}, "footer": {"text-color", "background-color", "number-color"},
                  "selected-row": {"text-color", "background-color"}, "result-row": {"number-color", "directory-color"},
                  "progress-modal": {"current-item-path-max-len"}, "use-old-size-bar": None}}
# (and "default", the terminal's own colour: tcell's GetColor gives Default for it, and Color.String() writes
# Default as "default": github.com/gdamore/tcell color/color.go, read 10 Dec 2026)
names = {"black", "maroon", "green", "olive", "navy", "purple", "teal", "silver", "gray", "red", "lime", "yellow", "blue", "fuchsia", "aqua", "white",
         "default"}
pc = dict(re.findall(r"^(\w+)=([0-9a-f]{6})$", open(sys.argv[2]).read(), re.M))
row = {"text-color": f'"#{pc["text_on_select"]}"', "background-color": f'"#{pc["band"]}"'}
path, bad = [], []
for n, ln in enumerate(open(sys.argv[1]), 1):
    if not ln.strip() or ln.lstrip().startswith("#"): continue
    m = re.match(r"( *)([a-z-]+):(?: (.*))?$", ln.rstrip("\n"))
    if not m: bad.append(f"line {n}: not key: value"); continue
    depth = len(m.group(1)) // 2
    path = path[:depth] + [m.group(2)]
    d = keys
    for k in path[:-1]: d = d.get(k) if isinstance(d, dict) else None
    if not isinstance(d, (dict, set)) or path[-1] not in d: bad.append(f"line {n}: {'.'.join(path)} is not a key gdu has"); continue
    if path[:2] == ["style", "selected-row"] and len(path) == 3:
        if m.group(3) != row[path[-1]]: bad.append(f"line {n}: the row under the cursor's {path[-1]} is {m.group(3)!r}, not {row[path[-1]]}")
    elif m.group(3) is not None and path[-1].endswith("-color") and m.group(3) not in names:
        bad.append(f"line {n}: {m.group(3)!r} is not one of tcell's 16 terminal colours")
if "selected-row" not in open(sys.argv[1]).read(): bad.append("no selected-row: gdu's own blue band")
print("\n".join(bad))
EOF
)
eq "$out" ""
done
case_ "gdu.yaml: ~/.config/gdu/gdu.yaml is theme.sh's link to the mood's (current/), no file of its own in configs/home"
has "$(cat "$REPO/theme.sh")" '"../fedokawaii/current/gdu.yaml:.config/gdu/gdu.yaml"'
[[ ! -e $REPO/configs/home/.config/gdu/gdu.yaml ]] && _ok || _no "a second gdu.yaml, the same for both moods"
if [[ -n $REAL_GDU ]]; then
  case_ "gdu reads gdu.yaml (no screen: --non-interactive) and sizes a folder"
  mkdir -p "$HOME/t/sub"; head -c 300000 /dev/zero >"$HOME/t/sub/big"; : >"$HOME/t/small"
  out=$("$REAL_GDU" --config-file "$GDU" --non-interactive --no-progress "$HOME/t" 2>&1); r=$?
  eq "$r" 0 "$(tail -n 2 <<<"$out" | tr '\n' '|')"; has "$out" "sub"; lacks "$out" "rror"
else skip "gdu is not installed (dnf install gdu) — gdu.yaml is checked, gdu itself is not run"; fi

# ── fzf ──────────────────────────────────────────────────────────────────────
config .config/fedokawaii/fzf.opts
case_ "fzf.opts: every place filled in, three lines"
lacks "$(cat "$HOME/.config/fedokawaii/fzf.opts")" "@ICON_"
eq "$(grep -c . "$HOME/.config/fedokawaii/fzf.opts")" 3
if [[ -z $REAL_FZF ]]; then
  skip "no fzf here: the options are not parsed"
else
  case_ "fzf.opts: every option and colour parsed by fzf ($("$REAL_FZF" --version | cut -d' ' -f1))"
  out=$(FZF_DEFAULT_OPTS_FILE=$HOME/.config/fedokawaii/fzf.opts "$REAL_FZF" --filter x </dev/null 2>&1); r=$?
  eq "$r" 1 "1 = nothing matched; 2 = an option it does not know: $out"
  case_ "fzf.opts: the search line first (no margin), in its box (S249: fzf's sharp input border in edge2, a well's line; no chevron, no separator), the first row under it; the count on the search line; never an ellipsis; the pointer U+FF011"
  out=$(FZF_DEFAULT_OPTS_FILE=$HOME/.config/fedokawaii/fzf.opts SHELL=/bin/bash python3 -I "$REPO/tests/lib/pty_run.py" \
    --cols 40 --rows 8 --hangup 1.5 -- bash -c "printf 'alpha\nbeta gamma delta epsilon zeta eta theta iota\n' | '$REAL_FZF'" \
    | python3 -I -c 'import sys,pyte; s=pyte.Screen(40,8); pyte.ByteStream(s).feed(sys.stdin.buffer.read()); print("\n".join(l.rstrip() for l in s.display))')
  mapfile -t L <<<"$out"
  # (no margin of fzf's, S233 canon 10: the search line is the window's first; foot's pad is the paper)
  eq "${L[0]:0:1}${L[2]:0:1}" "┌└" "the box's top and bottom round the search line"; eq "${L[1]:0:2}" "│ " "what is typed from the third column, no chevron"
  has "${L[1]:-}" "2/2"; has "${L[3]:-}" "alpha"; lacks "$out" "…"; lacks "$out" ".."
  has "${L[3]:-}" $'\U000FF011'"alpha" "the pointer U+FF011 in the row's first column, the row from the next"
  # the windows' own command lines: fzf's stand-in runs the real one, filtering, with them
  stub fzf "exec '$REAL_FZF' \"\$@\" --filter '' >/dev/null 2>\"\$HOME/fzf.err\" </dev/null"
  stub kawa-cell 'echo 9x21'; stub cliphist
  for w in "kawa-clip --tui"; do
    case_ "$w: fzf takes every option and key it is given"
    rm -f "$HOME/fzf.err"; $w; r=$?
    eq "$(cat "$HOME/fzf.err" 2>/dev/null)" "" "fzf's complaint"; ((r <= 1)) && _ok || _no "fzf exited $r"
  done
fi

# ── neovim: lazy.nvim's own settings ─────────────────────────────────────────
case_ "lazy.nvim: no luarocks (no plugin needs a rock: :checkhealth lazy has no ERROR for a missing luarocks or Lua 5.1), no update checks"
L=$REPO/configs/home/.config/nvim/lua/config/lazy.lua
setup_tbl=$(sed -n '/^require("lazy").setup({$/,/^})$/p' "$L")
has "$setup_tbl" "  rocks = { enabled = false }," "rocks off, at the top of setup()"
has "$setup_tbl" "  checker = { enabled = false },"
eq "$(tr -cd '{' <<<"$setup_tbl" | wc -c)" "$(tr -cd '}' <<<"$setup_tbl" | wc -c)" "{ } balanced"
has "$setup_tbl" "  change_detection = { enabled = false }," "no timer watching the config"
case_ "neovim: nvim +Tutor stays possible (the Learn book's first exercise): tutor is never among the plugins taken off"
line=$(grep 'disabled_plugins = ' "$L")
has "$line" '"gzip"'; lacks "$line" '"tutor"'

# ── neovim: lighter, and at the lock's commits (T30) ─────────────────────────
NV=$REPO/configs/home/.config/nvim
case_ "the lock is shipped, in lazy.nvim's own form: one plugin a line, sorted as it sorts them, 40-digit commits; the line nvim_off_lock reads"
LOCK=$NV/lazy-lock.json
out=$(python3 -I -B - "$LOCK" <<'PY'
import json, re, sys
text = open(sys.argv[1]).read()
d = json.loads(text)
names = list(d)
print(names == sorted(names), all(re.fullmatch("[0-9a-f]{40}", v["commit"]) and v["branch"] for v in d.values()))
want = "{\n" + ",\n".join(f'  "{n}": {{ "branch": "{v["branch"]}", "commit": "{v["commit"]}" }}' for n, v in d.items()) + "\n}\n"
print(text == want, len(d))
PY
)
has "$out" "True True"; has "$out" "True $(sed -n 's/^ *"\([^"]*\)": *{.*"commit": *"\([0-9a-f]*\)".*/\1 \2/p' "$LOCK" | wc -l)"
case_ "his own config, minimal: the lock is the handful and no more, and no line asks for LazyVim"
eq "$(sed -n 's/^ *"\([^"]*\)": *{.*/\1/p' "$LOCK" | tr '\n' ' ')" "gitsigns.nvim iron.nvim lazy.nvim mason.nvim nvim-dap nvim-dap-ui nvim-nio nvim-treesitter snacks.nvim which-key.nvim "
lacks "$(grep -rl 'LazyVim\.\|lazyvim' "$NV" 2>/dev/null)" "nvim"
case_ "every plugin a spec names is in the lock (a plugin not pinned would float)"
for s in $(grep -rhoE '"[A-Za-z][A-Za-z0-9_-]*/[A-Za-z0-9_.-]+"' "$NV/lua/plugins" | grep -v '^"text/' | tr -d '"'); do has "$(cat "$LOCK")" "\"${s##*/}\":"; done
case_ "nothing floats: no Lazy! sync or update; every plugin step is Lazy! restore"
for f in setup.sh theme.sh; do
  lacks "$(cat "$REPO/$f")" "Lazy! sync"; lacks "$(cat "$REPO/$f")" "Lazy! update"; lacks "$(cat "$REPO/$f")" "Lazy! install"
  has "$(cat "$REPO/$f")" "'+Lazy! restore' '+Lazy! clean'"
done
case_ "Mason: setup installs what verify asks for (nothing else fetches them)"
tools=$(sed -n 's/^MASON_TOOLS="\(.*\)"$/\1/p' "$REPO/setup.sh")
[[ -n $tools ]] && _ok || _no "no MASON_TOOLS in setup.sh"
has "$(cat "$REPO/verify.sh")" "for b in $tools; do test -x ~/.local/share/nvim/mason/bin/"
case_ "the status line: nothing cut with an ellipsis, and every group it names is the colourscheme's"
SL=$NV/lua/config/statusline.lua
lacks "$(cat "$SL")" "…"
missing=""
for g in $(grep -o 'KawaSt[A-Z][A-Za-z]*' "$SL" | sort -u); do
  n=${g#KawaSt}
  grep -q "\"$n\"" "$NV/lua/plugins/colorscheme.lua" || missing="$missing $n"
done
for n in Normal Insert Visual Replace Command Terminal Error Warn Info Hint; do
  case $n in
    Error|Warn|Info|Hint) grep -q "$n = \"#" "$NV/lua/plugins/colorscheme.lua" || missing="$missing $n" ;;
    *) grep -q "tile(\"$n\"" "$NV/lua/plugins/colorscheme.lua" || missing="$missing $n" ;;
  esac
done
eq "$missing" ""
case_ "the parsers: setup's step reads prefetch.lua's list, one list; the languages taught are in it"
parsers=$(sed -n '/^local PARSERS = {/,/}/p' "$NV/lua/config/prefetch.lua")
for l in python rust bash lua markdown markdown_inline json toml; do has "$parsers" "\"$l\""; done
for l in tsx typescript javascript html xml; do lacks "$parsers" "\"$l\""; done
has "$(cat "$REPO/setup.sh")" "require(\"config.prefetch\").sync()"

case_ "neovim: its font 2 px bigger and its ground solid while it runs, the see-through he chose back when it ends or is suspended, in both moods and after a theme switch; the notes page reads init alone and stays see-through"
if command -v nvim >/dev/null; then
  mkdir -p "$TMP/glasshome/.local/state/fedokawaii"; printf '[colors-dark]\nalpha=0.96\n' >"$TMP/glasshome/.local/state/fedokawaii/foot-glass.ini"
  out=$(HOME=$TMP/glasshome nvim --clean --headless -c "lua
    local sent = {}
    vim.api.nvim_ui_send = function(s) sent[#sent + 1] = (s:gsub('\27', 'E'):gsub('\\\\', 'B')) end
    vim.cmd.colorscheme = function() end
    local s = dofile('$NV/lua/plugins/colorscheme.lua')[1]
    s.init()
    local function say(what) io.stdout:write(what, ': ', table.concat(sent, ' '), '\n'); sent = {} end
    vim.cmd('silent! doautocmd UIEnter'); say('init alone')
    s.config(); say('config')
    vim.o.background = 'dark'; sent = {}
    vim.cmd('doautocmd UIEnter'); say('enter')
    vim.cmd('doautocmd VimSuspend'); say('suspend')
    vim.cmd('doautocmd VimResume'); say('resume')
    vim.o.background = 'light'; sent = {}
    vim.cmd('doautocmd ColorScheme'); say('switch')
    vim.cmd('doautocmd VimLeavePre'); say('leave')" -c 'qa!' 2>&1)
  has "$out" "init alone: "$'\n'
  has "$out" "config: E]7700;2EB"
  has "$out" "enter: E]11;[100]#181715EB"
  has "$out" "suspend: E]11;[96]#181715EB E]7700;0EB"
  has "$out" "resume: E]7700;2EB E]11;[100]#181715EB"
  has "$out" "switch: E]11;[100]#e8e3c2EB"
  has "$out" "leave: E]11;[96]#e8e3c2EB E]7700;0EB"
fi

case_ "foot's overlays in the active theme's inks (cp1, F13): the patch reads the scroll indicator, search box, URL marks and jump labels from term_theme_get, as foot 1.28.0 read [colors-dark] whichever theme was on"
fp=$REPO/src/foot/foot.patch
for k in scrollback_indicator search_box url jump_label; do
  grep -qE "^\+.*term_theme_get\(term\)->(use_custom\.)?$k" "$fp" && _ok || _no "foot.patch: $k still read from colors_dark"
done
lacks "$(grep -E '^\+' "$fp" | grep -v '^+++')" "colors_dark" "foot.patch adds a read of colors_dark"
has "$(sed -n '/^\[colors-light\]/,/^\[/p' "$REPO/configs/home/.config/foot/foot.ini")" "scrollback-indicator=e8e3c2 122625"
done_
