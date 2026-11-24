#!/usr/bin/env bash
# tests/content/test_nvim_picker.sh — the pickers (Space Space, Space /) really filter: a headless
# neovim with the repo's config and the installed plugins, the letters typed over its socket
# (O82: with `autocomplete` on, neovim's own menu opened over the prompt and took the letters).
. "$(dirname "$0")/lib.sh"
sandbox
NV=$REPO/configs/home/.config/nvim
PL=${XDG_DATA_HOME_REAL:-/home/${SUDO_USER:-$USER}/.local/share/nvim}
if [[ -z $REAL_NVIM || ! -d $PL/lazy/snacks.nvim ]]; then
  case_ "the pickers filter"; skip "no neovim or no snacks.nvim installed here"; done_; exit 0
fi
case_ "Space Space and Space / filter what is typed: no completion menu over the prompt, fewer items than files"
W=$TMP/nvh; mkdir -p "$W/.config" "$W/.local/state" "$W/.cache" "$W/.local/share" "$W/proj"
cp -r "$NV" "$W/.config/nvim"; ln -s "$PL" "$W/.local/share/nvim"
for i in $(seq 1 30); do echo "gsettings $i" >"$W/proj/kawa-$i.txt"; echo "other $i" >"$W/proj/zz-$i.txt"; done
sock=$W/nv.sock
( cd "$W/proj" && HOME=$W XDG_CONFIG_HOME=$W/.config XDG_DATA_HOME=$W/.local/share XDG_STATE_HOME=$W/.local/state \
  XDG_CACHE_HOME=$W/.cache "$REAL_NVIM" --headless --listen "$sock" >/dev/null 2>&1 & echo $! >"$W/pid" )
sleep 3
ex() { "$REAL_NVIM" --server "$sock" --remote-expr "$1" 2>&1; }
snd() { "$REAL_NVIM" --server "$sock" --remote-send "$1" >/dev/null 2>&1; }
shown='luaeval("(function() local p=Snacks.picker.get()[1] return p and #p.list.items or -1 end)()")'
snd '<Esc>:lua Snacks.picker.files()<CR>'; sleep 1.5; snd 'kawa'; sleep 3
eq "$(ex 'pumvisible()')" 0 "files: a menu is open over the prompt"
eq "$(ex "$shown")" 30 "files: kawa should leave the 30 kawa-N files"
snd '<Esc><Esc>'; sleep 0.5
snd ':lua Snacks.picker.grep()<CR>'; sleep 1.5; snd 'gsettings'; sleep 3
eq "$(ex 'pumvisible()')" 0 "grep: a menu is open over the prompt"
eq "$(ex "$shown")" 30 "grep: gsettings is on 30 lines"
snd '<Esc><Esc>'; sleep 0.5
# letters one by one, as typed by hand: the cursor stays after what is typed (the statusline's redraw
# on the mode change once put it back at column 0 after the first letter)
snd ':lua Snacks.picker.grep()<CR>'; sleep 1.5
for c in g s e t t; do snd "$c"; sleep 0.5; done; sleep 3
eq "$(ex 'luaeval("(function() local p=Snacks.picker.get()[1] return p.input.filter.search end)()")')" gsett "grep: the letters typed one by one keep their order"
eq "$(ex "$shown")" 30 "grep: gsett typed by hand is on 30 lines"
kill "$(cat "$W/pid")" 2>/dev/null
done_
