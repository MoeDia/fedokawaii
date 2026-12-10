-- ~/.config/nvim/lua/config/statusline.lua — the editor's bottom line, without a plugin: there in
-- the first frame (lualine came 10–40 ms after the text, and redrew the first screen when it
-- came), and drawn in the same frame as the key that changed it (lualine's own timer: up to 16 ms
-- later, a second draw for most keys). Its colours are colorscheme.lua's (KawaSt*): they follow
-- the theme. The first screen has no line at all, and no row is given up or taken back for that.
local M = {}

-- what nvim_get_mode() says → the word (lower case, S232 canon 11, 12), and its ink's group
local MODES = {
  n = { "normal", "Normal" }, no = { "o-pending", "Normal" }, nov = { "o-pending", "Normal" },
  noV = { "o-pending", "Normal" }, ["no\22"] = { "o-pending", "Normal" },
  v = { "visual", "Visual" }, vs = { "visual", "Visual" }, V = { "v-line", "Visual" },
  Vs = { "v-line", "Visual" }, ["\22"] = { "v-block", "Visual" }, ["\22s"] = { "v-block", "Visual" },
  s = { "select", "Visual" }, S = { "s-line", "Visual" }, ["\19"] = { "s-block", "Visual" },
  i = { "insert", "Insert" }, ic = { "insert", "Insert" }, ix = { "insert", "Insert" },
  R = { "replace", "Replace" }, Rc = { "replace", "Replace" }, Rx = { "replace", "Replace" },
  Rv = { "v-replace", "Replace" }, Rvc = { "v-replace", "Replace" }, Rvx = { "v-replace", "Replace" },
  c = { "command", "Command" }, cv = { "ex", "Command" }, ce = { "ex", "Command" },
  r = { "replace", "Command" }, rm = { "more", "Command" }, ["r?"] = { "confirm", "Command" },
  ["!"] = { "shell", "Terminal" }, t = { "terminal", "Terminal" }, nt = { "normal", "Normal" },
}
local UNKNOWN = { "normal", "Normal" }
local LOCK = "\243\190\128\160"     -- Sumi Icons: lock (U+FE020), as in icons.sh
local FOLDER = "\243\190\128\177"   -- Sumi Icons: folder (U+FE031), as in icons.sh

-- (a word in the line: a % in it is a %)
local function text(s) return (s:gsub("%%", "%%%%")) end

