-- ~/.config/fedokawaii/notes.lua — the notes window (kawa-notes, Super+N): neovim as a page.
-- Neovim's whole configuration in that window (nvim -u): not the editor's config and its plugins,
-- which took most of a second to start for a page of text — so the window has its text the
-- moment it appears, and goes as fast. Kept from the editor: its colours (the kawa scheme
-- of ~/.config/nvim/colors/kawa.lua, with colorscheme.lua's additions), the clipboard as
-- the editor keeps it (~/.config/nvim/lua/config/clipboard.lua: a copy goes to the desktop's,
-- what you delete stays here), the mouse, undo that outlives the window, searches that ignore
-- case. A text screen like every other one (docs/design-system.md §7, screen.sh): along the
-- top its heading — the note icon in accent_text, two columns, the name in text, the rule in
-- edge2 to the right edge, two columns in; the text four columns in, where a list's rows have
-- their glyph; along the bottom, the footer in muted: the file and the keys, instead of the
-- editor's statusline. The inks are the theme's, read from ~/.config/fedokawaii/current/
-- colors.sh, and again whenever the theme switches.

vim.loader.enable()                        -- (Lua byte-compiled once, read from the cache after)
-- neovim's new message UI (ui2, 0.12 — its own windows for messages and the command line): with
-- the old message grid and no command line (cmdheight 0, below) every write cleared the line a
-- message would take — the footer — and drew it again a frame later: the footer blinked at each
-- save (seen frame by frame, 1 Nov). The window is otherwise drawn pixel for pixel the same.
-- (a neovim without it keeps the page working; tests/content/test_notes.sh holds the installed
-- one to having it, so an update that drops it is caught, not lived with)
pcall(function() require("vim._core.ui2").enable() end)
dofile(vim.fn.stdpath("config") .. "/lua/config/clipboard.lua").setup()   -- (by its path: any runtime path)
vim.o.mouse = "a"
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.shortmess = vim.o.shortmess .. "I"   -- (no intro screen)
-- nothing ever written over the footer: with no command line (cmdheight 0, below) neovim
-- prints its messages on the bottom line itself — "-- INSERT --", the keys of a command
-- being typed, "written" after each save, the file's name and size — so while you typed,
-- the footer flickered between them and its own words. None of them is said here
vim.o.showmode = false
vim.o.showcmd = false
vim.o.ruler = false
vim.o.shortmess = vim.o.shortmess .. "WFcsS"
-- the editor's colours: kawa (colors/kawa.lua of the editor's config), with what the editor's
-- plugin spec adds on top of it; plain colours where the config is not there yet
do
  local spec = vim.fn.stdpath("config") .. "/lua/plugins/colorscheme.lua"
  if vim.uv.fs_stat(spec) then
    local ok = pcall(function()
      dofile(spec)[1].init()
      vim.cmd.colorscheme("kawa")
    end)
    if not ok then vim.cmd.colorscheme("default") end
  end
end

