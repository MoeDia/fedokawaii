#!/usr/bin/env bash
# tests/content/test_notes.sh — kawa-notes (Super+N) and its page (notes.lua), as the owner asked in
# S225.13: one window, write and save — a list of notes and the page, nothing else. The key's
# command (a kawa-term --once window), what runs inside (neovim on ~/notes/notes.md, notes.lua its
# whole configuration), what is typed saved at once with no save key, Tab / Shift+Tab / Ctrl+N, the
# column (notes.md first, the rest by name, never an ellipsis), "saved" at the foot, a change on disk
# read in, misuse. The window's neovim is the real one when this machine has it.
. "$(dirname "$0")/lib.sh"

setup() {   # setup — a fresh sandbox
  sandbox; unset KAWA_NOTES KAWA_NOTES_DIR
  export N=$HOME/notes/notes.md
}

# ── the key and the window ───────────────────────────────────────────────────
case_ "Super+N's command (kawa-notes): one floating kawa-term window, once (the same key closes it), running --inside — nothing else, the notes untouched"
setup; stub kawa-term
rc 0 kawa-notes
called "^kawa-term --float --once notes notes 64x41 -- .*/kawa-notes --inside\$"
[[ ! -e $N ]] && _ok || _no "the press touched the notes"
not_called 'kawa-warm'

case_ "inside: neovim on notes.md (made if missing, with its folder), notes.lua its whole configuration, no swap file, no ShaDa, KAWA_NOTES_DIR handed over"
setup; stub nvim 'printf "%s\n" "$@" >"$HOME/nvim.args"; env >"$HOME/nvim.env"'
kawa-notes --inside
eq "$(cat "$HOME/nvim.args")" "-n
-i
NONE
-u
$HOME/.config/fedokawaii/notes.lua
--
$N"
has "$(cat "$HOME/nvim.env")" "KAWA_NOTES_DIR=$HOME/notes"
[[ -f $N && ! -s $N ]] && _ok || _no "notes.md not made empty"
case_ "...notes already there: kept as they are"
printf 'milk\n' >"$N"; kawa-notes --inside; eq "$(cat "$N")" "milk"
case_ "...KAWA_NOTES elsewhere (spaces, Arabic, Japanese): made there, its folder the list's"
setup; stub nvim 'env >"$HOME/nvim.env"'
export KAWA_NOTES="$HOME/my notes/ملاحظات/日記.md"
kawa-notes --inside
[[ -f $KAWA_NOTES ]] && _ok || _no "not made"
has "$(cat "$HOME/nvim.env")" "KAWA_NOTES_DIR=$HOME/my notes/ملاحظات"
case_ "...the folder cannot be made (a file in its place): fails, no neovim"
setup; : >"$HOME/notes"; stub nvim 'echo ran >"$HOME/ran"'
rc 1 kawa-notes --inside; [[ ! -e $HOME/ran ]] && _ok || _no "neovim ran"

case_ "misuse and help: a stray argument is exit 2, nothing started; --help names Super+N"
setup; stub kawa-term
rc 2 kawa-notes --bogus; rc 2 kawa-notes --today; rc 2 kawa-notes --tidy; rc 2 kawa-notes --todo; rc 2 kawa-notes notes.md
not_called 'kawa-term'
rc 0 kawa-notes --help; has "$(kawa-notes --help)" "Super+N"

# ── notes.lua, in a real neovim ──────────────────────────────────────────────
if [[ -z $REAL_NVIM ]]; then
  skip "no neovim here: notes.lua not run"
