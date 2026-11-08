# lane-content notes

Started Sun 8 Nov 23:55 from main b261128a.
Sun 8 23:58 sb13o done: term clashes resolved in 15 wip lessons; tests pass.
Mon 9 00:16 sb13m done: nvim-daily-keys standard 2, all wip lessons now standard 2; test_lessons and test_lessons_course green. Review by fresh opus not run (no agent budget in this lane).
Mon 9 Nov 00:20 sb13n done: guide §37.2, §37.4, commands table, ch. 38 and the appendix now say fedokawaii snapshots (Super+U → snapshots) with its real output (from configs/setup/fedokawaii); test_lessons, test_lessons_course green.
Mon 9 Nov 00:32 sb13u done: docs/memtest86plus-boot.md line 3 no longer names the old release; test_release 5/5, test_lessons 76/76, test_lessons_course 5/5.
Mon 9 Nov 00:38 sb13v done: deployment-basics uses stat -c %A (not ls -l, his ls is eza); help-man-tldr says man opens in Neovim (MANPAGER nvim +Man!) and warm-up uses wc --help; test_lessons 76/76, test_lessons_course 5/5.
Mon 9 Nov 00:46 lu01 done: Lua track outline (10 lessons days 20-29 + project day 30, 5.4 vs LuaJIT 5.1 table) in docs/lessons/lua-track.md; bin/dojo installs lua (5.4.8, dnf info lua) and neovim; sources: lua.org/manual/5.4, nvim 0.12.6 :help lua-compat; test_lessons 76/76, course 5/5, dojo 26/26, release 5/5.
Mon 9 Nov 01:00 lu02 done: lua-values-nil, lua-strings, lua-tables-lists, lua-tables-maps, lua-functions-closures in docs/lessons/lua/ (standard 2, own folder until lu05 gives them days; order.tsv); examples run on Lua 5.4.8 (rpm lua-5.4.8-5 unpacked to ~/.cache/lua54, not installed), new tests/content/test_lua_lessons.sh (skips without lua); terms renamed where the course already defines them (Lua table, Lua function, Lua closure, placeholder); lua-track.md no longer names the old release. test_lessons 76/76, course 5/5, release 5/5, lua lessons 2/2. Review by fresh opus not run.
