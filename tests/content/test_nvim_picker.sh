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
# his plugin folder is linked in: the copy of the config must never install into it
sed -i "s/install = { colorscheme/install = { missing = false, colorscheme/" "$W/.config/nvim/lua/config/lazy.lua"
for i in $(seq 1 30); do echo "gsettings $i" >"$W/proj/kawa-$i.txt"; echo "other $i" >"$W/proj/zz-$i.txt"; done
( cd "$W/proj" && git init -q && git add . && git -c user.name=t -c user.email=t@t commit -qm t ) >/dev/null 2>&1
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
# the small input box (Space e then a: a new file; r: rename), keys typed one by one, ONE Enter
snd '<Esc><Esc>:cd '"$W/proj"'<CR>'; sleep 0.5
snd ' e'; sleep 2.5
snd 'a'; sleep 1.5
eq "$(ex 'luaeval("vim.bo.filetype")')" snacks_input "new file: the input box opened"
for c in k a w a; do snd "$c"; sleep 0.4; done
eq "$(ex 'pumvisible()')" 0 "new file: a menu is open over the box"
snd '<CR>'; sleep 1.5
eq "$([[ -e $W/proj/kawa ]] && echo yes || echo no)" yes "new file: one Enter made the file"
snd '<Esc><Esc>'; sleep 0.5
# every vim.ui.input (the tree's rename, Space c r): one Enter returns what was typed
snd ':lua vim.ui.input({prompt="name"}, function(v) vim.g.got = v end)<CR>'; sleep 1.5
for c in k a w a; do snd "$c"; sleep 0.4; done
snd '<CR>'; sleep 1
eq "$(ex 'get(g:, "got", "none")')" kawa "vim.ui.input: one Enter returns the typed name"
case_ "typing in a .sql file never waits: neovim's sqlcomplete sleeps 2 s a time (no dbext), as-you-type completion calls it"
printf '' >"$W/proj/a.sql"; snd '<Esc><Esc>:e! a.sql<CR>i'; sleep 1
a=$(date +%s%N)
for c in S E L E C T ' ' t i t l e ' ' F R O M ' ' b '.'; do snd "$c"; done
eq "$(ex 'getline(1)')" "SELECT title FROM b." "what is typed is not there"
ms=$((($(date +%s%N) - a) / 1000000)); ((ms < 2000)) && _ok || _no "20 keys took $ms ms"
eq "$(ex '&omnifunc')" "" "the sleeping completion is still the file's"
snd '<Esc>:e! kawa-1.txt<CR>'; sleep 0.5

case_ "a JSON file shows its quotes (conceal is Markdown's), and the Markdown opened after it still hides its marks"
printf '{\n "title": "Kokoro"\n}\n' >"$W/proj/b.json"; printf '# a\n' >"$W/proj/c.md"
snd '<Esc><Esc>:e! b.json<CR>'; sleep 1; eq "$(ex '&conceallevel')" 0 "the quotes are hidden"
snd ':e! c.md<CR>'; sleep 1.5; eq "$(ex '&conceallevel > 0')" 1 "Markdown's marks show"
snd ':e! kawa-1.txt<CR>'; sleep 0.5

# the Space sweep: every key that opens a picker opens a prompt whose completion is off
snd '<Esc><Esc>:e kawa-1.txt<CR>ihello<Esc>:w<CR>'; sleep 1   # something to undo, a recent file
# (Space f r reads the old-files list, empty in a fresh session; Space f d lists the language server's problems: nothing opens without one running here)
for k in ' ,' ' fh' ' fk' ' gs' ' gl' ' gb' ' fu' ' /' '  '; do
  snd '<Esc><Esc>'; sleep 0.4; snd "$k"; sleep 1.8
  eq "$(ex 'luaeval("vim.bo.filetype")')" snacks_picker_input
  eq "$(ex 'luaeval("vim.o.autocomplete and 1 or 0")')" 0 "Space${k}: its prompt has no completion"
done
snd '<Esc><Esc>'; sleep 0.4
kill "$(cat "$W/pid")" 2>/dev/null
done_