local where = os.getenv("KAWA_NOTES_WHERE") or "~/notes/notes.md"   -- (shown as it is: the footer is a float, no statusline's %)
local BOX = { [false] = "\243\190\128\179", [true] = "\243\190\128\178" }   -- box-off (U+FE033), box-on (U+FE032)
local TODO = os.getenv("KAWA_TODO") or vim.fn.expand("~/notes/todo.md")
-- the left column (the design he approved, v9-spec 5): the notes numbered — today's, the to-do, then every other
-- .md of the folder —, the open one on the band with the pointer, "+ new" at its foot, a line between it and
-- the page. A float over the editor's first COLUMN columns: the page stays one window, its margin that much
-- further right. A window too narrow for both has the page alone
local COLUMN = 18
local DIR = os.getenv("KAWA_NOTES_DIR") or vim.fs.dirname(TODO)
local function col_w() return vim.o.columns >= COLUMN + 24 and COLUMN or 0 end

local function colours()
  -- the theme's inks (colors.sh, written by tools/build-themes.py): the current one's, or —
  -- no theme switched on yet — the dark one's, from its own file (no colour is written here)
  local c = { GROUND = false, EDGE2 = false, FAINT = false, MUTED = false, TEXT = false, ACCENT = false, ACCENT_TEXT = false }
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
  -- (the selected row's band: the family's, panel.conf — the menus' own)
  local band = g
  local pf = io.open(vim.fn.expand("~/.config/fedokawaii/current/panel.conf"))
    or io.open(vim.fn.expand("~/.config/fedokawaii/themes/dark/panel.conf"))
  if pf then
    for line in pf:lines() do
      local v = line:match("^band=(%x%x%x%x%x%x)$")
      if v then band = "#" .. v end
    end
    pf:close()
  end
  vim.api.nvim_set_hl(0, "KawaSlotNo", { fg = "#" .. c.FAINT, bg = g })
  vim.api.nvim_set_hl(0, "KawaSlot", { fg = "#" .. c.TEXT, bg = g })
  vim.api.nvim_set_hl(0, "KawaBand", { bg = band })
  vim.api.nvim_set_hl(0, "KawaBandNo", { fg = "#" .. c.FAINT, bg = band })
  vim.api.nvim_set_hl(0, "KawaBandName", { fg = "#" .. c.ACCENT_TEXT, bg = band })
  vim.api.nvim_set_hl(0, "KawaBandPointer", { fg = "#" .. c.ACCENT, bg = band })
  vim.api.nvim_set_hl(0, "KawaDivide", { fg = "#" .. c.EDGE2, bg = g })
  vim.api.nvim_set_hl(0, "KawaColumnHead", { fg = "#" .. c.FAINT, bg = g, underline = true, sp = "#" .. c.EDGE2 })
  for name, k in pairs({ KawaIcon = "ACCENT_TEXT", KawaMuted = "MUTED" }) do
    vim.api.nvim_set_hl(0, name, { fg = "#" .. c[k], bg = g })
  end
  vim.api.nvim_set_hl(0, "KawaGround", { bg = g })
  -- the paper (the design he approved, S163.4, v9-spec 5): a dotted rule under every row in edge2, a small
  -- mark in the accent before each written line, a day's line in accent_text on its rule; the heading: the
  -- page's name in accent_text and the date quiet at the right, an accent rule under the whole row
  vim.api.nvim_set_hl(0, "KawaRule", { underdotted = true, sp = "#" .. c.EDGE2 })
  vim.api.nvim_set_hl(0, "KawaMargin", { fg = "#" .. c.ACCENT, bg = g })
  vim.api.nvim_set_hl(0, "KawaDay", { fg = "#" .. c.ACCENT_TEXT, underdotted = true, sp = "#" .. c.EDGE2 })
  vim.api.nvim_set_hl(0, "KawaHead", { fg = "#" .. c.ACCENT_TEXT, bg = g, underline = true, sp = "#" .. c.ACCENT })
  vim.api.nvim_set_hl(0, "KawaHeadFill", { bg = g, underline = true, sp = "#" .. c.ACCENT })
  vim.api.nvim_set_hl(0, "KawaHeadDate", { fg = "#" .. c.FAINT, bg = g, underline = true, sp = "#" .. c.ACCENT })
  vim.api.nvim_set_hl(0, "KawaFaint", { fg = "#" .. c.FAINT, bg = g })
  vim.api.nvim_set_hl(0, "TabLine", { bg = g }); vim.api.nvim_set_hl(0, "TabLineFill", { bg = g })
  vim.api.nvim_set_hl(0, "TabLineSel", { bg = g }); vim.api.nvim_set_hl(0, "NormalFloat", { bg = g })
  vim.api.nvim_set_hl(0, "KawaDone", { fg = "#" .. c.MUTED, bg = g, strikethrough = true })   -- (a to-do done)
  vim.api.nvim_set_hl(0, "StatusLine", { bg = g })
  vim.api.nvim_set_hl(0, "StatusLineNC", { bg = g })
  -- the margin is plain page, not a strip of its own
  vim.api.nvim_set_hl(0, "FoldColumn", { bg = g })
  vim.api.nvim_set_hl(0, "WinBar", { bg = g })
  vim.api.nvim_set_hl(0, "WinBarNC", { bg = g })
end

-- the bottom line, as every text screen's footer: the file and the keys, muted, two columns in
-- (the notes: "saved" alone, quiet, at the right — v9-spec 5; the file's own place is the page's name above)
local function footer_of(_) return string.rep(" ", math.max(2, vim.o.columns - col_w() - 2 - #"saved")) .. "saved" end
local function todo_footer(name, typing)   -- (the keys of the moment: an item typed, or the list)
  if col_w() > 0 then return "  " .. (typing and "esc: the list" or "space ticks") .. "  ·  tab: the next page" end
  return "  " .. name .. (typing and "  ·  esc: the list" or "  ·  space ticks") .. "  ·  tab: the notes"
end
-- the page's foot (T21: margins that never move): no statusline — the window runs to the last
-- row, and two floats lie over its last two: a row of paper, then the footer; scrolloff keeps the
-- pen five rows from the edge — never under the floats, three ruled rows of fresh paper ahead of
-- it as it goes down the page, however far the page scrolls (the play's frames: T21)
local foot = {}
local ROOM = 5                                -- the pen's rows to the window's foot: the floats' two, three of paper
local function foot_rows(text)
  local function float(i, row, line, hl)
    local f = foot[i] or {}
    if not (f.buf and vim.api.nvim_buf_is_valid(f.buf)) then f.buf = vim.api.nvim_create_buf(false, true) end
    vim.api.nvim_buf_set_lines(f.buf, 0, -1, false, { line })
    vim.api.nvim_buf_clear_namespace(f.buf, -1, 0, -1)
    if hl and #line > 2 then vim.api.nvim_buf_set_extmark(f.buf, vim.api.nvim_create_namespace("kawa_foot"), 0, 2, { end_col = #line, hl_group = line:match("saved$") and "KawaFaint" or hl }) end
    local cfg = { relative = "editor", row = row, col = i == 2 and col_w() or 0, width = vim.o.columns - (i == 2 and col_w() or 0), height = 1, focusable = false, style = "minimal", zindex = 40 }
    if f.win and vim.api.nvim_win_is_valid(f.win) then vim.api.nvim_win_set_config(f.win, cfg)
    else f.win = vim.api.nvim_open_win(f.buf, false, cfg) end
    vim.wo[f.win].winhighlight = "Normal:KawaGround,NormalFloat:KawaGround,EndOfBuffer:KawaGround"
    foot[i] = f
  end
  float(1, vim.o.lines - 2, "", nil)
  float(2, vim.o.lines - 1, text, "KawaMuted")
end
local foot_text = footer_of(where)
local function page_footer()
  vim.o.laststatus = 0
  vim.o.cmdheight = 0
  vim.o.scrolloff = ROOM
  foot_rows(foot_text)
end

colours()
page_footer()
local group = vim.api.nvim_create_augroup("kawa_notes", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", {
  group = group,
  callback = function() colours(); vim.schedule(page_footer) end,
})
vim.api.nvim_create_autocmd("User", {
  group = group, pattern = { "VeryLazy", "LazyLoad" },
  callback = function() vim.defer_fn(page_footer, 30) end,
})

-- a page rather than code: no line numbers, signs, folds or spell marks; four columns of
-- margin (where a list row's glyph stands: the margin, the cursor's column, two spaces); long lines wrapped at words. Another file
-- opened in the window (:e ~/notes/japan-trip.md) is a page too, its name in the footer
local notes = vim.api.nvim_get_current_buf()
-- (the page shows what was typed: no markdown highlighting, so none of its conceal — a "[ ]", a
-- link's address, "**" stay as written (the master, 2 Nov); tree-sitter's stop brings the old
-- syntax back, so that goes off after it. Conceal hides a day's "## " alone: the rules' extmark.
-- Again after a reload — the day's heading written by kawa-notes is one —: the reload's FileType
-- starts markdown's highlighting anew)
-- today as the bar writes it ("MON 16 NOV"): English whatever the locale, the day in two figures
local DAYS = { "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" }
local MONTHS = { "JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC" }
local function today_words()
  local t = os.date("*t")
  return ("%s %02d %s"):format(DAYS[t.wday], t.day, MONTHS[t.month])
end
-- a written line's mark (statuscolumn, above): its first row alone
function _G.kawa_notes_mark()
  if vim.v.virtnum ~= 0 then return " " end
  local line = vim.fn.getline(vim.v.lnum)
  return (line == "" or line:match("^## %d%d%d%d%-%d%d%-%d%d")) and " " or "▪"
end
-- the notes, in the column's order: today's (the file the window was started on), the to-do, the folder's others
local function note_list()
  local function real(f) return vim.uv.fs_realpath(f) or f end
  local out = { { name = "today", path = vim.api.nvim_buf_get_name(notes) }, { name = "to-do", path = TODO } }
  local seen = { [real(out[1].path)] = true, [real(TODO)] = true }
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
local function note_at(list)                  -- the open one's number
  local here = vim.api.nvim_buf_get_name(0)
  here = vim.uv.fs_realpath(here) or here
  for i, n in ipairs(list or note_list()) do
    if (vim.uv.fs_realpath(n.path) or n.path) == here then return i end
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
  -- (a blank row, the slots, a blank row, "+ new" on the window's last: more notes than rows, the open one kept in sight)
  local slots = h - 3
  local first = math.max(1, math.min(at - math.floor(slots / 2), #list - slots + 1))
  column.first, column.slots = first, slots
  local lines, marks = {}, {}
  local function row(pieces)                  -- a row of the column: its pieces, the air, the line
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
      row({ { " ", "KawaGround" }, { "▸", "KawaBandPointer" }, { " ", "KawaBand" }, { ("%02d"):format(i), "KawaBandNo" },
        { " ", "KawaBand" }, { fit(n.name, w - 8), "KawaBandName" }, band = true })
    else
      row({ { "   ", "KawaGround" }, { ("%02d"):format(i), "KawaSlotNo" }, { " ", "KawaGround" }, { fit(n.name, w - 8), "KawaSlot" } })
    end
  end
  row({})
  row({ { "   +  new", "KawaSlotNo" } })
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
local function plain(b)
  pcall(vim.treesitter.stop, b)
  vim.bo[b].syntax = "OFF"
end
local function page()
  local b = vim.api.nvim_get_current_buf()
  if vim.bo[b].buftype ~= "" then return end
  vim.opt_local.number = false
  vim.opt_local.relativenumber = false
  vim.opt_local.signcolumn = "no"
  -- the margin: two columns of paper, a written line's mark (a small square in the accent: a line's first
  -- row alone, never a blank line's, a wrapped row's or the ruled rows under the text), a column — the
  -- words at the fourth, where a list row's glyph stands
  vim.opt_local.statuscolumn = "%#KawaGround#" .. string.rep(" ", col_w()) .. "  %#KawaMargin#%{v:lua.kawa_notes_mark()}%#KawaGround# "
  vim.opt_local.foldcolumn = "0"
  vim.opt_local.foldmethod = "manual"
  vim.opt_local.foldenable = false
  vim.opt_local.spell = false
  vim.opt_local.cursorline = false          -- (a page: no bar across it, only the cursor)
  vim.opt_local.wrap = true
  vim.opt_local.linebreak = true
  vim.opt_local.fillchars:append({ wbr = " ", eob = " " })   -- (no ~ under the last line: a page ends in paper)
  local name = b == notes and where or vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":~")
  local is_todo = vim.api.nvim_buf_get_name(b) == TODO
  plain(b)
  vim.opt_local.conceallevel = 2
  vim.opt_local.concealcursor = "n"
  -- (the heading in the tabline — the editor's top row, never scrolled — and a blank winbar under
  -- it: the §3 blank line, there at every scroll position)
  -- (the tabline fills %= with spaces, not the winbar's ─: the rule is drawn out, edge2, from after
  -- the name to the page's right edge, where the paper's rules end too — a notebook's lines run to
  -- its edge — again at each resize)
  -- (the design he approved, S163.4: the page's name in the accent's words ink, today's date quiet at the
  -- right, an accent rule under the whole row — the row's own underline, to its last column but the margins)
  -- (another file opened in the window — :e ~/notes/trip.md —: its own name, without its ending)
  -- (with the column: the word "notes" quiet over it on its own thin rule, and the diary's page is "today", as its slot)
  local word = is_todo and "to-do" or b == notes and (col_w() > 0 and "today" or "notes") or vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":t:r")
  local over = col_w() > 0 and ("%#KawaGround#  %#KawaColumnHead#notes" .. string.rep(" ", COLUMN - 9) .. "%#KawaGround#  ") or ""
  vim.o.showtabline = 2
  vim.o.tabline = over .. "%#KawaGround#  %#KawaHead#" .. word:gsub("%%", "%%%%") .. "%#KawaHeadFill#%=%#KawaHeadDate#"
    .. today_words() .. "%#KawaGround#  "
  vim.opt_local.winbar = "%#KawaGround# "
  foot_text = is_todo and todo_footer(name, vim.api.nvim_get_mode().mode:sub(1, 1) == "i") or footer_of(name)
  foot_rows(foot_text)
  column_rows()
end
-- the paper's rules (T21, .claude/notes/notes-notebook.md): every line ruled across the whole
-- row (line_hl_group: wrapped rows too), the page below the last line ruled to its foot
-- (virt_lines, as many as the screen has rows — the window's are fewer: never short of paper); a
-- day's line ("## 2026-11-01 · Sun", as the file keeps it) its date in accent_text, the "## "
-- hidden. The whole page laid again when the count
-- of lines changes (14 000 lines take 3.9 ms, measured), else the line typed on alone — a day's
-- line edited in place keeps its look whole. Laid before the screen is drawn: on each change
-- (TextChanged/I) and right after the window's own edits (a start's -c precedes TextChanged)
local rules = vim.api.nvim_create_namespace("kawa_rules")
local DAY = "^## %d%d%d%d%-%d%d%-%d%d"          -- a day's line, as kawa-notes writes it
local ruled = {}                              -- buffer → the line count its rules were laid for
-- The page under the last line: one mark per buffer, held at the last line's END —
-- and moved there INSIDE every change that makes a new last line (on_lines, before the command
-- works out its view): o, p, :put, Go add a line after the last, below the mark, and the command's
-- own scroll would see the pen forty rows down and jump the page (the master, 2 Nov: verdict 2's
-- must-fix 1; a Return at the end splits the line, which takes the mark along by itself)
-- (a namespace of its own: a clear of the rules never takes the paper, nor gives its id to a rule)
local paperns = vim.api.nvim_create_namespace("kawa_paper")
local paper, attached, sheet = {}, {}, { cols = 0, lines = 0 }
local seen_top = {}                           -- window → its top line at the last look (keep_room, below): a
                                              -- window's, as the view is; forgotten when another page enters it
                                              -- (one window for the session: nothing to drop)
local ticks, written = {}, {}                 -- page → its change count at the last change handled; at its last write
local look                                    -- the pen while a wheel in typing looks away: {line, column}
local function rows()                         -- the paper's virtual rows, as many as the screen has
  if sheet.cols ~= vim.o.columns or sheet.lines ~= vim.o.lines then
    local row = { { string.rep(" ", vim.o.columns), "KawaRule" } }
    sheet = { cols = vim.o.columns, lines = vim.o.lines }
    for i = 1, vim.o.lines do sheet[i] = row end
  end
  return { unpack(sheet, 1, sheet.lines) }
end
local function to_end(b)                      -- the paper under the last line, as it is now — the one paper
  local n = vim.api.nvim_buf_line_count(b)      -- (a reload strands a mark: never two); left as it is when
  local line = vim.api.nvim_buf_get_lines(b, n - 1, n, false)[1] or ""   -- it is there already (laid again,
  local size = vim.o.columns .. "x" .. vim.o.lines                       -- the window scrolled a second row)
  local at = paper[b] and vim.api.nvim_buf_get_extmark_by_id(b, paperns, paper[b].id, {}) or {}
  if at[1] == n - 1 and at[2] == #line and paper[b].size == size then return end
  vim.api.nvim_buf_clear_namespace(b, paperns, 0, -1)
  paper[b] = { id = vim.api.nvim_buf_set_extmark(b, paperns, n - 1, #line, { virt_lines = rows() }), size = size }
end
local function lay(b, r, line, last)          -- one line's marks: its rule, a day's date, the page under the last
  vim.api.nvim_buf_set_extmark(b, rules, r, 0, { line_hl_group = "KawaRule" })
  if line:match(DAY) then
    vim.api.nvim_buf_set_extmark(b, rules, r, 0, { end_col = 3, conceal = "" })
    vim.api.nvim_buf_set_extmark(b, rules, r, 3, { end_col = #line, hl_group = "KawaDay", priority = 200 })
  end
  if last then to_end(b) end
end
local function rule(b, force)
  if not vim.api.nvim_buf_is_loaded(b) or vim.bo[b].buftype ~= "" then return end   -- (at -u time the file is not read yet: BufWinEnter lays them)
  if not attached[b] then
    attached[b] = true
    vim.api.nvim_buf_attach(b, false, {
      on_lines = function(_, buf, _, _, last_old, last_new)
        if last_new ~= last_old and paper[buf] then to_end(buf) end
      end,
      on_detach = function(_, buf) attached[buf], paper[buf], ruled[buf], ticks[buf], written[buf] = nil, nil, nil, nil, nil end,
    })
  end
  local n = vim.api.nvim_buf_line_count(b)
  if force or ruled[b] ~= n then
    ruled[b] = n
    vim.api.nvim_buf_clear_namespace(b, rules, 0, -1)
    for i, line in ipairs(vim.api.nvim_buf_get_lines(b, 0, -1, false)) do lay(b, i - 1, line, i == n) end
  elseif b == vim.api.nvim_get_current_buf() then
    local r = vim.api.nvim_win_get_cursor(0)[1] - 1
    vim.api.nvim_buf_clear_namespace(b, rules, r, r + 1)
    lay(b, r, vim.api.nvim_buf_get_lines(b, r, r + 1, false)[1], r == n - 1)
  end
end
-- The page moves by LINES (a notebook's: a wrapped line leaves the top whole, two rows at once),
-- here and in neovim's own scrolling alike.
-- the pen above the floats, paper ahead: a resize (the window's first size reaches neovim after it
-- started) keeps the cursor's place as a fraction of the window, not scrolloff — so the page is
-- moved up until the pen has its rows again (the master, 2 Nov: a start on a written day)
local function pen_room()
  for _ = 1, vim.o.lines do
    if vim.fn.winline() <= vim.fn.winheight(0) - ROOM then return end   -- (first: the view as it stands)
    local v = vim.fn.winsaveview()
    if v.topline >= v.lnum then return end
    v.topline = v.topline + 1
    vim.fn.winrestview(v)
  end
end
-- the page opens on a day's line (the master, 2 Nov: never mid-day): the latest day whose line
-- leaves the pen its room above it as well (scrolloff keeps ROOM rows on both sides) — today's
-- own line when today fills that much, else the day before it and so on — on the page's first
-- row; the pen's room below kept first: a day too long for it opens as the pen needs (pen_room)
local function on_day()
  local pen = vim.fn.line(".")
  local lines = vim.api.nvim_buf_get_lines(0, 0, pen - 1, false)
  for i = #lines, 1, -1 do
    if i == 1 or lines[i]:match(DAY) then
      local above = vim.api.nvim_win_text_height(0, { start_row = i - 1, end_row = pen - 2 }).all
      if above + 1 > vim.fn.winheight(0) - ROOM then break end
      if above >= ROOM or i == 1 then vim.fn.winrestview({ topline = i, topfill = 0 }); return end
    end
  end
  pen_room()
end
page()
rule(notes, true)
vim.api.nvim_create_autocmd("BufWinEnter", {
  group = group, callback = function(ev) page(); rule(ev.buf, true); seen_top[vim.api.nvim_get_current_win()] = nil; look = nil end,
})
vim.api.nvim_create_autocmd("FileChangedShellPost", { group = group, callback = function(ev) plain(ev.buf); rule(ev.buf, true) end })
-- after every change and every move, the pen keeps its room: scrolloff alone keeps it for a step of
-- one row, but a jump to the end — a paste, lines given at once, the to-do opened at its end — lands
-- the pen on the window's last row, under the floats, and scrolloff keeps it there (the master, 2 Nov:
-- verdict 2's must-fix 2). (Safe since the paper moves inside the change: asking the pen's row then
-- never sees a new line below the old paper)
-- A scroll he made is his (the master, verdict 4): when the page went UP since the last look, the
-- view stays and the PEN yields, up a line at a time into its room; otherwise the view follows the
-- pen (pen_room). Only his scrolls (Ctrl+Y, Ctrl+B, the wheel) take the top up and leave the pen
-- below its room: the pen gone up past the top (k, a search), on_day and a resize each bring the
-- page to the pen, so the yield finds it in its room and moves nothing; typing never yields (follow,
-- below). Neovim's own scrolloff does the same, but the paper's rows meet it under the floats. (The
-- look is the window's, forgotten when another page enters it: its line numbers are another page's)
local function pen_yield()
  local room = vim.fn.winheight(0) - ROOM
  for _ = 1, vim.o.lines do
    local r, c = unpack(vim.api.nvim_win_get_cursor(0))
    if vim.fn.winline() <= room or r <= vim.fn.line("w0") then return end
    local up = vim.api.nvim_buf_get_lines(0, r - 2, r - 1, false)[1] or ""
    vim.api.nvim_win_set_cursor(0, { r - 1, math.min(c, #up) })
  end
end
local function keep_room()
  local w, top = vim.api.nvim_get_current_win(), vim.fn.line("w0")
  if seen_top[w] and top < seen_top[w] then pen_yield() else pen_room() end
  seen_top[w] = vim.fn.line("w0")
end
-- (a typed key is a change, never a scroll of his: CursorMovedI follows the pen; and the TextChanged
-- that leaving typing brings, with no new change in it, is only a look — the master, verdict 5)
local function follow()
  if look then return end                     -- (the cursor neovim drags along with a look: no key of his)
  pen_room()
  seen_top[vim.api.nvim_get_current_win()] = vim.fn.line("w0")
end
vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
  group = group,
  callback = function(ev)
    rule(ev.buf)
    if ev.buf ~= vim.api.nvim_get_current_buf() then return end
    local tick = vim.b[ev.buf].changedtick
    -- (a write counts as a change — the pause's `update` a second after his last key: nothing he
    -- did, so nothing moves — the master, verdict 7)
    if tick ~= written[ev.buf] then
      if ticks[ev.buf] == tick then keep_room() else follow() end
    end
    ticks[ev.buf] = tick
  end,
})
-- (leaving typing after a wheel up — the wheel in typing moves no pen and is only a look (below):
-- neovim's own check as typing ends would scroll the page back to the pen; the pen yields first,
-- pen_yield's rule with its rows counted by text_height, as winline() would make that check itself)
vim.api.nvim_create_autocmd("InsertLeave", {
  group = group,
  callback = function(ev)
    look = nil
    ticks[ev.buf] = vim.b[ev.buf].changedtick
    local w, top = vim.api.nvim_get_current_win(), vim.fn.winsaveview().topline
    if not (seen_top[w] and top < seen_top[w]) then return end
    local room, pen = vim.fn.winheight(0) - ROOM, vim.api.nvim_win_get_cursor(0)
    local r = pen[1]
    while r > top and vim.api.nvim_win_text_height(0, { start_row = top - 1, end_row = r - 1 }).all > room do r = r - 1 end
    if r ~= pen[1] then
      local line = vim.api.nvim_buf_get_lines(0, r - 1, r, false)[1] or ""
      vim.api.nvim_win_set_cursor(0, { r, math.min(pen[2], #line) })   -- (its column kept, as pen_yield keeps it)
    end
    seen_top[w] = top
  end,
})
vim.api.nvim_create_autocmd("BufWritePost", { group = group, callback = function(ev) written[ev.buf] = vim.b[ev.buf].changedtick end })
vim.api.nvim_create_autocmd("CursorMovedI", { group = group, callback = follow })
vim.api.nvim_create_autocmd("CursorMoved", { group = group, callback = keep_room })
-- the wheel in typing is a look: the page moves, the pen stays where he typed. Neovim keeps the
-- cursor inside the window, so past one notch — or one anywhere but at the foot, where the paper's
-- rows give it room — it drags the cursor along with no key, and his next keys went into an older
-- line (the master, verdicts 6 and 7). The pen is noted as a look begins and put back before the
-- next key acts — any key: a letter, Enter, Backspace, an arrow, Ctrl+O act from the pen, the
-- page brought to it (the put-back splits the typing's undo, as an arrow does; a completion ends
-- when the look drags the cursor — neovim's own); a paste too (foot's is no key: vim.paste, below;
-- the middle button's pastes at the cursor: the pen goes back first). Esc ends the look where the
-- page is, and yields (InsertLeave); a click on a line of the page ends it where it points
-- (putting the pen back first would scroll the page under the pointer — the master, verdict 8),
-- a click on the heading's two rows puts the pen back (verdict 9: the next key went into the line
-- the look had dragged the cursor to); one on the foot is swallowed whole (below) — the look stays
-- and the next key puts the pen back; a move, a drag, a release leave the look as it is: decided by
-- where a press lands, never by a key's name. The program
-- placing the pen ends it too: the page shown again, turned (BufWinEnter), left.
-- Nothing is noted meanwhile: WinScrolled does nothing in typing (neovim tells it a wheel only once
-- the window has been through normal mode), follow() nothing during a look
local function pen_back(at)                   -- the pen put back where he typed, the page brought to it
  pcall(vim.api.nvim_win_set_cursor, 0, at)
  follow()
end
-- (the pointer over a line of the page: in this window, on a buffer line, above the foot's two rows
-- — floats neovim looks through, to the hidden line under them)
local function on_page()
  local m = vim.fn.getmousepos()
  return m.winid == vim.api.nvim_get_current_win() and m.line > 0 and m.screenrow <= vim.o.lines - 2
end
vim.on_key(function(key)
  if not vim.api.nvim_get_mode().mode:find("^[iR]") then look = nil; return end
  local k = vim.fn.keytrans(key)
  if k:find("ScrollWheel", 1, true) then look = look or vim.api.nvim_win_get_cursor(0); return end
  local at = look
  if not at then return end
  if k:find("Mouse", 1, true) or k:find("Drag", 1, true) or k:find("Release", 1, true) then
    if k:sub(-6) ~= "Mouse>" then return end   -- (a move, a drag, a release: not a press)
    look = nil
    if k:find("Middle", 1, true) or not on_page() then pen_back(at) end
    return
  end
  look = nil
  if k ~= "<Esc>" then pen_back(at) end
end, vim.api.nvim_create_namespace("kawa_look"))
-- a click on the foot places nothing (neovim gave it to the hidden line under the floats: the pen
-- landed there and the page scrolled five lines — the master, verdict 9's nit 5) — one click or
-- more (neovim counts them itself: the second comes as <2-LeftMouse>, a word selected there and his
-- next letters commands — verdict 10), in every mode with a cursor to place; the middle button
-- outside typing (in typing it pastes at the pen, wherever it is pressed). (An operator waiting for
-- its motion is left to neovim, as ctrl- and alt-clicks are)
local function foot(k)
  return function()
    local m = vim.fn.getmousepos()
    if col_w() > 0 and m.screencol <= COLUMN and m.screenrow > 1 then   -- (the column: a slot opened, "+ new"; no pen put there)
      if k == "<LeftMouse>" then
        local r = m.screenrow
        vim.schedule(function() kawa_notes_click(r) end)
      end
      return ""
    end
    return m.screenrow > vim.o.lines - 2 and "" or k
  end
end
for _, n in ipairs({ "", "2-", "3-", "4-" }) do
  for _, b in ipairs({ "LeftMouse", "RightMouse" }) do
    vim.keymap.set({ "n", "i", "x", "s" }, "<" .. n .. b .. ">", foot("<" .. n .. b .. ">"), { expr = true })
  end
  vim.keymap.set({ "n", "x", "s" }, "<" .. n .. "MiddleMouse>", foot("<" .. n .. "MiddleMouse>"), { expr = true })
end
local paste = vim.paste
vim.paste = function(lines, phase)          -- (a paste's first part: the pen put back before it goes in)
  if look and phase < 2 then local at = look; look = nil; pen_back(at) end
  return paste(lines, phase)
end
vim.api.nvim_create_autocmd("WinScrolled", {
  group = group,
  callback = function() if not vim.api.nvim_get_mode().mode:find("^[iR]") then keep_room() end end,
})
vim.keymap.set("i", "<C-c>", "<Esc>")         -- (Ctrl+C ends typing as Esc does: neovim's own skips InsertLeave, the yield)
vim.api.nvim_create_autocmd("VimResized", {
  group = group,
  callback = function()   -- (the pen at the notes' end, as they open: on a day's line again)
    page(); rule(vim.api.nvim_get_current_buf(), true)
    if vim.api.nvim_get_current_buf() == notes and vim.fn.line(".") == vim.fn.line("$") then on_day() else pen_room() end
    seen_top[vim.api.nvim_get_current_win()] = vim.fn.line("w0")   -- (the new size's page: a look)
  end,
})

-- every change written (`update`: only when there is one) once you pause — a second
-- without a change — and at once as the window is put away (Super+N, Super+Q: dwl puts a warm
-- window away rather than closing it), as you leave the line you type on, or neovim. Only a
-- window ended outright (the session itself ending) within that second loses that second.
-- fsync is off in this window (no wait for the disk on each write; the kernel writes it out
-- within seconds, and kawa-notes has it written out as soon as the window is gone).
vim.o.fsync = false
local buf = notes

-- the notes changed elsewhere while the window is open (a sync tool, another editor, a
-- line added from a shell): the page takes the change in at once, and a write never stops
-- to ask "the file has been changed — write anyway? (y/n)" (that question would eat the
-- next key, and either answer loses something). A change that lands in the very moment
-- you type wins over that one key. Deleted elsewhere: the page stays, and the next write
-- puts the file back.
vim.o.autoread = true
local real = vim.uv.fs_realpath(vim.api.nvim_buf_get_name(buf))
local function stamp()   -- the file as it is on disk now: when, and how big
  local st = real and vim.uv.fs_stat(real)
  return st and string.format("%d.%d:%d", st.mtime.sec, st.mtime.nsec, st.size) or ""
end
local seen = stamp()     -- …as this window last wrote or read it
local function fresh()   -- take in what changed on disk (nothing happens when nothing did)
  if vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_call(buf, function() vim.cmd("silent! checktime") end)
    seen = stamp()
  end
end
vim.api.nvim_create_autocmd("FileChangedShell", {
  buffer = buf,
  callback = function() vim.v.fcs_choice = vim.v.fcs_reason == "deleted" and "" or "reload" end,
})
vim.api.nvim_create_autocmd("BufWritePost", { buffer = buf, callback = function() seen = stamp() end })
-- (the folder is watched, not the file: a sync tool puts a new file in its place)
local watch = real and vim.uv.new_fs_event()
if watch then
  local name = vim.fs.basename(real)
  watch:start(vim.fs.dirname(real), {}, function(err, file)
    if not err and file == name then vim.schedule(fresh) end
  end)
end

local function save()
  if not vim.api.nvim_buf_is_valid(buf) then return end
  -- (written elsewhere since: taken in first — after this key's event, as neovim checks a
  -- file only then)
  if stamp() ~= seen then return vim.schedule(function() fresh(); save() end) end
  vim.api.nvim_buf_call(buf, function() vim.cmd("silent! update") end)
end
-- Written when you pause (a second without a change), and at once when you leave the line
-- you type on, the window or neovim — never a write per key, which redrew the page (its
-- footer flickered with every letter)
local pause = vim.uv.new_timer()
local function save_all()   -- the notes, and any other page open here with a change
  save()
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if b ~= buf and vim.api.nvim_buf_is_loaded(b) and vim.bo[b].buftype == "" and vim.bo[b].modified
        and vim.api.nvim_buf_get_name(b) ~= "" then
      vim.api.nvim_buf_call(b, function() vim.cmd("silent! update") end)
    end
  end
end
vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
  group = group,
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" then return end
    pause:stop()
    pause:start(1000, 0, vim.schedule_wrap(save_all))
  end,
})
vim.api.nvim_create_autocmd({ "InsertLeave", "FocusLost", "BufLeave", "VimLeavePre" }, {
  group = group,
  callback = function(ev)
    if ev.buf == buf then pause:stop(); return save() end
    -- (another file opened here: saved as you go too, as the line along the bottom says)
    if vim.bo[ev.buf].buftype == "" and vim.api.nvim_buf_get_name(ev.buf) ~= "" then
      vim.api.nvim_buf_call(ev.buf, function() vim.cmd("silent! update") end)
    end
  end,
})

-- A warm window (kawa-warm): put away and shown again, never closed — kawa-warm calls these
-- through the page's socket (kawa-notes --inside listens). Going: saved, then the end of the
-- file tidied (kawa-notes --tidy: no blank lines, no heading left with nothing under it) and
-- taken in. Showing: today's heading (kawa-notes --today) taken in, and the notes (whatever
-- file was open) with the cursor on a fresh line at the end, typing — as the window always opens
local function run(arg)
  vim.fn.system({ "kawa-notes", arg })
  fresh()
end
local todo_open, todo_tidy                  -- (the to-do's, below)
local function notes_open()                 -- the page turned back: the notes, typing at their end
  todo_tidy()
  vim.api.nvim_win_set_buf(0, buf)
  rule(buf)
  local n = vim.api.nvim_buf_line_count(buf)
  vim.api.nvim_win_set_cursor(0, { n, #vim.api.nvim_buf_get_lines(buf, n - 1, n, false)[1] })
  on_day()
  vim.cmd("startinsert!")
end
function _G.kawa_notes_hidden()
  look = nil                                  -- (Super+N's hide and show come by RPC: no key ends a look)
  todo_tidy()
  save_all()
  run("--tidy")
  return ""
end
function _G.kawa_notes_shown()
  look = nil
  save()
  run("--today")
  vim.cmd("silent! wall")                     -- (another file open here: saved, and the notes back)
  vim.api.nvim_win_set_buf(0, buf)
  local n = vim.api.nvim_buf_line_count(buf)
  vim.api.nvim_buf_set_lines(buf, n, n, false, { "" })
  rule(buf)
  vim.api.nvim_win_set_cursor(0, { n + 1, 0 })
  on_day()
  vim.cmd("startinsert!")
  return ""
end

-- ── the to-do (owner 2026-10-25 18:48): a page beside the notes — dead simple: things to do,
-- each with a box; done ones struck through; nothing else (no dates, no reminders). One file,
-- ~/notes/todo.md, a line a thing: "[ ] call the bank", "[x] buy rice" (readable anywhere). The
-- page draws the box over those four characters — on the notes' text column, the words two
-- columns after it, as a list row's glyph and name stand (docs/design-system.md §7). Tab (not
-- typing) turns from one page to the other. The to-do opens as the notes do: typing, on a fresh
-- item at its end (the master, 2 Nov: the first key a word, never a command); esc or an empty
-- item's enter gives the list — an item left with no words goes —, where space ticks or unticks,
-- enter adds one under the cursor, dd takes one away. Tab is its only way in (owner, 1 Nov:
-- Super+N alone, never Super+U). Saved as you go, as the notes are.
local ns = vim.api.nvim_create_namespace("kawa_todo")
local todo                                  -- its buffer, once opened
local ITEM = "^%[([ xX])%] "                -- an item: its box, a space, its words
local function todo_marks()
  if not (todo and vim.api.nvim_buf_is_valid(todo)) then return end
  vim.api.nvim_buf_clear_namespace(todo, ns, 0, -1)
  for i, line in ipairs(vim.api.nvim_buf_get_lines(todo, 0, -1, false)) do
    local m = line:match(ITEM)
    if m then
      local done = m ~= " "
      -- (the icon one cell, drawn across two — foot's overflow into the space after it —, then two of air)
      vim.api.nvim_buf_set_extmark(todo, ns, i - 1, 0, {
        virt_text = { { BOX[done], done and "KawaMuted" or "KawaIcon" }, { "   ", "KawaGround" } },
        virt_text_pos = "overlay",
      })
      if done and #line > 4 then
        vim.api.nvim_buf_set_extmark(todo, ns, i - 1, 4, { end_col = #line, hl_group = "KawaDone" })
      end
    end
  end
end
local function item_at(row)                 -- the line, and whether it is an item
  local line = vim.api.nvim_buf_get_lines(todo, row - 1, row, false)[1] or ""
  return line, line:match(ITEM) ~= nil
end
local function new_item(row, words)         -- an item put in after line ROW, typing at its words
  local empty = vim.api.nvim_buf_line_count(todo) == 1 and item_at(1) == ""
  if empty then row = 0 end                 -- (an empty page: its one line becomes the item)
  vim.api.nvim_buf_set_lines(todo, row, empty and 1 or row, false, { "[ ] " .. (words or "") })
  if vim.api.nvim_get_mode().mode:sub(1, 1) == "i" then
    vim.api.nvim_win_set_cursor(0, { row + 1, 4 })
  else                                      -- (from the page: typing at its end, after the box)
    vim.api.nvim_win_set_cursor(0, { row + 1, 0 })
    vim.cmd("startinsert!")
  end
end
todo_tidy = function()                      -- an item with no words goes (an enter too many)
  if not (todo and vim.api.nvim_buf_is_valid(todo)) then return end
  local lines = vim.api.nvim_buf_get_lines(todo, 0, -1, false)
  for i = #lines, 1, -1 do
    if lines[i]:match("^%[[ xX]%] *$") then vim.api.nvim_buf_set_lines(todo, i - 1, i, false, {}) end
  end
end
todo_open = function()
  if not (todo and vim.api.nvim_buf_is_valid(todo)) then
    vim.fn.mkdir(vim.fs.dirname(TODO), "p")
    todo = vim.fn.bufadd(TODO)
    vim.fn.bufload(todo)
    vim.bo[todo].buflisted = true
    local k = function(lhs, fn, modes) vim.keymap.set(modes or "n", lhs, fn, { buffer = todo, nowait = true }) end
    k("<Space>", function()                  -- tick or untick (a line of words: made an item)
      local r = vim.api.nvim_win_get_cursor(0)[1]
      local line, is = item_at(r)
      if is then
        local m = line:match(ITEM)
        vim.api.nvim_buf_set_text(todo, r - 1, 1, r - 1, 2, { m == " " and "x" or " " })
      elseif line:match("%S") then
        vim.api.nvim_buf_set_text(todo, r - 1, 0, r - 1, 0, { "[ ] " })
      end
    end)
    k("<CR>", function() new_item(vim.api.nvim_win_get_cursor(0)[1]) end)
    k("o", function() new_item(vim.api.nvim_win_get_cursor(0)[1]) end)
    k("O", function() new_item(vim.api.nvim_win_get_cursor(0)[1] - 1) end)
    -- typing: enter gives the next item (the words after the cursor go with it); on an empty one
    -- the list ends; backspace never goes into the box — on an empty item it takes the item
    -- away and goes on at the end of the one before. (Keys returned, not typed again: they act
    -- in their place, however fast the keys come)
    local function at() local r, c = unpack(vim.api.nvim_win_get_cursor(0)); return r, c, item_at(r) end
    _G.kawa_todo = {
      enter = function()
        local r, c, line = at()
        if not line:sub(5):match("%S") then
          vim.api.nvim_buf_set_lines(todo, r - 1, r, false, {})
          return vim.cmd("stopinsert")
        end
        -- (split at the cursor: no space left at the end of one or the start of the other)
        local head = line:sub(1, 4) .. line:sub(5, c):gsub("%s+$", "")
        vim.api.nvim_buf_set_lines(todo, r - 1, r, false, { head })
        new_item(r, (line:sub(c + 1):gsub("^%s+", "")))
      end,
      back = function()
        local r, _, line = at()
        if not line:sub(5):match("%S") and r > 1 then
          vim.api.nvim_buf_set_lines(todo, r - 1, r, false, {})
          local prev = vim.api.nvim_buf_get_lines(todo, r - 2, r - 1, false)[1]
          vim.api.nvim_win_set_cursor(0, { r - 1, #prev })
        end
      end,
    }
    vim.keymap.set("i", "<CR>", function()
      local _, _, _, is = at()
      return is and "<Cmd>lua kawa_todo.enter()<CR>" or "<CR>"
    end, { buffer = todo, expr = true })
    vim.keymap.set("i", "<BS>", function()
      local _, c, _, is = at()
      if is and c <= 4 then return "<Cmd>lua kawa_todo.back()<CR>" end
      return "<BS>"
    end, { buffer = todo, expr = true })
    -- the cursor never on the box: on an item it stays at its words
    local function off_box()
      local r, c = unpack(vim.api.nvim_win_get_cursor(0))
      local _, is = item_at(r)
      if is and c < 4 then vim.api.nvim_win_set_cursor(0, { r, 4 }) end
    end
    vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, { group = group, buffer = todo, callback = off_box })
    vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI", "BufEnter" }, {
      group = group, buffer = todo, callback = todo_marks,
    })
    vim.keymap.set({ "n", "i" }, "<Tab>", function() kawa_notes_turn(1) end, { buffer = todo })
    -- typing ended: an item left with no words goes; the footer names the keys of the moment
    vim.api.nvim_create_autocmd("InsertLeave", {
      group = group, buffer = todo, callback = function() todo_tidy(); todo_marks(); rule(todo); off_box() end,
    })
    vim.api.nvim_create_autocmd("ModeChanged", {
      group = group, buffer = todo,
      callback = function()
        foot_text = todo_footer(vim.fn.fnamemodify(TODO, ":~"), vim.api.nvim_get_mode().mode:sub(1, 1) == "i")
        foot_rows(foot_text)
      end,
    })
  end
  vim.api.nvim_win_set_buf(0, todo)
  todo_tidy()
  new_item(vim.api.nvim_buf_line_count(todo))   -- (a fresh one at the end, typing: as the notes open)
  todo_marks()
  rule(todo)
  vim.cmd("startinsert!")
end
-- tab turns the page, typing or not (the notes open typing: a tab there would be typed)
-- (tab: the next page of the column — with the notes and the to-do alone, to the to-do and back; shift+tab: the one
-- before; a click on a slot: that one; ctrl+n, or a click on "+ new": a new note, its name asked)
local function open_note(i)
  local list = note_list()
  i = (i - 1) % #list + 1
  local here = vim.api.nvim_get_current_buf()
  if i == 1 then
    if here ~= buf then
      if here ~= todo then save_all() end
      notes_open()
    end
  elseif i == 2 then
    if here ~= todo then
      save_all()
      todo_open()
    end
  elseif i ~= note_at(list) then
    todo_tidy()
    save_all()
    vim.cmd("silent! edit " .. vim.fn.fnameescape(list[i].path))
    local b = vim.api.nvim_get_current_buf()
    rule(b)
    local n = vim.api.nvim_buf_line_count(b)
    vim.api.nvim_win_set_cursor(0, { n, #vim.api.nvim_buf_get_lines(b, n - 1, n, false)[1] })
    vim.cmd("startinsert!")
  end
  column_rows()
end
function _G.kawa_notes_turn(by) open_note(note_at() + by) end
function _G.kawa_notes_new()
  local ok, name = pcall(vim.fn.input, { prompt = "  new note: " })
  name = ok and vim.trim(name or ""):gsub("[/%z]", ""):gsub("%.md$", "") or ""
  if name == "" or name:sub(1, 1) == "." then return column_rows() end
  local path = DIR .. "/" .. name .. ".md"
  if not vim.uv.fs_stat(path) then
    vim.fn.mkdir(DIR, "p")
    vim.fn.writefile({}, path)
  end
  local real = vim.uv.fs_realpath(path) or path
  for i, n in ipairs(note_list()) do
    if (vim.uv.fs_realpath(n.path) or n.path) == real then return open_note(i) end
  end
end
function _G.kawa_notes_click(row)             -- a click in the column, on the screen's ROW
  if row >= vim.o.lines then return kawa_notes_new() end
  local i = column.first + row - 3
  if row >= 3 and row < 3 + column.slots and note_list()[i] then open_note(i) end
end
vim.keymap.set({ "n", "i" }, "<Tab>", function() kawa_notes_turn(1) end)
vim.keymap.set({ "n", "i" }, "<S-Tab>", function() kawa_notes_turn(-1) end)
vim.keymap.set({ "n", "i" }, "<C-n>", "<Cmd>lua kawa_notes_new()<CR>")