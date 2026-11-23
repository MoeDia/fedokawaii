#!/usr/bin/env bash
# tests/static/test_superseded.sh — S57.3: what the design replaced stays replaced. Every piece docs/superseded.md
# lists as "remove" is named below; the test fails while a tracked file carries that name or a tracked file refers
# to it (allowed: docs/superseded.md, .claude's notes, this test). A row that becomes "removed" keeps its names here,
# so the old piece cannot come back. The dwl motions (s57f) are code enums, checked by test_dwlconfig.sh.
. "$(dirname "$0")/../lib/harness.sh"

names=(
  lock-samurai greet-samurai art/samurai.txt build-samurai.py          # the samurai lock and boot menu (s57c, s57e)
  head-bar head-32 head-48 head.six browser/head-   # the Fedora head in the bar, fetch, Helium (s57c)
  fedora-head.txt build-head.py docs/art/heads.md plymouth/sumi/head   # its sources and the splash's pictures (s57c2)
  kawatype/hands.txt build-typing-art.py                                # the typing hands (s57d)
  bar-options.py lock-options.py lk-options.py menu-options.py pixel-options.py helium-options.py   # option sheets (s57c)
)

case_ "docs/superseded.md still lists every name below as a row"
for n in "${names[@]}"; do
  [[ $n == *-options.py ]] && n=options.py       # (the doc writes them as tools/{bar,lock,…}-options.py)
  grep -qF -- "${n%.py}" "$REPO/docs/superseded.md" && _ok || _no "$n is not in docs/superseded.md"
done

files=$(git -C "$REPO" ls-files | grep -vE '^\.claude/|^docs/superseded\.md$|^tests/static/test_superseded\.sh$')
for n in "${names[@]}"; do
  case_ "nothing tracked is named or refers to $n"
  hit=$(grep -F -- "$n" <<<"$files" | head -n 3 || true)
  refs=$(cd "$REPO" && tr '\n' '\0' <<<"$files" | xargs -0 grep -lIF -- "$n" 2>/dev/null | head -n 5 || true)
  [[ -z $hit && -z $refs ]] && _ok || _no "still there: ${hit//$'\n'/ } ${refs//$'\n'/ }"
done

# S108.2 (the owner, 12 Nov: "we ditched that fully"): no surface draws or names Fedora's mark; the skull or nothing,
# the OS name as text only (allowed besides the above: the regress list's history and the owner's own words in
# docs/nitpicks.tsv, S207.1)
case_ "no tracked file draws or describes the Fedora mark (S108.2)"
refs=$(cd "$REPO" && grep -vxE 'tools/regress/README\.md|docs/nitpicks\.tsv' <<<"$files" | tr '\n' '\0' | xargs -0 /usr/bin/grep -lIiE -- 'fedora[ _-]?(head|logo|mark)' 2>/dev/null | head -n 5 || true)
[[ -z $refs ]] && _ok || _no "still there: ${refs//$'\n'/ }"

# r29 d04: the torii of the old lock and boot art is gone: no file named for it, no code line (comments and the
# wallpapers' own titles aside) draws or names it
case_ "no tracked file is named for the torii, no code line names it (d04)"
refs=$(cd "$REPO" && grep -vxF configs/home/.local/share/fedokawaii/wallpapers.list <<<"$files" | tr '\n' '\0' \
  | xargs -0 /usr/bin/grep -InE -- '^[^#]*torii' 2>/dev/null | grep -vE '^(docs/|tests/)' | head -n 5 || true)
[[ -z $refs && -z $(grep -i torii <<<"$files") ]] && _ok || _no "still there: ${refs//$'\n'/ }"

# r29 d04: the old launcher (fuzzel) and the old lock and menus (swaylock, wofi, bemenu, rofi) are gone: no tracked file
# is named for them and no script in bin/ or configs/ runs them (theme.sh's retire lines and the docs aside)
case_ "no file is named for fuzzel or the old menus, no script runs them (d04)"
refs=$(cd "$REPO" && tr '\n' '\0' <<<"$files" | xargs -0 /usr/bin/grep -InE -- '^[^#]*\b(exec|run|spawn|Popen|"|\x27)?(fuzzel|swaylock|wofi|bemenu)( |"|\x27|$)' 2>/dev/null \
  | grep -E '^(bin|configs)/' | grep -vE '/(policies|chromium)/' | head -n 5 || true)
[[ -z $refs && -z $(grep -iE 'fuzzel|swaylock|wofi|bemenu' <<<"$files") ]] && _ok || _no "still there: ${refs//$'\n'/ } $(grep -iE 'fuzzel|swaylock|wofi|bemenu' <<<"$files")"

# r29 d04: the old icon sets are gone: the product's icons are Sumi Icons only; no manifest line installs Font Awesome,
# Material, Papirus or a Nerd symbols font
case_ "no manifest or setup line installs an old icon set (d04)"
refs=$(cd "$REPO" && /usr/bin/grep -nIiE -- '^[^#]*(fontawesome|font-awesome|papirus|material-icons|symbols-nerd)' lib/manifest.sh setup.sh theme.sh 2>/dev/null | awk -F: -v r="$(grep -n '^RETIRED_PKGS' "$REPO/lib/manifest.sh" | cut -d: -f1)" '$1!~/manifest/ || $2<r' | head -n 5 || true)
[[ -z $refs ]] && _ok || _no "still there: ${refs//$'\n'/ }"

# r29 d04: no demon or angel outside the wallpapers (r28-dn01): no code line in bin/, configs/setup, lib or the shell
# entry points names one, and the boot splash is Sumi's, not a stock theme
case_ "no code line names the demon or the angel, the boot splash is sumi (d04)"
refs=$(cd "$REPO" && /usr/bin/grep -InE -- '^[^#]*\b(demon|angel|oni)\b' bin/* configs/setup/kawa-* lib/*.sh setup.sh theme.sh fedokawaii.sh 2>/dev/null | head -n 5 || true)
[[ -z $refs && -d $REPO/configs/setup/plymouth/sumi && $(ls "$REPO/configs/setup/plymouth") == sumi ]] && _ok || _no "still there: ${refs//$'\n'/ }"

# r29 O35 (S175: "Helium goes whatever"): Firefox is the one browser, so nothing the product ships, builds or teaches
# names Helium: not the Guide, not a lesson, not a check or a comment. Allowed: theme.sh's retire line (it clears an
# old install's launcher) and helium-bin in FORBIDDEN_PKGS and PACKAGES.md's never-present list (verify fails while it is installed); the tests, the round's
# notes and history (superseded.md, nitpicks.tsv, the regress list) aside
case_ "nothing shipped, built or taught names Helium (O35)"
refs=$(cd "$REPO" && grep -vE '^(tests/|docs/superseded\.md$|docs/nitpicks\.tsv$|tools/regress/README\.md$)' <<<"$files" | tr '\n' '\0' \
  | xargs -0 /usr/bin/grep -InIi -- 'helium' 2>/dev/null | grep -vE "^theme\.sh:[0-9]+:retire [^ ]*helium\.desktop 'Helium'$|^lib/manifest\.sh:[0-9]+:.*brave-keyring helium-bin |^PACKAGES\.md:[0-9]+:\(chromium, brave-browser, brave-origin, helium-bin\) " || true)
[[ -z $refs ]] && _ok || _no "$(wc -l <<<"$refs") lines still name it, first: $(head -n 5 <<<"$refs" | cut -c1-120 | tr '\n' ' ')"

done_