else
  setup; rm -f "$STUBS/nvim"; config .config/fedokawaii/notes.lua .config/fedokawaii/icons.sh; config .config/nvim/lua/config/clipboard.lua
  stub nvim "exec '$REAL_NVIM' --clean \"\$@\""     # (the page alone, without the editor's config)
  ours() { local p; for p in $(pgrep -f "$TMP" 2>/dev/null); do kill -KILL "$p" 2>/dev/null; done; }
  trap ours EXIT
  mkdir -p "$HOME/notes"; printf 'first\n' >"$N"
  printf 'a clock\n' >"$HOME/notes/ideas.md"; printf 'rice\n' >"$HOME/notes/shopping.md"
  printf 'x\n' >"$HOME/notes/a-very-long-name-of-a-note.md"; printf 'not a note\n' >"$HOME/notes/list.txt"
  steps() {   # steps — the window's neovim set up as the window sets it up, then steps.lua run; one line per step
    cat >"$TMP/steps.lua" <<'STEPSLUA'
local function out(s) io.stdout:write(s .. "\n") end
local function keys(k) vim.api.nvim_feedkeys(vim.keycode(k), "tx", false) end
local function col()
  for _, w in ipairs(vim.api.nvim_list_wins()) do
    local c = vim.api.nvim_win_get_config(w)
    if c.zindex == 45 then return w, c end
  end
end
local function rows()
  local w = col()
  if not w then return "none" end
  local t = {}
  for _, l in ipairs(vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(w), 0, -1, false)) do
    local s = l:gsub("│", ""):gsub("%s+$", "")
    if s ~= "" then t[#t + 1] = s end
  end
  return table.concat(t, "|")
end
local function name() return vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":t") end
local function answer(a) vim.fn.input = function() return a end end
local function foot()
  for _, w in ipairs(vim.api.nvim_list_wins()) do
    local c = vim.api.nvim_win_get_config(w)
    if c.zindex == 40 then return (vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(w), 0, 1, false)[1]:gsub("^%s+", "")), c.row == vim.o.lines - 1 end
  end
  return "none", false
