# The Lua track (S38.A): outline

Part 2, right after Bash (days 12 to 19), before Python's functions and files. Lua first because
his Neovim is written in it: every later track (Python, git, Neovim) gets a language he can bend.
Eleven days: ten lessons (days 20 to 29) and a project (day 30). Every day after Bash moved down by 11 (Python, functions
and files starts on day 31 instead of day 20; done in lu05: syllabus.tsv, and the "day N" mentions in the lessons). The Lua days are Part 2 alone (Part 1 resumes on day 31), 25 minutes each.

## Which Lua
Two Luas, one course. Both are checked against official sources (November 2026):
- **Lua 5.5.1**, the standalone `lua` in the dojo (Fedora 45's `lua-5.5.1-2.fc45`; source
  lua.org/manual/5.5). Lessons 1 to 7 run here, in the dojo.
- **LuaJIT 2.1 in Neovim 0.12.6**: Lua 5.1 semantics plus a few extras (`nvim -l`, `:help lua`,
  `:help lua-compat`: "Lua 5.1 is the permanent interface for Nvim Lua"). Lessons 8 to 10 run
  here, headless (`nvim -l file.lua`); `print(_VERSION)` prints `Lua 5.1` there, `Lua 5.5` in the dojo.

Every lesson that touches a difference ends its `idea` with a box "5.1 / 5.5" naming it.

## The differences to teach (each one a small puzzle, never a lecture)
| Topic | Lua 5.5 (dojo) | Neovim's LuaJIT (5.1) |
|---|---|---|
| numbers | integer and float subtypes; `3 // 2` is `1`, `3 / 2` is `1.5`, `math.type` | one number type (a double); no `//`, no `math.type` |
| bit operators | `&`, `\|`, `~`, `<<`, `>>` | none; use the `bit` library (always present in Nvim) |
| unpack | `table.unpack` | global `unpack` |
| `goto` | yes | LuaJIT has it, but Nvim docs say to avoid it in plugins |
| `<const>` and `<close>` | yes | no |
| `#t` | any border; exact for a sequence | the same rule; teach "keep it a sequence" |
| `utf8` library | yes | none; Nvim gives `vim.str_utfindex` and friends |
| modules | `require`, `package.path` | the same, plus Nvim searches `lua/` in the runtimepath |
| `global` | a reserved word: `global x` declares a global (§3.3.7); never a name | an ordinary name |
| `for` variable | read only: assigning to it is a compile error (§8.1) | assignable (but the lessons never do) |

The rows are re-run by the test suite (sb04's rule: every example has its expected output) on the
interpreter that the lesson names.

## The ten lessons and the project
| Day | id | Idea | Runs in |
|---|---|---|---|
| 20 | lua-values-nil | values, `local`, `nil`, `false`; only those two are false | lua 5.5 |
| 21 | lua-strings | strings are values, `..`, `#`, `string.format`, `%s` and `%d`; the integer/float split | lua 5.5 |
| 22 | lua-tables-lists | a table as a list: 1-based, `#`, `ipairs`, `table.insert` | lua 5.5 |
| 23 | lua-tables-maps | a table as a map: `pairs`, `nil` deletes, nested tables | lua 5.5 |
| 24 | lua-functions-closures | functions are values, multiple returns, closures keep their variables | lua 5.5 |
| 25 | lua-modules-require | a file that returns a table; `require` loads it once | lua 5.5 |
| 26 | lua-errors-pcall | `error`, `pcall`, `assert`; a message, a table as an error | lua 5.5 |
| 27 | lua-iterators-metatables | a closure as an iterator; `setmetatable`, `__index`, light | lua 5.5 |
| 28 | lua-nvim-options-keymaps | `vim.o`, `vim.opt`, `vim.keymap.set`; his Space scheme | nvim -l, headless |
| 29 | lua-nvim-autocmds-commands | `nvim_create_autocmd`, augroups, `nvim_create_user_command` | nvim -l, headless |
| 30 | lua-project-plugin | a small plugin of his own (lu05), tests headless, README | nvim -l, headless |

Days 20 to 24 are written in lu02, days 25 to 27 in lu03, days 28 and 29 in lu04 (options and
keymaps; autocommands and user commands), the project in lu05.

## Wiring
- **Dojo image:** `bin/dojo`'s Containerfile installs `lua` and `neovim` (headless runs need both).
- **Cards:** every lesson ships 2 or 3 spaced-review cards; the Lua cards come back inside the
  later tracks (Neovim, days 58 to 61 after the shift).
- **Standard:** standard 2 (`docs/lesson-standard.md`), the Rust lessons the model.
- **Checked:** lua.org/manual/5.5 (§3.4.1 `//`, §3.4.2 bitwise, §3.3.4 goto, §3.3.7 `<const>` and
  `global`, §3.3.8 `<close>`, §3.4.7 `#`, §8.1 incompatibilities with 5.4; 10 Nov 2026: every example of
  lessons 1 to 10 re-run on fedora:45's Lua 5.5.1 and Neovim, `tests/content/lua_lessons.py` all ok); no book: *Programming
  in Lua* covers 5.3 at most (docs/research/learning-sources.md L4, L5); Neovim `:help lua-guide`, `:help lua-compat` (0.12.6, from the
  installed `/usr/share/nvim/runtime/doc`).
