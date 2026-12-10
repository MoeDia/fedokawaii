-- ~/.config/nvim/lua/config/lsp.lua — the language servers: programs that read your code and answer
-- neovim (errors, completion, go to the definition, rename, format). Neovim speaks to them itself;
-- each needs only its command, the files it is for, and what marks a project's folder. Mason
-- installed them (setup.sh MASON_TOOLS), rust-analyzer comes with rustup.
local run = require("config.run")

-- Python's types and names. The project's .venv (uv's) when it has one, else the Python on PATH.
vim.lsp.config("basedpyright", {
  cmd = { "basedpyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "uv.lock", ".git" },
  settings = { basedpyright = { analysis = { typeCheckingMode = "standard" } } },
  before_init = function(_, config)
    local py = run.venv_python(config.root_dir)
    if py then config.settings.python = { pythonPath = py } end
  end,
})

-- Python's lint, imports and formatting, beside basedpyright.
vim.lsp.config("ruff", {
  cmd = { "ruff", "server" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" },
  -- The same way of counting columns as basedpyright: one buffer, two servers, the columns agree.
  capabilities = { general = { positionEncodings = { "utf-16" } } },
  -- K asks basedpyright alone: ruff has nothing to say about what a name is.
  on_attach = function(client) client.server_capabilities.hoverProvider = false end,
})

-- Rust; it checks with clippy on every save, and its lints come as problems.
vim.lsp.config("rust_analyzer", {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  root_markers = { "Cargo.lock", ".git", "Cargo.toml" },
  settings = { ["rust-analyzer"] = { check = { command = "clippy" } } },
})

-- Lua, for this very config: it knows neovim's own vim.* functions.
vim.lsp.config("lua_ls", {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = { ".luarc.json", ".git" },
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = { library = { vim.env.VIMRUNTIME }, checkThirdParty = false },
    },
  },
})

-- TOML (Cargo.toml, pyproject.toml).
vim.lsp.config("taplo", {
  cmd = { "taplo", "lsp", "stdio" },
  filetypes = { "toml" },
  root_markers = { ".git" },
})

-- The problems: a square before the message at the line's end, the sign in the margin, the worst
-- first, and a float in the pop-ups' frame ('winborder', lua/config/options.lua).
-- A float has no padding of its own (:help 'winborder', nvim 0.12.6, read 10 Dec 2026), and the frame's left hairline lies
-- 2 px from its cell's right edge (Sumi Icons Term U+FF006): a column of paper each side of what a float says, as the
-- completion menu has — the diagnostics' own prefix and suffix (their highlights know of them), a hover's and a
-- signature's lines padded here (markdown only: the diagnostics' float is plaintext and places its highlights itself)
local float_preview = vim.lsp.util.open_floating_preview
vim.lsp.util.open_floating_preview = function(contents, syntax, opts, ...)
  if syntax == "markdown" and type(contents) == "table" then
    contents = vim.tbl_map(function(l) return l == "" and l or " " .. l .. " " end, contents)
  end
  return float_preview(contents, syntax, opts, ...)
end
vim.diagnostic.config({
  virtual_text = { prefix = "■", spacing = 2, source = "if_many" },
  float = {
    header = "",   -- (nvim's own "Diagnostics:": the sign says it, and never a word in capitals)
    source = "if_many",
    prefix = function(_, i, total) return total > 1 and (" " .. i .. ". ") or " ", "" end,
    suffix = function(d) return (d.code and (" " .. tostring(d.code)) or "") .. " ", "" end,
  },
  -- the margin carries the same square, in the severity's colour, not nvim's letters E W I H
  signs = { text = {
    [vim.diagnostic.severity.ERROR] = "■", [vim.diagnostic.severity.WARN] = "■",
    [vim.diagnostic.severity.INFO] = "■", [vim.diagnostic.severity.HINT] = "■",
  } },
  severity_sort = true,
})

-- The kinds of file formatted on every save: Python (ruff), Rust (rustfmt), TOML (taplo). Shell and
-- Lua keep the layout you gave them; Space c f still formats them when you ask.
local FORMAT_ON_SAVE = { python = true, rust = true, toml = true }

local group = vim.api.nvim_create_augroup("kawa_lsp", { clear = true })

-- Taking a server's completion also does what it asks for (an import added, a snippet expanded).
vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    if client:supports_method("textDocument/completion") then vim.lsp.completion.enable(true, client.id, ev.buf) end
    -- Rust shows what it worked out (the types, the parameter names) in grey inside the code;
    -- Space c h hides them, or shows them in any language whose server has them.
    if vim.bo[ev.buf].filetype == "rust" and client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
    end
  end,
})

-- One format before each save, by the server that can do it. Asked at the save, not as the server
-- attaches: ruff only says it can format a moment after that.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  callback = function(ev)
    if not FORMAT_ON_SAVE[vim.bo[ev.buf].filetype] then return end
    if #vim.lsp.get_clients({ bufnr = ev.buf, method = "textDocument/formatting" }) == 0 then return end
    vim.lsp.buf.format({ bufnr = ev.buf, timeout_ms = 3000 })
  end,
})

-- All of them on: each starts with its first file, in its project's folder.
vim.lsp.enable({ "basedpyright", "ruff", "rust_analyzer", "lua_ls", "taplo" })
