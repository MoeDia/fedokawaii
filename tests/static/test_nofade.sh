#!/usr/bin/env bash
# tests/static/test_nofade.sh — S162.1a (owner): "never use fading as an animation anywhere in this system". dwl's
# moves are held by test_dwl_anim.sh; this holds the rest of what draws: the boot splash, the greeter, the lock's
# module and every stylesheet that ships. Shown or hidden is fine (an opacity of 0 or 1); a value in between, or
# one that changes over time, is a fade.
. "$(dirname "$0")/../lib/harness.sh"

case_ "the splash (plymouth sumi): every SetOpacity is 0 or 1, and line_opacity is only ever called with 0 or 1"
s="$REPO/configs/setup/plymouth/sumi/sumi.script"
bad=$(grep -n 'SetOpacity(' "$s" | grep -vE 'SetOpacity\((0|1|o)\);' | head -3)
calls=$(grep -n 'line_opacity *(' "$s" | grep -v '^[0-9]*:fun ' | grep -vE 'line_opacity\((0|1)\);' | head -3)
inner=$(sed -n '/^fun line_opacity/,/^}/p' "$s" | grep -c 'SetOpacity(o)')
[[ -z $bad && -z $calls ]] && ((inner > 0)) && _ok || _no "a splash opacity in between: ${bad}${calls}"

case_ "the greeter and the lock's module: an opacity or alpha is a literal 0 or 1 (kawa-greet's marks drawn at 1, never stepped)"
g="$REPO/configs/setup/kawa-greet" m="$REPO/src/kawa-lockmod/kawa-lockmod.c"
bad=$(grep -nE 'set_opacity\(' "$g" "$m" | grep -vE 'set_opacity\([^,]*,? *(0|1)\)' | head -3)
bad+=$(grep -nE '\bdrawn\(' "$g" | grep -v 'def drawn' | grep -vE 'drawn\([^)]*, (1|1\.25 if f else 1), 1, flat\)' | head -3)
[[ -z $bad ]] && _ok || _no "a stepped opacity: $bad"

case_ "no shipped stylesheet animates: no @keyframes, no animation, no transition but 'none'"
mapfile -t css < <(cd "$REPO" && find configs -name '*.css' | sort)
bad=$(cd "$REPO" && grep -nE '@keyframes|(^|[;{ ])animation(-[a-z]+)? *:|(^|[;{ ])transition(-[a-z]+)? *: *[^n ;]' "${css[@]}" | head -3)
((${#css[@]} > 5)) && [[ -z $bad ]] && _ok || _no "a stylesheet that moves (${#css[@]} files): $bad"

done_
