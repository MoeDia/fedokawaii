-- ~/.config/fedokawaii/notes.lua — the notes window (kawa-notes, Super+N): a list of your notes and the
-- page, nothing else (S225.13, the owner, 8 Dec 2026: "one window, write and save … a list of notes and the
-- page"). Neovim's whole configuration in that window (nvim -u): not the editor's config and its plugins,
-- so the window has its text the moment it appears. Kept from the editor: its colours (the kawa scheme,
-- with colorscheme.lua's additions), the clipboard as the editor keeps it, the mouse, undo that outlives
-- the window, searches that ignore case. What is typed is saved as it is typed: there is no save key.
--
--   the column   on the left, every note of ~/notes (notes.md first, then the others by name), numbered;
--                the open one on the band with the pointer (U+FF011); "+ new" at its foot. Tab and Shift+Tab turn
--                to the next and the one before, a click opens one, Ctrl+N (or a click on "+ new")
--                asks for a name and starts it
--   the page     the note, plain text, wrapped at words; its name over it as a heading (§7: the sign muted, the
--                name strong, the beads in edge2 to the last column), as the column's word over the column
--   the foot     "saved", quiet, at the right
-- The inks are the theme's, read from ~/.config/fedokawaii/current/colors.sh, and again whenever the
-- theme switches.

vim.loader.enable()                        -- (Lua byte-compiled once, read from the cache after)
-- neovim's message UI (ui2, 0.12): with no command line (cmdheight 0) every write would clear the foot's
-- row and draw it again a frame later; ui2 keeps messages in windows of their own
pcall(function() require("vim._core.ui2").enable() end)
dofile(vim.fn.stdpath("config") .. "/lua/config/clipboard.lua").setup()   -- (by its path: any runtime path)
vim.o.mouse = "a"
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.autoread = true
vim.o.shortmess = vim.o.shortmess .. "IWFcsS"   -- (no intro, no "written", no file info: nothing over the foot)
vim.o.showmode = false
vim.o.showcmd = false
vim.o.ruler = false
vim.o.laststatus = 0
vim.o.cmdheight = 0
do                                         -- the editor's colours, plain ones where its config is not there yet
  local spec = vim.fn.stdpath("config") .. "/lua/plugins/colorscheme.lua"
  if not (vim.uv.fs_stat(spec) and pcall(function() dofile(spec)[1].init(); vim.cmd.colorscheme("kawa") end)) then
    vim.cmd.colorscheme("default")
  end
end

local DIR = os.getenv("KAWA_NOTES_DIR") or vim.fn.expand("~/notes")
local FIRST = DIR .. "/notes.md"           -- the notes Super+N opens on
local COLUMN = 18                          -- the column's width; a window too narrow for both has the page alone
local function col_w() return vim.o.columns >= COLUMN + 24 and COLUMN or 0 end

local function colours()
  -- the theme's inks (colors.sh, tools/build-themes.py): the current one's, or the dark one's
  local c = { GROUND = false, EDGE2 = false, FAINT = false, MUTED = false, TEXT = false, STRONG = false, ACCENT = false }
  local f = io.open(vim.fn.expand("~/.config/fedokawaii/current/colors.sh"))
    or io.open(vim.fn.expand("~/.config/fedokawaii/themes/dark/colors.sh"))
  if f then
    for line in f:lines() do
      local k, v = line:match("^C_([%u%d_]+)=(%x%x%x%x%x%x)")
      if k and c[k] == false then c[k] = v end
    end
    f:close()
  end
  for k, v in pairs(c) do
    if not v then error("notes: the theme has no C_" .. k .. " (~/.config/fedokawaii/current/colors.sh)") end
  end
  local g = "#" .. c.GROUND
  local band, on_band = g, "#" .. c.TEXT   -- the selected row's band and its words: the menus' own (panel.conf)
  local pf = io.open(vim.fn.expand("~/.config/fedokawaii/current/panel.conf"))
    or io.open(vim.fn.expand("~/.config/fedokawaii/themes/dark/panel.conf"))
  if pf then
    for line in pf:lines() do
      local v = line:match("^band=(%x%x%x%x%x%x)$")
      if v then band = "#" .. v end
      v = line:match("^text_on_select=(%x%x%x%x%x%x)$")
      if v then on_band = "#" .. v end
    end
    pf:close()
  end
  local hl = vim.api.nvim_set_hl
  hl(0, "KawaGround", { bg = g })
  hl(0, "KawaSlotNo", { fg = "#" .. c.FAINT, bg = g })
  hl(0, "KawaSlot", { fg = "#" .. c.TEXT, bg = g })
  hl(0, "KawaBand", { bg = band })
  hl(0, "KawaBandNo", { fg = "#" .. c.FAINT, bg = band })
  hl(0, "KawaBandName", { fg = on_band, bg = band })
  hl(0, "KawaBandPointer", { fg = "#" .. c.ACCENT, bg = band })
  hl(0, "KawaDivide", { fg = "#" .. c.EDGE2, bg = g })
  hl(0, "KawaHeadSign", { fg = "#" .. c.MUTED, bg = g })    -- a heading (§7): its sign muted, its word strong, its beads edge2
  hl(0, "KawaHeadWord", { fg = "#" .. c.STRONG, bg = g })
  hl(0, "KawaBead", { fg = "#" .. c.EDGE2, bg = g })
  hl(0, "KawaFaint", { fg = "#" .. c.FAINT, bg = g })
  for _, name in ipairs({ "TabLine", "TabLineFill", "TabLineSel", "NormalFloat", "StatusLine", "StatusLineNC",
                          "FoldColumn", "WinBar", "WinBarNC" }) do
    hl(0, name, { bg = g })
  end
end

-- the foot: "saved", quiet, at the right of the page, on the window's last row (a float over it)
local foot = {}
local function foot_row()
  if not (foot.buf and vim.api.nvim_buf_is_valid(foot.buf)) then foot.buf = vim.api.nvim_create_buf(false, true) end
  local w = vim.o.columns - col_w()
  vim.api.nvim_buf_set_lines(foot.buf, 0, -1, false, { string.rep(" ", math.max(2, w - #"saved")) .. "saved" })
  vim.api.nvim_buf_clear_namespace(foot.buf, -1, 0, -1)
  vim.api.nvim_buf_set_extmark(foot.buf, vim.api.nvim_create_namespace("kawa_foot"), 0, 0,
    { end_col = math.max(2, w - #"saved") + #"saved", hl_group = "KawaFaint" })
  local cfg = { relative = "editor", row = vim.o.lines - 1, col = col_w(), width = w, height = 1, focusable = false,
                style = "minimal", zindex = 40 }
  if foot.win and vim.api.nvim_win_is_valid(foot.win) then vim.api.nvim_win_set_config(foot.win, cfg)
  else foot.win = vim.api.nvim_open_win(foot.buf, false, cfg) end
  vim.wo[foot.win].winhighlight = "Normal:KawaGround,NormalFloat:KawaGround,EndOfBuffer:KawaGround"
end

-- the notes: notes.md first, then every other .md of the folder by name
local function real(f) return vim.uv.fs_realpath(f) or f end
local function note_list()
  local out, seen = { { name = "notes", path = FIRST } }, { [real(FIRST)] = true }
  local rest = vim.fn.globpath(DIR, "*.md", false, true)
  table.sort(rest)
  for _, f in ipairs(rest) do
    if not seen[real(f)] then
      seen[real(f)] = true
      out[#out + 1] = { name = vim.fn.fnamemodify(f, ":t:r"), path = f }
    end
  end
  return out
end
local function note_at(list)               -- the open one's number
  local here = real(vim.api.nvim_buf_get_name(0))
  for i, n in ipairs(list or note_list()) do
    if real(n.path) == here then return i end
  end
  return 1
end
-- a name in W columns: whole, or cut at a word's end (- _ . or a space), or at W — never an ellipsis
local function fit(name, w)
  if vim.fn.strdisplaywidth(name) <= w then return name end
  local cut = vim.fn.strcharpart(name, 0, w)
  while vim.fn.strdisplaywidth(cut) > w do cut = vim.fn.strcharpart(cut, 0, vim.fn.strchars(cut) - 1) end
  local word = cut:match("^(.*[^%-_%. ])[%-_%. ][^%-_%. ]*$")
  return word and #word >= 3 and word or cut
end

-- the desktop's signs (icons.sh, tools/build-icons.py), and the beads of a heading's rule (Sumi Icons Term U+FF00E,
-- one every other column, the last on the rule's last column: screen.sh screen_rule)
local function sign(name)
  local f = io.open(vim.fn.expand("~/.config/fedokawaii/icons.sh"))
  if not f then error("notes: no ~/.config/fedokawaii/icons.sh") end
  local s = f:read("a"); f:close()
  local esc = s:match("\nICON_" .. name .. "=%$'([\\x%x]+)'")
  if not esc then error("notes: icons.sh has no ICON_" .. name) end
  return (esc:gsub("\\x(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end
local SIGN_LIST, SIGN_PAGE = sign("NOTE"), sign("PEN")
local POINTER, BEAD = "\xf3\xbf\x80\x91", "\xf3\xbf\x80\x8e"   -- U+FF011 the one pointer, U+FF00E a bead
local function beads(n)
  local t = {}
  for i = n - 1, 0, -1 do t[#t + 1] = (i % 2 == 0) and BEAD or " " end
  return table.concat(t)
end
-- a heading as a tabline piece: the sign at column 0 of W, two columns, the word, a space, the beads to W's last column
local function heading(sg, word, w)
  word = fit(word, math.max(w - 5, 1))
  local n = w - 3 - vim.fn.strdisplaywidth(word) - 1
  return "%#KawaHeadSign#" .. sg .. "%#KawaGround#  %#KawaHeadWord#" .. word:gsub("%%", "%%%%")
    .. (n >= 1 and ("%#KawaGround# %#KawaBead#" .. beads(n)) or "")
end

-- the column: a float over the editor's first COLUMN columns, the page's margin that much further right.
-- A blank row, the slots, a blank row, "+ new" on the window's last; more notes than rows: the open one
-- kept in sight
local column = { first = 1, slots = 0 }
local colns = vim.api.nvim_create_namespace("kawa_column")
local function column_rows()
  local w, h = col_w(), vim.o.lines - 1
  if w == 0 or h < 4 then
    if column.win and vim.api.nvim_win_is_valid(column.win) then vim.api.nvim_win_close(column.win, true) end
    column.win = nil
    return
  end
  if not (column.buf and vim.api.nvim_buf_is_valid(column.buf)) then column.buf = vim.api.nvim_create_buf(false, true) end
  local list = note_list()
  local at = note_at(list)
  local slots = h - 3
  local first = math.max(1, math.min(at - math.floor(slots / 2), #list - slots + 1))
  column.first, column.slots = first, slots
  local lines, marks = {}, {}
  local function row(pieces)               -- a row of the column: its pieces, the air, the dividing line
    local text, at_col, used = "", 0, 0
    for _, pc in ipairs(pieces) do
      marks[#marks + 1] = { #lines, at_col, at_col + #pc[1], pc[2] }
      text, at_col, used = text .. pc[1], at_col + #pc[1], used + vim.fn.strdisplaywidth(pc[1])
    end
    local air = string.rep(" ", math.max(0, w - 1 - used))
    marks[#marks + 1] = { #lines, at_col, at_col + #air, pieces.band and "KawaBand" or "KawaGround" }
    marks[#marks + 1] = { #lines, at_col + #air, at_col + #air + #"│", "KawaDivide" }
    lines[#lines + 1] = text .. air .. "│"
  end
  row({})
  for i = first, first + slots - 1 do
    local n = list[i]
    if not n then row({})
    elseif i == at then
      row({ { POINTER, "KawaBandPointer" }, { " ", "KawaBand" }, { ("%02d"):format(i), "KawaBandNo" },
        { " ", "KawaBand" }, { fit(n.name, w - 8), "KawaBandName" }, band = true })
    else
      row({ { "  ", "KawaGround" }, { ("%02d"):format(i), "KawaSlotNo" }, { " ", "KawaGround" }, { fit(n.name, w - 8), "KawaSlot" } })
    end
  end
  row({})
  row({ { "  +  new", "KawaSlotNo" } })
  vim.api.nvim_buf_set_lines(column.buf, 0, -1, false, lines)
  vim.api.nvim_buf_clear_namespace(column.buf, colns, 0, -1)
  for _, m in ipairs(marks) do
    if m[3] > m[2] then vim.api.nvim_buf_set_extmark(column.buf, colns, m[1], m[2], { end_col = m[3], hl_group = m[4] }) end
  end
  local cfg = { relative = "editor", row = 1, col = 0, width = w, height = h, focusable = false, style = "minimal", zindex = 45 }
  if column.win and vim.api.nvim_win_is_valid(column.win) then vim.api.nvim_win_set_config(column.win, cfg)
  else column.win = vim.api.nvim_open_win(column.buf, false, cfg) end
  vim.wo[column.win].winhighlight = "Normal:KawaGround,NormalFloat:KawaGround,EndOfBuffer:KawaGround"
  vim.wo[column.win].wrap = false
end

-- the page: plain text, no numbers, signs, folds or spell marks, no markdown highlighting (what was typed
-- is what shows); the words four columns in, past the column; its name in the top row, a heading
local function page()
  local b = vim.api.nvim_get_current_buf()
  if vim.bo[b].buftype ~= "" then return end
  pcall(vim.treesitter.stop, b)
  vim.bo[b].syntax = "OFF"
  vim.opt_local.number = false
  vim.opt_local.relativenumber = false
  vim.opt_local.signcolumn = "no"
  vim.opt_local.foldenable = false
  vim.opt_local.spell = false
  vim.opt_local.cursorline = false
  vim.opt_local.wrap = true
  vim.opt_local.linebreak = true
  vim.opt_local.fillchars:append({ eob = " " })
  vim.opt_local.statuscolumn = "%#KawaGround#" .. string.rep(" ", col_w() + 4)
  local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":t:r")
  -- (over the column: its sign over the numbers, "notes" over the names, the beads to the band's last column but one;
  -- over the page: its sign three columns before the words, the name over them, the beads to the window's last column)
  local cw = col_w()
  local over = cw > 0 and ("%#KawaGround#  " .. heading(SIGN_LIST, "notes", cw - 4) .. "%#KawaGround#  ") or ""
  vim.o.showtabline = 2
  vim.o.tabline = over .. "%#KawaGround# " .. heading(SIGN_PAGE, name, vim.o.columns - cw - 1) .. "%#KawaGround#%="
  vim.opt_local.winbar = "%#KawaGround# "
  column_rows()
  foot_row()
end

-- saved as it is typed: every change written at once (a write costs nothing next to a keystroke for a
-- page of notes), and on the way out; what changed on disk meanwhile is read in
local function save(b)
  b = b or vim.api.nvim_get_current_buf()
  if vim.bo[b].modified and vim.bo[b].buftype == "" and vim.api.nvim_buf_get_name(b) ~= "" then
    vim.api.nvim_buf_call(b, function() vim.cmd("silent! noautocmd write") end)
  end
end
local group = vim.api.nvim_create_augroup("kawa_notes", { clear = true })
vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI", "InsertLeave", "FocusLost", "BufLeave", "VimLeavePre" },
  { group = group, callback = function(ev) save(ev.buf) end })
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, { group = group, command = "silent! checktime" })
vim.api.nvim_create_autocmd("BufEnter", { group = group, callback = function() vim.schedule(page) end })
vim.api.nvim_create_autocmd({ "VimResized" }, { group = group, callback = function() page() end })
vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = function() colours(); vim.schedule(page) end })

local function open_note(i)
  local list = note_list()
  i = (i - 1) % #list + 1
  if i ~= note_at(list) then
    save()
    vim.fn.mkdir(DIR, "p")
    vim.cmd("silent! edit " .. vim.fn.fnameescape(list[i].path))
  end
  local b = vim.api.nvim_get_current_buf()
  local n = vim.api.nvim_buf_line_count(b)
  vim.api.nvim_win_set_cursor(0, { n, #vim.api.nvim_buf_get_lines(b, n - 1, n, false)[1] })
  vim.cmd("startinsert!")
  page()
end
function _G.kawa_notes_turn(by) open_note(note_at() + by) end
function _G.kawa_notes_new()
  local ok, name = pcall(vim.fn.input, { prompt = "  new note: " })
  name = ok and vim.trim(name or ""):gsub("[/%z]", ""):gsub("%.md$", "") or ""
  if name == "" or name:sub(1, 1) == "." then return page() end
  local path = DIR .. "/" .. name .. ".md"
  if not vim.uv.fs_stat(path) then
    vim.fn.mkdir(DIR, "p")
    vim.fn.writefile({}, path)
  end
  for i, n in ipairs(note_list()) do
    if real(n.path) == real(path) then return open_note(i) end
  end
end
function _G.kawa_notes_click(row)          -- a click in the column, on the screen's ROW
  if row >= vim.o.lines then return kawa_notes_new() end
  local i = column.first + row - 3
  if row >= 3 and row < 3 + column.slots and note_list()[i] then open_note(i) end
end
-- a click: in the column it opens a note (or "+ new"); on the page it places the cursor, as always
local function click(k)
  return function()
    local m = vim.fn.getmousepos()
    if col_w() > 0 and m.screencol <= COLUMN and m.screenrow > 1 then
      if k == "<LeftMouse>" then
        local r = m.screenrow
        vim.schedule(function() kawa_notes_click(r) end)
      end
      return ""
    end
    return m.screenrow >= vim.o.lines and "" or k
  end
end
for _, b in ipairs({ "LeftMouse", "RightMouse", "2-LeftMouse", "3-LeftMouse" }) do
  vim.keymap.set({ "n", "i", "x" }, "<" .. b .. ">", click("<" .. b .. ">"), { expr = true })
end
vim.keymap.set({ "n", "i" }, "<Tab>", function() kawa_notes_turn(1) end)
vim.keymap.set({ "n", "i" }, "<S-Tab>", function() kawa_notes_turn(-1) end)
vim.keymap.set({ "n", "i" }, "<C-n>", "<Cmd>lua kawa_notes_new()<CR>")
vim.keymap.set("i", "<C-c>", "<Esc>")      -- (Ctrl+C ends typing as Esc does)

colours()
-- the window opens on the note it was given (notes.md), typing at its end
vim.api.nvim_create_autocmd("VimEnter", { group = group, once = true, callback = function() open_note(note_at()) end })