end
local function disk(f) local h = io.open(f); local s = h:read("a"); h:close(); return (s:gsub("\n", "|")) end
local function run()
  out("list: " .. rows())
  out("tabline: " .. vim.o.tabline)
  local f, last = foot()
  out("foot: " .. f .. " " .. tostring(last))
  out("first: " .. name() .. " mode " .. vim.fn.mode())
  keys("<Esc>A hello<Esc>")                         -- no save key: the file has it at once
  out("typed: " .. disk(vim.env.KAWA_NOTES_DIR .. "/notes.md"))
  local round = {}
  for _ = 1, 5 do keys("<Tab>"); round[#round + 1] = name() end
  out("tab: " .. table.concat(round, " "))
  keys("<S-Tab>"); out("shift+tab: " .. name())
  keys("<S-Tab>"); out("back round: " .. name())
  keys("<Tab>"); keys("<Tab>"); keys("<Tab>"); keys("<Esc>A clock<Esc>"); keys("<Tab>")     -- ideas, typed in, left by Tab
  out("left typed: " .. disk(vim.env.KAWA_NOTES_DIR .. "/ideas.md"))
  answer("trips/2027.md"); keys("<C-n>"); keys("<Esc>Apack the tent<Esc>")
  out("new: " .. name() .. " " .. rows() .. " | " .. disk(vim.env.KAWA_NOTES_DIR .. "/trips2027.md"))
  answer(""); keys("<C-n>"); answer(".hidden"); keys("<C-n>")
  out("no name: " .. name() .. " " .. #vim.fn.globpath(vim.env.KAWA_NOTES_DIR, "*.md", false, true))
  answer("ideas"); keys("<C-n>"); out("same name: " .. name() .. " " .. #vim.fn.globpath(vim.env.KAWA_NOTES_DIR, "*.md", false, true))
  kawa_notes_click(4); out("click slot 2: " .. name())
  kawa_notes_click(3); out("click slot 1: " .. name())
  kawa_notes_click(2); kawa_notes_click(20); out("click nothing: " .. name())
  answer("ideas"); kawa_notes_click(vim.o.lines); out("click + new: " .. name())
  local f2 = vim.env.KAWA_NOTES_DIR .. "/ideas.md"                    -- changed on disk meanwhile
  local h = io.open(f2, "a"); h:write("from the phone\n"); h:close()
  vim.cmd("checktime"); out("read in: " .. table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "|"))
  vim.cmd("qa!")
end
vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = function() vim.defer_fn(run, 200) end })
STEPSLUA
    KAWA_NOTES_DIR=$HOME/notes timeout 20 nvim --headless -n -i NONE -u ~/.config/fedokawaii/notes.lua -c "luafile $TMP/steps.lua" -- "$N" 2>&1
  }
  out=$(steps)
  case_ "the column: notes.md first, then the other .md files by name (no .txt), numbered, the open one marked by the one pointer (U+FF011) in the first cell, + new at its foot; a long name cut at a word, never an ellipsis"
  has "$out" "list: 󿀑 01 notes|  02 a-very|  03 ideas|  04 shopping|  +  new"
  lacks "$out" "…"; lacks "$out" "list"$'.txt'
  case_ "the headings (§7): over the column its sign muted, \"notes\" strong, the beads (U+FF00E) edge2; over the page its sign, the note's name, the beads to the last column; no underline anywhere"
  has "$out" "tabline: %#KawaGround#  %#KawaHeadSign#"; has "$out" "%#KawaHeadWord#notes%#KawaGround# %#KawaBead#"
  has "$out" "%#KawaGround# %#KawaHeadSign#$(sed -n "s/^ICON_PEN=\$'\(.*\)'$/\1/p" "$REPO/configs/home/.config/fedokawaii/icons.sh" | xargs -0 printf '%b')%#KawaGround#  %#KawaHeadWord#notes%#KawaGround# %#KawaBead#"
  lacks "$(cat "$HOME/.config/fedokawaii/notes.lua")" "underline"
  case_ "the page opens on notes.md, typing; \"saved\" quiet at the foot, on the window's last row"
  has "$out" "first: notes.md mode i"; has "$out" "foot: saved true"
  case_ "what is typed is in the file at once, with no save key"
  has "$out" "typed: first hello|"
  case_ "Tab turns to the next note, round to notes.md again; Shift+Tab to the one before, and round the other way"
  has "$out" "tab: a-very-long-name-of-a-note.md ideas.md shopping.md notes.md a-very-long-name-of-a-note.md"
  has "$out" "shift+tab: notes.md"; has "$out" "back round: shopping.md"
  case_ "a note left by Tab keeps what was typed in it"
  has "$out" "left typed: a clock clock|"
  case_ "Ctrl+N asks a name: NAME.md made in the folder (no folder in the name, no second .md), opened typing, in the column in its place; no name, or a hidden one: nothing; a name that is there opens that one"
  has "$out" "new: trips2027.md   01 notes|  02 a-very|  03 ideas|  04 shopping|󿀑 05 trips2027|  +  new | pack the tent|"
  has "$out" "no name: trips2027.md 5"; has "$out" "same name: ideas.md 5"
  case_ "a click in the column opens a note (a slot), on the air nothing, on + new asks a name"
  has "$out" "click slot 2: a-very-long-name-of-a-note.md"; has "$out" "click slot 1: notes.md"
  has "$out" "click nothing: notes.md"; has "$out" "click + new: ideas.md"
  case_ "a change made on disk meanwhile (a sync tool, a shell) is read in"
  has "$out" "read in: a clock clock|from the phone"
  eq "$(ls "$HOME/notes" | tr '\n' ' ')" "a-very-long-name-of-a-note.md ideas.md list.txt notes.md shopping.md trips2027.md " "(the folder: nothing stray — no swap, no other file)"

  case_ "the window closed under the typing (a hangup a moment after the last key): nothing lost; the next start asks nothing about a swap file"
  printf 'first\n' >"$N"
  python3 -I "$REPO/tests/lib/pty_run.py" --timeout 20 --answer 'saved' ' hello world' --hangup +1.2 -- kawa-notes --inside >/dev/null
  eq "$(cat "$N")" "first hello world"
  out=$(python3 -I "$REPO/tests/lib/pty_run.py" --timeout 20 --answer 'saved' '' --hangup +0.3 -- kawa-notes --inside | tr -d '\0')
  has "$out" "saved" "(the page came up)"; lacks "$out" "E325"; lacks "$out" "ATTENTION"
  eq "$(find "$XDG_STATE_HOME" "$HOME/notes" -name '*.sw?' 2>/dev/null)" "" "no swap file kept"
  sleep 0.3; eq "$(pgrep -f -- "-u $HOME/.config/fedokawaii/notes.lua" 2>/dev/null)" "" "no neovim left running"
  ours
fi

done_
