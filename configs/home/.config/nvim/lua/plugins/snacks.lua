-- ~/.config/nvim/lua/plugins/snacks.lua — snacks.nvim, one plugin with many parts; only these are
-- on: the first screen, the finder, the file tree, lazygit, the terminal, the indent line.
local WIDTH = 60 -- snacks' own: the first screen's width, and so its heading's

-- The first screen as a text screen of the desktop's (docs/design-system.md §7; S232 canon 3, 8): the heading (its
-- sign muted, the name strong, the beads to the right edge: U+FF00E every other column, the last on the last), the
-- rows (each key its tile: U+FF001, U+FF000 + the letter, U+FF002), how long the start took.
-- The colours are colorscheme.lua's, so they follow the theme.
local function row(icon, key, desc, action) return { icon = icon .. " ", key = key, desc = desc, action = action } end
local NAME = "  editor "
local ICON = "\243\190\128\191" -- Sumi Icons: code (U+FE03F), as in icons.sh
local BEAD = "\u{FF00E}"
local function beads(n)
  local t = {}
  for i = 1, n do t[i] = (n - i) % 2 == 0 and BEAD or " " end
  return table.concat(t)
end
local function tile(key)
  local t = { "\u{FF001}" }
  for c in key:gmatch(".") do t[#t + 1] = vim.fn.nr2char(0xFF000 + c:byte()) end
  t[#t + 1] = "\u{FF002}"
  return table.concat(t)
end

-- (the statuscolumn of the finder's list: a global, as 'statuscolumn' evaluates v:lua names)
function _G.kawa_pointer()
  local win = vim.g.statusline_winid
  if win and vim.api.nvim_win_is_valid(win) and vim.v.lnum == vim.api.nvim_win_get_cursor(win)[1]
      and vim.v.virtnum == 0 then
    return "%#KawaPointer#\u{FF011}%*"
  end
  return " "
end

return {
  {
    "folke/snacks.nvim",
    -- At once, and before the rest: the first screen is its work.
    lazy = false,
    priority = 900,
    opts = {
      dashboard = {
        width = WIDTH,
        formats = { key = function(item) return { tile(item.key), hl = "key" } end },
        preset = {
          keys = {
            row("\u{f002}", "f", "find file", ":lua Snacks.picker.files()"),
            row("\u{f15b}", "n", "new file", ":ene | startinsert"),
            row("\u{f022}", "g", "find text", ":lua Snacks.picker.grep()"),
            row("\u{f0c5}", "r", "recent files", ":lua Snacks.picker.recent()"),
            row("\u{f423}", "c", "config", ":lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })"),
            row("\u{f04b2}", "l", "plugins", ":Lazy"),
            row("\u{f426}", "q", "quit", ":qa"),
          },
        },
        sections = {
          { -- (the icon one cell, as every heading's: its ink spills into the space after it)
            text = {
              { ICON, hl = "KawaIcon" },
              { NAME, hl = "KawaName" },
              { beads(WIDTH - 1 - #NAME), hl = "KawaStitch" },
            },
            align = "left",
            padding = 2,
          },
          { section = "keys", gap = 1, padding = 1 },
          -- how long the start took, in the desktop's words (lower case, S232 canon 12; snacks' own startup section
          -- says "⚡ Neovim loaded 4/11 plugins in 13.38ms"): the same lazy.nvim count, muted, no picture
          function()
            local d = Snacks.dashboard
            d.lazy_stats = d.lazy_stats and d.lazy_stats.startuptime > 0 and d.lazy_stats or require("lazy.stats").stats()
            local st = d.lazy_stats
            return {
              align = "center",
              text = { { string.format("%d of %d plugins, ready in %d ms", st.loaded, st.count, math.floor(st.startuptime + 0.5)), hl = "footer" } },
            }
          end,
        },
      },
      -- The finder; and the tree, which is one of its windows, opens folders too.
      -- (its search line's sign the desktop's find chevron, Sumi Icons U+FE027, faint: S232 canon 7; kawa's SnacksPickerPrompt)
      -- The chosen row's mark (S234.9): the one pointer, U+FF011 in the accent on the band, in a one-cell column of the
      -- list's own (the statuscolumn: snacks draws the list's rows from the second cell, nothing of the plugin changes);
      -- the other rows' cell blank. snacks.nvim has no option for a mark on the cursor row: its `icons.ui.selected` is the
      -- multi-select tick (lua/snacks/picker/config/defaults.lua at the pinned commit, read 10 Dec 2026).
      picker = { enabled = true, prompt = "\u{FE027} ", win = { list = { wo = { statuscolumn = "%!v:lua.kawa_pointer()" } } } },
      explorer = { enabled = true, replace_netrw = true },
      -- The line beside the block you are in, there at once, not drawn out over 16 frames.
      indent = { enabled = true, animate = { enabled = false } },
      -- lazygit (Space g g): the mood's config (LG_CONFIG_FILE: ~/.config/fedokawaii/current/lazygit.yml), coloured from the theme's
      -- inks, the accent for the panel you are in, and no Nerd Font icons among the pixel letters.
      lazygit = {
        config = { gui = { nerdFontsVersion = "" } },
        theme = {
          activeBorderColor = { fg = "SnacksPickerBorder" },   -- (the accent: the focus edge, S232 canon 9)
          searchingActiveBorderColor = { fg = "SnacksPickerBorder" },
          inactiveBorderColor = { fg = "WinSeparator" },   -- (edge2: the quiet frame, S223)
          optionsTextColor = { fg = "DiagnosticInfo" },
          selectedLineBgColor = { bg = "CursorLine" },
          unstagedChangesColor = { fg = "DiagnosticError" },
        },
      },
    },
  },
}
