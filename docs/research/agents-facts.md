# Claude Code and herdr: the facts the Agents lessons teach (row s149)

Read Wed 25 Nov 2026 from the first-party pages below (Anthropic's Claude Code documentation,
herdr's own site and repository). Installed here: Claude Code 2.1.311 (`claude --version`),
herdr 0.9.5 (`herdr --version`). Where a page was only seen as a summary, the line says so and the
lesson does not use it. How to re-check: Super+U time, open the pages again and `claude --help`,
`herdr --help`; a changed key or name changes the lesson and `software.tsv`.

## Claude Code (https://code.claude.com/docs/en/, each page read 25 Nov 2026)
- quickstart.md, commands.md: `claude` interactive; `claude "task"` starts with a prompt; `claude -p "query"` runs once and exits; `-c` / `--continue` continues the newest conversation of this folder; `-r` / `--resume` picks an older one.
- commands.md: `/clear` (aliases `/reset`, `/new`) starts a new conversation with empty context; `/compact [instructions]` summarises to free context; `/context` shows context use as a grid; `/model` switches the model and saves it as the default.
- memory.md: `~/.claude/CLAUDE.md` (user), `./CLAUDE.md` or `./.claude/CLAUDE.md` (project), `./CLAUDE.local.md` (local, to .gitignore); files of the working folder and every folder above load at launch; imports `@path`, four hops deep at most; `.claude/rules/*.md`, path rules with `paths:` frontmatter; "target under 200 lines per CLAUDE.md file"; "Claude treats CLAUDE.md files and auto memory as context. They aren't enforced configuration" (to block an action: a PreToolUse hook); `/init` writes one, `/memory` edits.
- permission-modes.md: modes `default`, `acceptEdits`, `plan`, `auto`, `dontAsk`, `bypassPermissions`; `Shift+Tab` cycles; from v2.1.283 auto is the built-in starting mode of interactive sessions; `--permission-mode <mode>` sets one; bypassPermissions: "Only use this mode in isolated environments like containers or VMs".
- permissions.md: keys `permissions.allow`, `permissions.deny`, `permissions.ask`; order "deny, then ask, then allow"; deny rules hold in every mode.
- permission-modes.md (plan mode): `Shift+Tab`, `/plan`, or `--permission-mode plan`; Claude reads and explores and writes a plan but edits nothing until the plan is approved; `Ctrl+G` opens the plan in the editor.
- context-window.md: the window holds instructions, files read, Claude's answers, and content that never shows in the terminal; Claude Code compacts automatically near the limit; `/clear` for unrelated work; subagents keep large reads out of the main context.
- sub-agents.md: each runs "in its own context window with a custom system prompt, specific tool access, and independent permissions" and "doesn't see your conversation history"; files in `.claude/agents/` and `~/.claude/agents/` (Markdown, YAML frontmatter, `name` and `description` required); built-ins Explore, Plan, general-purpose; "count toward the same usage limits as your main conversation".
- skills.md, hooks-guide.md, mcp.md: a skill is a `SKILL.md` in `~/.claude/skills/NAME/` or `.claude/skills/NAME/`; a hook is a shell command run on an event (PreToolUse, PostToolUse, Notification, SessionStart, Stop), exit code 2 blocks; `claude mcp add --transport http NAME URL` adds an MCP server, `/mcp` shows status.
- headless.md: `claude -p`, `--output-format text|json|stream-json`; exit 0 on success; in -p, calls that would prompt are denied unless allowed.
- worktrees.md: `claude --worktree NAME` (`-w`) makes `.claude/worktrees/NAME/` on branch `worktree-NAME`; add the folder to .gitignore; a clean unnamed one is removed on exit; a subagent can use `isolation: worktree`.
- remote-control.md: `claude remote-control`, `claude --remote-control`, `/remote-control`; "Claude keeps running locally the entire time"; needs a subscription login, API keys are not supported.
- checkpointing.md: `/rewind` (or `Esc` twice on an empty prompt); every prompt that starts a turn makes a checkpoint; the 100 most recent are kept; edits made only by Bash commands, and external edits, are not tracked; "continue using version control, such as Git".
- model-config.md, costs.md: `/model`, `claude --model`; aliases default, best, fable, sonnet, opus, haiku, opusplan; `/effort` levels low to max; `/usage` shows the session's estimated cost and the plan's usage; messages "You've hit your session limit" and "You've hit your weekly limit". The pages state no number of messages per plan.
- Not stated in these pages: a docs version or date; plan limit numbers; the risk of acceptEdits.

## herdr (https://github.com/herdrdev/herdr, https://herdr.dev/docs/, release v0.9.5, read 25 Nov 2026)
- README: "the runtime your coding agents live on"; agents run in real terminal panes in a background server; each pane is marked working, blocked or idle.
- keyboard (herdr.dev/docs/keyboard/): prefix `ctrl+b`; `prefix+?` lists the keys; new tab `c`; split right `v`, down `minus`; focus `h j k l`; zoom `z`; close pane `x`; workspaces `w`; new workspace `shift+n`; detach `q`.
- agents (herdr.dev/docs/agents/, socket-api): states idle, working, blocked, done (idle and not yet seen), unknown; found by reading the bottom of the pane screen against rules; a blocked agent makes its pane, tab and workspace blocked; the docs warn that an unexpected prompt may show as idle; `herdr agent explain TARGET` says why.
- socket-api: `herdr pane split w1:p1 --direction right`, `herdr pane run w1:p2 "CMD"`, `herdr pane read w1:p2 --source recent --lines 50`, `herdr agent wait w1:p1 --until done`; herdr does not start agents itself, you run them in panes.
- session-state: detach with `ctrl+b q`, the server and its processes keep running, `herdr` reattaches; after the server stops the layout comes back and agents with a session reference resume (`[session] resume_agents_on_restore`, default true); `herdr server stop`.
- configuration: `~/.config/herdr/config.toml`; works with no config; `herdr --default-config` prints a full one.
- Not read (the pages were not fetched): the full CLI reference, the integrations page, the plugins page.