-- the file's path from the working folder (or the project's root), its last three parts: its
-- folders, and its name
local function path()
  local full = vim.api.nvim_buf_get_name(0)
  if full == "" then return "", "" end
  local name = full
  local cwd = vim.uv.cwd() or ""
  if full:sub(1, #cwd + 1) == cwd .. "/" then
    name = full:sub(#cwd + 2)
  else
    local root = require("config.root").get()
    if full:sub(1, #root + 1) == root .. "/" then name = full:sub(#root + 2) end
  end
  local parts = vim.split(name, "/", { plain = true })
  local dir = #parts > 1 and table.concat(parts, "/", math.max(1, #parts - 2), #parts - 1) .. "/" or ""
  local file = vim.bo.modified and "%#KawaStChanged#" or "%#KawaStFile#"
  return "%#KawaStQuiet#" .. text(dir), file .. text(parts[#parts]) .. (vim.bo.readonly and " " .. LOCK or "")
end

-- the project's name, when it is not the folder neovim was started in
local function root()
  local r = require("config.root").get()
  if r == vim.uv.cwd() then return "" end
  return "%#KawaStRoot# " .. FOLDER .. " " .. text(vim.fs.basename(r))
end

-- (the Nerd Font's marks, a space after each)
local DIAGNOSTIC = { Error = "\u{f057} ", Warn = "\u{f071} ", Info = "\u{f05a} ", Hint = "\u{f0eb} " }
local GIT = { added = "\u{f0fe} ", modified = "\u{f14b} ", removed = "\u{f146} " }
local SEVERITY = { { "ERROR", "Error" }, { "WARN", "Warn" }, { "INFO", "Info" }, { "HINT", "Hint" } }
local function diagnostics()
  local counts = vim.diagnostic.count(0)
  local out = ""
  for _, d in ipairs(SEVERITY) do
    local n = counts[vim.diagnostic.severity[d[1]]]
    if n then out = out .. "%#KawaSt" .. d[2] .. "#" .. DIAGNOSTIC[d[2]] .. n .. " " end
  end
  return out == "" and "" or " " .. out
end

-- what gitsigns counted in this file
local function changes()
  local g = vim.b.gitsigns_status_dict
  if not g then return "" end
  local out = ""
  if (g.added or 0) > 0 then out = out .. "%#KawaStAdded#" .. GIT.added .. g.added .. " " end
  if (g.changed or 0) > 0 then out = out .. "%#KawaStModified#" .. GIT.modified .. g.changed .. " " end
  if (g.removed or 0) > 0 then out = out .. "%#KawaStRemoved#" .. GIT.removed .. g.removed .. " " end
  return out
end

-- a language server at work: its name and how far it is, until it says it has finished
local busy = ""
local function on_progress(ev)
  local value = ev.data.params.value
  local client = vim.lsp.get_client_by_id(ev.data.client_id)
  if value.kind == "end" or not client then
    busy = ""
  else
    busy = client.name .. (value.percentage and " " .. value.percentage .. "%" or "")
  end
  vim.cmd.redrawstatus()
end

-- A window too narrow for the whole line loses whole pieces, the least needed first, and never one
-- cut in its middle (neovim's own cut, %<, left "kawa.py<op   1:1" at 80 columns, no place at 60)
local GIVE_WAY = { "busy", "root", "dap", "kind", "dir", "changes", "branch", "where", "diagnostics", "rec", "name", "place" }

-- the cells a piece takes: colours, the fill and a %'s escape take none
local function cells(s)
  return vim.api.nvim_strwidth((s:gsub("%%#[^#]*#", ""):gsub("%%[*=]", ""):gsub("%%%%", "%%")))
end

local function join(p)
  return p.tile .. p.branch .. p.root .. p.diagnostics .. "%#KawaStQuiet#" .. p.kind .. " " .. p.dir .. p.name
    .. "%#KawaStQuiet#%=" .. p.busy .. p.rec .. p.dap .. p.changes .. p.where .. p.place
end

function M.render()
  -- (the first screen: the terminal's own ground, as the rest of it)
  if vim.bo.filetype == "snacks_dashboard" then return "%#Normal#" end
  local mode = MODES[vim.api.nvim_get_mode().mode] or UNKNOWN
  local head = vim.b.gitsigns_head or vim.g.gitsigns_head or ""
  local dir, name = path()
  local rec = vim.fn.reg_recording()
  local dap = package.loaded["dap"] and require("dap").status() or ""
  -- the place: top, end or its percent, the line, the column
  local line, last = vim.fn.line("."), vim.fn.line("$")
  local where = line == 1 and "top" or line == last and "end" or string.format("%2d%%%%", math.floor(line / last * 100))
  local p = {
    tile = "%#KawaSt" .. mode[2] .. "# " .. mode[1] .. " ",
    branch = head ~= "" and "%#KawaStKey# " .. text(head) .. " " or "",
    root = root(),
    diagnostics = diagnostics(),
    kind = vim.bo.filetype ~= "" and " " .. text(vim.bo.filetype) or "",
    dir = dir,
    name = name,
    busy = busy ~= "" and "%#KawaStQuiet#" .. text(busy) .. " " or "",
    rec = rec ~= "" and "%#KawaStRecording#recording @" .. rec .. " " or "",
    dap = dap ~= "" and "%#KawaStDebug# " .. text(dap) .. " " or "",
    changes = changes(),
    where = "%#KawaStKey# " .. where,
    place = "%#KawaStKey#" .. string.format(" %3d:%-2d ", line, vim.fn.charcol(".")),
  }
  local whole = join(p)
  local over = cells(whole) - vim.o.columns
  if over <= 0 then return whole end
  for _, piece in ipairs(GIVE_WAY) do
    over = over - cells(p[piece])
    p[piece] = ""
    if over <= 0 then break end
  end
  return join(p)
end

function M.setup()
  -- (no 'showcmd': it has no row here, and in this line it flashed a pending key at every j — a
  -- frame of its own before the key's; which-key shows what a pending key can become)
  vim.o.showcmd = false
  vim.o.statusline = "%!v:lua.require'config.statusline'.render()"
  local group = vim.api.nvim_create_augroup("kawa_statusline", { clear = true })
  -- what the line says and neovim does not know it says: drawn again when that changes
  vim.api.nvim_create_autocmd({ "ModeChanged", "DiagnosticChanged", "RecordingEnter", "RecordingLeave" }, {
    -- (a tick later: redrawn inside the mode change, a picker's prompt lost its cursor to column 0
    -- after the first letter, and a live grep searched "allw" for "wall")
    group = group, callback = function() vim.schedule(function() vim.cmd.redrawstatus() end) end,
  })
  vim.api.nvim_create_autocmd("User", {
    group = group, pattern = { "GitSignsUpdate", "DapProgressUpdate" }, callback = function() vim.cmd.redrawstatus() end,
  })
  vim.api.nvim_create_autocmd("LspProgress", { group = group, callback = on_progress })
  -- the command line opens on this line's own row: the same rows are left for the text, so nothing
  -- above moves, and no row stays empty the rest of the time. Both options in one step, in the same
  -- frame (ui2 would close its window a tick later: a frame of this line one row too high)
  local function rows(height, status)
    if vim.v.event.cmdlevel ~= 1 then return end   -- (Ctrl+R = inside a command line: the outer one stays)
    vim.cmd("noautocmd set cmdheight=" .. height)
    vim.o.laststatus = status
  end
  vim.api.nvim_create_autocmd("CmdlineEnter", { group = group, callback = function() rows(1, 0) end })
  vim.api.nvim_create_autocmd("CmdlineLeave", { group = group, callback = function() rows(0, 3) end })
end

return M
