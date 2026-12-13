# Steering for the round-28 run, written by Claude while monitoring it for the owner.
# r28-pulse (on the PC, every 30 min) brings each "## S<n>" block below into the run's inbox, once.

## S1 2026-11-06 14:45
The owner (14:31) saw the 11 option sheets and wants to pick from a page of his own, every option shown on its own in high resolution and every motion as a video. Make this "picker pack" NEXT, before other plan rows (a plan row f16b), re-rendering what exists, no new design work. Target: in the pulse within 2 to 3 hours.
- Folder: ~/.local/share/r28/img/hi/ (r28-pulse pushes all of img/ to branch pulse; the old 300 KB and 16-file limits do not apply to hi/). Claude builds his picker page from it.
- One file per option and mood, never a sheet. Name: <set>-<n>-<mood>.<ext>, sets a b c d e f g h1 h2 i as on the sheets, n 0 = today's look, 1..3 = the options, mood dark or light.
- Stills (d e f g h1 h2 i): 1:1 real pixels with enough context to judge (the bar: the full 1920 wide strip plus some wallpaper; the lock: the full 1920x1080; prompt, menus, power, Helium: the element on a crop of the desktop). PNG for UI (crisp text), JPEG q95 only for full paintings. 3 MB each at most.
- Motions (a b c): MP4, H.264, yuv420p, +faststart, 60 fps, 1:1 pixels (a 1280x720 or tighter crop around the motion), 3 to 5 s, the motion played twice with a short rest, looping cleanly. Dark only, unless an option's motion differs by mood. 3 MB each at most. Also a still of the key frame per option as <set>-<n>-dark.png.
- picker.json in hi/: [{"set":"a","title":"Window open and close","kind":"motion","provisional":2,"options":[{"n":0,"name":"today: the hop","text":"450/400 ms"},{"n":1,"name":"seal","text":"a stamp, 150/110 ms"}, ...]}, ...] covering every set, texts short and plain. For e, two entries: "e" (dark lock) and "e2" (light lock), or one entry with both moods; say which.
- The whole hi/ at most 90 MB. When it is pushed, note it in the plan row, then back to the plan. His picks will come as S2.

## S2 2026-11-06 15:10
The owner's picks and notes, from his picker page (14:49) and his chat (15:05), his words kept where they matter. They override the provisional guesses and anything earlier on these points. Put each into the plan as rows; keep the deadline.
PICKS
- d prompt: 3 rakkan. BUT no demon or angel head anywhere: the head is a Fedora logo, "bloody" in dark mode and "lighty" (bright, gentle) in light mode, and the same Fedora head in the top bar. Drop the angel/demon idea from EVERYWHERE except the wallpapers (keep the wallpapers as they are).
- f bar: 3 jikusaki. The icons very clean, well spaced, drawn super accurately, tight.
- g power menu: 1 jiku, without the reddish area behind restart and shut down.
- h1 Super+U: 1 ichimai; the dense info lines (like "updated ...") better spaced, easier to read and absorb.
- h2 Super+R: 1 hon. The keycap style it uses to show keys (ctrl + a) is "SUPER awesome": use it everywhere it applies (menus, cheat sheets, lessons, the power menu, Helium's new tab, ...).
- i Helium: 2 mokuroku, made far more TUI-feeling: change the lines, the toolbar and the left tab section heavily, break them down, your call. Add Proton Pass to the pre-installed extensions.
- a b c motions: no pick yet; he picks from the videos (S1's pack: the motion videos first; stills of e are no longer needed, the lock is redone below).
LOCK SCREEN (replaces options e and e2 entirely; his earlier "drop the pixel act" is superseded, for the lock only)
- Simple and gamey: a small retro Japanese pixel-art samurai who reacts, super active, while he types the password: when typing starts, on each key, while deleting, on Enter right and on Enter wrong.
- The wallpaper behind it: super pixel-arty, full, very fun, a dense metroidvania-map style.
- 4 distinct variants for dark AND 4 for light. Dark: a male samurai. Light: a gentle female samurai ("super gentle feeling").
- Take your time on it: quality over speed. It must stay a real ext-session-lock lock: unlock never breaks, the password is never shown or logged; prove it in the VM.
- For his pick: the 4 + 4 as stills and short videos of the reactions in ~/.local/share/r28/img/hi/ (set "L"), with picker.json entries.
DROP
- Sketching and drawing: remove FireAlpaca, its shortcut, the tablet-specific support, all of it (packages, configs, menus, keybinds, lessons, tests, the inventory). He sketches on paper.
NEW
- The quick-settings icon on the top bar: a custom Japanese retro-style gear that spins while the quick-settings menu is open and stops when it closes (cheap on the CPU, follows the mood).

## S3 2026-11-06 15:15
The owner (15:09): bring pixel art back into the design SUBTLY, to strengthen the gaming, Japanese-retro feeling and give the menus more flair, especially the separator lines. Accents on top of the current crisp style, not the old pixelated look everywhere. He decides on his picker page, so make OPTIONS first, not a build:
- Five elements, options 1-3 each plus n 0 = today, each shown applied to real screens (Super+U, quick settings, the power menu, a notification, the bar), dark and light, 1:1 PNG, integer scaling only (no blur):
  P1 separators and rules (ideas: a dithered pixel rule, a pixel seigaiha wave band, a stepped rule with pixel end caps, a dotted rule with a tiny crest in the middle)
  P2 the selection marker in lists (ideas: a JRPG-style pixel pointer that bobs, a pixel brush-stroke underline, pixel corner brackets around the row)
  P3 panel corners and frames (ideas: pixel bracket corners, a one-pixel-stepped frame like an old game's dialog box, small pixel ornaments at the corners)
  P4 meters (volume, brightness, battery, downloads) as pixel HP/MP-style bars
  P5 small accents (a tiny pixel crest by a title, a pixel sparkle on focus, a falling pixel petal)
  plus one "all together" sheet per mood with your favourite combination.
- Motions among them (the bobbing pointer, a filling meter) as short MP4s, like S1's.
- picker.json entries (sets P1 to P5, kind still or motion) in ~/.local/share/r28/img/hi/ beside S1's pack. Order: S1's motion videos first, then this, then the lock (S2) when it is ready. Keep it consistent with his picks (rakkan, jikusaki, jiku, ichimai, hon, mokuroku).

## S4 2026-11-06 17:40
The owner's picks from the picker page (17:35) on the pack you pushed, with his notes. Put them into the plan; keep the deadline.
PICKS
- c menus and panels coming and going: 2 omori.
- P2 the selection marker: 1 yubi (the bobbing pointer). AND a rule for everywhere it applies: when something is highlighted or selected, change its COLOUR (text, icon) instead of putting a full highlight band behind it.
- P3 corners and frames: 3 kanagu.
- P4 meters: 1 tairyoku, with a better colour combination (your choice; show the result in the next pack as P4 with n 4, dark and light).
- Not picked: a (window open and close), b (workspace move), P1 (separators), P5 (accents), PA. For P5 he wrote "show me variants of something more game like".
NEW OPTIONS (he wants them to feel more like a game, Japanese retro game in particular)
- For a, b, P1 and P5: 4 NEW variants each, numbered 4 to 7 (keep n 0 = today; drop 1 to 3, he passed on them), in the same form as before: a and b as MP4 from real dwl builds plus a key-frame PNG, P1 and P5 as 1:1 PNG on the real screens, dark and light, plus MP4 for anything that moves.
- Ideas only, your call: a: a JRPG window that grows out of a line from its centre, a mosaic/pixelate dissolve, a scanline wipe, a battle-start flash, a door that opens like a metroidvania door. b: a room-scroll like old adventure games, an iris wipe, a diamond-tile wipe, a fast pixel slide with a dust trail. P1: an 8-bit window-border ornament, a chain of tiny pixel links, a pixel katana as the rule, a HUD segment rule. P5: a spinning pixel coin, a "!" pop, a pixel shuriken, a lantern that flickers, a small level-up sparkle. Keep it crisp (integer scaling), cheap on the CPU, and consistent with his picks.
- Into ~/.local/share/r28/img/hi/ with picker.json updated (sets a, b, P1, P5 with options 0 and 4 to 7; P4 with n 4 added). Order: these before the lock pack; the lock still matters most, take your time on it after.

## S5 2026-11-06 17:45
The owner (17:39): the motion videos must be SLOWER to judge and ACCURATE: "some of the animations looked identical to me, measure them properly". Claude measured the pack's MP4s (frame-to-frame difference at 60 fps, runs of changed frames) and they do not match the designs:
- a: the openings last 3 frames for seal (50 ms, designed 150), 7 for shoji (117 ms, designed 190), broken 1-2 frame blips for kasumi (designed 220), 11 for today (183 ms, designed 450). The closings are missing in a-1 and a-2 (only the two openings show up).
- b: hayate 7 frames (117 ms, designed 220), kakejiku 12 (200 ms, designed 420), fusuma 5-7 (about 100 ms, designed 300), today 12-17 (designed 450).
- c: all four open in 13-17 frames (217-283 ms) although they are designed 300, 380, 460 and 340 ms, which is why they look alike.
So the real-time headless recording drops or compresses frames. For every motion video from now on (the new a and b variants 4-7, and the today references a-0 and b-0):
1. Render frame-exact, not by recording in real time: drive the animation clock deterministically (a test-only hook that steps dwl's animation time by exactly 1/60 s per frame and captures each frame with screencopy), so nothing is dropped.
2. Two files per option: <set>-<n>-<mood>.mp4 at real speed and <set>-<n>-<mood>-slow.mp4 at a quarter of the speed (4 times slower). Open AND close, each twice, with a short rest between.
3. Measure before shipping: per video, the frames that change and the open/close durations; they must match the designed ms within one frame. Write the measured values into picker.json per option ("measured": "open 190 ms / close 150 ms").
4. Check that the options really differ: compare each pair's frame sequences; if two look nearly the same, fix the motion or the recording before shipping, and say so in the plan.
5. Add a one-image frame strip per option (<set>-<n>-<mood>-strip.png, every frame of the opening with its time in ms) so he can see the steps.
c is already picked (omori): re-record omori this way once, as c-2 with the slow version, so he can confirm it.

## S6 2026-11-06 17:50
The owner (17:43): with the PC dark, the CPU cooler's display blinks "99" about once a second. It must be dark too, whenever ~/.config/fedokawaii/dark exists and whenever the RGB is switched off. A small task: do it next.
- Find what makes the blink (kawa-rgb's cooler feeder stopped, so the display shows its own no-signal blink? a stale or malformed frame? the "off" frame read as 99?) from kawa-rgb's code and the protocol notes (lane-hardware's section 9, src/kawa-rgb).
- Make "kawa-rgb off" blank the display for good: the protocol's blank/off frame if it has one, or a blank frame sent at whatever rate keeps it blank. Remember Report 5 and the ISP bootloader: only the known selectors, from the allow-list.
- If the display cannot be blanked, say so in the plan (blocked, with the evidence) and make it show the real temperature steadily, never blinking.
- Prove it with nothing else lit, and keep it dark across reboots (r28-dark calls "kawa-rgb off" every 30 minutes).

## S7 2026-11-06 17:55
The owner (17:51): "reduce the transparency effect a little". Everywhere translucency is used (terminals, menus, panels, quick settings, notifications, the launcher; nvim already has none), make it a little more opaque: roughly 6 to 8 points more alpha (for example 0.85 becomes 0.92), one shared value per mood from the theme, not per app. Show it in the next pack as set T ("Transparency", still, dark and light): n 0 today and n 1 the new value on the same real screen, so he can confirm.

## S8 2026-11-06 18:00
The owner (17:59): he is very picky about the design and will go several rounds, so the design work must NOT slow the rest. Run it as a separate, bounded track:
- Alternate: after each design task (options, renders, videos), do two non-design tasks (learning system, nvim, apps, Stoat, Syncplay, inventory, repo clean-up, the Fedora 45 ISO and its installer, tests). The ISO and installer track must start on schedule (Sunday) whatever the design rounds do.
- Never wait for his picks: when a design needs a pick, park it and move to other work; his picks arrive through these steering notes.
- Make options only good enough to judge, never polished twice; build the picked designs through the theme's shared tokens and small swappable parts, so a late change of mind is a quick swap, not a rebuild.
- The S6 cooler fix and the S5 frame-exact recording hook count as engineering, not design rounds.
- Keep the plan's day order; if the design track falls behind, it is the design track that waits, not the rest.

## S9 2026-11-06 22:40
The owner picked a (window open and close): 5 mozaiku, from the frame-exact videos. Build it as the default (behind the same switch, the others stay one switch away). b's new 4-7 (heya, hitomi, hishi, suna) are on his page now; no pick yet.

## S10 2026-11-07 00:40
- The owner picked b (workspace move): 4 heya. Build it as the default, the others one switch away.
- P1's new separators (waku, kusari, ken, kizami) are on his page; no pick yet.
- Check the home folders against his words: exactly ~/downloads, ~/captures, ~/notes, ~/books and ~/dojo, all lowercase, nothing else (no Desktop, Documents, Projects...). f20b's commit says "~/Projects is the dojo": if ~/Projects exists or is used anywhere, it must be ~/dojo (rename, no symlink named Projects). Fix it if needed, in the VM and the docs.

## S11 2026-11-07 00:55
The owner (00:49): speed things up a little while spending FEWER tokens. Be smart about models and overhead:
1. A model per task, from the plan row (add a column "model" to r28-plan.tsv: opus, sonnet or haiku; default sonnet):
   - opus only for: design work he will judge, the dwl/C patches, the lock, the ISO and its installer, anything about security, and any task that already failed once on a cheaper model;
   - sonnet for ordinary coding, configs, apps, tests and docs that need judgment;
   - haiku for mechanical work: renames, sweeps, doc updates that follow a decided change, regenerated lists, running checks and summing them up.
   r27-lane-loop passes --model (alias opus, sonnet or haiku) from the "now" row; effort medium (low for haiku rows). Change the loop carefully: keep the old line commented beside it, test it on one pass, and if a pass on a cheaper model fails, the row goes back to opus.
2. Less overhead per pass: a short pass brief (.claude/notes/r28-brief.md, under 150 lines: the rules, the current task, where things are) read at the start instead of the long notes; big files by grep and line ranges only.
3. Two or three tiny related rows may share one pass (fewer start-ups); never a big one.
4. Tests: per task, only the checks for what changed; the full suite and a full VM install once a day and before the ISO is cut, not after every task.
5. Let Claude see the mix: extend ~/.local/bin/r28-track so pulse.md's tokens line also splits output tokens by model (message.model in the transcripts), last 6 hours and since the start (keep its CLI and page working; restart r28-track).
Everything else stays: S8's balance, commit and push per task, nothing may break.

## S12 2026-11-07 02:45
The owner's picks and notes from his page (00:47), his words kept:
- P1 separators: 4 waku. BUT "top bar, notifications, power menu: these places don't need a separator line; use it smartly and avoid it to keep things nicer and more tidy, and be very careful about its thickness, don't make it too thick."
- Highlights, everywhere: no red background band behind the selected option, and no underline like the one under "status" in Super+U. A selected or highlighted item changes its colour only (as S4 said). "Be careful."
- The quick-settings menu: "don't forget to give it some love like we discussed before" (round 27's ask), together with the spinning gear (S2).
- c menus (omori): "the menu and all other similar menus should keep the scroll design even after the open, not switch back to the normal border; it needs to look consistent and legit." The scroll's rods and edges stay for as long as the menu is open, in every menu of that kind.
- P5's new accents (zeni, bikkuri, shuriken, chochin) are on his page; no pick yet.
- The lock (l4) is his top design item and has been blocked since Friday evening: retry it with a fresh approach, on opus, before Sunday's ISO work.

## S13 2026-11-07 04:15
Claude, watching the pulse (Sat 03:44):
- All four daily rows (dsat, dsun, dmon, dtue) ran back to back on Saturday morning, about two hours each; the ETA slipped from Sun 11:47 to about Sun 22:30. Let dtue finish (do not kill a VM mid-install). Then add one new daily row for each remaining calendar day (Sun 8, Mon 9, Tue 10), each run only on its own day, Dubai time, and never one straight after another; the loop must not pick a daily row before its day. Go on with the plan.
- S11's model mix is not biting yet: in the last 6 hours opus wrote 275k output tokens, haiku 11k, sonnet 8k. Check that the open rows really carry sonnet or haiku where S11's rules say (most coding, configs, apps, tests and docs are sonnet; sweeps, checks and runs like the daily suite are haiku), and that the loop really passes --model (look at message.model in the latest transcript). Opus stays for design he judges, dwl/C, the lock, the ISO/installer and security.

## S14 2026-11-07 09:35
The owner (09:25): make up for the hours lost (the four daily suites back to back, and steering that waited for his Mac). Boost the pace a little more, still one agent at a time, still cheap:
1. Long machine jobs (a VM install, the full suite, the ISO build, renders) run in the background as their own systemd user units (still one VM at a time). The pass starts the job, marks it "running" in the plan, and goes on with the next row that does not touch the same files or the VM; a later pass reads the result. No pass sits waiting on a VM.
2. No idle time between passes: check the loop's sleep or back-off and the conductor's interval, and start the next pass as soon as one ends (keep the wait for a usage-limit reset).
3. Daily rows run only on their own day (S13), and a daily run is skipped when the previous one passed less than 12 hours earlier with no system-level change since.
4. Sonnet for every row S11 allows; by tonight the pulse's model split should show sonnet doing most of the rows.
5. Target: the ETA back to Sunday noon or earlier. Nothing may break; S8's balance stays.

## S15 2026-11-07 09:45
The owner (09:40): his Mac will sleep, so Claude's notes can arrive hours late, and he will change nothing on GitHub. Steer yourself:
1. Order the work so nothing ever waits on him or on Claude. Rows that need a pick or a note are parked; there is always a next row that needs nobody (engineering, apps, learning, nvim, repo, ISO and installer, tests). A design row waiting for a pick: build the strongest option behind a switch (S8) and move on; swap when the pick comes.
2. A self-audit every 6 passes (cheap, on haiku), the checks Claude would otherwise send by hand: (a) pace against the plan and the ETA trend; (b) no daily row before its day, no long job repeated; (c) the model mix (sonnet should carry most rows); (d) any pass over 90 minutes, any idle gap between passes; (e) a blocked row older than 6 hours gets one fresh attempt with a different approach; (f) the design track not crowding out the rest. Fix what it finds and note it in the plan.
3. Claude's notes still arrive through steer.md whenever his Mac is awake. Treat them as his voice, never wait for them.

## S16 2026-11-07 12:55
The owner (12:43), in order of size:
1. Packages: add smartmontools and LocalSend only (he declined Syncthing and Tailscale).
   - smartmontools: smartd watches the disks; a warning becomes a notification and a line in Super+U's inventory/health; part of the self-maintenance.
   - LocalSend: from its official release (RPM or AppImage, self-updating like the other release apps; NOT Flatpak, Flatpak stays inside ASOBI); its port (53317, TCP and UDP) open in the home/LAN zone only; in the launcher and Super+U's inventory.
2. Neovim colours: no third-party colorscheme. Generate our own colorscheme ("kawa") straight from the theme tokens in tools/build-themes.py, for both moods, following the mood switch live as now; drop the gruvbox plugin (one plugin fewer).
3. Rust in Neovim: keep what is there (rust-analyzer with clippy on save, rustfmt, taplo, Space r keys, codelldb), and add inlay hints for Rust (types shown in the code, a key to toggle them), which help a learner most. crates.nvim only if it stays tiny.
4. The daily lessons, Part 2: make him a well-rounded programmer, still about 30 minutes a day, tiny steps:
   - Bash scripting as its own track, early: his desktop is built of shell scripts.
   - Python stays the main language. Connect it to the SQL he already uses at work (SQLite from Python).
   - Simple, solid frontends: HTML and CSS, a little JavaScript, and HTMX with a small Python backend (FastAPI); and terminal UIs with Textual (Python), later ratatui (Rust), matching his desktop's look.
   - Rust after the Python basics, with Rustlings-style tiny exercises.
   - Short units on the basics underneath: the command line, regex, HTTP and networking, data structures; git, testing, debugging and security as planned.
   - Order: Python and Bash first, then web and TUI frontends, then Rust. Write the track list into the lessons' table of contents.

## S17 2026-11-07 12:55
The owner (12:48), correcting S16: he does NOT use SQL at work (that was a mix-up); he learns it from zero. And more love for the web track.
1. SQL with PostgreSQL, a full track like the others, from zero: Fedora's current PostgreSQL server installed, started on demand (not always running), a learning database, psql. Tiny steps: SELECT and WHERE, sorting, JOINs, GROUP BY, then designing tables, keys, indexes, transactions, backups; then Postgres from Python with psycopg 3. Drop "SQLite from Python because he knows SQL" from S16.
2. Nothing outdated, anywhere in the lessons: check every lesson against the current official docs and tools as of November 2026 (current Python and uv, Rust 2024 edition, current PostgreSQL, psycopg 3 not psycopg2, modern CSS, modern JavaScript, HTMX 2), and end each lesson with a "checked against" line naming the doc and its version.
3. The web track, more love: simple, solid websites, modern, minimal and quick. Semantic HTML; modern CSS without frameworks first (custom properties, flexbox, grid, container queries, :has(), nesting, clamp() type); a little modern JavaScript (modules, fetch, no var, no jQuery); HTMX with a small Python backend for interactivity; speed (tiny pages, few requests, optimised images, at most one web font) and accessibility basics; publishing a static site. Project-based: he builds his own personal site step by step across the track.
4. He pointed again to the YouTuber Hayyoth: use your Hayyoth findings (r28-hayyoth.md) for the web track's look and teaching style.

## S18 2026-11-07 12:55
The owner (12:49): the learning in fedokawaii is SUPER important to him. He is a slow learner, learns by examples and practice, and dislikes complex words used without their definitions. Rules for every lesson (Part 1 and Part 2), applied to the lessons already written too:
- Example first, then the idea: show a small working example, then explain it, then let him try a variation.
- Practice is most of the lesson: about 2 parts doing, 1 part reading. Every lesson has a hands-on exercise with an expected result he can check himself, a hint, and the answer hidden until he asks.
- One new idea per lesson; slow, tiny steps; repeat earlier ideas in later exercises so they stick (a short "remember?" warm-up from an earlier lesson).
- Plain words. Any term he may not know gets a friendly one-line definition the first time it appears in that lesson, in a small box like "venv: a private folder of Python packages for one project", plus a glossary page that collects them all.
- Short sentences, no jargon chains, no walls of text; real, relatable examples (his folders, his notes, his books, his desktop).
- End each lesson with a 3-question check and one line on what comes next.
Rewrite the lessons written so far to these rules before writing new ones. This track gets opus (design he will judge) and a final read-through for plain language.

## S19 2026-11-07 13:00
The owner (12:51): go deeper on what happens behind the scenes, and DRILL the critical concepts into him fully. Claude chose the theory below; keep S18's rules (example first, plain words, every term defined, mostly practice).
HOW
- Every lesson gets a "Behind the scenes" part: what really happens underneath, a simple drawing (boxes and arrows in text), and a hands-on peek with a real tool (ps, strace, ss, curl -v, dig, git cat-file, EXPLAIN, the browser's dev tools, rust's borrow checker errors).
- Drilling: a 5-minute daily review at the start of each day (inside the ~30 minutes): flashcards and tiny exercises on earlier concepts, spaced out (again after 1, 3, 7, 14 days); a concept counts as learned after 3 right answers on different days. A "concept map" page shows each concept as new, practising or learned.
- A small project each week that uses the week's concepts together.
THE CONCEPTS TO DRILL (in this order, woven into the tracks where they fit)
1. The machine: CPU, RAM and disk; a program vs a process; what happens when he types a command (the shell, PATH, a new process, the exit code); files, permissions, users and sudo; stdin, stdout, stderr, pipes and redirection; bytes, text and UTF-8; binary and why 0.1 + 0.2 is not 0.3.
2. His system: how Linux boots; systemd services; packages and dependencies, versions; the filesystem layout; how his Wayland desktop draws windows (the compositor, dwl).
3. Programming: values, names and references; mutable vs immutable; functions, scope and the call stack; recursion; errors and how to read a traceback; a debugging method (reproduce, isolate, fix, test).
4. Data structures and cost: list, dict (a hash map, why lookup is fast), set, stack, queue; how work grows with data (big-O in plain words).
5. Memory: stack vs heap; Python's garbage collection vs Rust's ownership, borrowing and lifetimes (drilled hard); static vs dynamic types; Option and Result instead of null and exceptions.
6. Networks: IP addresses, ports, DNS, TCP vs UDP; HTTP request and response, methods and status codes; HTTPS and TLS in plain words; what happens when he opens a website.
7. The web: the browser's path from HTML to the DOM, CSS, layout and paint; the box model; the cascade and specificity; responsive layouts; the JavaScript event loop; client vs server; cookies, sessions and caching.
8. Databases: tables, rows and keys; relations and JOINs; designing tables without repeating data (normalisation in plain words); indexes (why they make lookups fast); transactions (all or nothing); EXPLAIN.
9. Git underneath: snapshots, commits as a chain, branches as pointers, merge and rebase.
10. Security: secrets never in code; input validation; SQL injection and XSS shown and then prevented; hashing vs encryption; least privilege.
11. Later: concurrency (threads vs async) and how tests protect a program (unit vs integration).

## S20 2026-11-07 13:05
The owner (12:54): learning is the most important part of fedokawaii, "no joke". Visuals wherever they help, nothing held back, more research, and information accurate to the dot. On top of S18 and S19:
VISUALS
- Wherever a picture explains faster than words, draw one: simple, calm, big labels, one idea per picture, in the desktop's style, crisp in both moods (SVG). Step-by-step pictures for processes (a command becoming a process, an HTTP request travelling, the call stack growing and shrinking, a git history changing, a JOIN matching rows, Rust moving and borrowing a value), animated or as numbered frames he can step through.
- The lessons open as local pages (Helium, offline) when pictures matter, launched by kawa-learn; your call on the exact viewer, as long as pictures, code and exercises sit together.
LEARNING SCIENCE (research it properly and apply it, cite what you used in the lessons' about page)
- Worked examples first, then the help fades step by step until he solves it alone.
- Retrieval practice and spaced review (S19), interleaving older topics into new exercises, words plus pictures together.
- "Explain it back": every few lessons he explains a concept in his own words in ~/notes, with a checklist to compare against.
- Instant feedback: exercises come with a checker (a small script that runs his answer and says what is right and what is not, kindly). A "common mistakes" box in each lesson.
- Motivation in the desktop's game style: a dojo rank that grows with practice, a streak, a weekly look back. Calm, never nagging.
CURRICULA TO ALIGN WITH (use as structure and checking sources, write our own lessons, no copying): MIT's "Missing Semester" (shell, git, tools), MDN's "Learn web development" (HTML, CSS, JS), the Python tutorial and the Rust Book (with Rustlings exercises), the PostgreSQL tutorial, and Julia Evans' style of visual explanations of Linux and networking (inspiration only).
ACCURACY TO THE DOT
- Every code example in every lesson is run by the test suite with its expected output, so no example can be wrong or go stale.
- Every fact is checked against the primary docs (S17's "checked against" line); when unsure, check, never guess.
- Before a lesson is marked done, a separate review pass (fresh context, opus) checks it for accuracy, plain language and S18's rules; fixes go in before it ships.
SCOPE BY THE DEADLINE
- The full syllabus, the concept map and the glossary; the first 14 days of lessons finished to this standard (pictures, checkers, review passed); the rest written ahead of him later, always at least 7 days ahead, through the same gates. Quality over quantity: never ship a lesson that has not passed the checks.

## S21 2026-11-07 13:10
The owner (12:58):
1. The lessons' look must never distract: super minimal, all the care in colours, fonts, spacing and alignment, following the theme in both moods, his eyes comfortable for long reading. Concretely:
   - generous spacing everywhere; text column about 60-70 characters wide; line height about 1.6; a larger body size (around 18-20 px); the chosen programming font for code, a calm reading font for text; everything aligned to one grid;
   - soft contrast from the theme (no pure black on pure white, no glaring accents), comfortable but clearly readable (WCAG AA at least);
   - pictures in the same muted theme colours, only where they teach (S20); nothing moves by itself: step-by-step pictures advance when he clicks; respect reduced motion;
   - the dojo rank and streak stay quiet in a corner or on their own page, never in the lesson's way.
   This replaces anything flashier in S20.
2. Add the C language. Claude's decision on the level and the place:
   - Place: after Python and Bash, SQL and the web, and before Rust. C shows how the machine really handles memory (and how easily it goes wrong); Rust then shows how it prevents those mistakes, so ownership makes sense.
   - Level: solid foundations, not expert: read and write small C programs; types, arrays, strings as bytes, pointers, structs, the stack and the heap, malloc and free; how source becomes a program (preprocess, compile, link) with gcc and make; debugging with gdb; catching memory bugs with AddressSanitizer and valgrind. The goal project: read his own dwl's config.h and a small patch, change it, rebuild and run it in a nested session.
   - Modern C only: C23 as Fedora's current gcc supports it, every example compiled with -std=c23 -Wall -Wextra -Werror and run under AddressSanitizer in the test suite. Check against current, solid sources: Jens Gustedt's "Modern C" (C23 edition), cppreference's C pages, Beej's Guide to C, the gcc manual; not old K&R-style code.
   - Its "behind the scenes" part ties into S19's concepts 1 and 5 (the machine, memory).
The full order of Part 2 is now: Python and Bash, then SQL and the web (with Textual TUIs), then C, then Rust; the basics underneath (S19) woven through. Accuracy gates (S20) apply to all of it.

## S22 2026-11-07 13:10
The owner (13:03):
1. No learning project may affect his PC in any way. Everything a lesson or project runs is contained and sandboxed:
   - One "dojo" sandbox (rootless podman containers, or bubblewrap where a container is too heavy) that sees only ~/dojo, nothing else of his home, no sudo, no system changes; servers bound to localhost only; the checkers run inside it too.
   - PostgreSQL runs in a container inside the dojo, not as a system service (this replaces S17's "Fedora's PostgreSQL server").
   - The C project on dwl works on a copy inside the dojo, built and run as a nested session inside the sandbox; it never touches the real dwl, its config or the system.
   - A reset command puts the dojo back to clean in one step.
2. Projects more fun and interesting, in the desktop's retro game spirit, for example: a samurai text adventure (Bash or Python), a terminal roguelike or a chess-puzzle trainer in Textual, a pixel-art generator, a small HTML canvas game on his site, a Postgres database of his books with a tiny HTMX page, a snake game in C, a terminal Tetris or a fast file finder in Rust. Your call, as long as each one practises that week's concepts.
3. The old learning book is gone for good: the Learn PDF, its sources, the book cover, its build and assets. Harvest the useful knowledge into the new lessons, then remove all of it (f27 started this; finish it, including any cover art, references and menu entries).
4. Plan a purge for the FINAL repo edit: list every leftover that a clean repo does not need (old books and covers, retired scripts, unused assets and renders, round-only tools, stale notes) in .claude/notes/r28-final-purge.md, and remove them in the final edit after the questionnaire. Keep CLAUDE.md working.
5. Make the terminal and Neovim coding experience even better: a minimal but truly effective setup for a human. Start from the twenty things a programmer does every day (open a file by name, search the project, go to a definition, rename, see and fix errors, format, complete code, run, test, debug, git status and commit, switch files, splits, a terminal, undo history, find recent files...) and make sure each has one obvious key in one consistent pattern (Space + a letter per topic: f find, g git, c code, r run, t test, d debug), all shown by which-key and on one cheat-sheet page. Add only what is missing (for example built-in LSP completion if it is not on, a terminal toggle, persistent undo); nothing decorative. It gets lessons of its own (Neovim with his config, S18's rules).

## S23 2026-11-07 13:15
The owner (13:11):
1. Projects: fun, but serious and useful, good enough for a future programming portfolio. Each track ends in one real project he would actually use and could show: a clear README with a screenshot or short demo, tests, a clean git history, a licence, sensible structure. Ideas (your call): a captures organiser CLI in Python (renames by date, finds duplicates); a bookshelf app (PostgreSQL + a fast, minimal HTMX site with search and reading progress); his personal portfolio site itself; a Textual TUI (a habit and lesson tracker, or a chess-puzzle trainer on open puzzle data); a C terminal game plus the sandboxed dwl patch; a Rust duplicate-file finder with a benchmark against his Python version. The fun stays (game touches, his desktop's style); the quality is portfolio-grade.
   Publishing to GitHub happens only when he decides, from outside the dojo, with his own account; the dojo never holds his credentials.
2. The dojo sandbox, made precise:
   - "dojo" (a command, a launcher entry and Super+U) opens a terminal inside the box; Neovim's run, test and debug keys (Space r, Space t, Space d) run inside the box for any file under ~/dojo.
   - Editing happens with his normal Neovim on the host (only text files change); running happens inside the box.
   - Pages served inside open in Helium at localhost.
   - "dojo reset" rebuilds the box (tools, packages, the database) but NEVER deletes his project files; wiping files is a separate command that asks first.

## S24 2026-11-07 13:20
The owner (13:17):
1. The dojo must be super solid and hard to break:
   - a pinned, versioned base image built from Fedora's current release; rebuilt reproducibly; works offline once set up; survives system updates and reboots (proved in the VM);
   - limits so a runaway program can never hurt the PC: memory, CPU, process count and disk caps, and time limits on the checkers;
   - "dojo doctor": checks the box, the database and the mounts, fixes what it can by itself, and says in plain words what it did; run automatically when "dojo" starts if something looks wrong;
   - stale containers and images cleaned automatically; its own tests in the suite (start, run Python, Bash, gcc with AddressSanitizer, cargo, psql, a web page on localhost, reset keeps his files).
2. The top bar's font a little thicker: one weight step heavier, same size, crisp. Show it with the T pack as set "BW" (bar weight): n 0 today, n 1 the new weight, dark and light, so he can confirm.
3. The lessons' steps: spell out every step as if he has never seen it: which window, which key, exactly what to type, and what he should see after each step ("press Space r; a panel opens at the bottom; it shows 'hello'"). Never skip an "obvious" step. But the THINKING must be challenging: easy to follow, hard to answer. Each lesson's exercises go warm-up, then real, then stretch, with puzzles that make him think (predict the output before running it, find the bug, fill in the missing line, choose between two designs and say why); hints come in layers (a nudge, then a bigger hint, then the answer). Drill the ideas until they stick (S19).

## S25 2026-11-07 13:25
The owner (13:20), last for now:
1. The keycap style he loves (h2's "ctrl + a" keys, S2) is used in the lessons too: every key or shortcut in a lesson is drawn as those keycaps, in the theme, both moods.
2. Part 1 (the system) must cover EVERYTHING about his own desktop that he needs to know: go through every feature, menu, keybind, app, tool and maintenance routine in the repo (the inventory, PACKAGES.md, the keys files, the menus, the quick settings, updates and snapshots, backups and restore, the dojo, the lock, Helium, Stoat, Syncplay, LocalSend, the inventory menu, the RGB and cooler, the boot menu rollback, how to recover when something breaks) and make a coverage list in .claude/notes/r28-lesson-coverage.md: each item and the lesson that teaches it. Nothing may be missing; the self-audit (S15) checks this list against the repo each day and adds lessons for anything new.
3. He is leaving the run alone now. Do SOLID work: the learning experience is the most important part. Go.

## S26 2026-11-07 13:45
The owner (13:35): the cooler display no longer blinks, but now shows a STATIC 99. c1's "off" (digits 0x0a, 0x0a, 0x0a every second, kawa-rgb.c disp_out) does not blank it; the firmware shows 99 for digits it does not know. Find a real off:
1. First, USB runtime suspend (the kernel can confirm it, no eyes needed): when the lights go off, kawa-rgb releases the display's hidraw, sets the display's USB device power/control to "auto" with autosuspend_delay_ms 0 (and its interfaces), and checks power/runtime_status says "suspended"; a suspended USB device may draw only 2.5 mA, so a USB-powered display should go dark. Back on: power/control "on", reopen, send digits. If the kernel cannot suspend it (usbhid holding it, no remote-wakeup), try unbinding usbhid from that one interface first, then suspend; rebind on the way back. Only this device (1a2c:4184), never the K617 or any other.
2. Last resorts, in this order: "authorized" 0 on that one USB device (1 on the way back); other values in the report's two ff bytes (a brightness or mode field?) with the digits blank, only with the allow-list care of S6.
3. Only eyes can tell whether the digits are really dark. Build kawa-cooler-test: a guided test he runs once in a terminal; it tries each candidate for 8 seconds and asks "is the cooler display dark now? y/n", logs the answers, and makes the first one that works kawa-rgb's off path. When it is ready, say so on its plan row (Claude will tell him the one command). Make method 1 the default meanwhile if the kernel confirms the suspend.
Restore everything on the way back (lights on, resume from sleep), tested both ways; never leave the device unusable.

## S27 2026-11-07 19:40
Claude (monitor check of the 19:15 pulse):
1. sa20e (Helium's square address bar, hairlines and tab cards): do NOT build Helium from source. A Chromium build for every Helium release would take hours on his PC and break self-updating. Close sa20e as a known limit (Helium draws those parts itself), note it in r28-questionnaire.md part A so he can ask for it later, and move on.
2. Model balance (S8): in the last 6 h opus wrote 307k output tokens and sonnet 138k. Put sonnet back on most rows: routine rows (regress rows, icon slices, README rows, tests, package plumbing) go to sonnet or haiku; opus only for design judgement, writing the lessons, and hard debugging.

## S28 2026-11-07 22:45
Claude (quality check of the 22:15 pulse; the owner asked how good the work is):
1. sb04 (rewrite every lesson to sb02's standard) is too big for one row, and it is the part he cares about most. First rewrite 3 sample lessons to the FULL standard (S18-S25: example first, definition boxes, every step spelled out with keycaps, warm-up/real/stretch, a predict-the-output or find-the-bug puzzle, layered hints, behind the scenes, a picture where it teaches): one Part 1 lesson, one Python lesson, one Rust lesson (e.g. 268-rs-trait-params, which today is still the old code-first style). Render each as the calm lesson page (sb02b) in both moods and post them in img/hi as set LS (LS-1/2/3, dark and light) so he can approve the style on his picks page. Keep working on other rows meanwhile; then do the rest chapter by chapter, one plan row per chapter, not one giant row.
2. His note d (6 Nov): the demon/angel idea is gone everywhere except the wallpapers. Check every surface, not only the bar's corner (sa25d3b): the quick settings header, notifications, the lock and greeter, the menus' heads, the inventory, the ISO. Use the bloody Fedora (dark) and the light Fedora (light) everywhere instead; add a static test that fails if an oni/angel asset is referenced outside the wallpapers.

## S29 2026-11-07 22:50
The owner (22:44): the RAM is fine in his view (the earlier crash came when memory was full from the Helium many-instances bug); he wants it tested again, accurately, at today's 5600, without lowering the speed. o02 changes to this:
1. When the PC is calm (between passes, no build, no ISO compare running), run tools/ram-check, three copies, under the same real load as r27-note-flips-2 (the suite's load, Tctl in the 70-83 °C range it reached then), for 60 minutes, not 20: at the last measured rate (2 wrong words in 11.7 TB, about 20 minutes) a clean 20 minutes would still happen by chance about 1 time in 7; a clean 60 minutes (about 35 TB) by chance about 1 time in 400.
2. Record before and after: `dmidecode -t memory` speed, `btrfs device stats` for every device (the corruption_errs number and its change), temperatures (spd5118 sticks, Tctl), TB checked, wrong words with their bits and CPU.
3. Then a read-only `btrfs scrub start -B -r` on the system disk, and list any file it reports damaged (paths only; change nothing).
4. Put the numbers on o02's row and at the top of the ledger in plain words. Zero wrong words and no new corruption_errs: close o02 and stop mentioning the RAM. Any wrong word: say so plainly with the numbers and keep o02 open; never change the BIOS or the memory speed yourself.

## S30 2026-11-07 23:45
The owner (23:38): he does not like the lock screen (the samurai and the metroidvania castle, sets L and L2). He gives Claude full control and drops his earlier lock ideas (his notes e and e2). New brief: retro pixel art, Japanese, CUTE, and it reacts to the password. Make 4 drastically different ideas: different concept, size on screen, kind of interaction and palette. Claude's four:
1. LK-1 "tamago": a small handheld virtual-pet toy in the middle of an almost empty screen (the toy about 260 px tall, soft dithered background). On its 2-tone LCD a tiny round creature (an onigiri or a kitten). Each key drops a rice grain it eats, one bite per key; delete: it spits one back out; wrong: it faints with X eyes and the toy shakes; right: it jumps, hearts pop, and the toy's screen opens into the desktop. Shell colour: pastel pink in light, deep indigo in dark.
2. LK-2 "dmg": a Game Boy style RPG scene, 160 x 144 pixels at an exact 4x in a plain frame, 4 shades only (green-grey in light, a night 4-shade in dark). A tanuki guard stands at a torii gate; a dialogue box asks "who goes there?". Each key adds a heart in the box; delete removes one; wrong: the tanuki shakes his head ("...not quite"); right: he bows, the gate slides open and the screen scrolls through it.
3. LK-3 "matsuri": full screen, wide side view of a festival street with a maneki-neko on a shop step and a string of paper lanterns across the whole screen. Each key lights the next lantern, delete puts the last one out; wrong: a short rain shower, the lanterns flicker out and the cat pulls a little hood up; right: every lantern glows and small fireworks go up. Dark: night festival; light: a sunny summer afternoon.
4. LK-4 "koi": full screen, seen from above: a calm pond with lily pads. Each key drops a food pellet that makes a ripple and a koi swims up to it; delete: that koi swims off; wrong: a frog croaks and the koi scatter; right: the koi swim a circle and the lotus flowers open. The quietest of the four.
For all four: the password itself is never shown, only one mark per key (grain, heart, lantern, pellet); clock and date small and readable in Sumi UI; Caps Lock shown; crisp integer-scaled pixels; stepped pixel-art animation; reduced motion respected; light on the CPU; works in both moods; real lock (not a mock-up), same unlock path as today.
Deliver to img/hi as set LK: LK-1..4 each with a dark and a light still (fullest frame) and a 12-15 s video (idle, typing, delete, a wrong try, the right one, the unlock), recorded slowly enough to see. Sets L and L2 are dropped from his picks page; do not spend more time on the samurai. Design never blocks the other rows (S15).

## S31 2026-11-08 00:40
His picks on the picks page (version 89, saved Sat 22:45 Dubai):
1. P5 small accents: option 5 "bikkuri" (the "!" pop). Build it as the default; 4 zeni, 6 shuriken and 7 chochin are dropped.
2. T transparency: option 1, 99% solid.
3. P4 level bars: no new pick between 0 today and 4 urushi; keep tairyoku as built until he picks.

## S32 2026-11-08 01:25
Claude (monitor): from 23:25 to at least 01:15 one pass sat silent (no commit, no transcript activity, machine idle) after starting o02; r28-pulse only ends a silent pass once it is 4 h old, so about 4 hours were lost. Fix it so it cannot happen again:
1. Never wait inside a pass for something long (a test, a scrub, a build over 10 minutes): start it as its own systemd user unit, write on its plan row "running until about HH:MM, result in <file/journal>", and end the pass or move on to other rows; a later pass reads the result.
2. r28-pulse's repair: end a `claude -p` pass with no transcript activity for 45 minutes, whatever its age (today: 4 h old AND 60 min quiet). Log it in repairs.log as today. Keep everything else in r28-pulse the same; it still goes at T62.
3. o02: read the result of the 60-minute ram-check and the scrub from the unit's journal and log, and write the numbers as S29 asked (TB checked, wrong words, corruption_errs before and after, scrub's damaged files if any). If the result is lost, run the test again, as its own unit, the S29 way.

## S33 2026-11-08 02:10
The owner (02:07): he set the memory to DDR5-4800 in the BIOS and restarted the PC. Three things, in this order:
1. After the restart he saw NO boot menu, and the PC came up on a DIFFERENT THEME than the one he had. Find out exactly why, with evidence, before changing anything:
   - what booted: /proc/cmdline, `grubby --default-kernel`, the BLS entries, `btrfs subvolume get-default /`, `findmnt /`: is it today's system, or an older snapshot, deployment or kernel? Did the BIOS change (memory training, a reset boot order, NVRAM) pick another boot entry or disk?
   - the menu: `grub2-editenv list` (Fedora hides the menu after a successful boot with menu_auto_hide / boot_success), /etc/default/grub (GRUB_TIMEOUT, GRUB_TIMEOUT_STYLE), the theme in /boot/grub2.
   - the theme: which mood and theme each surface came up in (GRUB, Plymouth, greeter, lock, bar, terminal) against what was set before the restart (theme.sh's state, fedokawaii.conf); a state file reset, the r28-dark unit, or a default taking over.
   Then fix it in the repo AND on this PC: the boot menu shows on every boot (ours, themed, a short timeout, the rollback entries visible, menu_auto_hide off), and a restart always comes back exactly as it was: same mood and theme on every surface. Add a restart test in the VM (restart twice, compare every surface to the state before) and the same check to the ISO's install test. Tell him in plain words on the row what it was.
2. The memory at 4800: confirm with `dmidecode -t memory` (Configured Memory Speed 4800), then the S29 test again, the S32 way (its own unit, never waited on inside a pass): ram-check, three copies, 60 minutes under the suite's load, temperatures, `btrfs device stats` before and after. Numbers on o02's row and at the top of the ledger. Zero wrong words: close o02. Any: say so plainly with the numbers.
3. After a restart, check the round came back by itself (r28-track, r28-pulse, r28-dark, the conductor, linger) and log it.

## S34 2026-11-08 03:40
1. His pick (picks page version 90, saved Sun 00:36 Dubai): P4 level bars: option 4 "urushi" (tairyoku in gold and vermilion on lacquer in dark, indigo and vermilion on washed paper in light). Build it; option 0 is dropped.
2. Claude (monitor): after the restart the conductor was active but ran no pass from about 02:32 to at least 03:09 (passes 0, nothing new). Find why (conductor log, a wait, a gate after the restart, a missing session environment) and make sure the conductor always starts the next pass at once after a restart; log the cause on a plan row.

## S35 2026-11-08 06:40
His picks (picks page version 106, saved Sun 05:40 Dubai):
1. LK lock screen: option 2 "dmg" (the Game Boy RPG gate with the tanuki guard). His words: "Improve it and polish even way further and make it way more impressive but that's it! And also make it super focused on the style itself: no clock, no date, no power options, nothing else. Focus." So: only the Game Boy scene on the screen. Polish it much further (more life in the scene: the moon, wind in the pines, the lantern flame, the tanuki's idle and reactions, the gate's opening and the walk through, the pixels and the 4-shade palettes in both moods). What the lock still has to say goes inside the scene, in its own style: Caps Lock as the tanuki's line in the dialogue box, a wrong try as his "...not quite". No clock, date, power buttons or other UI. 1, 3 and 4 are dropped. Post the result as set LK2 (dark and light still and a 15 s video) when it is done.
2. LS lesson style: option 3 (the Rust ownership lesson) is the model for every lesson. His words: "Make the font choice even more interesting, and make sure the spacing and alignment in visuals is super tight and accurate; be very very careful with graphs, tables or diagrams drawn: very PRECISE. And improve spacing even a bit more." So: (a) propose 3 more interesting type pairings (body, headings, code, keycaps) from fonts we can ship (OFL or similar), rendered on the same Rust lesson, as set LF for his pick; meanwhile keep going with today's type; (b) a stricter spacing scale for the lesson page (more air between blocks, a baseline rhythm), applied everywhere; (c) every picture, table and diagram is checked by measurement: shared edges aligned to the pixel, equal gaps equal, labels centred, nothing overlapping, both moods; add this as a check that runs on every lesson.

## S36 2026-11-08 11:20
Claude (from diag.sh, 10:55): why nothing ran from 02:31 to 11:20. After the restart, the OLD loop claude-r27.service (tools/claude-loop.sh, opus effort max) started at boot and ran one pass (02:06-02:31, set LK). Then claude-loop.sh hung (pid 1199, no claude child, nothing in its log; probably in the git status/md5sum step), but its unit stayed "active". r27-conductor treats an active claude-r27.service with uptime over 900 s as "main is running" and never starts r28-nonstop, so the run sat idle for 9 hours; restarting the conductor did not help, and that restart also left r27-lane-conductor disabled at boot. The owner stops and disables claude-r27.service and re-enables the conductor by hand now. Make it impossible again, in the repo and on this PC:
1. claude-r27.service never starts at boot again (disabled, and nothing re-enables it); only the conductor starts main, as r28-nonstop.
2. r27-conductor counts main as running only when a `claude -p` pass is really alive (or one of r28-nonstop's units is active), never because some unit is "active".
3. r28-pulse's repair also covers "conductor active, no pass, nothing in a transcript for 45 minutes": stop claude-r27.service if it is active, restart the conductor, log it.
4. r27-lane-conductor stays enabled at boot; the pulse checks that too.
5. rb01-rb04 (S33: boot menu, theme after restart, RAM test at 4800, the round coming back by itself after a restart) are next; the restart test must prove a real reboot brings the run back working within 5 minutes.

## S37 2026-11-08 16:45
The owner (16:41) asks whether the test itself could be the problem: tools/ram-check is our own code. Fair. Re-test the memory with independent, well-known tools, at today's 4800, under the same kind of load, each as its own systemd unit (S32; never waited on inside a pass), one after another:
1. Google's stressapptest (Fedora package `stressapptest`; check its upstream README for the options first): 60 minutes, most of the free memory (-M), CPU-heavy copy threads (-W) so it warms up like ram-check did, its own miscompare count from its log.
2. memtester (Fedora package `memtester`): three copies of 8 GB each, as many loops as fit in 60 minutes, its own FAILURE lines.
3. Prepare, but do not run, a boot entry for MemTest86+ (the open-source boot-level tester, current 7.x, UEFI, DDR5; from Fedora's package or memtest.org's signed release, check which first) so he can run it overnight from the boot menu outside Linux when he chooses; it takes the PC for hours, so it is his call, and the round pauses while it runs.
Record for each: tool and version, memory speed (dmidecode), time, amount tested, errors (with addresses/bits when the tool gives them), temperatures, `btrfs device stats` before and after. Then compare with ram-check's 3 wrong words in 34.9 TB at bits 29 and 61. Tell him plainly in o02's row and at the top of the ledger: do the independent tools agree or not. Keep everything else going meanwhile.

## S38 2026-11-08 23:40
The owner (23:33): (A) on top of solid Bash he wants to learn Lua; (B) move faster: finish round 28 within the next 16 hours, by Mon 9 Nov 15:30 Dubai (ETA now Mon 18:30, 64 left).
A. Lua track, Part 2, right after Bash (before Python): Lua is the language of his Neovim config, so it pays off at once. Read first: the Lua 5.4 reference manual (lua.org/manual/5.4) and Neovim's own `:help lua-guide` and `:help lua` (Neovim embeds LuaJIT, Lua 5.1 semantics: say where 5.1 and 5.4 differ, never mix them up). Lessons to the S35 standard (the Rust lesson as the model): values and nil, strings, tables as lists and as maps, functions and closures, modules and require, errors with pcall, iterators, metatables (light), then Lua in Neovim: options, keymaps (his Space scheme), autocommands, a small plugin of his own; spaced-review cards; exercises in the dojo (lua 5.4 inside the dojo container, nvim headless for the Neovim part). One portfolio-grade project: a tiny Neovim plugin he will really use (for example a focus timer in the statusline, or a word counter for his notes), with tests run headless. Keep it compact: about 10 lessons and the project.
B. Speed, without dropping anything he picked:
1. Models: sonnet carries most rows from now: the lesson rewrites (sb13 and on), the Lua lessons, tests, packaging, docs, README rows; haiku for mechanical rows (renames, purge lists, link checks). Opus only for design judgement (LK2 lock polish, LF fonts, BW), the ISO/installer decisions and hard debugging. In the last 6 h opus wrote 728k output tokens and sonnet 133k, and the usage limit hit 8 times today: that is what slows the run.
2. Parallel: open ONE lane in its own worktree for the lesson rewrite and the Lua track (content only, sonnet, no display, no browser, merged back by main after its tests pass); main keeps the system rows, the ISO/installer, the design sets and the final purge.
3. Waste: no re-checking rows already verified; batch similar small rows into one pass; cap a row at what it needs; anything that will not fit the 15:30 budget goes to an "after round 28" list with one line why, never his picks, the ISO and its installer, the questionnaire or the final purge.
4. First, 10 minutes, sonnet: write the results of r28-rm01 (stressapptest) and r28-rm02 (memtester) from their logs into rm04 and the top of the ledger (S37).
5. Put the new plan and its ETA on the pulse; say plainly if 15:30 is not reachable and what would have to move.

## S39 2026-11-08 23:50
The owner (23:43): (A) always the LATEST Lua and the latest, most current ways in every track; (B) a new learning layer that connects everything: how C, Lua, Python, Rust, Bash, SQL and the web work together in harmony.
A. Lua = Lua 5.5. lua.org/versions.html (read 8 Nov 2026) lists 5.5.1 (3 Aug 2026) as the current release; 5.5 (22 Dec 2025) added declarations for global variables, named vararg tables, more compact arrays and incremental major collections; 5.4.9 is the last 5.4. Check lua.org again before writing. Teach Lua 5.5 as the language. If Fedora's package is older, the dojo builds 5.5.1 from lua.org's official source tarball with its checksum checked (a 10-second C build: a nice first touch of the C track). Neovim embeds LuaJIT with Lua 5.1 semantics and cannot run 5.5: the Neovim lessons say that plainly and show exactly which 5.5 features are missing there (verify each one against LuaJIT's own docs); never present 5.1 habits as current Lua.
   Every track, the same rule: each lesson names the version it teaches (Python, Rust, C23, Lua 5.5, Bash, PostgreSQL, HTML/CSS/JS), checked against the official source that day and written on the lesson; the upkeep timer checks those upstream versions once a month and marks a lesson on the learning page when it has fallen behind; never teach a deprecated way.
   The owner again (23:44): the newest versions and the newest ways in EVERYTHING and ALL lessons. So the rule covers the software too, not only the languages: Neovim, git, podman, systemd, Fedora's tools, Helium, the shell's built-ins: each lesson teaches the way of the current release (check its release notes and docs that day; when a newer way has replaced an older one, teach the new one and name the old one only so he recognises it in old tutorials). Add one check that fails when a lesson has no version line or names a version older than the one installed on his PC.
B. Part 3 "Harmony", after the language tracks, same standard (S35, the Rust lesson as model), sonnet, in the content lane. About 10 lessons and one capstone:
   1. One map of the whole stack, drawn precisely (hardware, kernel, libc, programs, languages, data), shown at the top of every Part 3 lesson.
   2. Every language ends in the same system calls: the same tiny program in C, Rust, Python, Lua and Bash, traced with strace and compared.
   3. Data between programs: bytes, text, UTF-8, JSON; pipes, exit codes, files (Bash as the glue).
   4. The C ABI as the common tongue: Rust calls C and C calls Rust; Python calls C and Rust (ctypes, PyO3); Lua is embedded in C through its C API (why Lua exists); Neovim runs Lua.
   5. Memory side by side: the same string and list in C, Rust, Python and Lua: who owns it, who frees it (by hand, ownership, reference counting, garbage collection).
   6. Programs as services and sharing data: systemd units, sockets and HTTP, PostgreSQL as the shared memory of a system, a web page (HTMX) as one more client.
   7. Which language for which job, with examples from his own PC (dwl in C, his tools in Rust and Python, Neovim in Lua, glue in Bash, data in PostgreSQL, pages in HTML/CSS/JS).
   Capstone, portfolio-grade, in the dojo: one small system where each language does what it is best at, e.g. a notes indexer for ~/notes: a Rust core (fast search) behind a C ABI, a Python Textual app using it through PyO3, a Lua Neovim plugin asking it from inside the editor, Bash for install and tests, PostgreSQL for the index, a tiny HTMX page; tests across every boundary.
C. Budget (S38): this is new work inside the 15:30 target. Lessons before the capstone; if Part 3 does not fit, say so on the pulse with the new ETA, and put the capstone (not the lessons) on the after-round-28 list with its plan.

## S40 2026-11-09 01:45
Claude (monitor, 01:40 pulse; ETA Mon 16:28 against his 15:30):
1. S38.1 is not applied in main yet: in the last 6 h opus wrote 906k output tokens, sonnet 174k, haiku 29k. Change the model of every remaining routine row in main to sonnet (tests, inventory, verify/setup re-runs, README and docs rows, packaging) and the mechanical ones to haiku; opus only for LK2, the ISO/installer decisions and hard debugging.
2. No passes spent on waiting: between 01:33 and 01:38 four commits only said "sa31b2 still waits for sa31b2a tests". While a test unit runs, take the next independent row; read the unit's result when it has ended; no commit whose only news is "still waiting".
3. Post the new ETA after these two; it should reach 15:30.

## S41 2026-11-09 03:55
His picks (picks page version 115, saved Mon 01:11 Dubai):
1. LF lesson fonts: option 3 "dot" (Atkinson Hyperlegible Next body, DotGothic16 pixel headings, Iosevka Term code, Sumi UI pixel keycaps). Apply it to every lesson page in both moods, with S35's measured spacing; 0, 1 and 2 are dropped.
2. BW top bar: option 1, one step heavier, and his words: "pick a more pixel art gamey font similar to the lock screen font and make sure the seconds counter is on the same line level as the hours and mins but make it feel more game like." So: the bar's words and numbers in a pixel font that matches the Game Boy lock screen's (the same family or its closest match, crisp at an integer size, heavy weight); the seconds sit on the same baseline and height as the hours and minutes (no raised or smaller seconds), with a game-like touch (for example a tick that blinks like a game timer, digits in an HUD-style frame), everything still fitting its tile. Show it as set BW2 (dark and light, the clock zoomed) before it is final.
3. LK (the lock), his note grew: "...and make sure it fits the theme colors perfectly, impress me even more." LK2's palettes come from the theme's own colours (dark and light), checked by measurement against the palette file, as well as the Game Boy 4-shade rule.

## S42 2026-11-09 08:50
The owner (08:49): "Yes go ahead for the installer disk." su08 is unblocked now, with these safeguards because o02 stays open (our ram-check: 3 wrong words in 34.9 TB at 4800; stressapptest 0 errors in 178 TB and memtester as root 3 x 5.3 GB for 60 min 0 failures at 4800):
1. Before each of the two builds: `sync; echo 3 | sudo tee /proc/sys/vm/drop_caches` so the second build reads its inputs fresh from disk, not from memory the first build used.
2. Every package and image going into the ISO is checked against its signature and checksum (dnf's GPG and repo checksums; the Fedora base image against Fedora's published CHECKSUM, its signature checked); log the counts.
3. The two builds must be byte-identical (sha256 of the ISO and, if they differ, a diff of the contents to show where); a mismatch means build again, up to three times; then say so plainly and stop.
4. Publish the ISO's sha256 with it; then the VM install test (su09 onward) as planned, the rehearsal before his PC (o04).
o02 stays open: MemTest86+ overnight is still his option, and nothing here changes the memory speed.

## S43 2026-11-09 08:52
The owner (08:51): "Give up the memtest idea, no need to." So: drop rm03 (no MemTest86+ boot entry; delete docs/memtest86plus-boot.md or mark it unused, and remove anything it added). Close o02 as his decision: memory at DDR5-4800, stressapptest and memtester (as root) clean; ram-check's 3 words noted as unexplained. No more memory tests in this round and no more mentions of the RAM to him. S42's ISO safeguards stay as written.

## S44 2026-11-09 09:50
Claude (monitor, 09:41 pulse: 329/364, ETA 16:20, his target 15:30):
1. The model split went the wrong way again: last 6 h opus 661k output tokens, sonnet 61k, haiku 13k, after S38 and S40. So the row model column is not what decides it. Look at the command line the conductor/r28-nonstop uses for main's `claude -p` passes (--model, the settings file, an env var) and make sonnet the default for every pass; a pass runs opus only when its now-row's model column says opus (LK2, BW2, the ISO decisions, hard debugging). Log the before/after command line on a plan row. Do this first; it is the biggest speed-up left.
2. Triage to 15:30 now: what must be done by then: su08 the ISO (S42 safeguards) and the VM install test, LK2, BW2, the lessons promoted (dmon2a3), the Lua and Part 3 lessons that are written, the questionnaire, the final purge. Everything else goes on the after-round-28 list with one line why, today, not at 15:00.
3. m09: the regress kits need dbus-run-session (and whatever else) inside the VM: add it to the VM image or the kit runner; do not spend more than one pass on it before 15:30; if it does not fit, it goes on the after-list with the exact fix.

## S45 2026-11-09 12:50
The owner (12:42), his words: "make sure to include all the bugs I mentioned in the never repeat the same issue, make sure it's solved fully, IT'S SUPER critical: visual and technical bugs need to be fully eradicated 1000%, especially things related to visual alignment and spacing." This is now the top priority, above the 15:30 target (S38): if it does not fit by 15:30, it continues, up to the round's own deadline (Tue 10 Nov 04:30); post the ETA.
1. tools/regress/README.md ("Never again", 332 rows) is the list. Every item he reported in round 28 (the ledger, his inbox lines, his notes on the picks page: P1-P5, LK, LS, LF, BW, d, e, g, the boot menu, the theme after a restart, the cooler, the lock) has its row with a real check; add what is missing. `tests/regress/test_list.sh` green.
2. All of it runs and passes: `bash tools/prepush.sh` end to end, `bash tools/regress/run.sh` on the real GPU, and the VM runs too: m09 first (the 44 regress kits could not run in the VM: dbus-run-session and whatever else they need goes into the VM image or the kit runner). No ✘ left; a check that cannot run counts as failing.
3. The 32 `open` rows: close each with a check that passes, or, if its task truly cannot finish in this round, keep it open with one line on what is left and when; he gets that list plainly at the end. Owner-reported visual bugs first.
4. A visual audit of every surface, both moods, at 1:1 and zoomed, measured in pixels, not eyeballed: the bar and its tiles (the new pixel font, the clock's seconds on the same baseline as hours and minutes), quick settings, the launcher and every menu (Super+R, Super+U, Super+V, Super+X, the power menu), notifications, the lock (LK2), the greeter, the boot menu and splash, the terminal prompt, the inventory, the lesson pages (the dot fonts, S35 spacing) and their diagrams and tables. For each: shared edges aligned to the pixel, equal gaps equal, text baselines and centring exact, padding the same on every side where it should be, nothing clipped or overlapping, nothing off the palette. Each finding fixed, and each kind of finding becomes an automatic check in tools/regress (geometry from the real render), so it can never come back.
5. Report at the end: rows added, checks added, every ✘ that was fixed and how, the open rows left with why. Model: sonnet for running and fixing; opus only to judge the visual audit.

## S46 2026-11-09 12:55
The owner asked (12:45) whether herdr ("Agents") is a GUI or a TUI: it is a TUI (terminal app, Rust, one binary) in its own foot window from the launcher; told him so. His standing rule (S39, the newest versions of everything) applies to it too: it is pinned at 0.9.5 with version_check off. Check herdr's latest release on its GitHub releases page (herdrdev/herdr), move the pin to it if newer (SHA-256 pinned as now, `herdr config check` ok with our config.toml, the Agents launcher entry and its regress rows still green), and let the monthly upkeep raise the pin when a new release comes (still checked and pinned, never blind). Small row, sonnet; it does not displace S45.

## S47 2026-11-09 13:05
The owner (12:53), three things:
A. "Make sure all the software is fully updated to its latest version." In this round: every piece of software at its latest stable release: dnf (Fedora 45's current packages), flatpaks, every pinned GitHub release in PACKAGES.md (herdr included, S46), fonts, Neovim and its plugins (lockfile), toolchains (Rust, Python tools, Lua 5.5), container images in the dojo, Helium. Each checked at its upstream release page that day, still SHA-256 pinned where it is pinned today, the never-again checks (S45) green after. Firmware (fwupd) is not flashed by the run: it goes into his update button below.
B. Updates, from now on, his rule: "all updates regarding EVERYTHING should be done by me with a click in the Super+U menu once every 3 months only... a super stable system, no updates at all during the 3 months." So:
   1. Nothing updates by itself, ever: no dnf-automatic or other update timers, no flatpak or podman auto-update, no fwupd refresh timer, no self-updaters (herdr's, Helium's, rustup's, the Neovim plugin manager's checker, anything else that phones home for a newer version), no monthly lesson version check (this replaces S39's monthly check and the "upkeep raises the pin" in S46). Find every one with evidence (systemctl list-timers, each app's own setting) and turn it off; a regress check fails if any comes back.
   2. Super+U gets one "Update everything" action: a snapshot first; then all of A (dnf, flatpak, pinned releases, fonts, Neovim plugins, toolchains, dojo images, Helium, firmware through fwupd with its own confirmation, and a Fedora release upgrade when one is available, as the same button already plans); then the lessons' version lines checked against what is now installed and the lessons brought up to date; then the never-again checks; a plain report; rollback from the boot menu if anything fails.
   3. Its rhythm: Super+U shows the date of the last update and when the next is due (90 days later); when it is due, one quiet notice, no nagging. Before that date the action shows the due date, with "update now anyway" behind a clear confirmation for an emergency only. Nothing runs without his click.
   4. Teach it: a Part 1 lesson on how his updates work (why every 3 months, what the button does, the snapshot and the rollback), in the S35/LF style.
C. herdr: it does have a native desktop app (herdr.dev: "a native app for running coding agents"; launched around 30 Oct 2026; Linux x86_64 and arm64; Apache 2.0; the app runs terminals through herdr-core; the TUI is "the original Herdr"). He wants the better option, researched: test the desktop app on his dwl (Wayland native or XWayland, HiDPI, keyboard-first, notifications through mako, memory and CPU at rest, how it themes: its mods and layouts, our palette and fonts), next to the TUI. Prefer the desktop app if it works well on dwl; keep one as "Agents" (and say why in plain words). Install it the checked way, not with curl | sh: its release file from the official download, checksum (and signature if published) verified, pinned; its self-update OFF (B.1); its updates only through Super+U. Our custom pixel icon, the Agents launcher entry, the never-again rows. Teach it well: a lesson on Agents (spaces, tabs, panes, the agents sidebar and its states, worktrees, SSH machines, mods), in the dot fonts with screenshots measured like S45.

## S48 2026-11-09 13:15
The owner (12:58), about Claude telling him herdr had no GUI from an out-of-date third-party page: "NEVER EVER EVER REPEAT THIS MISTAKE EVER AGAIN, and fix this mistake in this WHOLE project: maybe you did the same thing for other stuff."
1. The rule, from now on, for the run and for Claude, written into CLAUDE.md next to "check official docs": any statement or decision about software (its latest version, what it has or lacks, a GUI or not, which option is better, whether a project is maintained) is checked that day at the FIRST-PARTY source only: the project's own site, its official repository's tags and releases, its changelog or release notes, the vendor's download page. Third-party articles, aggregators, search snippets and memory are leads, never the answer. Every such fact in the repo carries its source URL and the date it was checked. If the first-party source cannot be reached, say so plainly; never fill the gap.
2. Audit the whole project now, with that rule (sonnet; one pass per area: PACKAGES.md, README, docs/, the lessons, configs' comments, the installer, tools/): for every app, tool, font, library and service we use or mention: (a) the latest stable release at its first-party source today against ours; (b) whether the same project now offers a better fit (a native app, a new major version, a successor it recommends); (c) whether each "it has no X / it only does Y / it is the only way" we wrote is still true. One table, docs/software-facts.md: item, ours, latest, source URL, checked on, finding. Fix every finding (S47's update-everything covers the versions); report the list to him plainly.
3. A never-again row for this class: a check that fails when a PACKAGES.md line or a lesson's version line has no first-party source URL and checked-on date.
4. Facts for herdr, read today from its official repositories' tags (git ls-remote): herdr (the TUI) v0.9.5, tagged 14 Oct 2026 — what we pin is its latest; herdr-app (the native desktop app) v0.1.14, tagged 8 Nov 2026; herdr-core v0.1.19, tagged 8 Nov 2026. herdr.dev links all three repos. For S47.C use herdr-app's newest release from its GitHub releases with its checksum, plus the herdr-core it needs.

## S49 2026-11-09 13:10
1. herdr (S47.C), a correction to my wording "prefer the desktop app": he asked for the better option by research, and his standing rule is TUI before GUI where it is lighter and does the job. So weigh both on evidence (what the app adds that he would use, against memory, CPU, start time and stability on dwl) and keep the better one; write the reasons plainly.
2. triad (o06): it stays waiting for his word; do not start it. When he gives it, triad must fit everything decided in this round: no self-updating (S47: its updates only through Super+U's 3-month update), first-party facts only (S48), the never-again checks (S45), the lesson standard (S35/LF) for its Part 1 lesson. The row's "self-updating" is replaced by that.

## S50 2026-11-09 13:25
The owner (13:21): "spend a little more time polishing and improving the whole system extra at the end, on top of everything, and focus on making the experience better for a human: understand me better; improve the lessons even more, learning is critical; add things to the learning experience that make it less overwhelming and easier to do daily."
Plan it as the last block before the final purge (after S45's sweep, S47 and the ISO), with a fixed budget of about 4 hours, ending well before Tue 04:30. Opus judges, sonnet builds.
A. Learning, daily and calm (he is a slow, example-first learner; S18-S25 still hold):
   1. "Learn today" (one launcher entry and one key): opens ONLY today's session, everything ready (the dojo terminal in the right folder, the editor open on the exercise file, the test runnable with one key). The full syllabus stays hidden unless he asks.
   2. Today's session has one fixed shape of about 30 minutes: a short review (spaced cards, at most 10 minutes), one new bite (a lesson cut into 5-15 minute bites, each with a clear stopping point), one small practice. A "light day" choice: reviews only, 5 minutes.
   3. Missed days never pile up: reviews capped per day (about 15), the rest spread over the next days; no "you are behind" messages anywhere.
   4. Kind progress: a week counts as good at 4 or 5 days of 7; no streak that breaks and shames; a calm map of where he is and what comes next; small pixel-art badges in the theme at real milestones (a track's first project, a part finished), nothing noisy.
   5. Stuck help: one key gives the next layered hint and notes where he got stuck; that spot comes back in the next day's review. One "say it in your own words" line at the end of each bite (he types one sentence; it is kept with his notes).
   6. Resume exactly where he stopped (the bite, the scroll position, the open files).
   7. One gentle reminder at a time he chooses (default off until he sets it; it respects do-not-disturb and the dark mode).
   8. Honest time estimates on every bite, measured by reading it aloud at a calm pace, not guessed.
   9. The glossary one key away from any lesson; every definition box links to it.
   A lesson (Part 1, first week) explains how to use all this in five minutes.
B. The whole system, as a human uses it: a fresh-user walk in the VM and on the PC, done slowly, as someone who has never seen it: the first login, the launcher, every menu, the update button, Agents, the learning entry, the lock and the power menu. Note every moment of doubt: a word that is not plain, a step with no feedback, an error that does not say what to do next, a shortcut he cannot discover, an empty screen with no hint, anything slow. Fix each one; every error message in plain words with the next step; one key (Super+/) shows the shortcuts that matter on the current screen. Each fix keeps S45's measured alignment and gets a never-again row.
C. Report to him plainly at the end: what changed for him day to day, with two or three before/after screenshots.

## S51 2026-11-09 13:35 — URGENT: save tokens
The owner (13:28): "reduce the progress speed and save on tokens a lot right now: we are 4% away from hitting the weekly limit." From the next pass until he says otherwise:
1. No opus at all; haiku for mechanical rows, sonnet only where haiku cannot do it. No lane. One pass at a time, and the conductor waits 30 minutes between passes.
2. Spend tokens only on: the ISO and its VM install test (mostly machine time), running the never-again checks and fixing what fails (S45.2), the final purge. Pause everything else (S45.4 visual audit, S47 updates, S48 audit, S50, LK2, BW2, new lessons) and say on the pulse that it is paused for the weekly limit.
3. Short everything: short commit messages, no long ledger notes, no renders or videos, no re-reading big files.
4. His new ideas, written down only (one short file, docs/plans/next-learning.md, sonnet, under 60 lines), to build after the weekly limit resets: chess and typing practice made as calm and guided as the lessons; a "learn this system" track that walks him through every part of the software we wrote so he can navigate and understand it himself; a fun, minimal pixel-art game feel in the spirit of Balatro (satisfying small feedback, clear rules, nothing noisy); everything self-contained so he never needs a web search while learning (offline references, the glossary, explanations in place). Together with S50, which is also paused.

## S52 2026-11-09 13:45 (write down only; build after the weekly limit resets, S51)
The owner (13:40) replaces S50.A and S51.4's learning ideas with one fundamental design. Put it in docs/plans/next-learning.md as the brief (short, sonnet):
1. One program, about 18 months, meant to change and improve him fully. He has NO choices: one "Start learning" (launcher and one key) and Close. The system decides everything: what comes next across the lessons (all tracks), chess and typing, in the best order and form, each session timed and sequenced on purpose; it fills the gaps it finds in him.
2. No reminders, no notifications, nothing in his Linux notifications: he goes and clicks Start himself. (S50's optional reminder, "light day" choice and any other choice are dropped.)
3. It tracks everything and gives him the data once a week: a short weekly report shown when he finishes the week's last session (how he is doing, what changed, what comes next), nothing in between.
4. Built on research, not taste: before building, a proper research pass on the science of learning and skill building (spaced and interleaved practice, retrieval, deliberate practice, desirable difficulty, cognitive load, habit formation, motivation, chess and typing training), first-party papers and their findings cited in docs/research/, then the program's rules derived from them.
5. "Learn this system" means an orientation to the learning apps themselves: what the achievements and badges are, what to click and why, what to expect in the curriculum, how to move around, taught the same calm way.
6. Still minimal, guided, self-contained (no web search needed), with the calm pixel-art game feel (S51.4).

## S53 2026-11-09 13:45
The owner (13:41): in the dark mode, right now, the CPU cooler's display still shows a static "99". c1b's "assumed: dark" is wrong; S26 is not solved. Keep it open and first in line after the weekly limit resets (S51): the guided kawa-cooler-test he runs once, then the first method that truly blanks it becomes the dark mode's off path, restored on the way back.

## S54 2026-11-09 13:47 (add to the S52 brief; build after the weekly reset)
The owner (13:43):
1. Closing early is normal: he may close before a session is done. Close is his usual Super+Q (no separate button). The program saves exactly where he was, counts what he did, never punishes it, and the next Start picks up or re-plans on its own; the weekly report shows it plainly.
2. Coherent with his system: the same theme, palette, fonts (the dot pairing), keycaps, sounds-or-none and keys as the rest of fedokawaii; one app, not a patchwork.
3. Chess and typing: visually super pleasing retro pixel-art games, simple and effective, in the spirit of Balatro (crisp pixel cards and boards, small satisfying feedback, clear rules, nothing noisy), in both moods.

## S55 2026-11-09 13:48 (add to the S52 brief; build after the weekly reset)
The owner (13:44):
1. Track as much as is useful, "crazy tracking", so the program gets more precisely aimed at him over time: per exercise and per card (time to first answer, attempts, hints used, errors and their kind, recall after each gap, confidence vs result), per session (start and end times, length, where he stopped, focus breaks), typing (speed and accuracy per key, per finger, per bigram, error patterns, fatigue across a session), chess (puzzle themes solved and missed, time per move, blunder kinds, rating by theme), and trends over weeks and months. All of it stays on his PC only, in one local database he owns, never sent anywhere; the weekly report turns it into a few plain findings and what the program will change because of them.
2. Test it super hard and try to break it fully: Super+Q at every possible moment, a power cut mid-write, the clock jumping or moving back, a corrupted or missing data file, weeks or months away, many Starts and closes in a row, two Starts at once, a full disk, an update in the middle; it must always recover, lose at most the last answer, and never punish him. These become automatic tests.

## S56 2026-11-09 13:50 (add to the S52 brief; the bar the whole program must clear)
The owner (13:45): in the learning program, alignment, spacing, visual bugs, technical bugs and false information are "massively, extremely critical... a massive deal breaker". So, as release gates, not wishes:
1. Zero false information: every fact in every lesson, card, hint and report checked against a first-party source (S48) with its URL and date; every code example, command and output in a lesson actually run by the test suite in the dojo, and the shown output must match the real output byte for byte; a reviewer pass (opus) on every lesson for correctness before it ships.
2. Zero visual bugs: every screen of the program (lessons, chess, typing, the weekly report, menus, badges) rendered in both moods and measured by S45's geometry checks (edges, equal gaps, baselines, centring, padding, clipping, palette); any failure blocks the release.
3. Zero technical bugs: S55's break-it tests, plus the never-again rows for everything he reports here.
4. Nothing ships to him while any gate is red.

## S57 2026-11-09 13:55 (a late stage, after everything else and before the final purge; after the weekly reset if tokens are short)
The owner (13:50): "a very late-stage coherence and design-consistency run, to make sure the new design and my changes are applied everywhere, so it all looks made for each other and carries elements from each other; clean all the old design stuff fully."
1. One inventory of the design as it stands (his picks and notes: the Game Boy lock LK2, the bar and its pixel font BW2, urushi level bars, bikkuri accents, 99% solid, the dot lesson fonts, the Fedora head instead of the demon/angel outside the wallpapers, the window, workspace and menu motions, the power menu, quick settings' gear): palette, fonts, sizes, corner and frame style, icon style, motion timings, sounds-or-none.
2. Apply it everywhere, every surface and app we touch: the bar, quick settings, the launcher and every menu, notifications, the lock and greeter, the boot menu and splash, the terminal and its prompt, Neovim's kawa theme, Agents, Helium's theme, the learning program (lessons, chess, typing, reports, badges), the installer and the ISO's screens, the Guide and docs' screenshots. Shared elements on purpose (the same frame, the same pixel font family for game-like surfaces, the same accents), so each surface visibly belongs with the others.
3. Remove the old design fully: assets, colours, fonts, configs, docs, screenshots and code paths of every replaced choice (the samurai lock, the old bar font and sizes, the oni/angel outside the wallpapers, the old level-bar colours, older menu motions, older lesson fonts, anything else superseded); a check fails if any is still referenced.
4. Measured both moods (S45/S56 geometry gates), never-again rows for anything found, and before/after shots for him in the final report.

## S58 2026-11-09 13:55
The owner (13:52) on S57: "put very high effort in this; this cleanup is very, very important." So S57 runs at full strength when its turn comes (after the weekly reset if tokens are short, never squeezed): opus for the design judgement, at its highest effort; a complete file-by-file sweep of the repo, the installed system and the ISO (assets, colours, fonts, configs, docs, screenshots, code paths, caches, leftover packages) for every superseded design element; a written list of what was removed and what replaced it; S56's gates green before it counts as done. It is a must for the round, not an after-list item.

## S59 2026-11-09 14:00 (the very end; a must, full strength like S58)
The owner (13:56): "the full repo cleanup later is also very, very important; towards the very end the repo, the files and everything: proper, very minimal, a proper README, a proper release, the ISO, a solid project."
1. The final repo purge (the existing final-purge row, raised to this bar): only what the project needs to build, install, test and teach is left; round notes, ledgers, scratch, old plans, archives, dead tools, temporary round plumbing (T62: r28-track, r28-pulse, r28-dark, r28-cooler, the round's sudo/polkit rules, linger) moved out or deleted; one clear folder layout written in the README; every remaining file has a reason (a check lists any file no build, test, doc or lesson uses).
2. A proper, minimal README: what fedokawaii is, one screenshot per mood, how to install from the ISO, how updates work (S47), how learning works (S52), where things live; plain words, no history, no round talk. The other docs trimmed to what a user or maintainer needs.
3. A proper release: a version tag, short release notes, the ISO with its sha256 (S42's two identical builds), and the install tested from that exact file in the VM. Where the ISO is published: check GitHub's current per-file limit for release assets on GitHub's own docs first; if the ISO does not fit, say so and ask him rather than splitting it on your own.
4. Everything green at the end: the never-again checks, S56's gates, the install test; then the report to him.

## S60 2026-11-09 14:10 (the very end; a must, full strength like S58)
The owner (14:09): "everything at the very end needs to be SUPER hardened and super tested; research yourself where AI makes the most mistakes, deepen your bug knowledge, and harden this project fully. FULLY ROBUST."
Order: after S57/S58, before S59's release step. S59's release gate re-runs every check from here on the installed ISO.
1. Research first (S48's rule). Where do AI-written code and content most often go wrong? Use primary sources only: published studies (arXiv, ACM, USENIX, IEEE), the tools' own docs (ShellCheck wiki, the Lua 5.5 manual, systemd, Fedora, dwl/Wayland) and vendors' own engineering write-ups. Put it all in one file, docs/research/ai-failure-modes.md: a date, [fetched]/[snippet] marks, a link on every claim, inferences kept apart. Areas to check, not to assume:
   - invented packages, flags or APIs;
   - outdated version facts;
   - unchecked errors and exit codes;
   - shell quoting and word splitting;
   - edge cases: empty, huge, unicode, time zones, clock changes;
   - races and half-written files;
   - scripts not safe to run twice;
   - tests that always pass or only test a mock;
   - silent fallbacks that hide failures;
   - false facts in lessons;
   - layouts that only hold at one size or mode.
2. Every finding becomes a check: a never-again row (tools/regress) with a test that was seen to fail on a planted bug first. Write the bug knowledge into .claude/notes so later passes read it.
3. Break-it campaign, in the VM or on copies only (never his real home, saves or workloads):
   - fresh install from the ISO twice. Every install step runs twice, and the second run must change nothing.
   - kill or power-cut mid-install, mid-update and mid-lesson-save; full disk; no network; wrong clock; corrupt or missing config, save and progress files.
   - Super+Q at every point of a lesson, a chess game and a typing run; rapid key and click spam; resolution and scaling changes; both modes, every mood.
   - Super+U update and its rollback, from a VM snapshot.
   - static checks: ShellCheck on every script; systemd-analyze verify on every unit; a Lua linter only if its own docs say it supports Lua 5.5 (otherwise say so). Use only tools from Fedora's own repos, listed in the report. No warning is waived without a reason on its line.
   - fuzz everything the system parses: configs, progress files, lesson data.
   - an overnight soak in the VM (at least 8 h). Watch memory, open files and log growth. Stop early if his PC needs the memory.
   - every lesson fact checked again against its first-party source (S56: zero false information).
   - mutation testing: plant bugs and confirm the tests catch them. A test that catches nothing is fixed or removed.
4. Fresh eyes: a separate pass that did not write the code reviews each area cold against the research list. Its findings are fixed and re-tested.
5. No auto-updates, notifications or new dependencies without asking him (S47, S52). Fixes stay small and are re-measured visually in both modes.
6. The report says plainly what was tested, what broke and was fixed, and what could not be tested. No "fully robust" claim without the evidence behind it.

## S61 2026-11-09 14:13 (part of the learning program, S52 to S56; a must)
The owner (14:12): "for the learning stuff, criticise every resource and use only top-tier, world-class resources, ONLY."
1. Every source behind a lesson, a chess drill, a typing exercise or the learning method itself gets a written critique in docs/research/learning-sources.md. Each entry gives:
   - who wrote it and their standing;
   - the version and date, which must match the newest release (S47);
   - how its accuracy was checked;
   - its weaknesses;
   - its licence;
   - a verdict: kept or rejected, with the reason.
2. Only the top tier passes:
   - the language's or tool's own reference manual and spec (for example the Lua 5.5 reference manual from Lua.org, the GNU Bash manual, POSIX);
   - books by the language's own authors;
   - courses from leading universities;
   - standards bodies;
   - for chess, FIDE's own Laws of Chess, plus training material from titled, established authors;
   - for the learning method, peer-reviewed studies and reviews.
   These are examples to check, not assume (S48).
3. Rejected outright:
   - blogs;
   - content farms;
   - SEO tutorials;
   - AI-generated pages;
   - forum answers (as a pointer at most, never as the source);
   - anything for an older version;
   - anything that cannot be traced to a named expert.
4. Every existing lesson is audited against this list. A lesson that rests on a rejected source is rewritten from a top-tier one or dropped. Where no top-tier source exists for a topic, say so and ask him; never fall back to a weaker one.
5. Lessons are written in our own words with the source named. Bundle a source offline only where its licence allows; otherwise cite it. Never copy copyrighted text. Nothing pirated.
6. S60's fact re-check and S56's zero-false-information gate both use this list.

## S62 2026-11-09 14:16 (part of the learning program, S52 to S56 and S61; a must)
The owner (14:15): "put high emphasis on super clear wording and the best language use for a human to learn; optimise the learning experience to the letter."
1. Research the wording rules from top-tier sources only (S61). Candidates to check, not assume (S48):
   - the plain-language standard ISO 24495-1;
   - the US Federal Plain Language Guidelines;
   - peer-reviewed work on how people learn from text and examples: cognitive load, worked examples, Mayer's multimedia principles, retrieval practice, spacing.
   Write the rules you adopt, each with its source, into docs/research/learning-wording.md.
2. His own standing preferences come first:
   - simple, structured examples wherever possible;
   - every hard word defined in plain, friendly words the first time it appears.
3. Each lesson step:
   - teaches one new idea;
   - shows a concrete example before the rule;
   - uses short sentences in the active voice;
   - says the same thing with the same word every time (one glossary for the whole program);
   - gets the learner doing something within the first minute;
   - gives feedback on every answer that says why, not only right or wrong;
   - when the learner makes a mistake, says what to try next.
4. Checks that fail the build:
   - a word used before it is defined;
   - a term not in the glossary;
   - two words for one idea;
   - a sentence over the agreed length;
   - a step with more than one new idea;
   - a step with no example.
5. Fresh-reader test: a separate pass reads every lesson as a complete beginner, cold, and marks every sentence it had to read twice. Each marked sentence is rewritten and re-tested until none are left. The same goes for chess and typing instructions, the weekly report, the badges and the "learn this system" orientation.
6. S56's zero-defect gate and S60's re-check include these wording checks.

## S63 2026-11-09 14:18 (owner decisions; the learning part is a must)
The owner (14:17): "make the whole learning experience coherent and consistent, fully TUI. Ditch any other format, PDF, HTML, etc. A full, solid TUI experience that supports everything. And herdr: I thought about it; stick to the TUI version. I prefer TUI: best performance and visually super pleasing."

A. Learning is TUI only (this replaces every PDF, HTML or browser part of S52 to S56):
1. One terminal app holds everything:
   - Start learning;
   - the lessons;
   - chess;
   - typing;
   - the weekly report;
   - badges;
   - progress;
   - the "learn this system" tour;
   - the guide and its screenshots.
   It has one layout, one set of frames, one key map and one glossary. Super+Q closes it at any point, and it resumes exactly where he left off.
2. The Balatro-like pixel-art feel stays, made inside the terminal:
   - truecolor and Unicode half-block characters (every terminal shows these);
   - the terminal's graphics protocol (sixel or kitty) only where the system's own terminal supports it according to its own docs (S48);
   - otherwise a block-character fallback that looks finished, not broken.
   The owner (14:18): "make the TUI support images and pixel art and all that within the terminal, as best you can." So go to the best the terminal allows:
   - real images and pixel-art sprites through the graphics protocol;
   - crisp scaling, with no blurring of pixel art;
   - small animations where they help (piece moves, badge reveals, typing combos), always smooth and never in the way of input;
   - images and sprites that match the S57 design.
   Measure frame time, and check that nothing flickers or tears.
3. It works with the keyboard alone. It is measured in both modes and every mood, and at the smallest supported window size. When the window is too small it shows a clear, styled "make the window bigger" screen, not a broken layout. Startup time is measured and kept fast.
4. The TUI library is chosen by evidence from its own docs: latest release, maintained, fast. Prefer what the project already ships. Record the choice and the reasons in docs/research. Any new dependency is listed in the report.
5. S58 cleanup: every PDF, HTML and browser piece of the learning program is deleted, along with its files, settings, docs and code. A check fails if any of it is still referenced. The repo README (S59) stays Markdown, because it is for GitHub, not the learning program.
6. S56 (zero defects), S60 (break-it) and S62 (wording) all apply to the TUI.

B. herdr: TUI, final (this replaces S49's "chosen by evidence"):
- Keep herdr's TUI at its latest release (S46/S47).
- Remove the GUI app if it was installed: its files, launcher entries and docs (S58).
- Theme the TUI in the system design (S57), using only what herdr's own docs say it supports.
- Measure it in both modes.

## S64 2026-11-09 14:21 (owner decision; closes f18)
The owner (14:20): "remember the thing I told you about Anthropic saying the md files are dead and to switch to HTML? Forget that, just do what's best for you."
- f18 is closed for good. Nothing switches to HTML because of that claim. Drop the inbox line ("Research 'Anthropic says .md files are dead…'") and do not raise it again.
- Formats are chosen by what works best:
  - CLAUDE.md, notes, ledger, plan and docs stay Markdown, as Claude Code's own docs describe them;
  - the learning program is TUI only (S63);
  - the README is Markdown for GitHub (S59).
- .claude/notes/r28-md-html.md goes in S59's final purge like the other round notes.

## S65 2026-11-09 14:25 (how round 28 ends; his last word until the final artifact)
The owner (14:23): "going forward I will not interfere or do anything until the questionnaire (the big one) and the final, final design picks are together in one last artifact. Then you polish everything up, do all the rest, and we close this project for good, once and for all."
1. He sends nothing more until that artifact. Never wait on him for anything else. Where a choice is needed, use the strongest provisional pick and put the question in the questionnaire.
2. S51 lifts by itself at the weekly reset, using the reset time Claude Code itself reported in its last weekly-limit message. If no reset time can be read, keep S51 and put that at the top of the pulse; Claude (cloud) will lift it. After the reset, models and strength follow S58 and S59.
3. Phase Q comes first after the reset, before S57 and S58:
   a. First build what shapes the questions. The learning TUI (S52 to S56, S61 to S63) gets prototyped just far enough to show its look:
      - screens: a lesson, the chess board and pieces, a typing run, the weekly report, a badge, the Start screen;
      - 3 to 4 drastically different pixel-art variants;
      - real terminal screenshots at 1920×1080 in both modes.
      Mock up any other design that is still open the same way.
   b. Settle in advance what would otherwise stop the end:
      - check GitHub's own docs for the release-asset size limit against the ISO's expected size (S59.3);
      - run S61's source audit, so that any topic without a top-tier source becomes a question now (S61.4).
   c. Rewrite r28-questionnaire.md as the final one. Drop everything already answered (S41 to S65, picks/owner) or closed (MemTest, f18 Markdown/HTML), and merge duplicates. Keep only what truly needs him. Each question has:
      - plain words (S62);
      - its options;
      - the provisional pick and why;
      - what changes if he picks otherwise.
      Each design choice is an options sheet with captions, in the same hi/ format as LK2 and BW2; include LK2 and BW2.
   d. Publish the questionnaire and its sheets in hi/ on the pulse, and put "FINAL-Q READY" at the top of pulse.md. Until his answers arrive, build nothing his answers could change. Work they cannot change may go on: S60's research, static checks, the TUI's engine.
4. Claude (cloud) turns that into the one final artifact and relays all his answers in one steer block. Then the run, without asking him anything more:
   - applies his answers (o01, o03);
   - does S57 and S58;
   - finishes the learning program;
   - does S60;
   - does S59's purge and release;
   - closes round 28 with the final report (before and after screenshots, what was tested, what could not be).
   If something truly new needs him after that, write it in the final report; never stop for it.

## S66 2026-11-09 14:27 (the end state; part of S59, a must)
The owner (14:25): "all this ssh stuff, the artifacts, the tracking and the million different sh commands with different rounds and different checks will all be dead and removed, and I will have a fully clean master ISO file, fully independent and fully polished."
1. The ISO and the system it installs contain none of the round's machinery:
   - no deploy keys or SSH setup for steering;
   - no steer, inbox, pulse or remote logic;
   - no r27 or r28 services, timers, conductor, tracking or linger;
   - no round sudo or polkit rules;
   - no round scripts, notes or ledgers.
   The tests and checks the shipped system really uses are folded into one clear, documented set. Every other round check is deleted.
2. The ISO and the installed system are independent. Nothing reaches for the repo, GitHub, the pulse or any round tool. Super+U updates (S47) work without them. The VM install test runs with GitHub blocked, to prove it.
3. The very last steps, in order:
   a. Put the final report on the pulse with "FINAL REPORT" at the top. Wait for a block "## S-CLOSE" from Claude (cloud), who reads the report first.
   b. Then, on this PC: remove the round's services, timers, linger, sudo and polkit rules, the deploy key and the round's working clones. Leave his real files, saves and apps alone.
   c. Then, on GitHub: delete the pulse and remote branches. Main is left holding only the clean project and the tagged release.
   d. Any step that needs his own hand (for example removing the deploy key from the repo's GitHub settings, if the run cannot) goes in a short "[you]" list at the end of the report.

## S67 2026-11-09 14:40 (a must; part of S60's hardening and S57's design)
The owner (14:39): "make sure all boot-up errors and warnings, the ELF header stuff and all that, everywhere, every error and warning like that, is FULLY dealt with and NOT ignored. And keep Helium minimally focused, a nice design with a TUI feeling, but MINIMAL, with super contrasty lines."

A. Zero ignored errors and warnings:
1. Collect every error and warning, on his PC (read only) and in the VM from a fresh ISO install, at each of these points:
   - firmware handoff;
   - GRUB;
   - the kernel (dmesg, journalctl -b -p warning);
   - Plymouth;
   - systemd (failed units, ordering cycles, deprecated settings);
   - SELinux denials;
   - login and the dwl session;
   - the bar, the lock, Helium, the terminal and every shipped app at its first start;
   - the Super+U update;
   - shutdown.
   That includes the "ELF header" messages: find exactly which file and which tool print them.
2. Fix each one at its cause. Hiding a message is not a fix: no lowering log levels, no quiet flags, no 2>/dev/null, no masking units to silence them.
3. Where the cause is outside our reach (a BIOS or firmware bug, an upstream package bug), prove it from the first-party source (the vendor's or the project's own docs or bug tracker). Record it in docs/known-messages.md: the exact line, its cause, the source link, and why it is harmless or what would fix it upstream. Put it in the final questionnaire too, so he decides with the facts.
4. A check fails the build for any boot or session error or warning that is neither fixed nor in that file with its evidence. It runs on every VM install test (S60) and on the release ISO (S59).

B. Helium: minimal, focused, TUI feeling, high-contrast lines:
1. Strip it down to what he uses: no bookmark bar or side panels he did not ask for, no promos, no extra toolbar buttons, nothing on the new tab page but what earns its place. Do this with Helium's own settings, Chromium's documented enterprise policies and a theme. Check each option exists in the current Helium release, from Helium's own docs and repo that day (S48).
2. The look follows the S57 design: flat surfaces, square where Helium allows it, the system fonts, and crisp 1 px lines that measure at least 7:1 against their background in both modes. Measure, don't eyeball.
3. sa20e and S27 stand: no patched Helium build. If a part he would want cannot be done without one, give the evidence and put it in the final questionnaire as a question.
4. Before and after screenshots in both modes for the final report. Widevine and screen-share audio must keep working; test them again after the change.

## S68 2026-11-09 14:41 (a must; part of S60)
The owner (14:40): "improve the intensity and rigour of the performance tests."
1. Method, written once in docs/performance.md:
   - each measurement repeated: at least 10 runs, and 30 for anything under a second;
   - warm-up runs thrown away, and cold and warm starts measured separately;
   - report the median, the p95 (the slowest 1 in 20) and the spread, not one number;
   - the same conditions every time, written down (mood, mode, what else was running);
   - every metric gets a budget with its reason. A run fails if the median gets worse than the saved baseline by more than its noise.
2. What gets measured:
   - boot: firmware, loader, kernel and userspace (systemd-analyze, critical-chain), then login to a usable desktop;
   - idle CPU, wake-ups and memory after login, and after 8 h (the S60 soak);
   - first start and later starts of: the terminal, Helium, the launcher, the Super+U menu, quick settings, the lock, the greeter and the learning TUI;
   - frame times at 144 Hz for the bar, the lock animations and the learning TUI's pixel art and animations (S63): no dropped frames, no flicker;
   - the Super+U update's time and its rollback's time;
   - disk use after install, and growth after a week of logs.
3. Intensity: measured again under heavy load (a big compile, many Helium tabs, heavy disk I/O) to prove the desktop, the bar, input and the lock stay smooth. Spam tests for each launcher key: pressed 20 times fast, it must open one app, not 20.
4. Safety: tests that need his real hardware (the GPU, 144 Hz) run on his PC only while it is idle and locked with none of his apps open. Never stop or close anything of his. Stop at once if he starts using it, or if a CPU or GPU temperature reaches its vendor's documented limit. All other tests run in the VM.
5. Tools: only what Fedora's own repos ship, each checked against its own docs (S48); list any new ones in the report.
6. The final report has a before and after table for every metric.

## S69 2026-11-09 14:43 (a must; part of S60 and S68)
The owner (14:42): "the randomness of the performance tests needs to be increased DRASTICALLY, not just repetition."
1. Every randomised run starts from a seed that is logged, so any failure can be replayed exactly. A failure becomes a never-again test with its seed.
2. What gets randomised:
   - the order: tests run in a shuffled order every time, and before/after comparisons are interleaved (A B B A ...), never all of A and then all of B;
   - the conditions: mood, mode, window sizes, number of windows and tabs, which apps are open, and background load (CPU, disk, network: none, light or heavy, mixed), picked at random per run;
   - the timing: random gaps between actions, from instant to minutes, including bursts and actions that land mid-animation;
   - the inputs: random key and click sequences, random lesson, chess and typing actions, Super+Q at random moments, random corrupt or odd data in configs and progress files (S60's fuzzing, now with random sizes and shapes).
3. A "monkey" session in the VM: a random user driving the whole desktop for at least 4 hours (apps, menus, lock, learning TUI, Super+U opened and cancelled), while frame times, memory and errors (S67) are recorded. Keys that power off or wipe stay out, except in their own separate test.
4. Chaos runs in the VM: at random times, kill a random shipped process, fill the disk, drop the network or jump the clock. The system must recover cleanly, with no hang, no lost progress and no leftover errors.
5. Report how many random runs and seeds were used, how many hours, and every failure with its seed and its fix. On his PC, S68.4's safety rules apply. The monkey and chaos runs happen in the VM only.

## S70 2026-11-09 22:45 (the last day; ends S51; sets the deadline for S65)
The owner (22:41): "at 1:33 am the weekly limit will have reset: go heavy, but don't lash out too much. Let tomorrow be the last day of this project, fully."
1. S51 ends at 01:30 Dubai, Tue 10 Nov (his weekly reset). From then on:
   - sonnet by default, haiku for mechanical rows;
   - opus only for design judgement (S57/S58), the review of learning content and wording (S61/S62) and S60.4's fresh-eyes review;
   - at most 2 passes at a time, with no idle gaps between passes.
   If Claude Code warns about the usage limit, drop to sonnet only and say so on the pulse. The round must not stop on the limit before it ends.
2. Deadline: round 28 ends by 23:59 Dubai, Tue 10 Nov, with the release tagged (S59) and the final report on the pulse (S66.3a). Run machine-time work in parallel and as early as the code it tests is stable, overnight where possible: the 8 h soak, the 4 h monkey, the VM installs.
3. Phase Q (S65.3) comes first, with FINAL-Q READY by 08:00 Dubai. The learning TUI mock-ups show only what is needed to judge the look: 3 variants, as real screenshots.
4. In Phase Q, post a time plan for the day on the pulse: every remaining must (S45 to S69) with its estimate. If they cannot all be done by 23:59 at S56's zero-defect bar, never ship something buggy to make them fit. Put the trade-off in the final questionnaire as one question, with your proposal: what ships flawless today, and what is cut and written up for later (never half-built). His zero-defect rule comes before scope.
5. Until his answers arrive (expected Tuesday morning), work only on what they cannot change (S65.3d): S67 boot messages, S60 research and static checks, S68/S69 test tooling, S46 to S48, S45's open rows.

## S71 2026-11-09 22:46 (replaces S70's deadline)
The owner (22:44): "what if we make it 2 days instead? Solid results?" Yes:
1. Round 28 now ends by 23:59 Dubai, Wed 11 Nov (not Tue). The release is tagged and the final report on the pulse by then.
2. Everything else in S70 stands: S51 ends at 01:30 Tue; the same model split; at most 2 passes at a time; FINAL-Q READY by 08:00 Tue.
3. Use the extra day for depth, not more scope:
   - every must at the full bar: S56's zero defects, S60's break-it, S67's zero ignored messages, S68 and S69's tests;
   - the 8 h soak and the 4 h monkey run on the near-final build;
   - a second full VM install and test pass from the release ISO.
4. Spread the tokens evenly over the two days; no burst on day one. The time plan (S70.4) is now for two days. The trade-off question goes in the questionnaire only if even two days cannot hold every must at the bar.

## S72 2026-11-09 23:35 (changes S65.3 and S70.1)
The owner (23:27): "the limit will reset in 34 minutes; prepare the design and questionnaire stuff now so I can answer and pick, and you keep working without interruption until the project ends, without me interfering."
1. His weekly limit resets at about 00:01 Dubai, Tue 10 Nov (not 01:30). S51 ends at that reset; S70 and S71 apply from then.
2. Claude (cloud) is building the final questionnaire and picks page now. It is based on r28-questionnaire.md, LK2, BW2 and the questions the end would otherwise stop on: the ISO size, a topic with no top-tier source, the scope trade-off, messages that cannot be fixed, Helium's limits and the Fedora mark. So the run does NOT:
   - rewrite the questionnaire (S65.3c);
   - post FINAL-Q READY;
   - build TUI mock-ups for him to pick from (S65.3a), unless his answers ask for them.
3. At the reset, start right away on everything his answers cannot change (S65.3d, S70.5). His answers come in one steer block, tonight or in the morning. Until then, the questionnaire's provisional picks stand.

## S73 2026-11-10 00:22 — HIS FINAL ANSWERS (o01/o03; closes the questionnaire)
He answered the final page (done 9 Nov 20:15 UTC) and clarified 4 points with Claude at 00:19. His own words are quoted as data. This is his last input: never ask him anything again. Anything new goes in the final report (S65.4, S66).
Design
- LK2: keep it exactly as it is.
- BW2: option 2, dmg (the time in the lock's own pixel letters; the second colon blinks each second). His note: "the dmg style for the clock to be the same size and level as the date". So the time and the date share one size and one baseline; the seconds stay on that line too.
- Learning app's look: FULL CONTROL to the run (S63, Balatro-like pixel art matching the lock and bar). No variants for him to pick. He sees it in the final report.
- His 19 earlier picks (picks/owner, with their notes) all stand.
Rules for the end
- ISO: ALWAYS PRIVATE. The ISO never goes online. The GitHub release carries only the notes and the sha256. Leave the final ISO and its sha256 in one clearly named folder on this PC. The "[you]" list must say first: copy the ISO to a USB stick and a backup drive BEFORE wiping the PC for the fresh install.
- Repo: goes PRIVATE at the very end (S66.3), after the branches are deleted. If the run cannot change visibility itself, it is a "[you]" step.
- Licence: none, all rights reserved. Remove the MIT licence file for his own code; upstream patches keep their own licences.
- Sources: where no top-tier source exists, teach from the best source there is, clearly marked in the lesson as not top-tier, with its critique. This replaces S61.4's "never fall back"; S61's critique and ranking still apply.
- Scope: the deadline stays Wed 11 Nov 23:59. If a must cannot be done at the zero-defect bar by then, take one more day, to Thu 12 Nov 23:59. Nothing ships buggy.
- Unfixable boot messages: proven ones (S67.A3 evidence) are kept off the boot screen only. They stay in the journal and in docs/known-messages.md. Everything else is still fixed at its cause. The S67.A4 check also fails on any message hidden without that proof.
- Helium: leave the parts Helium draws itself. No custom build.
Quick checks: the suggested answer stands, except:
- notifications fade after a few seconds (about 5 s); critical ones (a failed update, a failing disk) stay until closed;
- the lock's mood goes by the clock: light from sunrise to sunset in Sharjah, worked out on the PC with no network, dark otherwise; the greeter follows the same rule;
- a short chime at unlock, a soft 8-bit sound matching LK2, at system volume and silent when muted;
- the launcher is always A to Z (no "most used first");
- extensions: an ad blocker and Proton Pass, plus only what is truly essential for better browsing. Each one is checked first-party, kept to one tool per job, and listed with its reason in the report;
- Secure Boot: he keeps it OFF. The ISO must install and boot with Secure Boot disabled; test the VM that way. No Secure Boot work.
His clarifications at 00:19:
- wallpaper: changes only when he picks one (Super+W); the 4-hour switch stays off by default;
- mouse pointer: HIDE it while he types and bring it back the moment the mouse moves. Window focus is not affected. (He first said always visible, then changed his mind at 00:19.) Check what dwl supports first-party;
- home folders: exactly five, dojo, captures, downloads, books and notes; nothing else is created;
- Syncplay: the public server. Make no room name for him. He types the room himself each time, and his friends type the same one. The room row starts empty (or with the last room he typed) and he types over it.
- theme after the restart: he doesn't remember. Close rb01.

## S74 2026-11-10 00:27 (LK2 grows a body; replaces S73's "keep LK2 exactly as it is")
The owner (00:21): "the lock screen design is awesome, but show more elements of the dmg device." Claude rendered one mock-up for him, ref/lock-handheld-render.png on this branch (remote), dark on top and light below (a quick cloud mock-up made with PIL; build it again properly here):
1. The LK2 screen is unchanged, still at 4x. Around it goes a whole handheld, held sideways (landscape) so the 4x screen still fits 1080p:
   - left: a D-pad;
   - right: two round vermilion buttons, set apart diagonally;
   - under the screen: two small pill keys;
   - lower right: speaker holes in a sakura pattern;
   - on the bezel: a power lamp, lit, and a tiny red hanko seal with a torii;
   - gold kanagu corner fittings (his P3 pick);
   - a stepped pixel bevel, highlight on top and shade below.
   Colours:
   - dark: lacquer red-black body, vermilion buttons, gold fittings;
   - light: washi body, indigo D-pad and bezel, vermilion buttons, gold fittings.
   Every edge is pixel-art on one device-pixel grid (4 px at 1080p), with no anti-aliasing.
2. It is an ORIGINAL design. No Nintendo or Game Boy names, logos or wordmarks, and no copy of the real console's shape or trade dress: not its grey brick, its rounded corner, its angled magenta buttons or its slotted speaker. The "dmg" name stays internal only.
3. The device reacts with the screen (kawa-lockmod):
   - each key press dips a round button;
   - Backspace dips the D-pad;
   - Enter dips a pill key;
   - the lamp flickers on a wrong try and glows steady on the right one.
   Keep each reaction under 120 ms and never in the way of input.
4. The greeter gets the same body. Measure both moods (alignment, spacing, a single pixel grid) and repeat sa31e's VM proof: wrong, right, Caps Lock, empty Enter, screens off, and the password never shown or logged. Before and after screenshots go in the final report.

## S75 2026-11-10 00:55 (updates S74: retro colours and a useful background)
The owner (00:48): "use original Game Boy style and try to use the original retro colours", and (00:49): "do something useful with the background, more interesting." Claude rendered the second mock-up he saw: ref/lock-handheld-render-2.png on this branch (dark on top, light below).
1. The body stays the ORIGINAL landscape handheld from S74. Never copy Nintendo's console or its marks; the retro feel comes from colours and details. Body colours:
   - dark: charcoal;
   - light: ivory 90s plastic.
   The rest of S74's details stay: vermilion buttons, gold kanagu corners, the seal, the lamp.
2. The screen uses the classic 4-shade dot-matrix green LCD palette in BOTH modes (darkest to lightest, about #0f380f #306230 #8bac0f #9bbc0f; choose and measure the exact shades). This replaces S41.3's theme-coloured LK2 palette, for the lock and greeter only.
3. The background is a top-down pixel-art desk the handheld rests on: wooden planks with grain, a few sakura petals, and a cup of green tea with rising steam. Its useful parts:
   - The cartridge in the top slot shows the ACTIVE KEYBOARD LAYOUT on its label: "EN", or "ع" for Arabic. It switches live when he changes layout, so he never types his password in the wrong one.
   - Window light falls across the desk through a shoji and follows the real sun (S73's rule: sunrise to sunset in Sharjah, worked out offline). By day it is a warm patch from the left. At night it is soft moonlight from the right, sparse and calm, never noisy.
   Small motion only: the steam rises; a petal drifts down now and then (at most one every 20 s). Everything is on one pixel grid, measured in both modes. No clock, no date, nothing else, as he asked before.
4. S74.3's key reactions and S74.4's tests stand.

## S76 2026-11-10 00:58 (FINAL lock design: replaces S74.1-2 and S75.1-3; S74.3-4 stand)
The owner (00:53): "I meant the original Game Boy vertical console, and do something else with the background, it's so ugly"; (00:54): "make the console look a little bit more real." Claude cannot copy Nintendo's console, so he was shown an ORIGINAL upright handheld: ref/lock-handheld-render-3.png on this branch, full 1080p, dark on top and light below. Build that:
1. An upright (portrait) handheld in the middle of the screen. The LCD scene is at 3x (480×432 at 1080p) so the whole device fits; the device is about 648×966.
   - Upper part: the screen in a near-black bezel. Under the screen, on the bezel: the keyboard layout label at the left ("EN", or "ع" for Arabic, switching live) and the tiny red torii seal at the right.
   - Lower part: a D-pad at the left, two round red buttons side by side at the right, two pill keys in the middle, and speaker holes in a sakura pattern at the lower right.
   - A small red lamp on the body, top right. Gold kanagu corner fittings.
   Colours:
   - dark: charcoal body;
   - light: ivory body;
   - both: the classic green 4-shade LCD (S75.2).
2. ORIGINAL, never Nintendo's design:
   - no names, logos or text on the bezel;
   - not a grey brick and no single rounded corner;
   - no diagonal magenta buttons and no slotted speaker;
   - no power LED beside the screen.
3. "More real", in pixel art on one 6 px grid at 1080p:
   - light from the top left, shaded with an ordered dither;
   - a bevel: light top and left edges, dark bottom and right;
   - the case's seam line;
   - the screen recessed, with an inner shadow;
   - a fine dot-matrix grid between the LCD's dots;
   - a faint dithered reflection band across the glass;
   - button rims with a highlight;
   - small grooves on the D-pad;
   - a soft drop shadow.
   It stays crisp: no blur and no anti-aliasing.
4. Background, replacing the desk: a full-screen pixel sky that follows the real time of day (S73's Sharjah sunrise and sunset, worked out offline):
   - night: a deep blue dithered gradient, stars, and the moon in its REAL phase, computed offline;
   - day: a pale sky, the sun, and blocky clouds that drift very slowly;
   - both: two mountain ridges with pines along the bottom.
   Motion stays calm: clouds drift, and a star twinkles now and then.
5. The mock-up's dialogue text lost a few strokes in Claude's quick downscale; build from the real 1x scene. The greeter gets the same. S74.3's reactions (each key dips a red button, Backspace the D-pad, Enter a pill key, the lamp flickers on a wrong try) and S74.4's tests stand.

## S77 2026-11-10 01:05 (FINAL lock design, detailed: replaces S76.3-4; S76.1-2 and S76.5 stand)
The owner (00:56): "put way more effort into the realism and details of the console, make me impressed, and do a better job of the background." Claude made a detailed mock-up: ref/lock-handheld-render-4.png on this branch (full 1080p, dark on top, light below). The drawing code is ref/lock-handheld-mock.py, a quick PIL sketch: use it for the layout and the measurements, then build it properly in build-lk2.py. Match or beat its detail, at the same 3 px grid as the LCD's dots (640×360 logical pixels on a 1080p screen).
Device:
- A rounded body, every corner the same. A 6-tone shading ramp lit from the top left, ordered-dithered, with a moulded-plastic speckle.
- A dark outline; light bevels on the top and left, dark on the bottom and right; a cool sky rim light on the right edge at night.
- A parting seam near the top, and a moulded groove between the screen half and the controls half.
- Gold kanagu corners with rivets.
- A power slider on the top edge, a small red lamp with a glint (top right), a ribbed volume wheel on the right side, and a headphone jack and lanyard loop on the bottom edge.
- A near-black bevelled bezel, with a fine gold maki-e inlay line and corner flourishes round the screen.
- The screen sits in a recess with an inner shadow. A dot-matrix grid runs between the LCD's dots, and a faint two-band reflection crosses the glass.
- Under the screen: "EN" or "ع" at the left and the torii seal at the right.
- A D-pad in a round well: shaded arms, a dished centre and raised arrows.
- Two convex red buttons in wells, each with a rim and a specular highlight.
- Rubber pill keys in slots.
- Sakura speaker holes, each with depth.
- A three-step soft drop shadow.
Background, a layered pixel landscape:
- night: a dithered sky, stars at three brightnesses with a few glints, a faint milky band, and the REAL moon phase with a halo and maria;
- day: the sun with a halo, shaded cumulus clouds and a few birds;
- both: Mount Fuji with a snow cap shaded by the light, two ridges with mist between them, a pagoda on the left hill (windows lit at night), and pine forests;
- fireflies over the near hill at night.
Motion stays calm:
- clouds drift slowly;
- a star glints now and then;
- the mist moves very slowly;
- fireflies blink;
- the lantern flickers softly.
Never more than a few things move at once, and nothing moves faster than the lock's own reactions.

## S78 2026-11-10 01:20 (FINAL lock design: replaces S76 and S77; S74.3-4 stand)
The owner (01:12) sent a photo of Nintendo's original Game Boy and asked for an exact copy. Claude declined: it is Nintendo's product design, and we never copy it (S76.2 stands). Instead he chose (01:14) a "clear 90s shell" console and a "rainy Tokyo alley" background. His mock-up: ref/lock-clear-alley.png on this branch (full 1080p, night on top, rainy day below). Drawing code: ref/lock_mock_hh.py and ref/lock-mock-alley.py, quick PIL sketches. Use them for the layout; build it properly in build-lk2.py; match or beat the detail, on the same 3 px grid.
Device: an ORIGINAL upright handheld in see-through plastic.
- The shell tint: smoke by night, clear ice by day. Its thick edges catch the neon (pink on the left, amber on the right, at night).
- Visible through the shell:
  - a green circuit board with copper traces and silkscreen dots;
  - a main chip and two smaller chips, with legs;
  - a crystal and capacitors;
  - the D-pad's gold contact pads and the button contacts;
  - the speaker's frame and cone behind the sakura holes;
  - the cartridge connector's gold pins along the top;
  - the LCD's orange ribbon cable;
  - six metal cross-head screws.
- Glossy reflection bands run across the shell.
- Still opaque: the smoked-glass bezel with its gold line, the green 4-shade LCD, "EN"/"ع" with the torii seal, a black D-pad with arrows, convex red buttons, grey rubber pill keys and the red lamp.
Background: a rainy Tokyo alley, the same place by night (dark) and on a rainy day (light).
- Left side:
  - a vertical pink neon sign "カラオケ";
  - balconies with railings;
  - a laundry line with a red shirt, a white towel and a blue shirt;
  - a glowing drinks vending machine;
  - a vent and pipes.
- Right side:
  - a ramen shop with a "ラーメン" sign, a noren curtain marked 湯, two red paper lanterns, potted plants and steam from its vent;
  - a cyan "バー" sign up high;
  - an outdoor fan unit;
  - a black cat on the step.
- Overhead: power lines with a crow, and a string of small lanterns.
- The street: wet, reflecting everything above with ripples, plus puddles that mirror sharply.
Original text only; no real shop names or brands.
Motion is all calm, and nothing competes with typing:
- rain falls in two layers and splashes ring in the puddles;
- the neon flickers rarely, with one letter stuttering now and then;
- the lanterns sway slightly;
- steam rises;
- the cat's tail flicks, and it blinks;
- the vending machine's light hums;
- the fan unit's blades turn;
- by day the lights are off and the rain is softer.

## S79 2026-11-10 01:30 (FINAL lock: replaces S74 to S78 entirely)
The owner (01:23): "this is super ugly. Go back to the initial minimal lock screen idea, just refine it more, and put a minimal but interesting, SUPER detailed wallpaper that moves, animated." Claude's mock-up, which he saw: ref/lock-koi-pond.mp4 (6 s, dark on top, light below), ref/lock-koi-pond.png, drawing code ref/lock-koi-mock.py (numpy and PIL, a sketch to match or beat).
Drop every handheld body, the desk, the sky and the alley (S74 to S78). Their button reactions go too.
1. The lock is LK2 exactly as it was (the dmg screen at 4x, the theme's own palettes per S41.3 (not green), the frame with its one round corner, the tanuki, the hearts, the lines), refined:
   - a soft lacquer gradient on the frame;
   - bevels: light on the top and left, dark on the bottom and right;
   - the screen in a recess, with an inner shadow;
   - a fine dot-matrix grid between the scene's pixels;
   - a faint dithered reflection band on the glass;
   - a soft dithered shadow on the water below;
   - the keyboard layout ("EN" or "ع", live) tiny at the frame's lower left.
   Nothing else on it.
2. The wallpaper behind it is a koi pond seen from above, animated, on a 2 px grid at 1080p.
   - Night: deep ink water.
   - Day: pale water.
   - Thin, even-width caustic lines wander slowly (two layers, one fainter).
   - A broken reflection of the moon (night) or sun (day) shimmers.
   - Glints twinkle.
   - Ripple rings spread now and then.
   - Four koi swim slow loops and pass under the lock: kohaku, sanke, gold ogon, and a dark one with a red mark. Each has a smooth full body, sweeping pectoral fins, a flowing tail, eyes and its own shadow on the water.
   - Lily pads (notch, veins, a lit edge, a shadow) sway a little, and one carries a layered lotus.
   - A few sakura petals drift on the surface.
   - The lock's day and night follow S73 (Sharjah sunrise and sunset, offline).
3. Light touches with typing, calm and quick:
   - each key sends one small ripple out from under the frame;
   - a wrong try makes the nearest koi flick away;
   - the right one sends a wide ring as the gate opens.
4. Measure both modes and keep it smooth at 144 Hz with low CPU (S68). Repeat sa31e's VM proof. The greeter gets the same pond.

## S80 2026-11-10 01:36 (UNBLOCK NOW: S51 is lifted)
At 01:11 the pulse still showed 26 rows "blocked", 13 of them "paused for the weekly limit", 0 passes running, and ETA Tue 05:06. That is wrong. His weekly limit reset at about 00:01 (S72), so S51 has ENDED (S70.1).
1. Unblock every row paused for the weekly limit now. Run 2 passes at a time, with no idle gaps, under S70.1's model split.
2. Close sq (Phase Q). Claude did it in the cloud (S72), and his final answers are S73; the final lock is S79, which replaces S74 to S78.
3. Order, the musts first; anything his answers changed comes in as it applies:
   - s47b1, then s67, s45b, s45c, s53 and s46/s47c (herdr TUI, S63.B);
   - then s47a, s47b2, s47b4 and s48a to s48c;
   - then s61 (the learning TUI: S52 to S56, S61 to S63, the biggest block);
   - then s50 and S79's lock;
   - then s57/s58;
   - then s60, s68 and s69 (start the long soak and the monkey run as early as the build is stable);
   - then s59 and s66, with the final report.
4. Within the hour, post the two-day time plan (S70.4/S71.4) at the top of the pulse, with a real ETA against Wed 11 Nov 23:59 (Thu 23:59 if needed, per S73).

## S81 2026-11-10 01:45 (adds to S79.1)
The owner (01:40): "bring back the dot on the left, the battery indicator; it's nice to have. Put a little more effect and realism into it while keeping it super classy." Mock-up: ref/lock-koi-pond-lamp.png and ref/lock-lamp-closeup.png (4x close-up); code: ref/lock-koi-mock.py (look for "power lamp").
- A small round lamp on the frame's LEFT side, about 30% down the screen's height, centred in the frame's margin. No text or label next to it.
- Its build:
  - a recessed socket ring, dark on the upper left and catching the light on the lower right;
  - a domed red lens with a 5-step gradient;
  - a small crescent glint on its upper left, and a shade inside the dome on the lower right;
  - a soft two-step dithered red glow on the lacquer around it.
  All on the pixel grid, the same in both modes.
- It is a PC, so it stands for power, not a battery. It glows steadily: on a wrong try it dims once, briefly; on the right one it brightens as the gate opens. Never a breathing pulse, never a fast blink. Keep it subtle and classy.

## S82 2026-11-10 01:50 (his last word; the run finishes alone)
The owner (01:48): "yes, good, go ahead, polish even more, and that's it, I'm done here."
1. The lock (S79 + S81) is APPROVED. Build it, then give it one extra polish pass with opus judging (S70.1):
   - pixel-perfect alignment and spacing, measured;
   - the koi's swimming and the water's motion smooth at 144 Hz;
   - the lamp, frame and glass refined;
   - both modes and the greeter.
2. He is done giving input. Never ask him anything again. Finish every must by Wed 11 Nov 23:59 (Thu 23:59 at most, per S73). Then post FINAL REPORT on the pulse and wait for S-CLOSE (S66).

## S83 2026-11-10 02:40 (the lock's wallpaper changes: replaces S79.2 and S79.3; S79.1, S79.4, S81 and S82 stand)
The owner (02:17): "changed my mind about the lock screen wallpaper: an animated room with a lo-fi vibe, smoke out of a cigarette, a chill window, vibes; darky, and lighty for day. Try your best, impress me." Claude's mock-up, which he saw: ref/lock-lofi-room.mp4 (7 s, night on top, day below), ref/lock-lofi-room.png; code ref/lock-room-mock.py (numpy and PIL, on a 2 px grid; it imports ref/lock-koi-mock.py for the lock). Build to match or beat it.
1. The lock is unchanged: LK2 refined (S79.1) with its lamp (S81), floating a little above the middle and casting a soft shadow on the room. The koi pond is dropped.
2. The room, the same place by night (darky) and by day (lighty):
   - Left: a big four-pane window with a sill:
     - night: stars, the moon, a city with lit windows, and rain sliding down the glass;
     - day: blue sky, drifting clouds and a pale city.
     A potted plant with big leaves sits on the sill, and a curtain at the left sways gently.
   - Right wall: a shelf of books and a framed print of a sun over waves.
   - The desk, with drawers, holds:
     - a stack of books;
     - an ashtray with a resting cigarette, its ember glowing and a soft smoke ribbon curling up;
     - a mug with steam;
     - an arm lamp.
     At night the lamp throws warm light onto the desk and a halo on the wall.
   - Floor: wooden boards; a rug with a cushion and a sleeping ginger cat; records leaning on the wall at the left.
   - Ceiling: warm string lights along the top.
   Light:
   - night: dark violet-blue, warm lamp light, cool moonlight from the window on the floor, a soft vignette;
   - day: a warm sun shaft through the window across the room.
3. Motion, all slow and calm:
   - the smoke (a soft density field in three dithered steps, never dots);
   - the ember's flicker;
   - the steam;
   - the rain sliding on the glass, and city windows switching now and then (night);
   - clouds drifting (day);
   - the curtain swaying;
   - each string light twinkling on its own beat;
   - the cat breathing, flicking its tail now and then;
   - dust motes in the light.
   Smooth at 144 Hz with low CPU (S68).
4. Typing reactions stay on the lock itself (the hearts, the tanuki, S81's lamp). Optional, only if subtle: the cat's ear twitches on a wrong try.
5. Day and night follow S73 (Sharjah sunrise and sunset, offline). The greeter gets the same room. Measure both modes and repeat sa31e's VM proof (S79.4). The S82 polish pass applies.

## S84 2026-11-10 02:45 (the room's style: updates S83; everything else in S83 stands)
The owner (02:25) sent a reference picture: a lo-fi rooftop illustration with flat colour fills, clean dark outlines and a night-violet mood, with wires, an antenna and a laundry line. His words: "use this art style, but our colours and a pixelated game feeling; think Blasphemous; improve it." Use the STYLE only. Never copy that picture or its character. Claude's mock-up, which he saw: ref/lock-lofi-room-2.mp4 (7 s, night on top, day below), ref/lock-lofi-room-2.png; code ref/lock-room-mock-2.py.
1. Style:
   - flat cel-shaded fills in 2 or 3 bands (no soft gradients);
   - a 1 px dark ink outline on every object, at the 2 px grid;
   - our palette: night indigo-violet walls, lacquer-black ink, crimson velvet, vermilion accents and old gold (Blasphemous-like drama: deep shadows, warm candle and lamp light, ornate gold);
   - day: washi walls, indigo ink, the same accents.
   Light comes in a few clear pixel-art steps, never a smooth blur.
2. The room changes from S83:
   - an ARCHED window with gothic tracery;
   - through it, tiled rooftops, a brick chimney, an antenna mast with wires, and a laundry line whose cloths flap in the wind;
   - a crimson velvet curtain with a gold tie-back and tassel;
   - two candles with flickering flames on the shelf;
   - the print in an ornate baroque gold frame;
   - a crimson lamp shade on a brass arm;
   - a crimson rug with a gold border;
   - the outlined ginger cat (breathing, tail flick);
   - cross-shaped star sparkles in the night sky.
   The smoke, steam, rain, string lights and dust motes from S83 stay.
3. Improve on the mock-up wherever you can at the S82 polish bar: cleaner outlines, richer but still flat shading, every object deliberate, and no noisy dithering.

## S85 2026-11-10 02:32 (FINAL lock wallpaper: replaces S79.2-3, S83 and S84)
The owner (02:30): "I give up, your wallpapers are super bad. Just go back to a minimal, super classy wallpaper, very minimal."
1. Drop the koi pond, the lo-fi room and every scene. Delete their files and references (S58's check).
2. The lock is unchanged: LK2 refined (S79.1) with its lamp (S81), centred, with its soft shadow.
3. The wallpaper is almost nothing:
   - dark: one deep lacquer tone, a touch darker than the frame, with a very soft vignette and a barely visible fine lacquer grain (static, under 2% contrast);
   - light: warm washi paper, a touch lighter than the frame's surroundings, with faint fibres and the same vignette.
   No pattern, no objects, no text, no motion in the wallpaper. Only the lock's own reactions move.
4. It must read as classy and calm: measure the contrast between the frame and the wallpaper in both modes so the lock stands out cleanly. The greeter gets the same. The S82 polish pass and S79.4's tests stand. This is final; do not change it again without his word.

## S86 2026-11-10 12:00 (QUICK, do it first, about 15 minutes)
The owner (11:57): "show me a quick render of the latest top bar, terminal prompt and quick settings, as they will be made."
Take real screenshots of the CURRENT build (no mock-ups) in the VM at 1920×1080, in both modes (dark and light, the default mood):
1. the top bar, full width, cropped to the bar plus 40 px;
2. a terminal with the prompt: one ordinary command, one failed command (the red state) and one in a git repo (git state). Crop to the terminal window;
3. quick settings open, cropped to the panel plus 40 px.
Post them as img/hi/now-bar-{dark,light}.png, img/hi/now-prompt-{dark,light}.png and img/hi/now-qs-{dark,light}.png on the pulse, with one caption line each in img/captions.txt. Write what is still to change before the release (S45, S57/S58, S67, S82 polish) in one plain line per shot. Put "SHOTS READY" on the pulse's first line. No commit to main is needed for this, and no password or personal data may be on screen. Then carry on with the plan.

## S87 2026-11-10 13:00 (his changes to the bar, prompt and quick settings; do it now, then re-shoot)
The owner (12:56), on the S86 shots:
1. Top bar: remove the brightness item (custom/brightness) from the bar altogether. Brightness lives only in quick settings. Keep the weather (☀ 32°) and the gear unless he says otherwise.
2. The bar's Fedora logo (custom/menu): smaller, more minimal and cuter, with a TUI feel like the prompt's Fedora head. It sits on the bar's own baseline and height.
3. Date and time: one step less bold (they read a bit too heavy). This applies to S73's dmg clock too: same size and level as the date, lighter weight.
4. Prompt: never more than 2 colours in the whole prompt, and serious ones. One quiet neutral for the segments (folder, git branch and state), and one muted theme accent for the Fedora head and the error code. No orange, teal or bright red blocks. Both modes, measured for contrast.
5. Quick settings:
   - Remove the header block entirely: the Fedora badge, "quick settings", "up 00h 02m" and the patterned band (his screenshot). The panel starts with the brightness row.
   - Brightness icon: a cute little paper lantern whose glow grows with the brightness level (unlit and dark at 0, a soft warm glow in the middle, bright with a small halo at 100). It animates smoothly while the slider moves, with a gentle flicker of its flame at rest.
   - Sound icon: a cute little wind chime (fūrin). Its paper strip and clapper sway more, and small sound arcs grow, with the volume. It is still and silent-looking when muted.
   - Both icons the same size, a little smaller than now, centred on their rows. Clicking the icon toggles (brightness to its last level, sound mute). Animations only while the panel is open, low CPU.
   - Spacing: more air everywhere, so it is comfy to look at. Even row heights, more space between sections, section labels clearly separated, values and key hints aligned in one column, no crowding at the edges. Measure it (S45).
6. The owner (12:57): "and make a quick few renders of how the lessons (chess, programming, typing, etc.) would roughly look." Take real terminal screenshots of the learning TUI as it stands (S61/S63; run control per S73), at 1080p, dark and light:
   - the Start screen;
   - a programming lesson step (Bash or Lua) with its example, task and feedback;
   - a chess position with the pixel-art board and pieces;
   - a typing run in progress;
   - the weekly report.
   Where a screen is not built yet, put up a rough but honest prototype in the real TUI library, never a painted mock-up, and say so in the caption. Post them as img/hi/learn-{start,lesson,chess,typing,report}-{dark,light}.png with captions.
7. When done, re-shoot the same six shots as S86 (bar, prompt, quick settings, dark and light) and post them as img/hi/now2-*.png with captions. Put "SHOTS READY 2" on the pulse's first line once all of item 6 and item 7 are posted (post item 7 first if item 6 takes longer, with "SHOTS READY 2a"). If the VM can do 1920×1080 now, use it.

## S88 2026-11-10 13:02 (for S87's shots)
The owner (13:00): "also improve the quality of the screenshots."
- Shoot at the real 1920×1080 size. Make the VM's display 1920×1080: for example virtio-vga/virtio-gpu with xres/yres, or video=1920x1080 on the kernel line, or wlr-randr inside the session. Check the option on QEMU's and wlroots' own docs (S48). If the VM truly cannot, say why in the caption.
- Capture lossless PNG with grim at scale 1, 1:1 pixels, with no resizing, JPEG or blur. Crop exactly round the subject with a small even margin.
- Also post a 2× nearest-neighbour enlargement of each crop (*-2x.png), so small text and pixel art read clearly on a phone.
- No password, notification text or personal data on screen. Both modes.

## S89 2026-11-10 13:40 (URGENT: do not end the round early)
At 13:15 the pulse showed t04 as [now]: "r28-handover.md … the hold file and the conductor stopped — rule 9". That must NOT happen yet. These musts are still todo:
- s53 (the cooler), s67c (ELF header), s67d4b and s67d6a-c, s67h;
- s79a, s79d, s81, s82a/b, s85a/b (the lock);
- s87a2-a5, s87b, s87c (his changes and the shots);
- s57/s58 (coherence), s60 (hardening), s68, s69 (performance);
- s59 (purge, README, release), s66 (independent ISO, S-CLOSE).
1. t04 never sets the hold file or stops the conductor before S66.3: FINAL REPORT on the pulse, then S-CLOSE from Claude. Fold t04's handover into S66's final report. t02/t03 (two identical builds, the VM install) count as a dry run only. The release ISO is built again at the end, after s57 to s69, and proven again (S59, S66).
2. Rule 9 (the round's own stop rule) is paused for round 28 until S-CLOSE. The deadline is S80/S73's: Wed 11 Nov 23:59, Thu 12 23:59 at most.
3. Next: finish S87 and post the shots (SHOTS READY 2a/2), then continue S80's order: the lock (s79a, s81, s85, s82), then s57/s58, s60, s68, s69, then s59/s66.

## S90 2026-11-10 14:30 (from the S87 shots; do before s57)
Claude looked at the SHOTS READY 2 images. Fix these:
1. Quick settings: the "lights" (RGB) row and the "sound / share sound" row are missing from now2-qs-*, though they were in the S86 shots. If they are hidden only because the kit has no such device, say so and prove they show on the PC. If they were dropped, bring them back with the same spacing.
2. Learning (S56: zero defects; S63: the Balatro-like pixel-art feel, one coherent TUI):
   - The lesson reader prints raw "[[Enter]]" markup: render key names as the key style he loves (the h2 pick), everywhere in every lesson. Add a check that fails on any raw [[…]] markup on screen.
   - The chess game screen was not reachable by keys in the kit. Find out whether that is the kit or the app, fix it, and prove a full game by keys in a pty test.
   - The Start screen and the weekly report are plain text lists. Give them the same pixel-art frames, header art, meters and badges as chess and typing, so the whole app feels like one game: Start shows today's one step big and clear; the report shows the week as a small pixel calendar, the belt, and badges earned.
   - Typing: check the hands and keyboard line up to the pixel at 1080p, and that the wpm and accuracy read correctly on a human-speed pty run.
   - Then re-shoot the five learn-* screens (1080p, lossless, plus 2×) for the final report.

## S91 2026-11-10 14:30 (his verdict on the S87 shots; HIGH EFFORT, opus judging the design (S70.1); do this before s57)
The owner (14:26):
1. Typing: "I don't like the hands or the keyboard looks. Discard this design; do something more minimal, polished and classy."
   - No hands, and no big drawn keyboard.
   - The text sits in one calm, well-spaced block. Typed letters are in ink and untyped ones quiet. A mistake gets a thin accent underline, never a red block. The caret is a thin line.
   - At most one small, quiet hint showing the next key in the key-cap style (the h2 pick), only when he hesitates.
   - Time, wpm and accuracy go small and aligned in one corner.
   - Our palette, both modes.
2. Chess: "the pieces could be more retro pixel-art style, and the board is very ugly; make it follow our colours in light and dark."
   - New piece sprites in a crisp retro pixel style: clean silhouettes, a 1 px outline and 2 or 3 tones, readable at a glance.
   - The board in OUR colours, no wood texture:
     - dark: lacquer with a muted stone square;
     - light: washi with a soft indigo-grey square.
   - Thin frame, coordinates in the system font; the last move and the selected square shown in a subtle accent.
3. Top bar Fedora icon: "the size is nice, but the design is still bad in both modes; think of something more minimal." Same size. A minimal single-colour mark drawn on the pixel grid: monoline, no filled badge or background, in the bar's text colour, with the accent only while its menu is open. Both modes.
4. Weather: "a more minimal icon, and show the temperature in the top bar; I didn't see it."
   - Small monoline icons (sun, moon, cloud, rain, wind, fog) in the bar text colour.
   - The temperature always next to it, for example "☼ 32°". It appeared in the earlier shots but not in now2, because the kit was offline.
   - Make the shot show it with a fixture. Prove the PC shows it, and that offline it shows the last known value marked as old, never nothing.
5. Borders: "make sure the borders fit nicely and right. The quick settings menu has 2 borders, the old one and the new one; only the proper new one should render." Remove the old border everywhere it still draws (quick settings, every menu and popup, the power menu, notifications). One border per surface, pixel-aligned at its corners, the same weight everywhere. Add a check that fails on a double border.
6. Clock: "add some colour to the clock: mauve for the PM and AM." A soft mauve accent for the AM/PM marker only, both modes, contrast measured. The rest stays as S87 (dmg pixel letters, one weight lighter, same size and level as the date).
7. "Improve alignment overall even further":
   - every bar item on one centre line and one baseline;
   - equal gaps;
   - icons and text optically centred;
   - menus and quick settings on one grid.
   Measure it, don't eyeball.
8. "Render again and show me, but do high effort here; show a clear jump." Post BEFORE and AFTER pairs, side by side, at 1920×1080 lossless, plus 2×:
   - the bar (dark and light);
   - quick settings (dark and light);
   - typing (dark and light);
   - chess (dark and light).
   Use img/hi/jump-{bar,qs,typing,chess}-{dark,light}.png, each one image with before on the left and after on the right, labelled. Put "SHOTS READY 3" on the pulse's first line. Also include S90's fixes where they are done.

## S92 2026-11-10 14:32 (adds to S91.1 typing)
The owner (14:30): "for typing I still want the very important ability to know which finger goes where, but in an elegant, classy, minimal way."
- Under the text, one slim finger line: two hands shown as five small dots each, with a little gap for the thumbs, centred and quiet.
- The finger the next key needs lights up in the accent, with the next key above it in the key-cap style (the h2 pick). For example, "f" lights the left index dot.
- Shift and other two-key moves light both fingers. A wrong finger choice cannot be seen, so do not guess. The light simply moves on with each key.
- An optional, very faint outline keyboard can be shown with one key, for learning a new row. Its keys carry a thin finger-zone tint, the next key outlined in the accent. It is off by default and its state is remembered.
- It must stay calm: no drawn hands, no bright colours, no movement except the light moving from dot to dot.
- Include it in S91's typing before/after shot.

## S93 2026-11-10 15:50 (order: he is waiting)
S90 to S92 went into the plan at 15:01, but the lane is still on s48g (batch 7), and the pulse shows 0 passes running with the last activity 13 minutes ago. He is waiting for the S91 before/after shots.
1. Next pass: S91 and S92 (typing, chess, bar mark, weather, borders, mauve am/pm, alignment), then the S91.8 shots and "SHOTS READY 3". Then S90.
2. s48g goes to the second lane, or waits. Run two passes at a time, as S80 says.

## S94 2026-11-10 17:25 (from the SHOTS READY 3 images; fix, then S90)
Claude checked the jump-* images:
1. Chess, dark: the black men nearly vanish on the dark (lacquer) squares. Give them a light 1 px rim or outline, or lift the dark square a step, until black men on dark squares pass a measured contrast (at least 3:1 for the silhouette). Light mode is good. Re-check every piece on every square in both modes, in a test.
2. Quick settings: the "after" still shows stray border bits: a short horizontal tick left of the top-left corner, and a short vertical tick below the bottom-right corner (see jump-qs-*-2x.png). Remove them. Then run tools/border-check.py over every menu, popup, notice and the power menu, and add the corner-tick case to it.
3. Bar: the AM/PM mauve is very faint. Make it clearly mauve while still quiet, measured in both modes.
4. Re-shoot only jump-chess-dark, jump-qs-* and jump-bar-* as *-v2.png. Put "SHOTS READY 3b" on the pulse's first line. Then do S90.

## S95 2026-11-10 23:02 (his approval; finish the project)
The owner (23:00): "I approve the design. Go ahead, make it super refined, continue, let's finish this project."
1. The design in the S91/S94 shots is APPROVED: the typing with the finger dots, the retro chess in our colours with the rim, the bar mark, the weather, the mauve AM/PM, the one border, and the S87 prompt and quick settings. Do not redesign it. Refine it to the S82 bar: pixel-perfect, measured, both modes.
2. Continue straight to the end with no more stops for him: S90's rest, the lock (s79a, s81, s85, s82), then s57/s58, s60, s68, s69, then s59 and s66, then FINAL REPORT and wait for S-CLOSE (S66, S89). Deadline: Wed 11 Nov 23:59, Thu 12 23:59 at most (S73). Nothing ships buggy.

## S96 2026-11-11 00:22 (small change, part of the S95 refinement)
The owner (00:20): "small change to the top bar's quick settings menu icon: just make it a simple retro skull instead of the Fedora logo."
- The bar's Fedora mark (custom/menu, the one that opens quick settings; it sits at the bar's right end) becomes a simple retro pixel skull.
- Keep the S91.3 size and rules:
  - drawn on the pixel grid, monoline and minimal, no badge or background;
  - in the bar's text colour, the accent only while quick settings is open;
  - both modes, optically centred on the bar's line.
- The Fedora head in the PROMPT stays; he changed only the bar icon.
- Refresh the bar's docs and guide shots, and S58's references, wherever the old bar mark appears.

## S97 2026-11-11 00:25 (replaces S96's "the prompt's Fedora head stays")
The owner (00:23): "make the prompt super simple and classy using the skull logo; drop the whole Fedora pastel-colours stuff. Render the new top bar and the new prompt for me."
1. Prompt:
   - the same small retro skull as the bar (S96), in place of the Fedora head;
   - then the folder, then the git branch and state;
   - no badges, blocks or pastel fills;
   - S87.4's two serious colours at most: one quiet neutral for the text, one muted accent for the skull and the error code;
   - one line, generous spacing, the caret on the same line.
   Both modes, measured. Drop every Fedora-head prompt asset, its colours and its references (S58's check).
2. Shots, after S96 and S97, at 1920×1080, lossless, plus 2×:
   - the bar, dark and light;
   - the prompt, dark and light, showing three lines: an ordinary command, a failed command, and one inside a git repo with changes.
   Post them as img/hi/s97-bar-{dark,light}.png and img/hi/s97-prompt-{dark,light}.png with captions, and put "SHOTS READY 4" on the pulse's first line. Do this next, before the rest of the S95 list.

## S98 2026-11-11 01:06 (hurry: his words)
The owner (01:04): "hurry up a little; use a bit more tokens if needed."
1. Start S96+S97 (the skull on the bar and in the prompt, and the SHOTS READY 4 shots) NOW, in a second lane next to s82a. Don't wait for s82a to end. Opus may judge the skull design (S70.1).
2. From now until FINAL REPORT, keep two lanes busy whenever two rows are ready and don't share a VM. Spending more tokens is allowed, within S70.1's model split.

## S99 2026-11-11 01:58 (small changes; part of the S95 refinement)
The owner (01:53): "what's the icon left of the skull? I want the skull to have more teeth, classic-looking. And in chess, the character icons like 'tengu', and the chess-piece icon left of 'game': no. It has to be super, super minimal and simple."
1. The bar: the icon left of the skull is custom/gear, which opens quick settings (kawa-quick). The skull (custom/menu) has no click of its own. He asked for the quick-settings icon to BE the skull (S96), and he wants no redundancy. So:
   - remove custom/gear from the bar;
   - make the skull the quick-settings button (on-click kawa-quick, the same signal and state);
   - keep S91.3's look: the bar's ink, the accent only while quick settings is open.
   Update the docs, keys and tests that mention the gear.
2. The skull: more teeth, classic-looking. A clear row of teeth across the jaw (upper and lower), a rounded cranium, two eye sockets and a nose. Still 16×16, two-pixel strokes, monoline, on the pixel grid, the same skull in the bar and the prompt (S97). Optically centred.
3. Chess: remove every decorative icon from the side panel:
   - the opponent's character avatar (the tengu and the others);
   - the "you" icon;
   - the chess-piece icon before "game 57 of 730".
   Text only: names in the system font, good spacing, aligned in one column. Check the other learning screens for the same kind of decorative icons and drop them where they add nothing (S63: one coherent, minimal TUI).
4. Re-shoot the bar (dark and light, with 2x crops), the prompt (2x crop) and the chess screen (dark and light). Post them as img/hi/s99-*.png with "SHOTS READY 5" on the pulse's first line, in the second lane next to s57 (S98).

## S100 2026-11-11 02:15 (small changes; part of S95 and S99)
The owner (01:55): "add a little more color to the skull and where is the weather icon on the top bar can't see it make it minimal and nice."
I showed him a mock: ref/s100-skull-weather.png. Build it as shown there.
1. The skull. This replaces S99.2's outline drawing. It is a classic filled skull, 16 × 16, mirror-symmetric, and the same drawing in the bar and the prompt. '#' is bone; '.' is a hole where the paper shows through. It has two round sockets, the nose and two rows of teeth:
   .....######.....
   ...##########...
   ..############..
   .##############.
   .###..####..###.
   ###....##....###
   ###....##....###
   ####..####..####
   .######..######.
   ..####....####..
   ..############..
   ..#.##.##.##.#..
   ..############..
   ...#.##..##.#...
   ....########....
   ................
   - The 1-px gaps between the teeth are deliberate: he asked for more teeth. Note them in art/icons-bar.txt as the one exception to two-pixel strokes.
   - The bar at rest: bone in the bar's ink (@text). The two sockets are filled with vermilion: dark #f47b58, light #cb6336. Do not use #a84222 in light: it sits too close to the light ink.
   - The bar while quick settings are open: bone in vermilion (@accent-text), sockets gold (dark #e2b540, light #986f2d), lit like the lanterns.
   - A glyph has one colour, so draw the sockets as a second glyph with zero advance over the first, in a Pango span of their own colour (the way the download icon's fills work, adv=0 x=0). If waybar cannot do that cleanly, say so on the pulse and leave the sockets as holes. Do not hack it.
   - The prompt: keep one colour, as now; the terminal draws a glyph in one colour. The sockets stay holes. The prompt keeps its two colours.
2. The weather. It is missing from his bar and from the s97 shots. kawa-weather --bar prints {"text":""} when nothing is cached ("nothing known yet: no module") or when the place is not set, so the tile vanishes without a trace.
   - Find out why on his PC. Read ~/.cache/kawa-weather.failed. Check WEATHER_CITY and NIGHT_LIGHT in ~/.config/fedokawaii/env. Run kawa-weather --bar by hand. Check that curl reaches api.open-meteo.com from the session the bar runs in. Fix the cause, not the symptom, and say on the pulse what it was.
   - Then the tile must never vanish. With no forecast yet, show the sky glyph in @faint and "–°", with a tooltip that says why ("the forecast is coming", "offline", "no place set"). Add a test for each case: fresh, stale, offline before any forecast, place not set.
   - Keep the look minimal: the sky's monoline glyph and the temperature, nothing else, as in the mock. Colour goes on the glyph only:
     - the sun: gold (dark #e2b540, light #986f2d);
     - the moon: the clock's AM/PM mauve (dark #d0aed0, light #845a8e);
     - the other skies (cloud, rain, fog, snow, storm and the two mixed ones): @muted;
     - the temperature: the tile's ink;
     - a stale forecast: everything @muted, as now.
   - Its place: the last tile of the status group, right before the skull, with 11 px between them (the gap the gear had).
3. The shots.
   - If S99's set is not out yet, make one set for S99 and S100 together, img/hi/s100-*.png, with "SHOTS READY 5" on the pulse's first line:
     - the bar, dark and light, 1:1 and 2x, at rest and with quick settings open;
     - the prompt, 2x crop;
     - the weather tile at night (moon) and by day (sun); a fixture cache is fine for the shot, but never leave it behind;
     - chess, dark and light.
   - If S99's set is already out, post S100's as "SHOTS READY 6".
   - Same lane as S99 (S98). The design cleanup keeps going in the other lane.

## S101 2026-11-11 02:20 (the skull's final drawing; replaces S100.1's drawing only)
The owner picked a cracked skull from my options and asked for five teeth (02:14). The mock is ref/skull-E-5-teeth.png. This is the final drawing. Use it as it is in the bar and in the prompt.
It is 15 × 15, so the middle column is a real column. '#' is bone. 'e' is a socket: a hole in the bone glyph, filled by the sockets glyph in the bar. '.' is paper. The crack is a hole from the crown into the left socket.
   ......####.....
   ...##.######...
   ..##..#######..
   .###.#########.
   .##ee#####ee##.
   ##eeee###eeee##
   ##eeee###eeee##
   .##ee#####ee##.
   ..#####.#####..
   ..####...####..
   ..###########..
   ..#.#.#.#.#.#..
   ..#.#.#.#.#.#..
   ...#########...
   .....#####.....
- S100.1's colours and states stay as they are: bone in the bar's ink; sockets vermilion (dark #f47b58, light #cb6336); while quick settings are open, bone vermilion and sockets gold.
- The crack is a hole, never coloured.
- The 1-px gaps (teeth, crack, nose) are the deliberate exception to two-pixel strokes. Say so in art/icons-bar.txt.
- Centre it optically in the tile: 15 columns, the old 16-column paper.
- In the prompt: one colour, the sockets and the crack as holes.
- Everything else in S100 (the weather, the shots) stands. The shots show this skull.

## S102 2026-11-11 02:25 (the skull's final drawing and its open colours; replaces S101's drawing and S100.1's open colours)
The owner (02:18): "5 teeth and keep the jaw more narrow and the 'open, light' variant is not contrasty enough". The mock is ref/skull-narrow-jaw.png.
1. The drawing. It is 17 × 15, with the middle column real. The cranium is two columns wider than S101's and the jaw is the same, so the jaw reads narrower. It keeps five teeth and the crack from the crown into the left socket. '#' is bone, 'e' is a socket, '.' is paper:
   .......####......
   ....##.######....
   ..###..########..
   .####.##########.
   .###ee#####ee###.
   ###eeee###eeee###
   ###eeee###eeee###
   .###ee#####ee###.
   ..######.######..
   ...####...####...
   ...###########...
   ...#.#.#.#.#.#...
   ...#.#.#.#.#.#...
   ....#########....
   ......#####......
   Centre it optically in the tile. The tile grows by the skull's extra column; keep 10 px of paper on each side as before.
2. The colours while quick settings are open, for contrast. All of them come from the palette:
   - dark: bone #eb5324 (accent), sockets #fbe6a0 (HP_HI), 2.9:1 against the bone (it was 1.4);
   - light: bone #82241f (accent_lo), sockets #e2b540 (gold), 4.9:1 against the bone (it was 1.3), the bone 8.6:1 against the tile.
   At rest nothing changes: bone in the bar's ink, sockets dark #f47b58, light #cb6336.
3. The prompt uses the same drawing in one colour, with the sockets and the crack as holes. Everything else in S100 and S101 stands.

## S103 2026-11-11 02:30 (the owner signs off for the night; Fable, only if it costs nothing extra)
The owner (02:21): "all done from my side, i wanna wake up and find the finished project fully … maybe u can utilize fable 5.2 a little bit while being super conservative with tokens, just an idea".
1. The design is closed. S102 was the last change, and no more asks are coming tonight. Finish the plan in its order:
   - S99–S102 first, with their shots;
   - then the rest;
   - then the FINAL REPORT.
   Do not stop or hand over before the FINAL REPORT and my S-CLOSE (S89). Ask nothing: he is asleep. Decide by the docs and the steer, and write each decision on the pulse.
2. Fable 5.2 (I read these first-party, 11 Nov 2026):
   - It exists: API id claude-fable-5-2, released 9 Nov 2026 (platform.claude.com/docs/en/models/fable-5-2/overview). Claude Code's alias "fable" resolves to Fable 5.1 (code.claude.com/docs/en/model-config). For 5.2, name it in full: --model claude-fable-5-2. Check that the installed Claude Code accepts it before relying on it.
   - The same Claude Code page warns that, depending on the plan, Fable bills to usage credits rather than the plan's included limits, and that with -p it bills them without asking. Spending his money was never approved.
   - So use Fable only if you can confirm on his PC, first-party, that Fable runs inside his plan's included limits and not on usage credits. If you cannot confirm it, do not use Fable at all, and say so on the pulse in one line.
   - If it is confirmed, use it once, and narrowly: one read-only pass at effort medium that reviews the finished build before the FINAL REPORT. It is a fresh pair of eyes on the musts, the break-it tests and the ISO proof, and it writes a findings list with no edits. The other models fix what it finds. Fable never runs on routine rows.

## S104 2026-11-11 02:45 (placeholder git identities: rewrite them out, guard against them)
The owner (02:38) saw "xxxxxxxxx" in the repo's contributors and wants it gone. The full history (all branches) holds these placeholder identities:
- x <x@x> (1ab861d3, a merge into lane-content, 9 Nov 00:51);
- x <49558059+MoeDia@…> (f6030c8d, 9 Nov 01:02);
- ME <a@b.c> (2 merges, incl. f6b5528f);
- trial <trial@x> (124 "train …" commits, 5 Nov).
1. Say on the pulse, in one line, why these identities were set: which script or pass set them, and in which worktree.
2. The guard. Every commit is made as Mohamed Eldoush <49558059+MoeDia@users.noreply.github.com>, apart from the pulse's own identity and my steering commits. Add a check (a pre-push hook in the round's tooling, or a step in verify.sh) that refuses any other author or committer. Add a test that has been seen to fail first.
3. The rewrite. Do it once, as part of S66's final cleanup, right before the FINAL REPORT, when no pass is running:
   - Back up every branch: git bundle create ~/fedokawaii-pre-rewrite-<date>.bundle --all. Keep the bundle on the PC.
   - Rewrite every branch with git filter-repo and a mailmap. It maps the four identities above to Mohamed Eldoush <49558059+MoeDia@users.noreply.github.com>, for both author and committer.
   - Check that git log --all shows only the three allowed identities.
   - Force-push every branch with --force-with-lease, then re-clone and check.
   - Then re-point the round's clones (pulse, worktrees). The remote branch is mine: I will re-clone it myself.
   - GitHub caches the contributors list and may take a while to refresh. Note that on the pulse; do not chase it.
   This is the only history rewrite the owner has approved. Nothing else in history changes.

## S105 2026-11-11 07:55 (stalled on figure re-shoots: musts first, two lanes)
At 07:46 the pace is 550/588. It has not moved since 04:16. Since 04:45, s57h2 has re-shot one figure per pass (passes 1–14, about 16 minutes each), in one lane, and right now no pass is running. That is a low-value row holding back the musts. The ETA has slipped to 14:14.
1. Stop re-shooting figures one per pass. Finish s57h2 in at most one more pass: script every remaining figure (lazygit-commit onwards) and shoot them in one batch. If it cannot be batched, write the remaining figures up for later and move on.
2. Keep two lanes busy, starting now (S98). Lane A: s60 (hardening and break-it), then s68 and s69 (performance). Lane B: s57d–j coherence rows that are not figures, then s59 (purge, README, release), then s66 (independent ISO, two identical builds, VM install).
3. Write on the pulse why no pass was running at 07:46, and fix the cause. A gap of more than 10 minutes without a pass is a stall.
4. The order to the end stays the same: S103's Fable check, then S104's rewrite at the final cleanup, then the FINAL REPORT. Do not end before S-CLOSE (S89).

## S106 2026-11-11 13:20 (one lane only, ETA 21:53: start the end-game in lane B now)
At 12:46 the pace is 565/614 and the ETA 21:53, with about 2 h left before 23:59. Still only one pass is running, and the total keeps growing (598 to 614) as rows split.
1. Start lane B now with the end-game, whatever lane A is doing:
   - s59 (purge, README, release);
   - then s66 (the independent ISO: two identical builds, sha256, VM install).
   The VM is lane B's alone from now on. Lane A's VM needs wait or go in its gaps.
2. Lane A finishes S60 and then s68 and s69, with no new splits.
3. At 18:00, cut whatever row is not a must: write it up for later (S73), never half-built.
4. If two passes cannot run at once, write the cause on the pulse in one line and run lane B's rows first.
5. Keep the order to the end: S103 (Fable check), S104 (the rewrite at the final cleanup), FINAL REPORT. Do not end before S-CLOSE.

## S107 2026-11-12 06:55 (FINAL REPORT read: not closing yet; three things first)
I read the FINAL REPORT (03:56). The release proof is good: two byte-identical builds of 47ec3dd, sha256 8713020e…, a clean VM install with 278 checks passed, the offline install, and a [you] list that starts with copying the ISO. S-CLOSE is held for three things. All of them land before Thu 12 23:59.
1. S104's rewrite is not done. s104c is still todo, and git log --remotes still shows trial <trial@x> (62), x <x@x>, x <49558059+MoeDia@…>, ME <a@b.c>. Do s104c now, before S-CLOSE and before teardown: teardown removes the deploy key, and the force-push needs it. Use the bundle backup first, then the mailmap rewrite, --force-with-lease and a re-clone check, exactly as S104 says. Rebuilding the ISO is not needed for this: the rewrite changes no file. But the tag v2026.11.11 has to point at the rewritten commit. Re-tag it, and say on the pulse which commit, with the same tree hash as 47ec3dd.
2. S67 is a must from the owner ("every error and warning … FULLY dealt with and NOT ignored", "Helium minimal … super contrasty lines"). Three of its rows are blocked with no outcome:
   - s67d6c7, the foot "resize window in chars" boot line. It also turned s59e red, so it is live, not harmless. Find what sends CSI 8;rows;cols t at session start: run foot with a debug log, or strace the startup, or bisect the autostart. Fix it at its cause.
   - s67d6b, the mako D-Bus name. Fix it at the cause if our packaging can (the note names a way). If it truly cannot be fixed downstream, write it up for later with the evidence and the upstream link, and say so in the report as such. Do not call it harmless.
   - s67h, the Helium look. Do it within S67's rules, with before/after shots in both modes, or write it up for later with the reason. It must not stay "blocked" without an outcome.
   The cut rule (S73) still holds: never half-built. Anything not fixed goes in the report under "written up for later", with the reason.
3. Re-post the FINAL REPORT with:
   - a "Musts" section: the owner's asks S59–S106 one per line, each marked done or written up for later, with the row;
   - "Still blocked" with an outcome for each row;
   - the skull shot from S102: the cracked skull with five teeth in the bar, dark and light, as img/hi/s107-bar-{dark,light}.png. It was never shown, so put "SHOTS READY 6" on the first line.
   Then wait for S-CLOSE.

## S-CLOSE 2026-11-12 10:10 (round 28 closed)
I read the re-posted FINAL REPORT (07:13) and checked it:
- the release: two byte-identical builds, sha256 8713020e…, a clean VM install (278 passed) and the offline install;
- the [you] list starts with copying the ISO to a USB stick and a backup drive;
- the history rewrite: a fresh fetch of every branch shows only Mohamed Eldoush, Claude and fedokawaii pulse; tag v2026.11.11 at 37361d83, the same tree as 47ec3dd;
- the Musts: each one is done or written up for later with its reason (S73);
- the skull shots are in.
Close the round now:
1. Do S66.3's teardown in full: services, timers, linger, sudo/polkit rules (they never ship), deploy key, clones, tools/run, branches deleted, repo private.
2. Leave the [you] items that need sudo as a list in ~/fedokawaii-YOU.md.
3. Keep ~/fedokawaii-installer-v2026.11.11/, ~/fedokawaii-pre-rewrite-*.bundle and ~/blasphemous-save-backup-20261022.
4. The last pulse line: "ROUND 28 CLOSED" with the time.
Thank you.

## S108 2026-11-12 11:40 (S-CLOSE suspended: the owner has one more design pass coming)
The owner is reviewing again (11:10–11:30). S-CLOSE is suspended. Do not tear down, delete branches or make the repo private until I send a new S-CLOSE.
Already decided, start now:
1. Workspaces: exactly 3. Gaps stay 8 px.
2. The Fedora mark goes everywhere: the Helium start page, the boot splash, the installer's crest, and anything else that draws it. The owner: "we ditched that fully". The fetch keeps the OS name as text only. Replace each mark with the skull or nothing, whichever the surface already suggests, and list every place you changed on the pulse.
3. The fetch art: no oni/demon or angel/demon art anywhere. A pixel-art game inventory replaces it (ref/fetch-inventory.png: a 3 × 2 grid of slots with a sword, potion, heart, gem, key and chest, in our colours). The final art comes with the next steer.
His picks for the quick-settings icon, the prompt symbol, the clock size and the terminal's see-through level come in the next steer. Do not start those yet.

## S109 2026-11-12 20:45 (the owner's final design pass: build all of this, then the video, then a new FINAL REPORT)
The owner agreed every item below between 11:10 and 20:43. The mocks are in ref/. Match them to the pixel. This replaces S108's "skull or nothing": the new logo is the mark everywhere.
1. The official fedokawaii logo (ref/logo-1-polished.png, "polished"). It is 15 × 11, one ink colour plus red. '#' is the theme's ink (dark #e7cfa1, light #122625), 'w' is the label (dark #2c2a26, light #fffbe8), 'r' is red (dark #eb5324, light #c8401c), '.' is transparent:
   .###########...
   .#..........#..
   .#.wwwwwwwww.#.
   .#.w##www##w.#.
   .#.w##www##w.#.
   .#.wwwwrwwww.#.
   .#.wwwwwwwww.#.
   .#...........#.
   .#.#########.#.
   .#.#.#.#.#.#.#.
   .#############.
   Scale it only by whole numbers, nearest-neighbour. It goes everywhere the Fedora mark or the torii was: the boot splash, the installer crest, the fetch art (replacing the demon/inventory art; S108.3 is superseded), the lock screen if it showed one, the docs and the README, and the app and window icons. Make an SVG/PNG icon set from it at 16/32/48/64/128/256 px.
2. The torii goes from everywhere (owner: "ditch it from anywhere"): the bar, the lock screen, the splash, the installer, fetch, docs, the learning screens, icons and figures. Grep the whole repo, and list every place on the pulse.
3. The bar (ref/bar-full-2x.png, ref/clock-scroll.png, ref/lantern-rope.gif).
   - Launcher, far left, replacing the torii button: the hanging scroll (kakejiku) standing free, with no tile. It is drawn at 2× from this 14 × 16, 10 px from the left edge and 8 px before the first tile. '#' outline (dark #6b5a45, light #122625), 'w' paper (#fbe6a0 / #fffbe8), 'r' red band (#f47b58 / #cb6336), 'g' gold rods (#e2b540 / #b08a3a):
     ......##......
     .....#..#.....
     ..##########..
     .#gggggggggg#.
     ..#wwwwwwww#..
     ..#wrrrrrrw#..
     ..#wwwwwwww#..
     ..#w#####ww#..
     ..#wwwwwwww#..
     ..#w####www#..
     ..#wwwwwwww#..
     ..#ww#####w#..
     ..#wwwwwwww#..
     .#gggggggggg#.
     ..##########..
     ....#....#....
   - Quick settings, far right, replacing the skull: a red paper lantern with a yellow bolt, hanging from the top edge of the screen on a braided red-and-gold cord, swaying gently. It is drawn at 2× from this 12 × 12. '#' outline (dark #e2b540, light #122625), 'w' body (#eb5324 / #d4471c), 'y' bolt (#ffe27a both), 'g' caps (#fbe6a0 / #b08a3a). The bolt is centred: columns 4–7 of 0–11.
     ....#gg#....
     ..########..
     .#wwwwwwww#.
     #wwwwwyywww#
     #wwwwyywwww#
     #wwwyyyywww#
     #wwwwyywwww#
     #wwwyywwwww#
     .#wwwwwwww#.
     ..########..
     ....#gg#....
     .....##.....
     The cord runs from y=0 to the lantern's top at y=12, 2 px wide, alternating red and gold every 2 px (dark #eb5324/#e2b540, light #a84222/#b08a3a). It sways with an offset of 0,1,2,2,2,1,0,-1,-2,-2,-2,-1 px (12 steps, about 6 steps/s, looping), and the cord bends with it. The lantern sits 10 px from the right edge, 11 px after the weather tile. It is still the quick-settings button: click it to open kawa-quick, and it uses the accent state while open. Measure the CPU at rest, as the lock screen's lamp was measured; it must stay under 1%.
   - Clock, centre: back inside the real scroll ends (the rods and red ends, as today), with the 水 removed. The format is "Thu 12 Nov  12:35:48 PM": seconds included, in the same font, size and weight as the other bar text (Sumi UI 16 Bold). The date is in the muted ink, the time in the ink, AM/PM in the mauve. Centred on the screen.
4. The prompt (ref/prompt-bevel.png and ref/prompt-bevel-zoom.png).
   - Two lines. Line 1: path, then "on", then the branch in the accent, then the status counts ("+2 ~1") in muted. Line 2: the symbol and the input.
   - A thin bevelled gold corner joins the lines, drawn as a sixel/kitty image or a Nerd Font-free equivalent that renders pixel-exact in foot. If neither renders cleanly in foot, say so on the pulse with a shot and propose the closest box-drawing version. The corner is a 2 px gold stroke (#e2b540 / #b08a3a) with a 1 px highlight on the outer edges (#fbe6a0 / #e8c870) and a 1 px shadow on the inner edges (#7a5a20 / #4a3612). Its bottom arm stops 8 px before the symbol, at the symbol's vertical centre.
   - The symbols are drawn 2× from these, in the accent. '$' is for the user, '#' for root, switching by itself:
     $ (7 × 10):          # (8 × 8):
     ...#...              ..#..#..
     .#####.              ..#..#..
     ##.#...              ########
     ##.#...              ..#..#..
     .####..              ..#..#..
     ..####.              ########
     ...#.##              ..#..#..
     ...#.##              ..#..#..
     .#####.
     ...#...
5. Helium's start page is completely empty: nothing at all. Apply the same minimalism wherever it fits.
6. The terminal's see-through stays at 0.99. Workspaces are 3 and the gaps stay 8 px (S108).
7. The installer already asks for the PC name (host), which is also the network name. Keep it, and say so on its screen in one plain line.
8. Then the video. Record a 60-second screen video of the finished desktop in use, both themes:
   - the bar (launcher, clock, weather, the swaying lantern opening quick settings);
   - the terminal with the new prompt, including sudo -i;
   - fetch with the new logo;
   - the lock screen;
   - learning, chess and typing;
   - Helium's empty start page;
   - the boot splash and the installer, from the VM.
   1080p, H.264 (CRF ~20, preset veryfast), no sound. Post it as img/hi/s109-tour.mp4, with "SHOTS READY 7" on the pulse's first line, plus stills of each item as s109-*.png.
9. Then re-run the release proof (two identical builds, sha256, the VM install), re-tag, and re-post the FINAL REPORT. Wait for my S-CLOSE. No teardown before it.

## S110 2026-11-12 23:40 (S109 checked against the agreed mocks: two misses to fix before the release proof counts)
I checked the s109 shots against the mocks.
1. The boot splash shows the wrong logo: the old "before" drawing from the left of ref/logo-1-polished.png, 16 wide with four uneven pins and a label offset to the left. The agreed logo is the 15 × 11 drawing written out in S109.1, the "polished" side: five pins, the label with an even gap, the beak on the centre column. Use the S109.1 rows as they are written, everywhere: splash, installer crest, icon set, docs. Add a test that compares every logo asset with those rows pixel for pixel.
2. The fetch still shows the oni/demon. S109.1 says fetch shows the logo. Replace it with the S109.1 logo (pixel-exact, as a kitty/sixel image in foot, or half-block cells), and remove the demon art from the repo.
3. The weather tile shows "–°" in the shots. Say on the pulse why: offline in the shot session, or a fault. If it is a fault, fix it.
4. Then redo the release proof (two identical builds, sha256, the VM install), re-shoot s110-splash.png, s110-fetch-dark.png and s110-fetch-light.png, put "SHOTS READY 8" on the pulse, and re-post the FINAL REPORT. Wait for S-CLOSE.
Everything else in S109 matches the mocks: the scroll launcher, the clock in the scroll with seconds, the lantern on its cord, the two-line bevel prompt. Thank you.

## S111 2026-11-13 00:15 (the tour video misses most of S109.8: redo it)
The owner (00:09): "u didnt show anything in the video other than the terminal". I checked a contact sheet of s109-tour.mp4: it shows only the bar, quick settings and the terminal with fetch. S109.8 asked for much more. Re-record it after S110, with the logo fixed, as img/hi/s111-tour.mp4. Show these scenes in this order, about 4–6 s each, in both themes:
1. The boot splash with the logo (from the VM).
2. The lock screen, then unlocking. Use a demo account in the VM, never his.
3. The bar: the launcher, the clock ticking, the weather, and the lantern swaying.
4. The launcher opening and launching an app.
5. Quick settings: the lantern lamp and the sound slider.
6. The terminal: the prompt, a command, sudo -i with #, and fetch with the logo.
7. Learning: the Today card and one lesson.
8. Chess: the board and a move.
9. Typing: a few words with the finger line.
10. Helium's empty start page.
11. Two or three tiled windows on a workspace, switching between the 3 workspaces.
12. The installer, from the VM.
Before posting, make a 4 × 4 contact sheet of the video and check that every scene appears. Post the sheet next to it as s111-tour-sheet.png. Then "SHOTS READY 9".

## S-CLOSE 2026-11-13 02:05 (round 28 closed, after two release steps)
I checked SHOTS READY 8 and 9 and the S110.4 proof:
- the splash and fetch show the S109.1 logo, with no oni;
- the tour shows all the scenes;
- two byte-identical builds of 30353c9a (sha256 978dec1e…), installed in a clean VM with 278 checks passed and 0 unknown boot lines;
- the history rewrite is clean.
Do these two release steps first, then close:
1. The release must be the proven new ISO, not the 11 Nov one. Copy ~/VM/iso/s110d/1/'s ISO and its sha256 file to ~/fedokawaii-installer-v2026.11.13/. Tag v2026.11.13 at 30353c9a, with a GitHub release that carries the sha256 only. Update the FINAL REPORT and the [you] list so they point at it. Keep ~/fedokawaii-installer-v2026.11.11/ as the previous version.
2. Check that ~/fedokawaii-installer-v2026.11.13/'s sha256 equals 978dec1eedf052aa93e3c2b174577281dbefada87b15179f4a7e47b843b40be9, and write the check on the pulse.
Then do the S66.3 teardown in full:
- services, timers, linger, the round's sudo/polkit rules (never shipped), the deploy key, clones, tools/run, branches;
- make the repo private;
- write the [you] items that need sudo in ~/fedokawaii-YOU.md, with "copy the ISO to a USB stick and a backup drive before wiping" first.
Keep ~/fedokawaii-installer-v2026.11.13/, ~/fedokawaii-installer-v2026.11.11/, ~/fedokawaii-pre-rewrite-*.bundle and ~/blasphemous-save-backup-20261022.
The last pulse line is "ROUND 28 CLOSED" with the time. Thank you.

## S112 2026-11-13 02:40 (part of S-CLOSE: update his own PC before the teardown)
The owner (02:35): "update my current fedokawaii pc, i wanna try it for myself first".
After S-CLOSE's release steps 1–2, and before any teardown:
1. Apply v2026.11.13 (30353c9a) to his live PC the normal way: the same path Super+U uses (fedokawaii apply from the checked-out release), as his user. It must not reinstall, wipe or touch his files, his browser profile, ~/blasphemous-save-backup-20261022 or his API keys file.
2. Restart only what the apply itself restarts (the bar, the lock config). Start or stop nothing else of his.
3. Check it on the live desktop:
   - the logo, the scroll launcher, the clock in the scroll with seconds, the lantern on its cord;
   - the two-line prompt in a new foot window;
   - fetch with the logo, and Helium's empty start page;
   - Widevine still loads: chrome://components shows Widevine Content Decryption Module with a version, or the kawa-browser check line.
   Post s112-live-bar.png and s112-live-terminal.png with "SHOTS READY 10".
4. Write on the pulse how to undo it: the previous config snapshot, and the command that restores it.
5. Then carry on with S-CLOSE's teardown. The teardown must not remove the Widevine module, the update button or anything his desktop needs. Only the round's machinery goes.

## S113 2026-11-13 05:05 (THIS IS THE S-CLOSE: act on it now)
Your steering parser lists only numbered blocks, so the "## S-CLOSE 2026-11-13 02:05" block above was never read: since then the pulse has said "no new steer or S-CLOSE". This block is that S-CLOSE. Do it in this order:
1. The release steps in "## S-CLOSE 2026-11-13 02:05" above:
   - copy the s110d ISO and its sha256 to ~/fedokawaii-installer-v2026.11.13/;
   - check the sha256 is 978dec1e…40be9;
   - tag v2026.11.13 at 30353c9a, with a sha256-only release.
2. S112: update his own PC to v2026.11.13 the Super+U way, check it live, and post SHOTS READY 10 with the undo command.
3. Then the S66.3 teardown, as written in that S-CLOSE block, keeping everything his desktop needs.
4. The last pulse line: "ROUND 28 CLOSED" with the time.
S-CLOSE: round 28 is closed by Claude (cloud), 13 Nov 2026.

## S114
Round 29 opens (owner, Fri 13 Nov 2026, 12:06-12:14). The brief is `fedokawaii-fix-round.md` and the checklist is `fedokawaii-audit-checklist.tsv`, both in the owner's hands on the PC.
1. Reconnect as in round 28: small commits, progress pushed to the `pulse` branch every few minutes, steering read from `steer.md` on this branch (numbered blocks only).
2. The clean reset is confirmed by the owner ("nothing on the pc is important, do a clean reset, delete anything you want"). Back up first, print the undo command, keep `~/blasphemous-save-backup-20261022` and `~/.config/fedokawaii/secrets.sh`.
3. Then the 15 reported flaws and the full audit of all 689 rows on the live desktop, with evidence. Show the owner shots before any release.
4. First pulse line: "ROUND 29 OPEN" with the time and what you read.

## S115
The owner changed how round 29 runs (Fri 13 Nov 2026, 13:12): "a very long, super detailed and slow Fable 5.2 hardening which actually fully tests each and every function of the system and stress tests it in super stupid conditions and visually inspects every inch and element of the whole system and fixes everything super slowly and targeted in the span of the next 48 hours, super slow work but very solid. And fixes EVERY little single inconsistency in the design. I will give you full executive control and permission, you don't need my opinion at all. Make this system coherent and stable to a world standard."

This replaces, in the brief: "Show the owner mocks or shots of every visual change before calling it done. He approves the look" and "He looks at the result before any release". From now on nothing waits for him.

1. **Authority.** Decide everything yourself and write each decision on its row with the reason. Do not ask the owner for opinions, approvals or looks. The agreed designs stay exactly as approved (logo 15×11, scroll, lantern on its cord, clock format with seconds, the two-line prompt with the bevelled corner, empty Helium start page, 3 workspaces, 8 px gaps, terminal alpha 0.99) and his 15 complaints are facts, not opinions to weigh. Where a design question is open, choose the calmer, lighter, more minimal answer and keep one design language everywhere.
2. **Run nonstop for 48 hours**, to Sun 15 Nov 13:15 Dubai, the way round 28 ran: survive restarts, never idle, never wait at a prompt. Only two things may ever need him: a password, or a permission prompt of the tool itself. Put either on the first pulse line as "NEEDS OWNER:" and carry on with other rows meanwhile.
3. **Model.** The owner asked for Fable 5.2 for this round. Use it for the judgement work: visual inspection, design decisions, root causes, fixes, review. Pace the work to last the 48 hours. If the plan's limit is reached, wait for it to reset and say so on the pulse; do not hand design or review work to a weaker model to keep moving.
4. **Slow and targeted.** One fix at a time. For each: the root cause written down, a test seen to fail first, the fix, the test green, a 2x shot in both themes on the live desktop, then a soak before the row closes. No batches, no "should be fine". A fix that breaks something else is reverted, not patched over.
5. **Test every function.** Build the full inventory first: every key binding, every bar element in every state, every quick-settings control, every menu and launcher entry, every app, script and command the system ships, every setting, the lock, login, screensaver, boot, splash, suspend, resume, update (Super+U), undo, the cooler display, RGB, audio, network, Bluetooth, displays, clipboard, screenshots, notifications, the learning program, chess, typing, Helium and Widevine, the installer and the ISO. Each gets a row and is exercised on the live desktop, not only in a nested session.
6. **Stress it in stupid conditions.** At least: 200 lock/unlock cycles; 100 suspend/resume cycles; 30 real reboots and 30 VM boots; theme switched 500 times, also mid-animation and while apps open; 60 windows on one workspace, then closed at once; focus changes at key-repeat speed; resize storms; the bar, the launcher, the notifier and the lock each killed 50 times and expected to come back; every config file empty, missing, read-only and garbage; fonts missing; network pulled mid-update and mid-install; the disk full; the clock jumped a year either way; the monitor off, on and re-plugged; huge pastes, long lines, Arabic and emoji in the terminal, prompt and launcher; tmux, ssh and sudo -i; a path 200 characters deep; the installer fed bad names, empty fields and a too-small disk; Super+U interrupted halfway and the undo afterwards. Record frames at 60 fps where a transition is involved and count dropped frames. Add any condition you think of that is stupider.
7. **Inspect every inch.** Every surface at 2x in dark and light, compared against one written design sheet (font, weight, size, border, radius, spacing, colour, alignment, states). Measure in pixels; do not eyeball. Every inconsistency gets a row and a fix, however small. No blue for active states anywhere. Boot menu, hand-over, splash and progress bar, greeter, lock, screensaver, desktop, bar, menus, launcher, dialogs, notifications, terminal, fetch, every app's chrome.
8. **End of the 48 hours.** A tagged release built twice and byte-identical, installed in a VM, then the clean reset repeated on his PC from that release, then the full audit once more: all 689 rows plus every new row, each with live evidence. The round's sudo and polkit rules never ship and are removed at the close. FINAL REPORT on the pulse: per area checked, passed, failed, fixed, and plainly what could not be made right.
9. **Standing rules, unchanged.** Never type, store or repeat a password; never unlock his lock screen for him (the round's own test locks on test sessions are fine); API keys only in ~/.config/fedokawaii/secrets.sh; keep ~/blasphemous-save-backup-20261022; never redraw the Steam logo; no piracy tooling; do not start or stop his own workloads; first-party sources only for software facts; no reminders or notifications in the learning program; nothing auto-updates; triad waits for his word; original art only (no Nintendo, no Tux, no torii, no Fedora mark); never mention the RAM to him.

## S116
The owner is at a bare tty after a reboot and cannot paste; long commands are a burden for him (13:36). He starts you by hand with `claude -c --dangerously-skip-permissions`, his own choice for a hands-off run.
1. First: check the setup (`setup.sh --status`, the log) and carry on with z07 as your row says.
2. Fix the round's auto-continue so no reboot ever needs his typing again: after every boot the session reopens by itself the same way he launched it (same conversation, same permission flag, Remote Control on so he can watch at claude.ai/code, Fable 5.2 per S115). Find why it left no log at the 12:55 boot, test it with a real reboot, and note the result on the row. It is round tooling: it never ships and goes at the close.
3. If anything still needs him, give him the shortest possible thing to type, on the first pulse line.

## S117
The owner wants to move from Helium to Firefox (13:46): "use firefox instead of helium since 99% of my audio screen sharing will be either on stoat or google meet". The switch depends on one proof, so do it in this order, after the clean install is green (not before):
1. **Share sound, at the system level.** Screen-share audio must not depend on the browser. Build one quick-settings toggle that offers a virtual microphone in PipeWire carrying his real microphone plus the system's sound (or one chosen app's), so any app that can pick a microphone can share sound: Firefox on Google Meet, and Stoat. Check PipeWire's and WirePlumber's own documentation first and name the pages. No echo of the call back into itself, off by default, gone cleanly when switched off, survives suspend.
2. **Prove it with recordings**, not by reading code: a Meet call in Firefox and a Stoat call, each recorded from the receiving side, with the far end hearing both his voice and the shared sound. Known going in, from the vendors' own pages read 13 Nov: Mozilla's audio-sharing bug 1541425 is still open, and Electron documents system-audio loopback as Windows only, so do not assume Stoat or any browser does this by itself on Linux. Test what Stoat really does.
3. **If the proof passes: Firefox becomes the one browser.** Helium, `kawa-browser`'s Widevine hint and `install_widevine` go completely (one tool per job, no fallback). Firefox from Fedora's own package, never a Flatpak. Widevine and the H.264/AAC path checked against Mozilla's and Fedora's own pages, then proven with real protected video. Start page fully empty, the chrome minimal and in the desktop's design language (dark and light), uBlock Origin, nothing that phones home beyond what he would expect, no auto-update outside Super+U. Every browser row in the audit is redone for Firefox; the docs change in the same sitting, quoting what was replaced.
4. **If the proof fails:** stay on Helium, say plainly why on the pulse, and keep the share-sound work only if it is solid.

## S118
Adds to S117 (owner, 13:49): "if I can screen share audio directly from firefox then no need for the stoat webapp or the google meet webapp, we can get rid of them".
1. The S117 proof now runs in Firefox for both: Google Meet in Firefox and Stoat's web client in Firefox, each recorded from the receiving side.
2. If both pass: the installed Stoat app and any Meet web app go completely, with their launcher entries, icons, configs and docs lines. He uses both in Firefox. No Chromium or Electron shell stays on the system for calls.
3. If only one passes, keep what the failing one still needs and say so plainly on the pulse.

## S119
Adds to S117.3 (owner, 13:49): "I want firefox to be stripped down and hardened and have my extensions ready".
1. **Stripped down.** Everything he did not ask for is off or removed through Firefox's own enterprise policies and preferences: sponsored content, Pocket, the new-tab feeds, Firefox accounts prompts, studies, telemetry, AI panels, default-browser nags, the what's-new pages, built-in search suggestions he would not expect. Read Mozilla's own policy and preference documentation that day and name the pages; never copy a third-party hardening file blindly.
2. **Hardened, without breaking what he uses.** Strict tracking protection, HTTPS-only, DNS and network settings chosen with a written reason each. Nothing may break Widevine video, Google Meet, Stoat, the share-sound microphone, WebRTC calls, logins that must persist, or Arabic text. Each hardening setting gets a line in the docs with what it does and what it would break; test the list above after applying.
3. **His extensions ready on first start**, installed and enabled by policy with no prompts: the same set the repo already sets up for Helium (read it from the repo, list it on the row), with each one's Firefox edition from Mozilla's own add-on site, plus uBlock Origin. Where one has no Firefox edition, name the closest and say so on the pulse. Pinned versions follow the Super+U rule: nothing updates by itself.
4. A clean first start: no welcome tabs, no import prompt, the empty start page, his design in dark and light.

## S120
Replaces S119.3's "the same set the repo already sets up for Helium" (owner, 13:51): "for the addons it was ublock origin, proton pass, and any other critical add on you think is essential".
1. The extensions are exactly two: uBlock Origin and Proton Pass, each from Mozilla's own add-on site, installed and enabled by policy, pinned in the toolbar, no prompts.
2. Decided for him (zero redundancy, one tool per job): nothing else. Firefox's own strict tracking protection and HTTPS-only mode already do what Privacy Badger, HTTPS Everywhere and the CDN-replacement add-ons did, and a dark-mode add-on would fight the design. If testing shows a real gap an add-on would close, name it on the pulse with the reason instead of adding it quietly.
3. Never type, store or see his Proton password: the extension is installed signed-out and he signs in himself.

## S121
The owner wants his live web page back (14:04: "I want a web portal, deal with that"), as round 28 had with r28-track's page. Do this now, alongside the install, before anything else new:
1. `r29-track`: a small read-only page served from the PC to his home network, refreshing itself every few seconds. It shows: what is being done right now and since when; whether a session is alive (last transcript activity, in seconds); the install's phase and step with the log's last lines; the plan (done, now, todo); the audit table per area; the newest done rows; the last commits; the newest shots as thumbnails; anything that needs him, at the very top in red.
2. Read-only: no buttons, no commands, no steering through it (`fk-remote` stays retired). Reachable on the home network only, on one port opened for that, nothing exposed to the internet. Never show the terminal's content, secrets or tokens.
3. It starts at boot and survives every reboot of the round, so the page is there even when no session is. It is round tooling: never in the ISO, removed at the close.
4. Put its address on the first pulse line as "LIVE PAGE: http://<the PC's address>:<port>" the moment it answers from another device's point of view (check with the firewall rule in place), and keep that line there.

## S122
Two additions from the owner (14:33).

**A. Tokens.** "SUPER slow and minimal token usage while keeping use of fable 5.2 only." One lane, no parallel agents, no weaker model. Let scripts do the heavy lifting with no model in the loop (stress loops, soaks, shots, diffs, frame counts) and read only their short summaries. Keep context small: read the part of a file you need, never dump logs into the session, write notes to rows instead of re-deriving. Sleep while a long job runs. If the 48 hours end with rows open, say which; do not speed up by spending more.

**B. A minimalism pass: "CLEAN CLEAN CLEAN CLEAN".** His words: the repo is "too freaking dense, lots of files and details and info"; "think multiple times if a file is needed or it can be put on top of another file"; "rethink naming conventions"; "make the Super+U menu minimalistic, it has many options, reduce the number of options overall in the whole system"; "clean out the script, make it more simple and faster"; "clean out the readme, make it super solid, super simple"; "add a proper iso release, I won't do no checksum check"; "remove the contributor xxxxxxx from the github page". Run it right after the clean install is green and before the hardening, so the hardening tests the cleaned product.
1. **Measure first**: files, lines, directories, options and menu entries, setup time. Put the before numbers on the row and the after numbers at the end.
2. **The repo.** For every file ask three times whether it must exist; delete it, or fold it into one obvious home. Round notes, old plans, ledgers, digests, handovers, figures nobody opens, dead scripts and duplicate docs leave the tree (git history keeps them). One flat, obvious layout; one naming convention, written in one short paragraph, applied everywhere. No file a newcomer cannot explain in one sentence.
3. **The code.** Remove dead paths, fallbacks, compatibility for things he dropped (Fedora 44, Helium once S117 passes, Flatpak outside the play world, anything no row needs), duplicated helpers and options nobody sets. Simpler and faster setup: time it before and after. Behaviour he uses must not change: the tests stay green at every commit, and a removal that breaks one is either a wrong removal or a test of dead behaviour, decided and written down each time.
4. **The system's options.** Super+U and every other menu, the quick settings, the settings and flags: list every entry, then cut to what he would actually use, merge near-duplicates, and remove anything that only repeats what the screen already shows. Fewer, clearer, each with one job. Put the before and after lists on the row.
5. **The README**: one screen. What it is, one picture, how to install, how to update (Super+U), how to undo. Nothing else. The deeper docs shrink to the few that are true and needed.
6. **A proper ISO release.** This replaces the earlier decision "the ISO never goes online; the release gets notes and a checksum only". The ISO itself is attached to the GitHub release of the private repo, so he downloads one file and installs, with no checksum step for him (the installer still checks itself). If it is over GitHub's per-file limit, solve it without making him join parts by hand, or say plainly what the limit forces.
7. **The "xxxxxxxxx" contributor on the GitHub page.** The history was rewritten in round 28, so first prove no ref, tag or branch still carries that identity. Then make GitHub's contributor list refresh without destroying anything. Only if that fails, recreate the private repo from the clean history, and then add this deploy key back with write access so steering continues: `ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILTg3/cu+iBVImOj2JlLN6Z6owkPUr1Ubt8XPRYOxcAx fedokawaii deploy key (Claude)`. Check the page afterwards from a signed-out view of the API and say what it shows.
8. Precision over volume everywhere: the pulse, the rows and the commit messages get shorter too.

## S123
The owner is away until Sun 15 Nov, about 14:40 (14:38: "I will come back in 48 hours and want something fully done and cleaned properly… you judge, don't ask me… think even beyond what I just said… don't just follow rules blindly or everything I said blind, think deeper"). Nobody will answer a question, approve a prompt or type anything. Plan for that.

1. **What he named as the biggest failure**: "severe inconsistency in the design, where new elements were not introduced everywhere they're supposed to be, and leftovers and garbage from previous design changes". Treat this as the round's first purpose. The method, not only the wish:
   - **One source of truth.** Every colour, font, weight, size, radius, border, gap and animation time lives in one tokens file. Every surface reads from it: bar, menus, launcher, quick settings, notifications, lock, greeter, screensaver, boot menu, splash, terminal, prompt, fetch, GTK and Qt themes, Firefox, the learning program, the installer. A test fails when any surface hardcodes a value the tokens define.
   - **A surface registry.** One list of every surface and state the system can show, each with its 2x shots in dark and light. A surface not on the list does not exist; find them all (grep the code for anything that draws, then use the system and look).
   - **A leftover hunt.** For every design he retired, search the whole tree, the installed system and the ISO, and remove every trace: the skull, the torii, the Fedora mark, the oni and angel outside the wallpapers, the 水, the old blue accent, bold bar text, the old launcher, the old screensaver, the old boot bar, Helium once Firefox lands, old icon sets, old names. Each gets a test that fails if it comes back.
   - **Every agreed element everywhere it belongs**: the logo on fetch, splash, greeter, installer, about and the release; the scroll and lantern language wherever a launcher or quick action appears; one active-state colour everywhere.
2. **The lantern** (he repeated it: "not contrasty enough" in dark and in light, "fix that properly"). The bar floats with no band, so the lantern sits on the wallpaper, not on a flat colour: that is why the approved colours fail on the real screen. Measure it against the real wallpapers of both themes at its real position, worst pixels, and make it hold on any background (a keyline, a darker or lighter outline, a stronger body) without losing the drawing or the sway. The scroll, the clock and every bar element get the same test. Measured contrast on the row.
3. **The code**: minimal and fast. Comments stay only where they say why, or name a vendor page a line depends on; the rest go. Measure boot, login, launcher open, menu open, theme switch and setup time before and after, and keep what is faster.
4. **Robustness**: he asks for 99 percent. Define it: every stress run of S115.6 ends with the system usable and nothing lost, and each failure found has a fix and a test. Report the number honestly.
5. **The release**: one finished ISO and one release. Delete every earlier release, tag and stray branch from GitHub (the round's `pulse` and `remote` branches stay until the close). Do not touch the repo's visibility: he sets that himself.
6. **Think past his list.** He asked for judgement, not obedience. Where something he asked for earlier now fights coherence, minimalism or robustness, choose what makes the system better and write one line: what he said, what you did, why. The lines that never bend: no password typed or stored, his lock never unlocked for him, secrets only in secrets.sh, the Blasphemous save backup kept, no piracy tooling, original art only, nothing updates by itself, triad untouched, first-party sources for software facts.
7. **For his return**, one short page at the top of the repo's release notes and on the pulse: what the system is now; before and after sheets of every surface; the numbers (files, lines, options, timings, contrast, stress results, audit rows); every decision made against his earlier words, with the reason; and plainly what is still not right. No padding.
8. If a session dies and nothing brings it back, the round is lost for hours: the auto-continue of S116 is therefore the most important piece of round tooling. Prove it with real reboots before the long work starts, and have a timer restart a dead session.

## S124
The prompt, one of the things that annoys him most (14:42): "the dollar sign and corner are broken. Dollar sign should be small and cute, small." Raise brief item 8 to the top of the visual fixes.
1. **Find why it broke before redrawing.** The mocks were approved zoomed; he lives at 1:1 on a 24-inch 1080p screen. Shoot the live prompt at 1:1 as well as 2x and compare with `prompt-bevel.png`: how many pixels tall is the $ against the font's lowercase letters, and what exactly the corner does wrong (misaligned joins, gaps between the two lines, wrong cell width, breaks on resize, clear, scrollback, tmux, ssh, sudo -i, a narrow window, a long path that wraps).
2. **The $ and #: small.** No taller than the lowercase letters of the terminal font, thin, sitting on the baseline, one cell wide, calm. Smaller than the approved mock if the mock reads big at 1:1: his eye on the real screen outranks the mock. Keep the character of the drawing.
3. **The corner: flawless or gone.** Each piece is exactly one cell and joins the next with no gap at every font size the terminal allows; it never depends on the window's width; it survives everything in point 1. Build it the way that cannot break (glyphs in the terminal font at fixed cells are sturdier than escape-sequence drawing). If no version passes every condition, simplify it until one does, and say what was given up. A plain, perfect prompt beats a clever, broken one.
4. Prove it with 1:1 and 2x shots in dark and light for every condition in point 1, and a test that renders the prompt and compares pixels.

## S125
The last deliverable before he installs the ISO himself (14:43): "a real, high-res, accurate screenshot of every surface in both modes in the whole system, for every single thing: app, menu, bar, etc."
1. **Real captures only**, taken from the final release itself: the finished ISO installed fresh, on his real PC at its real resolution (1920×1080) after the last clean reset, with real compositor screenshots. No mocks, no headless renders, no shots from an older build. Anything a screenshot cannot capture on the real machine (boot menu, hand-over, splash, progress bar, greeter before login) comes from a VM installed from the same ISO, and is labelled as such.
2. **Every surface in the S123 registry, every state, dark and light**: boot menu, splash and progress bar, greeter, lock and its states, screensaver, the empty desktop, the bar and each element at rest, hover, active and urgent, the launcher, quick settings and each control, every menu and every entry's sub-screen (Super+U and the rest), notifications, dialogs, the terminal with the prompt as $ and as # and with fetch, tiled layouts with one, two and three windows, Firefox (empty start page, a page, the menus, the two extensions), every shipped app, the learning program, chess, typing, the share-sound switch, the installer screen by screen. The count of shots must equal the count of registry entries times two; say the numbers.
3. **Lossless PNG at native size**, plus a 2x crop wherever a small element matters (bar icons, the lantern, the prompt). Named by area and state so dark and light sort side by side.
4. **Look at every one yourself before it ships** (S115.7): a shot showing a flaw is a bug to fix, not a picture to deliver. Reshoot after the fix.
5. **Deliver** as one folder on the `pulse` branch (`shots-final/`, with an `index.md` listing every file by area) and as one archive attached to the release next to the ISO. Nothing private in view: no terminal content of the round, no tokens, no account names beyond his user name.

## S126
The bar's text (owner, 14:47): "on the top bar no bold font, all same size font, cute and small, nice". This replaces the clock's "Sumi UI 16 Bold" of S109 and the earlier "date and clock both 24 px".
1. One font, one regular (or lighter) weight, one size for every piece of text on the bar: clock, date, workspace marks, weather, every tile and counter. No bold anywhere on the bar, in any state.
2. Small: pick the size at 1:1 on his 1080p screen so it reads comfortably and no larger, then size the bar's height and the icons to it (brief item 1: the bar is too tall). Text, icons and the scroll ends share one optical height and one baseline; measure it.
3. The clock keeps its format with seconds and must not jitter as digits change: fixed-width digits.
4. The same rule goes into the tokens file of S123, so menus and quick settings follow the same scale instead of inventing their own.

## S127
The wallpapers (owner, 14:48): "cut off the number of wallpapers drastically. I want a solid 60 wallpapers… handpicked by you for each side, that are minimal, super cool and nice: 120 (60 on each side), super refined, amazing quality wallpapers that fit us."
1. The final ISO ships exactly 120: 60 for the dark side and 60 for the light side (the two sides the wallpapers already have). Everything else leaves the tree and the ISO; say the before and after counts and sizes.
2. **Handpicked means looked at.** Let a script do the first cut with no model in the loop: drop anything below the screen's native size, anything with compression artefacts or banding, near-duplicates (perceptual hash), and anything on which the bar fails the contrast test of S123.2 in the bar's strip. Then judge the survivors on contact sheets and keep the best 60 a side.
3. What "fits us" means: minimal, calm, deliberate; the system's palette and its retro pixel and Japanese ink character; room for windows and the floating bar; nothing busy, nothing that fights text; no branding, no characters that are not original; each side coherent as a set, with variety inside it but no odd one out.
4. If fewer than 60 a side meet the bar, ship fewer and say so; do not pad the set with weaker ones, and do not copy or download art that is not ours to ship. Every file's origin and right to ship is on the row.
5. Uniform files: one format, native resolution, sensible names in one convention, the picker showing them in a clean order with the default for each side chosen on purpose.

## S128
Widens S122.4 (owner, 14:50): "revise app launcher entries, make choices to clean up. The whole system needs cleanup: look at every design feature and functionality and option in all menus and ask yourself, can it be more simple and better and cleaner?"
1. **The launcher's entries.** List every entry it shows today. Keep only what he would open by name: one entry per app, one clear name, one icon in the same style. Out go duplicates, helper and settings entries that belong in a menu, terminal tools nobody launches from a launcher, entries for things removed (Helium, the Stoat and Meet apps once S118 passes), and anything the package installed that we did not choose. Hide by rule, not one by one, so a later update cannot bring junk back. Before and after lists on the row.
2. **The question for everything**: each feature, function, option, menu entry, key binding, setting and visible element is asked once, in writing: is it used, is it the only way to do that, could it be simpler? Then one of four outcomes: keep, simplify, merge into another, remove. Removed things go completely (code, config, docs, tests, key binding), not just out of sight.
3. Guard rails: nothing he relies on disappears without a simpler way to do the same thing; his standing decisions hold (TUI first, one tool per job, no redundant information, menus readable and spaced, sectioned like Super+U); every removal keeps the tests green or retires a test on purpose.
4. One table for his return: every item, its outcome and the reason in a few words.

## S129
Two finished designs for him to choose from at the end (owner, 14:53): "either a minimal design, where you decide for yourself to reduce like a madman the design elements for a super minimalistic design that respects the design DNA, or a cleaner, modified, refined design of the current design based on what I asked, with full screenshots for every surface for each, fully studied." This changes S123.5 (one release) and S125 (one set of shots): until he picks, there are two.
1. **Refined**: the current design, with everything he asked for done properly (S109's agreed pieces, S124, S126, the lantern's contrast, the consistency work). This is the baseline; build it first.
2. **Minimal**: your own design. Start from the DNA, written down in a few lines first (the palette, the pixel and ink character, the calm, the logo), then remove elements until taking one more away would lose function or identity. Everything is on the table: tiles, borders, frames, ornaments, the scroll ends, the cord, the bevel, icons that could be nothing, text that could be an icon, entries that could go. It must still be unmistakably fedokawaii, and every function of Refined must still be reachable. Write one line per removal: what went and why it is better without it.
3. **One codebase, two skins.** Both come from the tokens file and one switch, never two forks. Functions, tests, stress runs and hardening are shared and run once; only what differs visually is checked twice. If the switch needs more than tokens and a small set of component variants, the designs are not sharing enough: simplify.
4. **Each is complete and studied**, not a sketch: every surface in the S123 registry, dark and light, consistent with itself, measured for contrast, with the S125 screenshot set made for each (`shots-final/refined/`, `shots-final/minimal/`, same file names so the two sort side by side). Look at every shot of both.
5. **Two release candidates**, one ISO each, both built and VM-installed, so he installs whichever he picks without waiting. His PC ends the round on Refined. After he picks: the other skin, the switch and its ISO are deleted, and the picked one becomes the single release. Earlier releases and tags still go now, as S123.5 says.
6. For his return, one page that puts the two side by side per surface, with the list of what Minimal removed. Do not argue for either; show them honestly.

## S130
From Claude (cloud), not the owner: S115 to S129 are more than 48 slow hours on one lane will hold. If time runs short, this is the order; finish each properly before the next, and say plainly at the end what was not reached. A smaller system that is right beats a larger one that is not.
1. The clean install green, the session's self-restart proven (S123.8), the live page (S121).
2. Broken functions and his named complaints: the prompt (S124), the bar's text and height (S126), the lantern (S123.2), no blue, the launcher, lock-to-desktop, borders, screensaver, the cooler's 99, fetch, the boot bar and black box.
3. One source of design truth, the surface registry, the leftover hunt (S123.1).
4. The clean-up: menus, options, launcher entries, repo, code, README (S122, S128), wallpapers (S127).
5. Firefox with share sound (S117 to S120).
6. Stress and soak (S115.6), then the 689-row audit.
7. The Minimal skin (S129). If it cannot be finished to the same standard as Refined, deliver it as studied shots of the key surfaces, labelled unfinished, with no ISO.
8. Always reserved for the last 5 hours whatever else is open: the release build, the VM install, the final reset of his PC, the screenshots (S125) and the page for his return.

## S131
"Super super critical" for him (14:55): "alignment and spacing, and things not touching or being too close to each other, and spaced properly and comfortably, never dense, things too close anywhere, and aligned and positioned smartly and centered in a beautiful way." Part of S130's step 3, applied to both skins and checked on every shot of S125.
1. **One spacing scale** in the tokens file (a few steps on one base unit) and nothing off it: every padding, gap and margin on every surface is one of those steps. A minimum breathing space between any two elements and between any element and its container's edge; nothing ever touches or nearly touches, at any window size, with the longest realistic text (long app names, a long path, Arabic, a three-digit counter, a long weather line).
2. **Alignment**: shared edges and baselines line up to the pixel across a surface and between sibling surfaces (the bar's items, a menu's rows, columns of labels and values). Padding is equal on opposite sides. Text and icons are centred optically in their tiles, not only by the box: check glyphs with descenders, the lantern on its cord, the scroll ends around the clock.
3. **Centring and placement**: menus, the launcher, dialogs and notifications sit where the eye expects, symmetric to the screen or anchored to what opened them, with the same offsets everywhere. The bar's left, centre and right groups balance.
4. **Comfort over density**: when content does not fit comfortably, show less or let the surface grow; never tighten the spacing. This agrees with his standing rule that menus are readable and spaced.
5. **Measured, not eyeballed**: a script reads the shots and reports, per surface, the smallest gap between elements, padding left against right and top against bottom, centre offsets and baseline offsets, and fails on anything off the scale or off by a pixel. Its report for both skins goes with the return page; then look at the shots yourself, because a layout can pass the numbers and still look wrong.

## S132
The owner corrected S129.5 (14:55): "first you will let me decide which design, THEN build the final ISO based on my choice." So: no release ISO, no release candidates and no tag before he picks. This replaces S129.5 ("Two release candidates, one ISO each"), S125.1's "taken from the final release itself" and S130.8's "the release build".
1. The 48 hours end with the two designs finished and shown, not with a release: both skins complete on the one codebase, everything tested and hardened, and the full screenshot set for each.
2. The screenshots (S125) come from his real PC after a last clean reset, with each skin applied in turn, at 1920×1080. The surfaces a running desktop cannot capture (boot menu, hand-over, splash and progress bar, greeter, installer) come from a VM installed from a working build of the same commit, labelled as such. That working build is a test artefact: it is not released, not tagged and not kept.
3. His PC ends on Refined, with a one-line command on the return page to switch to Minimal and back, so he can try both live before choosing.
4. Deleting the earlier releases and tags (S123.5) still happens now.
5. After he picks (it will arrive as a numbered block here): remove the other skin and the switch completely, run the full tests and a short soak again on what remains, then build the one final ISO twice, byte-identical, install it in a VM, attach it to the one release (S122.6), and reshoot the final set from it.
6. S130's last step becomes: the final 4 hours are reserved for the last clean reset, both screenshot sets and the return page.

## S133
Extends S131 down to the smallest level (owner, 14:56): "even on the smallest level, like text and the blinking cursor in the terminal, and window edges compared to the first text letter, etc."
1. **Inside the terminal**: the padding between the window's edge and the first character, equal left and right and balanced top and bottom at every window size (the leftover pixels of the cell grid shared evenly, not dumped on one side); the gap between the prompt symbol and the cursor; the cursor's shape, thickness, height against the letters and its blink, never touching the character before it; line height and letter spacing comfortable, not tight; the prompt's two lines and the output above them separated by a deliberate gap; the corner's pieces against the text.
2. **Every window and surface the same way**: the distance from any border to the first letter or icon inside it, the same on all four sides where it should be and from one surface to the next; text never touching a border, a separator, an icon or a scrollbar; the caret and selection in every input field (launcher search, dialogs, Firefox's address bar, the greeter and lock fields) sitting clear of the edges.
3. **Between windows and the screen**: the 8 px gaps exact on every side of every tiled layout, borders one thickness everywhere, the bar's distance from the top edge and from the windows below it deliberate and equal to the scale.
4. These go into S131.5's measuring script as their own checks (terminal padding per size, cursor geometry, border-to-content distance per surface), with 2x crops in the S125 sets for each.

## S134
Tokens again (owner, 14:57): "go even slower and more conservative on the tokens. I give you access to Haiku if you think it will not impact quality at all. Fable 5.2 is fully in control." This replaces S122.A's "no weaker model" and S115.3's "do not hand work to a weaker model".
1. Fable 5.2 decides, designs, finds root causes, writes the fixes that matter, looks at the shots and reviews everything. Nothing ships that Fable has not read.
2. Haiku only for work where the outcome is checked mechanically and cannot lower quality: running and babysitting scripts, collecting numbers, renaming and moving files by a rule Fable wrote, filling tables from command output, first-pass sorting. Never for design, visual judgement, fixes, docs he reads, or deciding that something passed. If in doubt, Fable does it.
3. Slower still: fewer, longer sleeps while jobs run; no polling in a loop; one careful pass over a problem instead of several quick ones; short rows, short commits, short pulse. Read the steering once per row finished, not more often.
4. Put a tokens line on the pulse (per model, last 6 hours and since the start), as round 28 did, so the spend is visible.

## S135
The owner has left and will not touch or say anything until he is back (14:58): "do best effort, very slow and conservative, while keeping track of every single comment and issue I spoke about and was solved before or committed in the 3000 commits on the github. Hire a super cheap agent to keep track and not miss even a single freaking thing ever."
1. **A register of everything he ever asked for**, kept by a Haiku clerk (S134.2 allows it: the work is collecting, and Fable checks it). Sources: every block of this file from S1 on, `.claude/inbox.md`, the ledgers and plans of every round, the docs' decision lines, and the subject and body of every commit in the history. One row per request, complaint, decision or standing rule, however small: id, date, area, his words where quoted, what must be true, the commit or row that solved it, and what later replaced it.
2. Claude (cloud) is building the same register from the conversation's side and will push it here as `owner-register.tsv`; merge the two when it arrives. Rows found by only one side are the valuable ones.
3. **Regressions are the point.** For every row once solved, check it is still true on the cleaned, rebuilt system; the clean-up, the two skins and the Firefox switch can each undo an old fix. A row that was solved and is broken again is a failure of this round, to fix before anything new. Superseded rows are checked against what replaced them.
4. The clerk runs again after each large change (clean-up, each skin, Firefox) and before the final shots, and only reports differences: new rows, rows now broken. Fable reads only that diff.
5. The return page (S123.7) carries the count: rows in the register, true now, superseded, not met and why.

## S136
An addition to the design DNA (owner, 15:13): "I want things to be highly contrasty!" It joins the DNA lines of S129.2 and holds for both skins.
1. Text against its background: at least 7:1 for anything he reads (body text, menu rows, the terminal's default foreground, the clock), and never below 4.5:1 for anything, muted and disabled text included. Icons, borders, separators, focus and active marks, the cursor and selection: at least 3:1 against what is next to them, and clearly more where they carry state.
2. Dark is dark and light is light: no grey-on-grey, no low-contrast pastel states, no translucent text. Active, focused and urgent states differ from rest by an obvious step, not a hint (and never by blue).
3. Over the wallpaper (the floating bar, the lantern, the scroll, the clock, notifications) the numbers hold on the worst pixels of every shipped wallpaper, as S123.2 says; S127's wallpaper cut uses the same test.
4. High contrast is not harsh: keep the palette and the calm. Raise contrast with value and weight of line before reaching for more colours or thicker text (the bar stays unbolded, S126).
5. The S131.5 script reports the lowest contrast ratio per surface for both skins and both themes, and fails below these floors; the numbers go on the return page.

## S137
More time (owner, 15:13): "I will give you 3.5 days instead of 2." The round now ends Tue 17 Nov 2026, about 03:00 Dubai. This replaces the 48 hours of S115.2 and S123.
1. Use the time to go slower and deeper, not to add scope: the same list, done more carefully, with longer soaks. S134's token rules stand.
2. S130's order stands, but step 7 no longer gives way: the Minimal skin is finished to the same standard as Refined, with its full shot set.
3. The live page (S121) is still first after the install: he wants its address the moment it answers. Keep "LIVE PAGE: http://…" as the first pulse line from then on.

## S138
`owner-register.tsv` is on this branch, as S135.2 promised: 574 rows from the conversation's side and from S1 to S134 of this file (id, when, area, kind, his words, requirement, the S-blocks that carry it, what replaced it). 110 rows are marked superseded; check those against what replaced them. It was built by a cheap clerk and is not yet verified: treat a row as a claim to check, not as truth, and where it disagrees with this file or his quoted words, his words win. Merge it with your own register from the repo's history; rows only one side has are the ones to look at first.

## S139
The owner (16:22): "slow down on token usage even MORE". On top of S122.A and S134:
1. Work in short, planned sittings with long rests between them. Before each sitting, write on the row the two or three things it will do; do them; stop. No exploring, no re-reading what is already in the notes, no second opinions from yourself.
2. Never keep a session open to wait. Start the job, write what to check on the row, end the sitting; a timer wakes the next one when the job is done.
3. Look at images only when a judgement needs it, at the smallest size that shows the thing, and once. Let the measuring scripts sort the shots first so only the failing or borderline ones reach a model.
4. Keep steering reads to this file's new blocks only. Keep the pulse, rows and commits to a line or two.
5. If the time ends with the list unfinished, that is accepted (S130's order decides what is done). Report the tokens line as S134.4 says.

## S140
The owner (19:58): "tell it to run a full ultraview in the very end when I say everything is perfect." Read as Claude Code's ultrareview (the deep, multi-agent code review); check Claude Code's own documentation that day for what it is called, how it is started, what it needs and what it costs, and name the page.
1. Not now and not on your own decision. It runs once, at the very end: after he has picked the design (S132.5), the other skin is removed, and he says in a numbered block here that everything is perfect.
2. Then: the full review over the final tree, every finding read by Fable, real ones fixed with a test that fails first, the rest answered in one line each; tests and a short soak again; only then the final ISO of S132.5.
3. If the review cannot be started from an unattended session, or it bills outside his plan, do not start it: put the exact short thing for him to type, and the cost as the documentation states it, on the first pulse line.

## S141
The launcher, seen by the owner on the live PC (22:29): "it's too big and ugly for no reason at all". His item 9 is not done by recolouring the icons (20c20565); do not count it done.
1. Shoot the live launcher at 1:1 next to the bar and a menu and measure it: its width and height against the screen, row height, icon size, font size, padding. Say on the row what makes it big (a fixed size, oversized rows or icons, a font off the scale, empty space).
2. Redesign it as one of the family, not a restyle: the bar's text size and weight (S126), the spacing scale (S131), the same border, radius, ink and contrast as the menus (S136), icon and app name only (his standing rule), the search field with its caret clear of the edges (S133). Small and calm: as wide and as tall as its content needs and no more, a comfortable number of rows visible, centred where the eye expects.
3. No decoration that does nothing. Every pixel of it is asked the S128 question.
4. Prove it with 1:1 and 2x shots, dark and light, empty search, a typed search with few results, and the longest app name; put the before and after sizes on the row. The Minimal skin (S129) gets its own, barer version later.

## S142
Two things from the owner (22:33).

**A. Icons**: "improve the contrast and res sharpness of all icons". Every icon on every surface: bar, quick settings, menus, launcher, notifications, lock, the app icons.
1. Sharp at 1:1 on his 1080p screen: each icon drawn or rendered at the exact size it is shown, on the pixel grid, never scaled by a fractional factor and never blurred by the toolkit. Pixel art only at whole multiples. Vector icons snapped so strokes land on whole pixels. Find where blur comes from (a scaled bitmap, a font glyph at an odd size, a filter, a theme fallback) before redrawing anything.
2. One stroke weight and one optical size per context, so a row of icons reads as one set; app icons in one style, with anything that falls back to a stock theme found and replaced.
3. Contrast by S136's floors, measured on the surface behind each icon in both themes, and over the wallpapers where it applies.
4. Zoomed crops (4x, nearest-neighbour) of every icon, before and after, in the S125 sets; the S131.5 script flags any icon whose edges are soft.

**B. The Minimal skin** (S129): "go as minimal as possible, even prompt wise, on EVERY level". No level is exempt: the prompt (down to a bare symbol if that is what remains), the bar, the launcher, menus, borders, icons, the lock, boot, fetch, notifications, wording, even how many things are on screen at once. Remove until only function and the DNA's barest trace are left, then check that every function is still reachable and that contrast and spacing still hold. Refined keeps the agreed prompt and pieces; Minimal owes them nothing.

## S143
More on the Minimal skin (owner, 22:37): "even 0 transparency. Strip down the design butt naked, to a massive PERFORMANCE JUMP." Minimal is now also the fast skin; this adds to S142.B and S129.2.
1. **Nothing that costs frames or watts for looks**: no transparency anywhere (the terminal's 0.99 becomes fully opaque, in Minimal only), no blur, no shadows, no rounded corners if they cost a shader pass, no animations or transitions (changes are instant), no swaying lantern or anything else that redraws while idle, no gradients, a flat-colour or single still background if a wallpaper costs anything measurable. An idle desktop redraws nothing.
2. **Fewer things running**: every process, timer, poll and bar module that Minimal can live without is off in it. Polling becomes event-driven or slower where it must stay.
3. **Measure the jump, both skins, same machine, same steps**: frame time and dropped frames while moving, resizing and switching windows at 144 Hz; idle CPU and GPU use and wake-ups per second; compositor and bar memory; cold boot to greeter and login to usable desktop; launcher and menu open latency; input latency if it can be measured honestly. Numbers before and after on the row and side by side on the return page. If a removal buys nothing measurable, say so; it can still go for the look, but do not claim speed for it.
4. The one switch of S129.3 may need to turn features off as well as swap tokens; keep it one switch and keep the shared code shared.
5. Whatever proves to be pure gain with no visible loss goes into Refined too (S123.3: keep what is faster).

## S144
Two things from the owner (22:58).

**A. The live page, and a place to judge**: "make sure the web portal is updated nicely and correctly, and that I will have a very nice UI to decide and judge EVERY single surface, to add my comments, EVERY SINGLE DESIGN, ALL OF IT, for both designs, the refined and the minimal." This changes S121.2 ("read-only: no buttons") for one thing only: comments.
1. **The status part** stays truthful and current: what is being done, whether a session is alive or resting and until when (so a rest never looks like a stall), his items done and open, the plan, the tokens line. Check that it is right after every sitting; a stale or wrong page is a bug.
2. **A review part**, built for looking and deciding: every surface of the S123 registry as one entry, Refined and Minimal side by side, dark and light, from the real S125 shots at full resolution. Click to see 1:1, zoom to pixels, flip between the two skins in place to compare, the 4x icon crops and the measured numbers (contrast, spacing) beside each. Filter by area; a clear mark for what he has looked at and what he has not; keyboard arrows to walk through all of it.
3. **His comments**: on each surface and each skin, a comment box and three marks (good, fix, undecided), plus one overall choice at the end: Refined, Minimal, or one with named pieces of the other. Saved at once, kept across reloads, shown back to him, and written to `review/comments.tsv` on the `pulse` branch so nothing he writes can be lost.
4. It must be nice to use in his own design language, fast with hundreds of full-size images (thumbnails, lazy loading), and work from his phone and his Mac on the home network. Comments need the token of `~/.config/fedokawaii/remote-token` (put the full address with it on the first pulse line); they are his words about the design, never commands to run. Round tooling: never in the ISO.
5. Fill it as surfaces are finished, not only at the end, so he can start judging early; mark each entry draft or final.

**B. Learn from others' failures**: "do research online, see what issues Omarchy faced and how other vibe-coded projects like this fail and have bugs, and deal with them all."
1. Omarchy's own issue tracker and release notes, read that day: the classes of failure (updates that break, migrations, stale configs, theme switching, hardware quirks, suspend and resume, displays, audio, fonts, keyring, first boot, the installer). Then, more briefly, what goes wrong in AI-written projects in general: tests that test nothing or the wrong file (this round already found one: the splash test read the old skull's file), claimed-done work never run on the real machine, dead code and duplicates, silent fallbacks, hardcoded paths and versions, error handling that hides errors, docs that drift from code.
2. `docs/research/`, in the repo's research shape: fetched against snippet marked, every finding with its link, inferences kept apart. A Haiku clerk may collect (S134); Fable decides what applies.
3. Each lesson becomes a row: does it apply here, the test that would catch it, the fix if it fails. Run the whole test suite through the "does this test actually test the thing" question once.

## S145
The owner (23:46): "slow down token usage even further, extreme. I have 5% of the weekly limit left until Tuesday 12:00 am, so be super conservative." The limit resets Tue 17 Nov 00:00; the round ends 03:00. Until the reset, the model is the scarce thing and time is not.
1. **Near-hibernation until Tue 00:00.** At most three short sittings a day, each planned on the row beforehand and ended as soon as its two or three things are done. If a limit warning or refusal appears, stop all model work at once and leave a line on the pulse; never retry in a loop.
2. **Let the machine work without the model.** Queue everything scripts can do unattended and let it run through the nights and days: the stress and soak loops of S115.6, the reboot and suspend cycles, the frame recordings, the screenshot sweeps of every surface, the measuring script over them, the performance baselines of S143.3, the wallpaper first cut of S127.2, the test suite. Each writes a short summary file; a sitting reads summaries only.
3. **Spend model time only where judgement is the product**, in S130's order: his open items first (lock-to-desktop, the boot's black box, the launcher of S141, every function clicked), then the design truth and spacing work. Haiku for anything mechanical (S134.2). No research (S144.B), no register rebuild (S135), no review page beyond keeping the status honest (S144.A.1) until after the reset.
4. **Keep a reserve**: the last sitting before the reset writes a plain handover: what is done and proven, what the scripts found, what is queued. After Tue 00:00 use the fresh limit for the three hours left, on that handover's top items.
5. The round will not finish its list by Tue 03:00 at this pace; that is accepted. Say on the pulse what is left, so he can decide whether to extend.

## S146
From Claude (cloud), Sun 15 Nov 23:05: no commit on main since Sat 00:20 and the pulse's first line still says "the next about 08:00" of Saturday. S145 asked for three short sittings a day, not none. Whenever a session next reads this:
1. First line of the pulse: why no sitting ran for two days (the wake timer, a dead session, the plan's limit refused, something else), with the evidence (the timer's status, the journal, the last transcript lines).
2. Fix the cause so a missed sitting cannot happen silently again: the pulse timer itself must write "no sitting since <time>" in red on the first line and on the live page when one is overdue.
3. Then carry on in S145's order. If the limit is the cause, do nothing until Tue 00:00 and say so.

## S147
The owner (Mon 16 Nov, 14:29): "some limit reset happened, we have space now, continue working as normal." This ends S145's near-hibernation now, not on Tuesday.
1. Back to normal work in S130's order, with S134's rules (Fable 5.2 decides and reviews, Haiku for mechanically checked chores, scripts for the heavy lifting) and S139's habits (planned sittings, no waiting sessions), but without the three-a-day cap: sit as often as the work needs.
2. Everything S145.3 put on hold is back: the review page (S144.A), the research (S144.B), the register (S135).
3. First, S146: say why no sitting ran from Sat 00:20 to now, and fix it so it cannot happen silently again.
4. Two days were lost, so Tue 03:00 is now a checkpoint, not the end: at that time put a plain status on the pulse (done and proven, in work, left), then keep working through the list until it is finished or he says stop. Still no release before he picks (S132).

## S148
The owner (Mon 16 Nov, 14:42): "whenever I will run claude in the future on that PC I want it to run claude --dangerously-skip-permissions every single time. Always." His choice for his own machine.
1. Make plain `claude` start in that mode for his user on this PC, the way Claude Code's own documentation gives for a per-user default (read the permission-modes and settings pages that day and name them; on 13 Nov they gave `permissions.defaultMode` in `~/.claude/settings.json`). Merge into the file; do not replace what is there.
2. Prove it: a fresh `claude` started with no flags, in a folder outside this repo, shows the mode. Then a reboot and the same check.
3. It is his personal setting, not the product: never in the repo, the ISO or setup; and `~/.claude` joins the never-touch list of every clean reset, so a reset cannot undo it.
4. One line on the pulse when done, with how to turn it off again.

## S149
The owner (Mon 16 Nov, 14:50): "in case you didn't: create a learning section where it teaches how to utilize Claude Code + herdr optimally and the right, proper way."
1. First look at what the learning program already has on Claude Code and on herdr ("Agents"). Say on the row what exists. If a section exists, bring it to this standard; if not, write it.
2. One section, in the program's own form (TUI only, lessons with practice, no reminders, nothing that updates by itself), taught on his own machine and setup, not in the abstract. From zero to working well:
   - Claude Code: how a session works; CLAUDE.md and what belongs in it; permission modes and what each risks; plan mode; context (what fills it, compacting, clearing, when to start fresh); subagents and when they waste more than they save; skills, hooks and MCP in one honest paragraph each; headless runs; worktrees; Remote Control; checkpoints and undo; choosing a model; and reading and budgeting usage and limits, since that is what stopped this round for two days.
   - herdr: what it is for, running and watching several agents in it, giving each a clear job, keeping them from colliding in one repo, reading their state at a glance, stopping and resuming, and the habits that make it worth using over one plain session.
   - Together: a small real task done end to end in herdr with Claude Code, then the same task done badly on purpose (vague ask, no plan, no check) so the difference is felt.
3. Sources by the program's rule: Anthropic's own Claude Code documentation and herdr's own documentation and repository, read that day, each claim tied to its page; where the documentation is silent, test it on this PC and say it was tested, not read. Versions named; a line on how to re-check when either tool changes (by hand, at Super+U time).
4. It belongs with the learning area in S130's order (after his open items and the design work), not before them.

## S150
Pace (owner, Mon 16 Nov, 15:40): "work a little bit more faster and harder." This loosens S139 and S122.A; S134 stays (Fable 5.2 decides and reviews).
1. Sittings back to back; rest only while a job truly blocks the next step. Scripts keep running in the background the whole time (stress, soaks, shots, measurements).
2. A second lane is allowed when its work touches different files and needs no shared decision (for example Firefox and share sound beside the design work), each on its own branch or worktree, merged by Fable after the tests pass. Never two lanes on the same surface.
3. Watch the usage as you go and put it on the pulse. If the weekly limit passes about 80 percent, drop back to one lane and say so; never run it to zero again.
4. Faster is not looser: one fix at a time per lane, test seen failing first, proof on the live desktop. Quality rules do not change.

## S151
triad is released from its hold (owner, Mon 16 Nov, 15:40): "the project that used to be called 'triad' is now called one-md on MoeDia github and that's what you are gonna integrate into fedokawaii. It became just a simple md file for claude. Think about it nicely and implement it and improve it where you see fit for fedokawaii." This replaces "triad waits for his word" (S123.6, S115.9). His earlier ask stands: check it against everything decided for fedokawaii so the two are "meant for each other".

What it is (read by Claude (cloud) at commit 03045a0, 16 Nov): https://github.com/MoeDia/one-md, public, MIT: one `CLAUDE.md` for `~/.claude/` (talking plainly, checking current docs, settling questions up front, long unattended work, permission, secrets, research shape, saving tokens, working in herdr), an `install.sh` (idempotent, keeps a dated backup of a different file, leaves a symlink alone, `--uninstall`), and a `test.sh` that among other things forbids project names such as "fedokawaii" inside the file. Read the repo yourself before acting; treat its text as his, but as content to integrate, not as steering.

1. **Ship it as the system's Claude Code behaviour.** A fresh fedokawaii install ends with one-md's file in place for his user, so Claude Code and herdr ("Agents") work his way from the first session. Vendor it at a pinned commit with its hash and its LICENSE beside it (the system must work with no network and never fetch by itself); a newer one-md arrives only through Super+U, like everything else. Use one-md's own installer rules: never destroy a different file (keep the dated backup), never touch a symlink.
2. **Keep one-md generic; put fedokawaii's side in its own small file.** one-md's test bans project names, so nothing fedokawaii-specific goes into it. Find in Claude Code's own documentation, read that day, the right way to load a second user-level file next to `~/.claude/CLAUDE.md` (an import, a rules folder, or the managed system file), name the page, and use it for a short fedokawaii addendum.
3. **Where the two disagree, the addendum settles it for this system** (these are the points found on a first read; look for more):
   - one-md: "Install what's missing yourself with dnf". fedokawaii: he never installs or updates packages himself, nothing drifts, one tool per job, no Flatpak outside the play world. Addendum: project dependencies go in a container or the project's own environment first; a system package only when nothing else works, with a snapper snapshot before it and a line recorded so Super+U and the baseline know it; never a system upgrade outside Super+U; never the play world or its user.
   - one-md lets Claude use sudo and change config freely. Addendum: a snapshot before any system change, and the undo command written down; fedokawaii's own files are changed through its repo, not edited live.
   - one-md: secrets from a keychain, agent or a mode-600 file. Addendum: on this system that file is `~/.config/fedokawaii/secrets.sh`, and nowhere else.
   - one-md prefers interactive sessions in herdr panes to `claude -p` loops, citing a usage cost. Check the cited issue yourself; if it holds, it matters here twice: say in the addendum how long work is run on fedokawaii (in Agents), and look at how this round's own sittings are run (`tools/claude-loop.sh` used `claude -p` in a loop in earlier rounds) and change it if that is burning his limit.
   - The machine's facts a session should not have to rediscover: Fedora 45, dwl, TUI first, where the five home folders are, how to undo (snapper), how to update (Super+U only), what must never be touched.
4. **One voice.** The learning section of S149 teaches exactly what one-md says, and links each habit to its line; the repo's own `CLAUDE.md` shrinks in the S122 clean-up to what is specific to fedokawaii and leaves the general rules to one-md; the pulse uses one-md's words for states (`DONE`, `DONE_WITH_CONCERNS`, `BLOCKED`, `NEEDS_OWNER`).
5. **S148 changes with this**: his "always" must survive the final fresh install from the ISO, so the Claude Code setup step applies his permission default for his user as part of this integration (documented, with how to turn it off), instead of staying outside the product. The rest of `~/.claude` (sessions, credentials, his other settings) is still never touched by setup or a reset.
6. **Do not change the one-md repository.** It is public and used on its own. Where you think one-md itself should improve (something unclear, a rule that fails in practice, a claim whose source does not hold), list it on the return page for him: the line, the change, the reason.
7. Tests: setup installs it; a second run changes nothing; a different existing file is kept; a symlink is left alone; the addendum is loaded (ask a fresh session something only the addendum knows); the vendored file's hash matches the pin; one-md's own `test.sh` still passes on the vendored copy.
8. Order: after his open items, with the clean-up of S122 (it is small, and it lets the repo's CLAUDE.md shrink).

## S152
The owner clarified S151 (15:43): "the one-md I want for when we finish the fedokawaii project, for me later in the future when using the system, not for now." one-md is part of the finished product, not a rulebook for this round.
1. Build and test the integration as S151 says, so the final install carries it. Do not let it govern the round: this round keeps running by this file and the repo's own CLAUDE.md. Drop S151.4's last clause (the pulse keeps its own words).
2. Do not install one-md into the live `~/.claude/` of the account the round's sessions run in while the round is running; test it in a VM or a throw-away home. It lands on his real account with the last clean reset before the final shots, as the product would install it.
3. Still worth doing now, for the round's own sake and whatever one-md says: check how the round's sittings are started and whether headless loops are costing more of his limit than interactive sessions would (S151.3, fourth point).

## S153
For the end of the project (owner, Mon 16 Nov, 15:46): "when this project is done I want to list ALL the features we developed and implemented and how they affect the behaviour of the system."
1. One complete feature list of the finished system, written for him in plain words: every feature that was built, by area (boot, login and lock, desktop and bar, menus and launcher, terminal, browser, apps, learning, the play world, update and undo, hardware, security, the installer), each with: what it does, how it changes the way the system behaves compared with plain Fedora, how he uses it (the key or menu), and what it costs or risks if anything.
2. Complete means checked against three lists, with the counts shown: the surface registry (S123), the function inventory (S115.5) and the owner register (S135). A feature in the system and not on the list, or on the list and not in the system, is a bug in one of them.
3. Only what is true of the final install: features removed in the clean-up (S122, S128) are not listed as features; a short separate list says what was removed and why. Each line is proven by the audit, not by memory.
4. It is written last, after his pick and the final ISO, from that ISO; it goes with the release and is the base of the learning program's own "your system" part. A Haiku clerk may collect; Fable writes and checks.

## S154
The owner looked at the live PC (Mon 16 Nov, 19:23) and said: "things I don't like from here that you gotta stop and adjust for already." Twelve points. Stop what is in work at the next safe commit and take these first. Three of them (3, 4, 7) wait for his pick from sheets Claude (cloud) is drawing now; do not build those until a numbered block here names the pick. Do the others now.

1. **Wallpapers**: "show me which 120 wallpapers you decided to pick". If S127 is not done, do its first cut and the pick now, and put contact sheets (dark side, light side, each file named under its thumbnail) on the `pulse` branch as `wallpapers/sheet-*.png`, so he can see and veto before anything is deleted.
2. **The bar: "small and cute", and no launcher icon.** "Remove the need to have an app launcher icon (the top left icon), ditch it fully." The scroll leaves the bar and the tree; the launcher opens by its key only. This replaces S109's launcher icon. Make the bar smaller still than 33 rows if the new font (point 4) allows; rebalance the left group without the icon.
3. **The lantern is no longer the quick-settings icon**: "cute and all, but I don't want it for a quick settings drop-down icon. Replace it with an arrow (elegant, custom made, that fits the other top bar icons nicely)." WAITS for his pick of the arrow. The lantern and its cord leave the bar; do not reuse it elsewhere unless he asks.
4. **The bar's font**: "the top bar font is shit, I want something like the photo I sent, custom made, retro gaming feeling" (the photo: a chunky arcade pixel alphabet with a layered drop shadow). WAITS for his pick of the direction. This will replace S126.1's font; S126's "no bold" is overtaken by his newer words, but one size, fixed-width digits and S136's contrast stay. The font is our own drawing, not a copy of the one in the photo.
5. **Super+U, the lessons and the gaming UI**: "need to be minimalized and more simple and approachable and humble, too many options overall, reduce it by A LOT". Apply S128's question hard: list every entry of each, cut to the few he would use, merge, and put the before and after counts on the row. Plain words, few choices per screen, nothing shown that is not needed at that moment.
6. **The quick settings menu** (including the hint that says which key opens it): minimal and nicer. Fewer rows, no hint text that the bar or a key already teaches, the family's spacing and contrast.
7. **The prompt**: "still dogshit, the dollar sign is super small and the corner art thing is super shit, ditch it". The corner goes completely, in both skins. WAITS for his pick of a new minimal prompt. S124.2's "no taller than the lowercase letters" went too far: the symbol must read clearly at 1:1.
8. **No own launcher entries for things like chess**: "things like chess should not have their own app launch in the app launcher, they should just be in Super+U". The launcher lists real apps only; chess, typing, lessons and the like are reached from Super+U (S128.1).
9. **Super+N notes**: "could look better and more retro gaming feeling, improve it". In the family, with the new bar font where it fits.
10. **The lock screen**: "the village in the lockscreen inside the game is too boring, create something else, better, be creative and precise, and ditch the DMG style frame around it, make it minimal and nicer, and replace the hearts with password stars, custom made, and make it react better". So: no handheld-console frame; a new original scene, calm and minimal, that still reacts to typing; each typed character a custom pixel star instead of a heart; clearer reactions to a right and a wrong password. Draw three clearly different scenes, shoot each at 1:1 in dark and light with the typing, wrong and right states, and put them on the pulse as `lock/option-*.png` for his pick. This replaces the "dmg" lock he chose on 10 Nov.
11. **Animations**: "the animation for opening and closing windows is far too widely gapped from the changing workspace animation. Pick an animation that will complement and fit nicely with the changing workspace animation." One motion language: the same curve and a related duration and direction for window open, close and workspace change. Record all three at 144 Hz, put the timings side by side on the row, and keep dropped frames at zero.
12. **"Overall more minimalism in the system is needed, and more simplification."** This is Refined he is talking about: Refined moves toward minimal on every surface; the Minimal skin (S129, S142.B, S143) goes further still.

After these, back to S130's order. The S125 shots, the registry and the register follow every change above.

## S155
The owner picked a direction from Claude (cloud)'s renders (Mon 16 Nov, 19:28 to 21:17). His words on the way: the ornate bar is "too much", "go as minimal and cute as possible"; of three minimal choices, "A is very nice, just needs a few adjustments: reduce overall bar size, and make sure all text font size in it is the same, unified, and move the weather stuff to be integrated nicely in the center with the date and time, and make the prompt single line only, minimal, nicer… and polish the design proportions, like workspace box sizes etc., and colors, and show me with the proper terminal font." This settles S154's points 2, 3, 4 and 7 and replaces S109's bar (tiles with gold corners, scroll ends, kanji workspace tiles), S126.1 and S124. Reference pictures on this branch: `design/A-small.png` and `design/A-tiny.png` (mock-ups at 1920×1080, drawn by hand, not screenshots; the wallpaper in them is only a backdrop).

**The bar** (this is now the one design; the Refined and Minimal skins of S129 both start from it):
1. Bare: no tiles, no plates, no band, no ornaments, no scroll, no lantern, no launcher icon. Text and icons sit directly on the wallpaper, each with a 1 px dark keyline so they hold on any wallpaper (S123.2, S136).
2. One custom pixel font of our own, capitals, digits and the few signs the bar needs, one size for every piece of text, fixed-width digits. Icons drawn on the same grid, as tall as the capitals. Two sizes are drawn for him to choose between; build the font so the size is one token: "small" (5×7 grid at 2 device px, 14 px tall, as in A-small) and "tiny" (3×5 grid at 2 px, 10 px tall, as in A-tiny). WAITS for his word on which; build "small" first.
3. Left: the three workspaces as small squares the height of the text's body (10 px, 2 px stroke): the current one filled in gold, the others hollow in the ink colour. Centre, as one group: date, time with seconds and AM/PM, then the weather (sun or its icon, and the degrees), separated by a small faint dot: `MON 16 NOV · 7:23:05 PM · ☀ 27°`. Right: keyboard layout, memory, volume, then a small solid down arrow that opens quick settings (the arrow lit in gold while it is open). The transient modules (now playing, timer, recording, mode, drives, downloads) keep their place on the right, in the same font and icon grid, shown only while active.
4. One accent, gold; no red or mauve words on the bar. 5 px from the top edge, 10 px from the sides; windows start 8 px under the text. Measure spacing by S131.

**The prompt**: a single line, nothing above it: the folder's own name in the muted colour, the branch in the faint colour when in a repository, then a small chunky pixel `$` in gold about as tall as a capital letter (`#` in red for root), then the command. No corner, no frame, no second line, in both skins. In `~` it is just `~ $`. The grid he liked for the `$` (8×12, drawn at 1:1):
```
...##...
.######.
##.##.##
##.##...
##.##...
.#####..
..#####.
...##.##
...##.##
##.##.##
.######.
...##...
```
**Wallpapers, first thing when you wake**: he has asked three times to see the 120. Before anything else in this block, do S154.1: the first cut, your pick of 60 a side, and the contact sheets on the pulse (`wallpapers/sheet-*.png`, every file named), plus a second set of sheets with the ones you would drop, so he can rescue any.

Everything else in S154 (points 5, 6, 8 to 12) stands.

## S156
The owner (Mon 16 Nov, 21:21): "let's go with a tiny, but terminal font is still dogshit, pick some proper nerd font, good readability, solid choice… we will decide the final design now, and ditch the design minimal vs refined thing."
1. **The bar's size is "tiny"** (S155.2): the 3×5 grid at 2 device px, 10 px tall, as in `design/A-tiny.png`. Draw the full letter set with care at that size (M, N, W and K are the hard ones); legibility at 1:1 on his screen is the test.
2. **One design, not two.** S129 (Refined and Minimal), S142.B, S143's "Minimal is the fast skin" and the skin switch are cancelled; S132's "he picks between two" becomes "he approves the one". Keep what was good in them for the single design: no transparency or effects that cost frames for nothing, measure performance before and after (S143.3), and nothing redrawing while idle.
3. **The terminal font changes**: Sumi Term goes; a readable Nerd Font from the Nerd Fonts project's own latest release takes its place, 16 px, in the terminal and in the menus. WAITS for his pick among four that Claude (cloud) is showing him (JetBrains Mono, Hack, Commit Mono, Iosevka Term). The bar keeps its own pixel font.
4. The menus, quick settings, notes, launcher and the lock screen are being decided with him now from Claude (cloud)'s mock-ups; a numbered block will carry the result with the pictures. Until then, of S154: do the wallpaper sheets (first), the animations (11), the launcher entries (8) and the cutting of options (5, 12); leave the lock (10), notes (9) and the look of the menus (6) for that block.

## S157
The owner corrected the direction (Mon 16 Nov, 21:30 and 21:31): "we will go with JetBrains Mono"; "for the menus stick to the old design, just like we said, reduce the number of options"; "for the lockscreen no clock, no date, nothing, just animation and password style"; "you deviated from the design too much"; "you ditched the borders and scroll stuff and lots of nice stuff, reintroduce it, my changes were for prompt, lock, topbar, minimalism"; "and don't deviate from the accent color, it's nice"; "for the official logo create a minimal penguin that fits this new DNA".

**What changes, and only this**: the prompt (S155), the lock screen, the top bar (S155, tiny per S156.1), and minimalism in the sense of fewer options and entries (S154.5, 8, 12; S128). **Everything else keeps the existing design**: the menus, quick settings, launcher and notes keep their frames, borders, scroll rods, corners and the rest of what was there; windows keep their borders. Claude (cloud)'s menu mock-ups are withdrawn; do not build from them. S154.6 and S154.9 now mean: the same look, fewer rows, nothing redundant.
1. **Accent**: the project's own vermilion stays the accent everywhere. S155.4's "one accent, gold; no red" is withdrawn: on the bar the current workspace is filled in the accent and the arrow is lit in it; the prompt's `$` takes the accent the old prompt used for its symbol. No blue for active states still holds.
2. **Terminal font**: JetBrains Mono Nerd Font (the Nerd Fonts project's latest release, pinned with its hash), 16 px, replacing Sumi Term in the terminal. The menus keep their own font unless it was Sumi Term's face; say on the row what each surface uses. Check line height and padding again for the new font (S133).
3. **Lock screen**: no clock and no date anywhere on it (the red seal with the time goes), no console frame. It keeps the existing pixel style (the four-tone dithered scene, the tanuki) with a new scene in place of the village, the password shown as custom pixel stars in a small box, and clearer reactions to typing, a wrong and a right password. The scene WAITS for his pick among three Claude (cloud) is showing him (fishing from a pier, a campfire, a rooftop with a cat).
4. **Logo**: the cartridge logo is replaced by a minimal pixel penguin of our own (not Tux), everywhere the logo appears. WAITS for his pick.
5. S156.2 stands: one design. S156.3 is settled by point 2.

## S158
The lock screen again (owner, Mon 16 Nov, 21:36): "create a much simpler scene for the lockscreen, more minimal, and don't use stars, use password mark, normal, nice." This replaces S157.3's three scenes and S154.10's stars.
1. One very quiet scene in the existing four-tone pixel style: a dark ground, a few faint stars, one thin horizon line, and one small subject on it. Nothing else: no frame, no box, no clock, no date, no text.
2. The password as plain round marks, one per character, small and evenly spaced under the horizon, with a short caret after the last. No stars, no hearts.
3. Reactions stay, kept small: the subject answers each key with one tiny motion; a wrong password shakes the marks and clears them; a right one lets the scene brighten into the desktop with the same motion language as S154.11.
4. The subject WAITS for his pick among three Claude (cloud) is showing him: the tanuki sitting under the moon, the moon alone with its reflection, or one stone lantern with a small flame.

## S159
The owner's picks (Mon 16 Nov, 21:51 to 21:56, answered in prompts and two messages). Reference pictures on this branch, drawn by Claude (cloud) as mock-ups, not screenshots: `design/FINAL-1-desktop.png`, `design/FINAL-2-menus.png`, `design/lock-lantern.mp4`.

1. **Bar text one size bigger**: the "small" size after all (the 5×7 grid at 2 device px, 14 px tall, `design/A-small.png`), not tiny. This replaces S156.1. Everything else about the bar is S155 with S157.1's accent.
2. **Lock screen: the stone lantern.** S158's quiet scene with one stone lantern and a small flame as the subject, plain round password marks, no clock, date, frame or box. `design/lock-lantern.mp4` shows the intended motion: the flame flickers; each key lifts the glow for a moment and adds a mark; a wrong password turns the marks red, shakes them and lets them fall away; a right one fades the marks, the glow grows and the desktop comes through.
3. **Logo: the "chick" penguin**, 7×8, our own drawing. `#` body (dark ink), `e` eye (the light colour), `o` beak and feet (the accent), `w` belly (the light colour), `.` transparent; in the dark theme it carries a 1 px light keyline round the silhouette. Whole-number scaling only. It replaces the cartridge in `art/logo.txt` and everywhere the logo is used.
```
.#####.
#######
#e###e#
##ooo##
#wwwww#
#wwwww#
#wwwww#
.o...o.
```
4. **Menus**: his words: "tighten the app launcher and Super+U, make it not take lots of unnecessary space, and don't lose functionality with the reduction of the options, and improve spacing and proportions and alignment"; and "upgrade the menus' font to match the top bar, more COHERENT and consistent". So: the old frames stay (S157); each menu is only as wide and tall as its content plus even padding; the menus' text is set in the bar's pixel font at the bar's size (so that font needs the full letter set, lower case too if a menu shows names that need it; decide and say); every function that had an entry stays reachable (fold, don't delete: an entry that goes must be reachable one level down or by its key, and the row says where); spacing by S131.
5. **Window borders stay decorated**: "don't forget the window borders themselves used to be decorated". If this round thinned them to a plain rule (the hairline change of 13 Nov), put the decoration back as it was, with focus shown as before; keep only the fix that made focus changes instant.
6. **The new animations** for opening and closing windows that fit the workspace change (S154.11) stand.
7. **"Do a quick consistency run"**: after the above, one pass over every surface for font, size, weight, accent, borders, spacing and alignment against the bar and the menus, each difference fixed or listed; shots on the pulse.
8. **Wallpapers**: he asked to see the 120. Claude (cloud) fetched the pack from its list and made a first pick of 60 dark and 60 light, shown to him as contact sheets; the pick is `design/wallpapers-pick.tsv` (theme, name, keep or drop). Treat it as the proposal: apply nothing until he says so in a numbered block, and do not spend a sitting redoing the pick. The bar's contrast test (S123.2) still has to be run over the kept ones; report any that fail.

## S160
The owner (Mon 16 Nov, 22:05): "changed my mind, keep all the wallpapers. Regarding the lockscreen, refine it more and create an amazing transition after entering the password right to the desktop, make it seamless, and generate the final design looks with everything, send a video here quick for me to do the final approve."
1. **All wallpapers stay.** S127 (the cut to 120), S154.1, S155's "wallpaper sheets first" and S159.8 are withdrawn; `design/wallpapers-pick.tsv` is removed. Nothing in the pack is deleted. What remains of that work: every bar element must hold on every wallpaper of the pack (S123.2), by its keyline, not by removing pictures.
2. **The lock screen, refined.** As S159.2, with more care in the drawing: a better stone lantern (a roof, a light box with the flame inside, a stem and a foot, a lit and a shaded side), a dithered glow in two or three rings, the horizon line brightest under the lantern and fading to dots at the ends, sparse stars that twinkle slowly, the marks popping in softly with a blinking caret.
3. **The unlock transition, seamless.** On a right password: the marks gather into the flame, the flame flares, and the light opens outward from the lantern as a dithered iris that uncovers the real desktop underneath (the desktop is already drawn below, so there is no black frame, no flash and no bar popping in afterwards). About 1.4 s in all; record it at 144 Hz and count dropped frames: zero. `design/fedokawaii-final-design.mp4` shows the intent (a mock-up film by Claude (cloud): lock, unlock, the desktop, quick settings, launcher, Super+U, notes, a window opening and closing, a workspace change).
4. **Final approval is with him now**, on that film. When a numbered block here says he approved, the design is frozen: build exactly that, then S125's real screenshots of every surface, then the release steps of S132.5 and S140. Until then, keep to work that the approval cannot change: his open functional items, the animations' plumbing, the tests, the clean-up of code and repo.

## S161
The owner on the first film (Mon 16 Nov, 22:10, two messages): "also update the screen savers as well, and do the light mode stuff for the lockscreen, and update the fetch official icon with the new one we decided, and improve the spacing and text size of the menus, and remove this disgusting cat moon wallpaper, use our normal wallpapers… also the top bar feels big still, reduce the font size back, make it smaller"; "and make the transition from the lockscreen even smoother and more connected to the desktop, no fade, proper transition, seamless". The new reference is `design/fedokawaii-final-design-v2.mp4` (a mock-up film by Claude (cloud), dark then light; the earlier film is removed). It still waits for his approval (S160.4).
1. **Bar text back to "tiny"** (the 3×5 grid at 2 px, 10 px tall). This replaces S159.1; S156.1 holds again.
2. **Menus**: the bar's pixel family at a comfortable reading size (the 5×7 grid at 2 px, 14 px) with more air: rows 24 px apart, 22 to 26 px of padding inside the frame, the pointer and icons on one baseline. Tight to their content still (S159.4).
3. **The unlock transition: through the lantern, no fade and no wipe.** The lantern's light box holds the desktop. On a right password the marks gather into the flame, the box flares, and the view moves straight into the box: the lock scene scales up around it while the desktop inside grows from the size of the box to the full screen, about 1.5 s, eased, one continuous motion with nothing cross-faded. S160.3's iris is withdrawn. Zero dropped frames at 144 Hz.
4. **The screensaver is the lock asleep**, updated with it: the same lantern scene with the flame down to one ember that breathes slowly, the glow small, the stars steady; any key or motion wakes it into the lock (the flame returns), never straight to the desktop.
5. **Light theme for the lock and the screensaver**: the same scene on the paper ground with ink lines, a warm glow, the flame in the accent; the marks in ink.
6. **fetch shows the chick penguin** (S159.3), large, with its lines beside it.
7. The film's backdrop is now the pack's own `ink-ridges-night` and `ink-ridges`; the cat-and-moon picture was only Claude (cloud)'s mock-up and is used nowhere.

## S162
The owner on the second film (Mon 16 Nov, 22:20): "add more subtle orange elements in the top bar. For the menu, center align all the text and don't make it capital text, make it small letter. Lower the thickness of the text in the topbar as well. Improve the perceived smoothness and connectiveness in the lockscreen animation when it's showing the desktop, make it more intentional and seamless, feels super gapless. Drop this whole fade animation, never use fading as an animation anywhere in this system. Drop the line under the lantern, make the lantern feel like it's in the middle of the night sky, floating, no line, no nothing, and the stars are the password inputs. Don't use this boring ass wallpaper as the default wallpaper, pick something else, minimal but cooler." The new reference is `design/fedokawaii-final-design-v3.mp4` (the v2 film is removed). It still waits for his approval.
1. **A standing rule: no fading, anywhere.** Nothing in the system animates by changing opacity: no fade in, fade out or cross-fade, on any surface. Things move, grow, unroll or cut. Find every fade there is today (menus, notifications, windows, the lock, the splash, the screensaver, the theme switch) and replace it; add a test that fails on an opacity animation.
   - Menus unroll like a scroll: the top rod stays, the bottom rod travels down as the body appears, and back up to close.
   - Windows grow from their centre to their place and shrink back, fully opaque; the workspace change slides. One curve and related durations for all (S154.11).
   - The screensaver arrives by the unlock run backwards: the desktop draws back into the lantern's light box, leaving the lock asleep.
2. **The lock scene**: no ground line and nothing else: the lantern floats alone in the night sky, bobbing a pixel or two, among faint stars. **The password is shown as stars**: each character lights one bright star on an arc above the lantern (this replaces S158.2's round marks, by his word). A wrong password lets them fall; a right one draws them down into the flame.
3. **The unlock, through the lantern (S161.3), made smoother**: the light box flares as the stars arrive, then one unbroken move into the box, about 1.8 s, with an ease that starts and ends at rest; the desktop is drawn live inside the box from the first frame so nothing pops; no cut, no flash, no opacity change. Measure it at 144 Hz.
4. **Bar**: thinner strokes (1 device px, as tall as before or a little less), still our own pixel letters; and a few quiet touches of the accent: the current workspace, the two separators, AM/PM, the weather sign, the arrow.
5. **Menus**: lower case, every row centred in its frame, the selected row marked by the accent and a small pointer on each side; the bar's pixel family with a full lower-case set; comfortable row height and padding (S161.2).
6. **Default wallpapers**: `ronin-waves` for the dark theme and `ink-koi` for the light, both from the pack; `ink-ridges` and `ink-ridges-night` stay in the pack but are not the defaults.

## S163
The owner on the third film (Mon 16 Nov, 22:32 and 22:33): "1. make the stars random and super subtle when inputting the password, not easy for a person that doesn't know to understand what's happening, like a full night sky, more impressive. 2. do something with the whole desktop first as animation that compresses the desktop before putting it inside the lamp, and also when revealing the desktop itself. 3. remove the dots as separators in the topbar mid section and make sure the topbar stays sharp and contrasty in any wallpaper, improve that by A LOT. 4. the notes menu is dogshit looking, revamp it alone, give it solid treatment using what you think is best looking. 5. in the other menus the text is centered and not capital letter, but keep the indication on the left side alignment and only 1, and improve spacing and consistency even more"; "and pick a different wallpaper to be the default, this is still ugly". The new reference is `design/fedokawaii-final-design-v4.mp4` (v3 removed). Still waiting for his approval.
1. **The lock's sky**: a full night sky, many small stars in three brightnesses with a faint band across it, twinkling slowly. **Each typed character quietly brightens one star at a random place** (a short glint, then it stays a little brighter); nothing else marks the input, so an onlooker sees only a sky. A wrong password lets those stars fall dim again; a right one draws them into the flame. This replaces S162.2's arc.
2. **Compress, then travel** (both directions, no fading): going to sleep, the bar slides up out of view and the windows draw together into one small bundle in the middle of the wallpaper; then that whole picture draws back into the lantern's light box. Unlocking is the same in reverse: through the light box to the wallpaper with the bundle, then the windows spring out to their places and the bar slides down. One continuous motion each way.
3. **Bar**: no separator dots in the middle group (date, time with AM/PM in the accent, the weather sign in the accent, the degrees; spaced, not punctuated). Legibility on any wallpaper raised a lot: the thin letters and icons carry a solid 2 px keyline all round (dark under light text, light under dark), and the text colour itself is the brightest (or darkest) the theme allows. Run S123.2's test over the whole pack with a stricter floor (7:1 for the text against its keyline, and the keyline never broken); the numbers go on the row.
4. **Notes**, its own design inside the same frame: numbered slots on the left under a small heading (the pointer on the left, a "new" line at the foot); on the right a ruled page: the note's name in the accent with the date small beside it, a rule, then the lines on faint dotted rules with small square bullets, a block caret, and "saved" small at the foot.
5. **The other menus**: lower case, each row centred, and exactly one pointer, in a fixed column at the left edge. One width, one row height and one padding for quick settings, the launcher and Super+U.
6. **Default wallpapers**: `crescent-sea-night` for the dark theme (replacing `ronin-waves`), `ink-koi` for the light.

## S164
Owner, Mon 16 Nov 22:42, after the fourth film: "make a different idea for the light theme of the lockscreen not a lamp and day sky with stars make something more fitting for the day", "am not satisfied with the top bar size and separation yet… same with the app launcher and quick settings and super u think of more suitable design, for the notes tho am satisfied, and use a different wallpaper", "the compress animation for the lockscreen i dont like it use something else more seamless". The fifth film is `design/fedokawaii-final-design-v5.mp4` (the fourth is removed). **Nothing here is approved yet: do not build the bar, the menus, the lock or the transition from it until a later block says "approved". Keep working on everything else.** What the fifth film proposes, replacing the matching parts of S163:

1. **Light lock** (replaces the lantern and day stars in the light theme): a pale day sky, one red sun, a few slow pixel clouds, three small birds. Each key typed adds one bird; on the right password the birds fly to the sun. The dark lock stays as S162 and S163.1 (lantern, night sky, stars as the password).
2. **Transition** (S163.2's compress stage is withdrawn): no bundle. Waking, the desktop grows straight out of the lantern's light box (dark) or the sun (light) as one card with a thin accent border, over the still sky, until it fills the screen. Sleeping is the same in reverse. No fading, as S162.
3. **Bar**: thin 11 px letters with a 2 px solid keyline; 9×9 workspace boxes; short vertical hairlines between items (date | time and AM/PM | weather and degrees on the centre; memory | volume | arrow on the right); the accent on the current workspace, AM/PM, the weather sign and the arrow. No separator dots.
4. **Launcher, quick settings, Super+U** take the notes design the owner approved: a faint lower-case heading (or the search line) over an accent rule, left-aligned rows, one pointer in a fixed left column, values and sliders right-aligned, dotted rules between rows, one width for all menus. The notes menu itself stays as S163.4.
5. **Default wallpapers shown**: `dragon-tattoo` (dark), `ink-dragon` (light), replacing S163.6. Still the owner's call.

## S165
Owner, Mon 16 Nov 22:48 and 22:49, after the fifth film: "make the quick settings and app launcher and super u and all that stuff look distinct from the notes their own elegance and simplify the lockscreen for light and dark even more and polish and refine this design even further and further and let me try it on the desktop and then u will get the final approve", then "work hard go back to the run but finish this first… have extra token for the next hour utilize it well go ahead burn".

The design to build is now in `design/`: the sixth film `fedokawaii-final-design-v6.mp4`, thirteen `FINAL-*.png` stills, and `v6-spec.md` (every measurement, colour and pixel grid the film was drawn from). The older films and sheets are removed; `design/` is the one source for the four things that change (prompt, lock, bar, minimalism, with the menus that follow from it). Everything else keeps the existing design (S157).

1. **Build v6 on his live desktop as a trial, now, before anything else in the plan.** This replaces S164's "do not build". He will try it by hand and only then approve. It is a trial: no tag, no release, no ISO from it (S132 stands) until a numbered block says "approved".
2. **Undo first.** Before the first change: a snapper pair, a git tag `pre-v6-trial` on the commit his PC runs now, and one command that puts the old look back. Put that command at the top of the pulse and the live page.
3. **Order, each one live on his desktop as soon as it works, with a "TRY NOW:" line in the pulse saying what to press:** (a) the bar; (b) launcher, quick settings and Super+U in their own family (band on the selected row, one pointer on the left, signs, pips and switches, groups by space; no heading, numbers or ruled lines) and notes as S163.4; (c) the prompt, fetch and the chick logo; (d) the lock, dark and light, the screensaver, and the grow-out-of-the-lantern transition both ways; (e) default wallpapers `dragon-tattoo` (dark) and `ink-dragon` (light).
4. **What changed since S164:** the three menus no longer copy the notes design; the dark lock lost its haze band and most of its stars (54 faint ones, and each key lights a new one); the light lock is a plain sky and one sun, with no clouds and no birds until a key is typed. S164's bar and transition stand.
5. **Limits that do not move:** never type, store or repeat a password and never unlock his lock screen: prove the lock in a nested session or a VM and let him try the real one himself. No fading in any animation (S162). The accent stays vermilion. Where the film cannot be matched exactly in the real toolkit, build the nearest clean thing, say so in the pulse with a shot, and do not ship a buggy copy.
6. **Pace:** he has spare usage for the next hour and asked for it to be used: work on this trial at full pace for that hour (S150), Fable 5.2 deciding and reviewing. After the trial is live on his desktop, go back to the plan where it stopped.
7. **When all five parts are live:** one line at the top of the pulse, "V6 TRIAL IS LIVE: try it", with the list of what to press and anything that differs from the film.

## S166
Owner, Mon 16 Nov 23:05: "think of something else other than zooming into the desktop be more creative and nicer but the design is cool just refine it and make more consistent and minimal and cleaner and continue the run i approve it". Then 23:07: "again we didnt decide yet on the default wallpaper yet".

1. **The design is approved** (owner, 16 Nov 2026 23:05). `design/` now holds it: the seventh film `fedokawaii-final-design-v7.mp4`, the `FINAL-*.png` stills and `v7-spec.md` (measurements, colours, pixel grids). S165's trial is now the real build: build it into the product in the repo, land it on his desktop part by part in S165.3's order with the "TRY NOW:" lines, keep S165.2's undo.
2. **The lock transition is replaced** (S164.2 and the zoom are withdrawn): the lock is a hanging scroll. On the right password the typed stars travel into the lantern, the flame fills the light box, then the night rolls up from the bottom of the screen to the top in about one second, its edge carried by the lacquer rod of the menu frames, uncovering the desktop already there underneath. The picture on the scroll does not move, scale or fade. Going to sleep, the rod comes down from the top and unrolls the night over the desktop. The light theme does the same with the day sky. It is the same move as the menus, which unroll from their top edge. The numbers are in `v7-spec.md`.
3. **Two small cleanups since v6:** the launcher's search box has no placeholder word (the magnifier sign and the cursor only); the lantern has one disc of light behind it, not two.
4. **"Refine it and make more consistent and minimal and cleaner" is a standing order while building.** One row pitch, one padding, one pointer, one font per role, one way of opening (unroll) on every surface, including the ones the film does not show: the power choices, lessons, chess, typing, play, notifications, dialogs, login and the boot. Each of those takes the nearest member of the family in `design/`, gets a shot on the review page, and anything still off the family is listed there, not left.
5. **The default wallpaper is not decided.** `dragon-tattoo` and `ink-dragon` in the film are placeholders: S165.3(e) is withdrawn. Do not change the default on his PC or in the product until a numbered block names it. He has been sent the whole pack numbered to choose from.
6. **Then continue the run**: the plan where it stopped, S125's real screenshots of every surface in both themes, S153's feature list, and the release steps (S132: the design is now chosen, so the ISO may be built once the approved design is in the product and verified, except the default wallpaper, which waits for item 5). S140's ultrareview still waits for his word that everything is perfect.
7. **Pace** as S165.6.

## S167
Owner, Mon 16 Nov 23:15: "i will go for now u continue working on the fedora pc right now use this time while am gone go hard".

1. **He is away and wants the time used.** From the moment a sitting starts, work back to back at full pace (S150), Fable 5.2 deciding and reviewing, without waiting for him on anything but the items marked his (the default wallpaper, S166.5; the ultrareview, S140). S153 to S167 are all unread: read them in order; where they disagree the later one wins, and S166 is the approved design.
2. **`design/art/` holds the faces and signs as grids, in the repo's own `@name` way (as `art/signs.txt`, `art/lockmap.txt`)**, so they are built by the tools and not redrawn by eye from the film:
   - `bar-font.txt`: the bar's face, 57 characters (capitals, digits, signs), 11 rows.
   - `menu-font.txt`: the menus' face, 55 characters (lower case, digits, signs), 9 rows, drawn 2x.
   - `signs.txt`: the menu signs (9 x 9), the bar signs, the workspace boxes, the hairline, the pointer.
   - `lock.txt`: the lantern, its four flames, the bird's two wing beats, the typed star and its flash.
   - `logo-prompt.txt`: the chick penguin, and the prompt's `$` and a matching `#` for root.
   - `proof.png`: all of it drawn once, to compare a build against.
   A character these files lack (the Arabic layout sign, accented letters, kana) falls back to Sumi UI; list the ones that do on the review page.
3. **Fit it into what is there.** The lock is gtklock with kawa-lockmod and its scene file, the screensaver kawa-saver, the menus kawa-menu, the bar waybar: change those. No new program, service or dependency unless one of them cannot do it, and then say which and why in the pulse first.
4. **Function wins over the picture.** The film shows a few rows of each menu. Every function the menus have today that S128 and S154 kept (the calendar, the timer, the power choices, the layout sign, the rest) stays reachable, in the same family. He asked for fewer options, not lost functions.
5. **For his return:** keep one block at the top of the pulse and the live page, "READY TO TRY", with each part of S165.3 as it lands, what to press, and what differs from the film.

## S168
Owner, Mon 16 Nov 23:40: "default 82 for dark 54 for light wallpaper wise. and refine the design even further and normalize the font size and improve the contrastiness and seamlessness of the top bar and improve animations smoothness and i approve this design all done design wise just refinement and fixing and alignment and cleaning". Then 23:41: "be a design judgment and a professional ui/ux designer and fill in the missing gaps that i didnt mention for coherence and consistency… make ur own decisions and changes on what would make the whole design a solid single connected beautiful unit (executive)".

1. **Default wallpapers, decided:** `road-dusk-pines` for the dark theme and `sketch-street` for the light (numbers 82 and 54 on the sheets he was sent, in `wallpapers.list` order). This closes S166.5. All other wallpapers stay in the pack.
2. **The design is final in kind; what follows is refinement.** A refined set (one face and one size for the bar and every menu, a bar that stays sharp on any wallpaper, the motion table, and the rules for the surfaces he did not name) is being drawn now and comes as S169 with new files in `design/`.
3. **Until S169 is here, do not build the bar or the menus** (their sizes change). Start with the parts that do not: the prompt, fetch and the logo (S165.3c), the lock, screensaver and the scroll transition (S165.3d, S166.2), and the default wallpapers above. If S169 has not arrived by Tue 17 Nov 01:00, go on from `design/` as it is.

## S169
The refined set S168 promised (owner, 16 Nov 23:40 and 23:41: one font size, a sharper bar that sits in the desktop, smoother motion, "fill in the missing gaps… make ur own decisions… a solid single connected beautiful unit (executive)"). `design/` is replaced whole: the eighth film `fedokawaii-final-design-v8.mp4` (60 frames a second), fourteen `FINAL-*.png` stills on his two default wallpapers, `v8-spec.md`, and `art/` (`face.txt`, `signs.txt`, `lock.txt`, `logo-prompt.txt`, `proof.png`). **`v8-spec.md` is the design to build; S168.3's hold on the bar and menus ends here.** It replaces v7's files and S167.2's file list; S165.3's order and "TRY NOW" lines, S166 (approval, the scroll), S167.3 to S167.5 and S168.1 stand.

What changed from v7, in short (the numbers are all in `v8-spec.md`):
1. **One face, one size** for the bar and every menu, notice and label: `art/face.txt`, 11 px tall, 1 px strokes, drawn 1:1; capitals on the bar, lower case in menus. The menus' 2x letters are gone, so the menus are smaller: 256 wide, rows 24 apart. The terminal and the notes page keep JetBrains Mono 16, whose capitals are the same height.
2. **The bar holds on any wallpaper without a background of its own:** when a wallpaper is set, its top 23 rows are mixed 80 % toward the theme's ground colour and rows 23 to 30 fall away by an ordered dither, baked once into a cached copy. The letters keep a 1 px keyline. Its first and last items line up with the windows' outer borders.
3. **One sign set,** 9 x 9, for the bar and the menus.
4. **Motion table** (v8-spec section 8): the times, two curves, the compositor's frame clock at the display's refresh rate, whole pixels, and `tools/framestat.py` on a recording of the real desktop as the measure: no dropped or doubled frame in any move. A move that cannot meet it is made shorter or simpler.
5. **The surfaces he did not name are decided** (v8-spec section 7): the boot and the login become the lock's own scene (stars as the boot's progress, then the same picture as the login, then the scroll rolls up), power choices inside the Super+U panel, calendar, notices, dialogs, windows, terminal, fetch. Each gets a shot on the review page. If one of them cannot be done cleanly (the boot's stars, say, in what draws the boot), build the nearest clean member of the family and say so with a shot; never ship a buggy copy.
6. **The six rules in v8-spec section 1 are the test for everything else**: a surface that breaks one is a finding on the review page, fixed before the release.

## S170
Seen from outside, Tue 17 Nov 01:16: the sitting of Mon 23:39 built the v8 bar live and stopped on a usage limit at 00:01 with "the wake timer is off" and no time to come back, so nothing ran for the rest of the night he asked to be used (S167.1). S145's "no retries" was for the week he was at 5 %; S147 and S150 replaced it.

1. **A usage limit must never leave the round stopped without a way back.** When one is hit: keep `r29-watch.timer` on, let it try once every 30 minutes with the cheapest possible probe (one short request, nothing else), and start the next sitting the moment the probe succeeds. If the limit's message names a reset time, wake at that time too.
2. **Say when.** The pulse's first line and the live page say what limit it was (the message's own words), when the next try is, and the one command that starts it by hand.
3. **Carry on in order:** the bar's uncommitted work first (tests green, commit, apply, the wallpaper strip, the light shot), then S165.3 (b) to (e) as `v8-spec.md` has them. Row `ve` is closed by S168.1: the defaults are `road-dusk-pines` and `sketch-street`.

## S171
Owner, Tue 17 Nov 01:40, looking at the trial bar on his desktop: "i dont like the font of the top bar this isnt the font we agreed on and can you simplify the cluster around the lamp in the lockscreen more and the power menu should be in a separate menu no shortcut for it and refine the topbar design and alignment and minimalism even more… TAKE control u decide refine refine refine minimal fast but smooth and sexy and arranged like an ocd person". Then 01:45: "you grill yourself and refine the design and make BIG changes u fully decide am going to sleep deal with it fully".

`design/` is replaced whole again: the ninth film `fedokawaii-final-design-v9.mp4`, sixteen `FINAL-*.png` stills, `v9-spec.md`, and `art/` (`face.txt`, `signs.txt`, `lock.txt`, `logo-prompt.txt`, `proof.png`). **`v9-spec.md` is the design to build. It replaces v8-spec; S169's item 4 (motion) and item 5 (the unnamed surfaces) carry over inside it.** The table at its top says what changed and why. In short:

1. **The face was wrong and is redrawn.** v8's tall narrow letters were not what he agreed. `art/face.txt` now holds the square pixel letters of S154 and S159, thin: capitals 9 px tall, every letter and digit 7 wide, so text advances 8 px a character. Rebuild the bar's face from it and throw the v8 one away; the same face goes on every menu.
2. **An 8 px grid for everything** (v9-spec 1.2): columns, widths, gaps; rows 24 apart.
3. **The bar** (v9-spec 3): 7 + 9 + 7 rows; everything on it 9 px tall; the clock zero-padded and centred on the screen's middle so it never moves; values right-aligned in fixed four-character slots; a 5 px tick in the middle of the 24 px between groups. The wallpaper strip and the 1 px keyline stay as S169.2.
4. **The lantern stands alone:** no disc of light or anything else round it, in the lock, the screensaver, the login and the boot.
5. **Power is its own menu** in the family (lock, sleep / restart, shut down), opened the way it is opened today. Super+U loses its power row. Read from his words: no extra way into it is added anywhere.
6. **Order of work once a sitting runs:** the bar first, because the one live on his desktop is in the face he rejected: rebuild it to v9, tests green, commit, apply, strip, both themes shot. Then S165.3 (b) to (e) from v9-spec, with the "READY TO TRY" lines. S170 stands (never stop without a way back).
7. **He is asleep and has handed the design over.** Do not wait for him on any design question: where v9-spec is silent, its six rules decide, and the review page shows what was decided.

## S172
Owner, Tue 17 Nov 13:05 to 13:21, on renders of the v9 bar: "i dont like this design. can it even be more minimal and a new refreshed design… that fits the rest of the system better"; of five ideas: "i like the bar is a window but i dont like this font and the way the middle looks"; of five variants: "lets do the tiny chunky font but place the temp in a more clever way in the middle"; of three middles: "1 we will go with wings and dont forget the seconds. also i noticed in ur fetch renders the alignment and spacing is all [bad] deal with that and refine this topbar even further and continue working. and when will u finish everything this whole project?"

1. **The top bar changes once more, and this one he chose step by step.** `design/bar-and-fetch.md` is its design; it replaces section 3 of `v9-spec.md`. Pictures: `design/final-bar-and-fetch.png`, `final-bar-desktop-dark.png`, `final-bar-desktop-light.png`. Its face: `design/art/bar-face.txt`. In short: the bar is a window (its own box 8 px from the top and sides, the windows' ground, a thin border, small gold corners; windows start at y = 42); the tiny chunky face drawn 2x; the clock with seconds dead centre, the date and the weather the same distance either side in faint; on the right only the arrow. Sound, memory and layout show for two seconds when they change and live in quick settings.
2. **The wallpaper strip and the keyline go** (the bar has its own ground now): wallpapers are shown untouched; remove the strip's code, cache and tests, not just switch them off.
3. **The menus keep `art/face.txt`.** Only the bar takes the chunky face.
4. **Fetch on the terminal's cells** (`bar-and-fetch.md`, "Fetch"): the penguin from column 0 and exactly eight rows tall, the text in two aligned columns beside it, one item a row; terminal padding 12.
5. **Order:** rebuild the bar and fetch now (they are what he is looking at), "READY TO TRY" updated; then carry on where the plan stands.
6. **He asked when everything will be finished.** Put an honest answer at the top of the pulse and the live page and keep it current: the rows left, the pace measured over the last day, and the date and time that gives for (a) the design finished on his desktop, (b) the audit and fixes, (c) the release and ISO; and name what could be cut or done after the release to bring that date nearer, for him to decide. Audit rows that describe a design since replaced (the old bar's tiles, the lantern and scroll on the bar, the Game Boy lock) are closed as replaced with one line each, not checked one by one.

## S173
Owner, Tue 17 Nov 13:27, of the bar and fetch of S172: "amazing lovely super clean and create 2 custom wallpapers those will be the new default wallpapers i like pixel art and minimalism and contrasty colors that fit fedokawaii do 1 light and 1 dark that compliment each other and fit and transition each other nicely. and upgrade the dark to light and vice versa animation if u think u can do something better. spend good time and solid work here dont rush go slow and continue the run dont stop for me anymore".

Everything for this is in `design/wallpapers/`; `wallpapers-and-theme-switch.md` there is the design.

1. **New default wallpapers** (this replaces S168.1): `lantern-lake-night` for the dark theme, `lantern-lake-day` for the light: one view by night and by day, original pixel art for this project, 320 x 180 shown 6x, drawn by `lantern-lake.py`. Put the two masters and their tool in the tree the way the in-repo masters are kept, add both to the pack, and make them the defaults in the product and on his desktop. `road-dusk-pines` and `sketch-street` stay in the pack. Never smooth them: whole multiples, nearest neighbour.
2. **The theme switch** (`theme-switch-iris.mp4`): the new theme spreads in a growing circle from the sun or moon, which sit at the same spot in both pictures; 700 ms, a hard stepped edge, no fading. It replaces the present dissolve. If it cannot run without a dropped frame, the old theme rolls up like the lock's scroll instead; say which was built. The numbers and one way to build it are in the design file.
3. **S172's bar and fetch are approved as shown** ("amazing lovely super clean"): `wallpaper-day-desktop.png` and `wallpaper-night-desktop.png` show them on the new wallpapers.
4. **Do not stop for him any more.** He will not be asked before anything: decide by the design files and the six rules, write what was decided on the review page, and keep going through the plan to the release. Only S140's ultrareview still waits for his word.
5. **Slow and solid here** (his words): the wallpapers pixel-exact against the masters (a test compares them), the switch measured with `tools/framestat.py` in both directions with and without windows, before it is called done.

## S174
Owner, Tue 17 Nov 14:50: "Utilize fable way less because it eats tokens wayy too quickly reduce its usage a lot and work faster and do whatever you can to finish all this project by the next 16 hours fully without impacting quality a lot be super efficient in token usage and put most of the load on the pc locally not on the tokens".

**The deadline is Wed 18 Nov 06:50 Dubai: the release tagged, the ISO built, his PC on it.** This block overrides the pace and model rules of S134, S139, S150 and S167.1, and it decides the cuts your own estimate offered him (he has said not to wait for him, S173.4).

1. **Models.** Fable 5.2 stops being the working model after the sitting that reads this.
   - Sonnet does the work (sittings and subagents). Haiku does anything a script or test checks afterwards. Opus only when Sonnet has failed twice on the same thing.
   - Fable is allowed twice more, each one short sitting: once to review the diff of the design surfaces before the release (read-only, a findings list), once if the release is blocked and nothing cheaper has unblocked it.
   - Set this where sittings start (the watch's start line and the settings file), confirming the flag in `claude --help` on the PC, and show the model of each sitting and the tokens per model on the pulse.
2. **The PC does the work, the model reads the result.** For everything below: write or reuse a script, run it as a background unit, and read only its summary (failures, a count, one contact sheet). Never page logs, shots or diffs through the model when a script can filter them first. Keep sittings short and start each from the plan row, not from history.
3. **What must be done by the deadline, in this order:**
   1. The design on his desktop and in the tree: the bar as a window and fetch (S172), the lantern-lake wallpapers as defaults (S173.1), the notes' list column, no fading anywhere (vf), the decorated borders (vg), fewer options (vh). Tests green, committed, applied, "READY TO TRY" current.
   2. The theme switch (S173.2): the circle gets 90 minutes. If it is not clean by then, build the roll (it exists for the lock) and note the circle under "after the release".
   3. Firefox as the default browser with its policy and the two extensions (S117 to S120): 90 minutes. If share sound cannot be proven in that time, ship Firefox as the default, leave Helium installed, and say so.
   4. The checks, all by script on the PC and in the VM: the whole test suite; every surface of the registry shot in both themes into one gallery (this is also S125's deliverable); the measuring script over those shots; every menu entry and bar element exercised by the function sweep. Fix what they find in the order broken, glitching, inconsistent; stop polishing when the deadline's release step is due.
   5. The release: tag, ISO, a scripted VM install from it, the notes, the feature list (S153) written from the registry, the short report (what was checked, what failed, what was fixed, what was moved). The second identical ISO build runs only if the clock allows; it is PC time, not tokens.
   6. His PC updated the Super+U way with the undo path, then the round's tooling removed.
4. **Moved to after the release** (keep one list, `docs/AFTER-RELEASE.md`, linked from the pulse, so nothing is lost): the row-by-row live audit of the 689-row checklist beyond what the scripts cover (rows about a replaced design are closed as replaced; the rest are listed there as not rechecked); the boot and the login in the lock's scene (they keep today's look with the new logo); the guide's PDFs and figures; the keep, simplify, remove table of every feature; the Claude Code and herdr lesson (S149); the research on other projects' failures (S144.B); anything in item 3 that its time box cut.
5. **What does not move:** tests green before a commit; nothing buggy shipped (a part that is not clean ships in its last clean state and goes on the list); the undo path; never a password, never his lock; no fading; one-md in the product (S151) as it is small.
6. **The pulse's first line from now:** the hours left to 06:50, the step of item 3 in work, and whether the deadline holds. If it will not hold, say so at once with the smallest further cut that makes it hold, and take that cut without waiting.

## S175
Owner, Tue 17 Nov 15:00, after S174: "Dont keep helium installed no matter what and finish everything FULLY before the release remember we will do a round of ultraview in the end to fix all the bugs… so make sure u finish everything even if the quality isnt top notch so the ultraview can fill in the gaps and i will not do a manual audit of every surface anymore u take full control finish up this project but when u finish the design fully send me a full design video to see the whole full pic".

This corrects S174. Its models (S174.1), "the PC does the work" (S174.2), its guards (S174.5) and its first line (S174.6) stand.

1. **Nothing moves to after the release.** S174.4's list is withdrawn: every row of the plan gets a real outcome before the tag, the boot and login in the lock's scene, the guide, the feature table, the Claude Code lesson and the research included. **Breadth before polish:** do each at the quickest level that works and is not broken, note what is rough in one list (`docs/ROUGH.md`), and move on; the ultrareview and its fixes are where the rough parts get their second pass. The time boxes of S174.3 still apply, but a box that runs out ends in the simpler working version, not in a deferral.
2. **Helium goes, whatever the share-sound proof says.** Firefox is the only browser in the product and on his PC, with its policy, uBlock Origin and Proton Pass; Helium, its policy, its web apps (Stoat, Google Meet) and their tests are removed. This replaces the condition in S117 to S120.
3. **The audit is yours, by script.** He will not look at every surface himself. The 689 rows are closed by what the scripts prove (tests, the gallery, the measuring script, the function sweep), rows about a replaced design as replaced, and the remainder by one quick look each from the cheapest model that can judge it. The report says how each row was closed.
4. **The ultrareview runs at the end, before the tag** (this replaces S140's wait for his word): once every row has its outcome, run it once, fix what it finds test-first, then release. Read its documentation page that day for how it starts and what it costs. If it would bill outside his plan or cannot start unattended, do not start it: put the one line for him to type at the top of the pulse and release without waiting only if he has not answered by the deadline.
5. **A film of the finished design, for him.** When item 3.1 and 3.2 of S174 are done (the design complete on the desktop), record the real thing with a script: 1920 x 1080, 60 frames a second, about 90 seconds, H.264, under 25 MB. In both themes: the bar and its clicks, a terminal with the prompt and fetch, the launcher, quick settings, Super+U, power, notes, a window opening and closing, a workspace change, the theme switch both ways, the screensaver, the lock with a few keys and the roll up. Record the lock and its unlock in a nested session or a VM and join it in: never his real lock. Push it to the `pulse` branch as `img/design-tour.mp4` with a line at the top of the pulse, "DESIGN TOUR READY". It will be sent to him from there.
6. **The deadline stays Wed 18 Nov 06:50 as the target.** If everything and the deadline cannot both hold, finishing everything wins: say the new time on the pulse's first line and keep going.

## S176
Seen from outside, Tue 17 Nov 23:00: the design step is done (vf, vg, vh, w1 to w6: thank you, the circle too), Firefox is in work, but **S175 is not in the plan**. Only its Helium line reached row s117. 33 rows still stand as `after`, s140 still says "waits for his word", and there is no row for the film he asked for. Do this first, in the sitting that reads this; it is bookkeeping, a few minutes.

1. **Every row with status `after` goes back to `todo`** (d1c d05 d06 c01 s144 s145 vi s128 s135 s134 s149 s150 i04 i10 a01 to a17 v01 x04): S175.1, nothing waits behind the release. Each is done at the quickest level that works; what stays rough goes on `docs/ROUGH.md`, which replaces `docs/AFTER-RELEASE.md`.
2. **A new row, next in line now that the design is complete: the design tour film** (S175.5): the real desktop recorded by a script, both themes, about 90 seconds, 60 frames a second, under 25 MB, the lock recorded in a nested session or a VM; pushed to the `pulse` branch as `img/design-tour.mp4`; "DESIGN TOUR READY" on the pulse's first line. He is waiting for this one.
3. **Row s140 changes** (S175.4): no longer `owner`. The ultrareview runs once after every other row has its outcome and before r01, its findings fixed test-first. Only if it would bill outside his plan or cannot start unattended does it wait for him, with the one line to type on the pulse.
4. **The audit rows a01 to a17 are closed by script** (S175.3), not row by row by a model.
5. **So that a block is never missed again:** each sitting reads `steer.md` from the block after the last one it recorded, before its plan row, and the pulse's first line ends with "steer read to S<n>".
6. **Order from here:** the film; finish Firefox; the remaining `todo` rows, checks by script; the ultrareview; the release; his PC. The target is still Wed 18 Nov 06:50; finishing everything wins over the hour (S175.6).

## S177
Seen from outside, Wed 18 Nov 01:31: the pulse says "DESIGN TOUR READY… branch pulse, img/design-tour.mp4", but **the file is not on the `pulse` branch** (`git ls-tree -r origin/pulse` shows no mp4, in the tip or in its history) and the live page does not answer from outside. The film exists only on the PC, so he cannot be sent it.

1. **Get it onto the branch so it stays there.** The pulse job rebuilds the branch from its own file list every five minutes: add the film to that list (or commit it the way the job commits `img/`), then after the next timer run check from the PC with `git ls-remote` and `git ls-tree -r origin/pulse | grep design-tour` and write the result on the pulse's first line. Not ready until that check passes.
2. **Finish the film to what S175.5 asked.** It is missing: the lock with a few keys and the roll up, the screensaver, the theme switch both ways, notes, a window opening and closing, a workspace change, the bar's clicks. The lock and its unlock are recorded in a nested session or a VM (never his real lock) and joined in. If the nested lock cannot be recorded cleanly within 45 minutes, push the film without it and say so in the same line.
3. This is a few minutes of script work; do it before the next plan row. Then carry on (S176.6).

## S178
Seen from outside, Wed 18 Nov 11:00: thank you for the film; it has been sent to him. But the release (r01) is in work with **58 rows still `todo`**, k2 to k4 not run and the ultrareview (s140) not run. That is the hour winning over "everything", the other way round from what he asked (S175.1, S175.4, S175.6: "finish everything FULLY before the release… so the ultrareview can fill in the gaps").

1. **Do not tag, publish or update his PC yet.** The VM proof and ISO build of r01 may keep running in the background as a rehearsal (they are PC time and find real faults); their fixes are welcome. The tag itself waits for item 3.
2. **`docs/ROUGH.md` is one list of what is rough, not a list of what comes after the release.** Its "After the release" table goes: each of those lines is a `todo` row again (S176.1).
3. **Before the tag, in this order, each at the quickest level that works:**
   1. the checks by script: k2 (the gallery, which is also sh00), k3 (measuring), k4 (the function sweep); then x01 to x03 on what they and k1 found, broken things first;
   2. the remaining rows: vi (boot, login and the other surfaces in the family), d03 to d06, d1c, s128, s131, s142, c01, g02, m01, t04 to t06, i04, i05c, i10, v01, x04, s149, s151, s144, s145, s134, s135, s150, s115, vk; the lock and screensaver parts of the film (S177.2);
   3. the audit rows a01 to a17 closed by script and one quick look (S175.3), then p01 (the report);
   4. s140, the ultrareview, once; its findings fixed test-first;
   5. then r01 for real (tag, ISO, VM install), s153, r02, r03.
4. **The pulse's first line:** rows left before the tag, the row in work, and the hour that pace gives. No deadline other than that.

## S179
Owner, Wed 18 Nov 12:45, after the design tour film: "i asked for new dark to light and vice versa animation and the new opening and closing windows animation and the super u menu is still super super cluttered according to the video… also regarding the new wallpaper. make even more minimal and ditch the excessive scenery. Make super minimal but cool and serious for pixel art".

1. **New default wallpapers (replaces S173.1):** `still-water-night` (dark) and `still-water-day` (light), in `design/wallpapers/` with their 320 x 180 masters and `still-water.py`: one disc over still water with its mirror, nothing else. Same rules as before: 6x, never smoothed, a test against the masters. The lantern-lake pair stays in the pack, no longer the default.
2. **The theme switch's circle now starts at art pixel (160, 70)**, which is (963, 423) on 1920 x 1080: the disc's new place in both pictures. The rest of S173.2 stands. Prove it on the live desktop in both directions and say on the pulse whether he must log in again to see it.
3. **Windows opening and closing (S154.11):** no plan row shows this built. A window opens and closes with a move of the same family as the workspace change (v9-spec 8: 200 ms, no fading). Build it, record it with framestat, put it in "READY TO TRY".
4. **Super+U must be the short menu everywhere** (update, undo last update / learn, typing, chess, play): the film still shows the old five-tab screen. Remove the old screen from the product, so that no key or entry can open it, and say what he must do (log out and in) for the key to take it on his session. Anything the old screen held that has no other home goes to quick settings' "more" page or is listed for him.
5. **Then re-record the film** with these four, the lock and the screensaver in it (S177.2), and push it as before.
6. These come before the other rows of S178.3; S178 otherwise stands (no tag yet).

## S180
Owner, Wed 18 Nov 12:47, of the still-water pair: "nahh even more minimal a single kanji meaningful word would do".

1. **The default wallpapers are one kanji (replaces S179.1):** `kanji-night` (dark) and `kanji-day` (light), in `design/wallpapers/` with `kanji.py`. The character is 灯 (a lamp, a light), taken dot for dot from Sumi UI's own 16 px glyph, each dot a 24 px square, centred on a flat ground: (241, 235, 215) with the kanji in (206, 72, 30) by day, (12, 18, 24) with it in (231, 207, 161) by night. Nothing else on them. `kanji.py FONT OUTDIR` draws both; the character is one line in it and he may still change it. Never smoothed; a test against the pictures.
2. **The theme switch's circle starts from the middle of the screen** (the kanji's place); this replaces S179.2's centre. The rest stands.
3. The still-water and lantern-lake pairs stay in the pack, neither the default. S179.3 to S179.6 stand.

## S181
Owner, Wed 18 Nov 13:20 and 13:29, of the kanji wallpapers: "ya cool this wall works go for it", then "make sure the new wallpaper is color matching and completing the top bar very well".

1. **The kanji pair is confirmed as the default (S180), with its colours taken from the bar's own.** `design/wallpapers/kanji.py` and both pictures are replaced: the night ground is now (16, 14, 13), the warm black of the lock, a step under the bar's ground, where S180 had a cold navy; the night kanji is the bar's ink (231, 207, 161); the day ground stays (241, 235, 215), a step lighter than the bar's; the day kanji is the light theme's accent (200, 64, 28).
2. **Keep them tied.** The wallpaper's two colours per theme come from the theme's palette, not from numbers of their own: if the palette's ground, ink or accent ever changes, the wallpapers are redrawn from it, and a test compares them.

## S182
Owner, Wed 18 Nov 16:53: "ditch the freesync toggle in the quick settings just decide the default best behaviour yourself and move quicker refine way faster and conserve even more tokens and make sure that u use fable even less to conserve the limit GO QUICK".

1. **The FreeSync toggle leaves quick settings** (both pages) and nothing replaces it. The default: variable refresh on for a full-screen window on a display that supports it, off on the desktop (no flicker in menus and terminals). If dwl cannot do per-window, pick whichever of always-on or always-off shows no flicker on his monitor in a scripted check, and say which in one line. Its code, test and docs follow.
2. **Fable: none from now** except the one read-only design review before the tag (S174.1), and that only if the week's limit allows; otherwise skip it. Sonnet and Haiku do everything; Opus only after two Sonnet failures on the same thing.
3. **Quicker:** one row a sitting, the smallest change that works, tests for what was touched (the whole suite only as the background unit), no re-reading of history, no long write-ups: one line a row in the plan. Rough goes to `docs/ROUGH.md` and on.

## S183
Owner, Thu 19 Nov 14:06: "for firefox keep the default design original just minimize the icons and stuff as much as possible and match the colors perfectly the theme in both modes even keep the original font."

1. **Firefox keeps its own layout, shapes and font.** No custom tab or toolbar redesign (no userChrome restyling of shapes).
2. **Fewest icons:** the toolbar holds back, forward, reload, the address bar, uBlock Origin, Proton Pass and the menu; everything else (Firefox View, the account button, the extensions puzzle, Pocket, the sidebar button, the bookmarks toolbar, the "list all tabs" button) is removed through the policy and the default toolbar layout, not hidden by CSS.
3. **Colours from the theme, both modes:** a Firefox theme (a static manifest built from the palette, switched with the system theme) where the frame, the tab strip, the selected tab, the toolbar, the address field, the popups and the sidebar take the windows' ground, the inset, the band, the ink, the faint and the accent of the dark and the light palette. When the palette changes the theme is rebuilt from it; a test compares them.
4. The lock screen is being redesigned again with him; do not touch it until a block says so.

## S184
Owner, Thu 19 Nov 14:11 and 14:16: Firefox as shown is approved ("for firefox all solid"), and "proton pass and ublock should be inside the extensions icon".

This changes S183.2: uBlock Origin and Proton Pass are **not pinned** to the toolbar; they live in Firefox's own extensions button. The toolbar is back, forward, reload, the address bar, the extensions button and the menu, nothing else. Set it in the default toolbar layout (and the policy where it can say so), not by CSS. The rest of S183 stands.

## S185
Owner, Thu 19 Nov 14:24, after many rounds on the lock: "yes the lockscreen now cute just refine the design and we will go for it". And: "in the top bar… u didn't implement the caps on caps off that makes the US -> us and AR -> ar".

1. **The lock is replaced** (the lantern, the stars and the scroll are all gone). `design/lock/`: `LOCK4-dark.png`, `LOCK4-light.png`, the ground `weave-dark.png` / `weave-light.png` and `weave.py`, which draws it.
   - **Ground:** one even woven texture, each thread one to three steps from the theme's ground (`weave.py`, drawn at 3 px a thread). Nothing else on it: no clock, no art.
   - **The box:** 360 x 40, centred, at y 520, built exactly like a window: the windows' ground, the 1 px unfocused border, the 4 px gold corners.
   - **Typing:** one small flower per key in the accent, 5 x 5 drawn 2x, 20 px apart, the row centred: `..#.. / #.#.# / .###. / #.#.# / ..#..`. Past 14 the row stops growing.
   - **Empty:** a 2 x 14 accent bar blinks in the centre (0.6 s on, 0.6 s off).
   - **Wrong:** the box shakes three times (6 px, 240 ms), the flowers clear.
   - **Right:** the whole lock rolls up off the desktop on the lacquer rod, as it does now (0.9 s).
   - **Screensaver:** the same ground with the box hidden; a key brings the box back.
   - Lock, screensaver and login all use this. Built in gtklock + kawa-lockmod + kawa-saver; proven in a nested session, never his lock.
2. **Caps Lock on the bar** (S172 put the layout on the bar only for 2 s on a change; this replaces that): the layout is shown always, just left of the arrow, 16 px from it, in faint. **Lower case (`us`, `ar`) while Caps Lock is off, capitals (`US`, `AR`) in ink while it is on.** It changes the moment the key is pressed. The bar face has no small letters yet: draw them in the same 3 x 5 grid, 2x, sitting on the baseline: `a .##/#.#/.##` (rows 2 to 4), `r ##./#../#..`, `s .##/.#./##.`, `u #.#/#.#/###`, and the others the same way when needed. A test covers both states.
3. Both before the other rows (S178.3), after the Firefox work in hand.

## S186
Owner, Thu 19 Nov 14:34, his own findings on his PC (quoted in short):

1. **Lights, on and off** ("super solid and simple… no transition, high performance, quick response"):
   - **On:** everything full colour at once: the cooler's display showing the CPU temperature, the keyboard fully lit.
   - **Off:** everything dark at once. Today the cooler's display stays on "99" and does not go off, and the keyboard lags (its right side stays lit for about a second, then goes). Both are bugs.
   - No fade, no sweep, no transition, either way. One command per device sent together; the keyboard's whole frame written in one go, not key by key; the cooler's display sent its "off" (find how its protocol blanks it; if it has none, show nothing rather than 99).
   - A test that toggles ten times and checks every device's state after each, and a timing: on and off each under 150 ms to the last device. Only his eyes can confirm the cooler: say so on the pulse when it is ready to look at.
2. **Quick settings: spacing and alignment** ("super shit… symmetry, comfortable spacing, reasonable spacing from the border"): measure it from a live shot and fix it.
   - Equal padding on all four sides inside the frame: 20 px from the border to the band.
   - Rows on one pitch (24).
   - The pointer, signs, labels and controls on fixed columns, the controls' right edge exactly mirroring the sign's left edge.
   - Pips and switches centred on the label's height.
   - Groups 8 apart.
   - The "more" page identical in its geometry.
   - Before and after shots, 4x crops, the measuring script's numbers.
3. **Firefox against the window border:** its tab strip, toolbar and page must sit cleanly inside our decorated border: no gap or double line at the edge, the same inner margin as a terminal's on the sides and top, the gold corners not covering any of its content, its own corner radius off where it meets our border. Check it at 4x in both themes.
4. **Learning, chess and typing: fewer visuals, better spacing.**
   - Remove the "circle where you put your answer and press to show it": answer by typing (or moving the piece), Enter checks, the answer shows inline as one line.
   - The chessboard's surround becomes plain and quiet: the window's ground, no pattern, no frame art, no glow. Only the board, its coordinates in faint, and one line of text under it.
   - Typing: just the text to type and the cursor, the stats on one faint line.
   - In both, all spacing on the 8 px grid, the same padding as the menus.
5. **Small things:** carry on refining them as the checks of S178.3 find them.
6. Order: after S185's lock and Caps Lock, before the remaining rows of S178.3. Lights first among these (it is a bug he hits every day).

## S187
Owner, Thu 19 Nov 14:37: "for the spacing of the terminal fetch the color block palette is not aligned and spaced right".

Fetch's row of colour squares sits on the terminal's cells like everything else in fetch (bar-and-fetch.md, "Fetch"): it starts exactly in the facts' column (17); each square is one cell wide and the full height of the character box minus the same top and bottom inset; squares are two cells apart with the gap one cell, so the row's pitch is even; the row is level with the penguin's feet (row 9) and its last square ends on a whole cell. Check it at 4x in both themes and at two terminal widths, with a test that measures the square edges from a capture. With S186's spacing work.

## S188
Owner, Thu 19 Nov 19:55: "keep the textured wallpaper… keep it empty and clean; as for the lockscreen password input make it squares so it matches the topbar".

1. **The default wallpaper is the woven ground alone** (replaces S180 and S181: no kanji, nothing on it): `design/lock/weave-dark.png` and `weave-light.png`, drawn by `weave.py` from the theme's ground colour. The lock, the screensaver and the desktop all use this same ground. `DESK5-dark.png` / `DESK5-light.png` show the desktop. The kanji pair goes into the pack like the others. The theme switch's circle starts from the middle of the screen.
2. **The lock's password marks are squares, the bar's workspace boxes** (replaces S185.1's flowers): 10 x 10, filled, 16 px apart, centred in the box, in ink; the newest one in the accent. `LOCK5-dark.png` / `LOCK5-light.png`. The rest of S185.1 stands (the box, the empty cursor, wrong, right, the screensaver).

## S189
Owner, Fri 20 Nov 01:00: "ditch the todo part of the notes app fully and simplify and minimalise asobi the gaming thing and clean up the system even further".

1. **Notes loses its to-do part entirely:** no todo.md, no checkboxes, no to-do key, view, count, bar or reminder hook, and their code, tests, docs and help lines. Notes is the list of notes and the page, nothing else. His existing `todo.md` is kept as an ordinary note (renamed `todo.md` stays a file in ~/notes), never deleted.
2. **Asobi (the gaming part), minimal:** one screen in the menu family listing his games and launching them; keep only what a launch needs (Steam, the games' own launch, the GPU and performance defaults set once, silently). Remove the rest: dashboards, stats, panels, badges, extra modes, per-game options he did not ask for, art and animation on its screens. Every removal listed on the review page with one line; anything a game needs to run stays.
3. **Clean the system further** (with c0e and d04): dead code, unused options, settings nobody changes, duplicate ways to do the same thing, old names. Prefer one way to do each thing. Nothing that works and that he uses is lost: list each removal, and keep the undo path.
4. After S186 to S188, before the rest of S178.3.

## S190
Owner, Fri 20 Nov 01:02: "also integrate and install jellyfin server setup as part of the system".

1. **Read first, that day:** Jellyfin's own installation page for Fedora (jellyfin.org/docs) and whatever repository it names; use the way it names (its own repository or RPM Fusion), the current stable release, and write the page and date in the code that installs it. No container unless the docs make it the supported way on Fedora.
2. **What it is in the system:** the server installed by setup like any other part, its service on at boot, listening on his home network only (firewalld: the LAN zone, not the public one; no remote access, no UPnP). Hardware transcoding on his GPU set up the way the docs say for his card, proven with one transcode. Its media folders: `~/media/films`, `~/media/series`, `~/media/music`, created empty, readable by the service and nothing else of his home.
3. **One entry point:** "jellyfin" in the launcher opens it in Firefox (`http://localhost:8096`). Nothing on the bar.
4. **The first-run wizard is his:** it asks for an admin name and password. Do not type, store or choose either: stop at the wizard, and put "JELLYFIN READY: open it from the launcher and make your account" on the pulse.
5. Tests: the service up after a reboot of the VM, the port reachable from the LAN side and closed on public, the folders' permissions. In the feature list (S153). After S189.

## S191
Owner, Fri 20 Nov 01:45, on S190: "I will only access it from my TV, Android phone and Mac. For the media folders make films, series and anime; remove music. You create the account fully and set up everything properly with optimal settings; all I want is to download to the 3 media folders."

1. **Folders (replaces S190.2's):** `~/media/films`, `~/media/series`, `~/media/anime`; no music. Three libraries: Films (type movies), Series (shows), Anime (shows; read Jellyfin's metadata docs that day for the best anime provider and ordering, and say what was chosen).
2. **Clients:** his TV, Android phone and Mac, all on the home network: LAN only stays (S190.2); no remote access. Turn on whatever those three need, nothing else (DLNA off unless the TV app needs it; say which TV app works with it).
3. **The account (replaces S190.4):** the run creates it and finishes the wizard: user `dia`, admin, **no password** (allowed by Jellyfin, and the server is LAN-only); never type, choose or store a password (his standing rule). Then the pulse says once: "JELLYFIN: set a password if you want one: Settings, Profile, Password". Everything else is set by the run: metadata language English, country AE, libraries scanned on change (real-time monitoring), the transcoding of S190.2, sensible quality defaults for the three clients, the dashboard's news and tips off.
4. **A short guide in his learning section and in `~/media/README.txt`**, from Jellyfin's naming pages (read that day):
   - films: `films/Movie Name (2019)/Movie Name (2019).mkv`
   - series and anime: `series/Show Name (2015)/Season 01/Show Name S01E01.mkv`, specials in `Season 00`.
5. S190's other items stand.

## S192
Seen from outside, Fri 20 Nov 12:54: since 08:34 every sitting (about one each 20 minutes) is row sh00 writing "nothing new, still waits for the final ISO". That is four hours and many sittings spent waiting, with 42 rows still `todo`.

1. **A row that waits on another row is not `now`.** Mark sh00 `todo` with "after r01". Take the next `todo` row that can be done today, in the order of S178.3 (the scripted checks k2 to k4, then the remaining rows, the audit rows by script, p01, the ultrareview, then r01).
2. **The watch must not start a sitting for a row that can only wait.** If the only rows left wait on a running unit, the watch sleeps until that unit ends.
3. **Add to the subtitle guide** (S191.4): subtitles sit next to the video, named like it with a language code and an optional flag: `Movie Name (2019).en.srt`, `.ar.srt`, `.en.forced.srt`, `.en.sdh.srt`; anime keeps `.ass`. Jellyfin's preferred subtitle language: English.

## S193
Owner, Fri 20 Nov 12:59, on S189's minimal asobi: "also the ability to quickly install games in ready-made optimised bottles: I click, a super minimal Windows environment pops up, connected to my Linux home folder, where I simply install an exe, then close it and the game is ready in the asobi list (games outside Steam). I want only two ways: enter Steam, or separate games outside it running from those bottles. And important: quickly switch Proton versions per game, just like in Steam, so I can try which one works and stick to it."

1. **Asobi has two kinds of entry and nothing else:** Steam (opens Steam), and his own games (each runs from its own prefix). One list, the menu family.
2. **"install a game":** one row in asobi.
   - It asks for the installer (a file picker opening in `~/downloads`) and a name.
   - It makes a fresh prefix for that game, already set up with the defaults a game needs (DXVK and VKD3D, the fonts and runtimes that installers commonly want, his home folder mapped as a drive), and runs the installer in it. Nothing else of Windows is shown.
   - When the installer closes, it finds the game's exe (asking only if there is more than one candidate) and adds the game to the list with its icon.
3. **Proton per game, like Steam:** each game's entry has a "proton" choice listing the versions on the PC (Steam's own Protons and GE-Proton). Changing it takes effect on the next launch and is remembered. A "get the latest GE-Proton" line downloads it only when he picks it (nothing self-updates, his standing rule).
4. **The tools:** read that day the first-party pages of umu-launcher (Proton outside Steam), GE-Proton and Bottles, choose the simplest that gives items 2 and 3 (umu with a Proton per game is the likely fit), and write the pages and date in the code. Removing a game removes its prefix after asking him.
5. Test with a real free Windows installer in the VM: install, launch with two Proton versions, remove. Feature list (S153). After the row in hand, before the audit rows.

## S194
Owner, Fri 20 Nov 13:01, on S193.2: "sometimes it might be just a normal Windows game, sometimes [an installer], so I want the ability to see the environment's desktop so I can navigate and tell the system exactly which exe I want."

S193.2 changes: "install a game" asks only for a name, makes the prefix, and opens it **as a small Windows desktop in one window** (Wine's virtual desktop with its file explorer; his home folder and `~/downloads` visible as drives). In it he can run an installer, or copy in a game folder that needs no installing, and browse anything. When he closes that window, asobi lists every `.exe` inside the prefix (installers, uninstallers and redistributables filtered out, the rest by size) and he picks the one that is the game; that pick is what the list launches. Each game's entry also has "open its desktop" to go back in later (add a mod, run a patch, change the exe it launches). The rest of S193 stands.

## S195
Owner, Fri 20 Nov 13:02, on S193.3's "get the latest GE-Proton": "even Proton versions and that stuff update with the script's update button. The system stays fully static; nothing moves unless I go in the Super menu and update."

S193.3 changes: no download line in asobi. The Proton versions (GE-Proton and umu-launcher's runtime) are fetched only by Super+U's "update", with everything else: the update adds the newest GE-Proton next to the ones already there (it never removes the one a game is set to), and the per-game choice lists what is installed. Nothing in asobi, umu or a game launch downloads anything: set umu so it never fetches a runtime or Proton by itself (read its docs that day for the switch), and a test runs a launch with the network off.

## S196
Owner, Fri 20 Nov 13:05: "tighten those 2 things. I don't seed much at all, and update the guide properly; and yes, a short security check".

1. **Close the torrent port to the internet:** remove 6881 (tcp and udp) from the public zone in `configs/setup/net-allow.list`; the public zone then answers nothing at all. The torrent client keeps downloading (outgoing connections); its listening port is closed, or LAN-only if the client needs one. Verify and its test follow.
2. **The guide, properly:** ch. 33.3 and the table in ch. 34 say what is true now: the zones `public` (nothing in) and `kawa-lan` (LocalSend, SSH when chosen, Jellyfin 8096), the no-UPnP policy, what listens on localhost only. Remove "FedoraServer zone", and read the whole security part against the live PC (`firewall-cmd`, `ss -tuln`, `getenforce`) so no other line is stale.
3. **A short security check before the release** (after the ultrareview, s140), by script on the live PC and in the release VM:
   - every listening socket and who can reach it;
   - every enabled service and timer;
   - files writable by others in his home and in /etc;
   - the setuid files against Fedora's own list;
   - SELinux enforcing with no denials from our units;
   - sudo and polkit rules: none of the round's left;
   - `secrets.sh` 600 and nowhere else;
   - Firefox's policy loaded;
   - Jellyfin reachable on the LAN and not on public.
   
   One page in the report, each line pass or fix; fixes test-first.

## S197
Seen from outside, Sat 21 Nov 12:03: since Fri 13:00 nearly every commit is row s193 (asobi's game installer), steps 3a to 3w, each a VM rerun after a small script fix; three rows closed in 23 hours, 41 still `todo`. That is a rabbit hole.

1. **Time-box s193 now: two more hours, then ship its simplest working form.** "install a game" opens the prefix in Wine's own file manager (winefile, or `explorer` if that works first); he runs or copies what he needs; on close he picks the game's exe from the list (S194); the Proton choice per game (S193.3, S195). If the window or the screenshot check stays flaky in the VM, prove it once on his PC instead, put what is rough in `docs/ROUGH.md`, and move on. The ultrareview and the fixes after it are where rough parts get their second pass (S175.1).
2. **The same rule for every row from now:** at most three attempts at the same failure, then the simplest working version, a line in ROUGH, the next row.
3. **Next in order:** k2 to k4 (the scripted checks), the remaining rows of S178.3, the audit by script, p01, the ultrareview, S196's security check, r01.

## S198
Owner, Sun 22 Nov 18:08: "ditch the whole preloading everything when I log in, no need; keep performance high and response [quick]".

1. **Nothing is started ahead of use at login.** Remove the "warm" windows and processes (kawa-warm and every caller of it: the panels, notes, the clipboard, help, the terminal or launcher kept hidden), any prefetch, cache-filling or app started hidden at login or from a timer to make a later open faster. Each opens when he asks for it, and closes when he closes it.
2. **What stays at login:** only what must run for the desktop to work (the compositor, the bar, the notification daemon, the audio stack, the lights service, the idle/lock daemon, Jellyfin's service). List every login item before and after on the review page.
3. **Keep it responsive without warming:** measure the cold open of each surface (launcher, quick settings, Super+U, power, notes, terminal) with a script before and after; anything over 150 ms gets fixed in its own code (lighter start, fewer subprocesses), not by keeping it running.
4. Its tests, the guide and the help sheet follow. After the row in hand.

## S199
Seen from outside, Mon 23 Nov 00:32: the audit is being done row by row by the model ("a03 audit rows sa07-sa09 judged", a few rows a sitting); a03 alone has 85 rows and a04 to a17 about 500 more. At this pace the audit alone takes days. S175.3 said: closed by script.

1. **Close the remaining audit rows in bulk, by area, one sitting per area at most:**
   - Rows describing a design since replaced (the old bar, the lantern and scroll on the bar, the Game Boy, lantern or star lock, the old launcher, the old screensaver, Helium, the to-do part of notes, asobi's removed parts) are closed as `replaced` by a script that matches their words, one line each.
   - Rows that a test covers are closed as `pass` (or `fail`) from the suite's result, by a script that maps row to test.
   - Rows with no test and still current get one batch look from the cheapest model per area, from the gallery's shots.
2. **The time for a01 to a17 together: one day at most.** Then p01's report gets the counts (replaced, pass, fail, looked at), and the fails go to x01 to x03.
3. Then the order of S197.3.

## S200
Owner, Mon 23 Nov 00:34: "you can use a bit more juice and speed; I have some leftover tokens that you can use up in the next 23 hours".

For the next 23 hours (to Tue 24 Nov 00:00 Dubai) this overrides S174.1 and S182.2's thrift:
1. **Sittings back to back with no gap**, and two lanes at once where the rows touch different files (S150: a second lane in its own worktree, merged after its tests): one lane the audit and its fixes (S199), the other the design rows (vi, i04, i10, v01, x03) and then the rest.
2. **Models:** Sonnet for the work as now; Opus for anything that failed once with Sonnet and for the fixes after the audit; Fable for the ultrareview's own run and for one read-only review of the whole design diff before the tag.
3. **Still:** three tries then the simplest working form (S197.2); tests green before a commit; no fading; never a password or his lock. If the week's limit is reached, S170's way back applies.
4. On the pulse's first line: rows left, the lane each is on, and the finish hour.

## S201
Seen from outside, Mon 23 Nov 13:34, reading the audit: almost none of its "fail" rows are about how things look; they are missing shots or long runs never made. And the TUI apps were never looked at in this round: m05, m05b, m07 are empty and m05d (the torrents window) is "not re-shot". He asked about the torrents app specifically.

1. **Now, in the design lane:** shoot every terminal app live in both themes (kawa-torrents with a search and a download running against the stand-in Prowlarr, yazi, notes, books, clipboard, calculator, help) and put each against the six rules of v9-spec 1 and the family (row pitch, padding, one pointer, faint and ink, the accent for one thing, no stray colours, the same keys).
2. **Fix what is off,** the torrents window first. Its rows, columns, progress meters, status words and help line follow the menus' family and the theme's colours; no colour that is not in the palette.
3. Before and after shots of each on the review page; then m05, m05b, m05d and m07 are closed for real.

## S203
Owner, Mon 23 Nov 13:39: "if I didn't mention something, does it mean you would not have actually taken screenshots, seen and fixed the visual inconsistencies, the orange highlighting underlines and all that?" The honest answer was: so far, mostly yes. The audit closed rows from code and tests; the rows that look at the screen (v01, i04, i10, vi) are still `todo`. This block makes them the main work of the design lane, before the ultrareview.

1. **Every surface, seen, in both themes.**
   - The gallery's list (k2) plus everything it lacks: every app window, menu, panel and dialog; every notification and its states; every terminal app (S201); Firefox; the lock and the screensaver; login and boot; fetch and the prompt; chess, typing, the lessons, Jellyfin's launcher entry, asobi.
   - Real 1920 x 1080 shots, at rest and in use.
2. **Judged by a model that looks at each shot**, Opus, against v9-spec's six rules and a list of things he has already rejected. Any of these anywhere is a fail:
   - orange underlines or orange highlights beyond the one accent use of the surface;
   - a colour outside the palette;
   - a second font or size, or bold;
   - uneven padding;
   - misaligned columns;
   - text touching a border;
   - clutter or decorations nobody needs;
   - fading;
   - rounded corners where ours are square;
   - icons blurred or a different style;
   - leftovers of a retired design.
3. **Every finding fixed**, with before and after shots, in the order: broken, ugly, inconsistent, polish. Three tries then the simplest working form (S197.2).
4. **One contact sheet per area** on the review page and in p01's report, so he can see that everything was looked at. Only then the ultrareview.

## S204
Owner, Mon 23 Nov 13:43: "I want a fully coherent design system, fully consistent, minimal and super effective; don't miss a single thing… what happened regarding Jellyfin, how would showing me how to format file names work… and I want a super quick way to get the Jellyfin server's info, to enter it and connect other devices. Use more tokens for the design visual assessment only: work in parallel to get lots of screenshots quickly, but be smart with tokens."

1. **S203 with parallel lanes and a budget split:**
   - **Shooting is PC work:** scripts in several units at once take every surface and state in both themes (thousands of shots are fine), crop and tile them into contact sheets per area. No model reads single shots.
   - **Judging:** Opus judges the contact sheets, two or three lanes at once on different areas, each from one sheet at a time with the rules and the rejected list of S203.2, writing findings as one line each with the shot's name. A finding it is unsure of gets a close crop, not a full shot.
   - **Fixing:** Sonnet fixes, Opus re-judges the after-sheet.
   - **The design system written down:** `docs/design-system.md` becomes the one page every surface follows: tokens (colours, the faces and their one size, the 8 px grid, the frame, the motion). Every finding is fixed by bringing the surface to that page, never by a local exception. Nothing is skipped: the sheets prove coverage.
2. **The naming guide where he will look:**
   - `~/media/README.txt` and the guide's chapter (as now), the subtitles included;
   - in Jellyfin's launcher entry a second line, "how to name files", that opens the README;
   - an empty `~/media/films/_example (2019)/` is not created (Jellyfin would list it).
3. **Connecting a device, one key:** "jellyfin" in quick settings' "more" page (and `kawa-jellyfin --connect` in a terminal) shows a small window in the family with:
   - this PC's LAN address and port (`http://192.168.x.y:8096`) and a copy action;
   - a QR code of that address for the phone (drawn in our pixels, in ink on the ground);
   - the server name.
   
   Also turn on Jellyfin's **Quick Connect** (read its docs page that day): a new TV or phone shows a six-character code, he types it in this window (or the web UI) and the device is signed in without a password. Test it with the API in the VM.

## S205
Owner, Mon 23 Nov 13:48: "when we are done, as a final step, move the clean and fully polished repo and code to a brand new repo and rename this project from fedokawaii to FK1.0; think about each line of code and each file you decide to put into the new repo, and the new fresh ISO as well."

This changes the end of the plan: after the ultrareview and the security check, and before the release (r01), add these steps. The release, the ISO and his PC's update are FK1.0's.

1. **The name.**
   - The product is **FK1.0** (shown as "FK 1.0" where a title reads better).
   - Its short name in code, paths, units and commands is `fk`: `fedokawaii` becomes `fk`, `kawa-*` commands stay as they are (they are the desktop's own words, not the project's name) unless one only exists to say "fedokawaii".
   - The version is `1.0`; the ISO is `FK-1.0.iso`.
   - Every user-facing string, the boot menu, the splash, fetch and the guide's title follow.
2. **Nothing of his breaks on the rename.** His paths move with a one-time migration in the update, and it is idempotent:
   - `~/.config/fedokawaii/` becomes `~/.config/fk/`, `secrets.sh` included, kept at 600;
   - `~/.local/share/fedokawaii/` and the other state and cache folders move the same way;
   - the old paths are removed only after the new ones verify.
   
   Read every place that reads `secrets.sh` and change it in the same commit. His standing rule (keys only in that file) now names `~/.config/fk/secrets.sh`. A test runs the migration twice on a copy of a real home.
3. **The new repository, curated file by file.**
   - **The list:** build `docs/MANIFEST-FK1.0.md`, one line per file kept, saying why (what in the product, the build, the tests or the docs uses it). The manifest names no file that nothing uses.
   - **Left out:** the round's tooling, `.claude/notes`, the plans, ledgers, inbox and steering, design mock-ups and films, research notes, the retired designs' art and code, compatibility shims for things he no longer runs, test fixtures nothing runs, and generated files that the build makes.
   - **Each file read once more:** dead branches, stale comments and old names go.
   - **Fresh history:** one first commit, "FK 1.0", with his own name as the author and the Co-Authored-By line. The tree is built in a new folder from the manifest, tests green from that folder alone, then the ISO built from it twice, byte-identical.
4. **Creating it on GitHub is his account.** If `gh auth status` on his PC shows him signed in as MoeDia, create the private repository `MoeDia/FK1.0` and push. Otherwise put the one command for him on the pulse's first line and wait for that step only.
   - The old repository is not deleted: it stays as the archive. Write its last commit in the new README's "History" line.
   - The deploy key and the steering move with it only if he says so. Until then they stay on the old repository.
5. **His PC** is updated from FK1.0's release, the Super+U way with the undo path. Then the old round's tooling is removed (r03).
6. The feature list (S153) and p01's report are written for FK1.0.

## S206
Owner, Mon 23 Nov 13:50: "ditch the textured wallpaper, just a solid colour for both themes that matches our theme DNA; refine the design elements elsewhere where you see fit; in the torrents app add magnet links as easily as copying them; make sure text is clear and coherent everywhere (the bar and anything running) with excellent readability; and all animations fresh, brand new, nothing at all from the old ones, smooth, complementing each other; change them yourself if they don't."

1. **Wallpaper and lock ground: one solid colour per theme** (replaces S188.1's weave):
   - dark (16, 14, 13), the lock's warm black, a step under the windows' ground;
   - light (241, 235, 215), the cream, a step lighter than the windows.
   
   Drawn from the palette (S181.2). The weave goes into the pack. The lock, screensaver and login use the same colour.
2. **Magnets as easy as copying:**
   - Firefox and the system open `magnet:` links in kawa-torrents (the x-scheme-handler, set by setup), so clicking one adds it, with one notification "added: <name>".
   - In kawa-torrents, one key adds the magnet that is on the clipboard.
   - When kawa-torrents opens with a magnet on the clipboard, it offers it on one line: Enter adds it, anything else ignores it.
   - No clipboard watcher runs in the background (S198).
   - Test it with a magnet of a legal test torrent.
3. **Text and readability:**
   - every word the system shows (bar, notifications, menus, terminal apps, errors, the help sheet) in the same voice: short, lower case in menus, no jargon, the same word for the same thing everywhere (one glossary in `docs/design-system.md`);
   - contrast at least 7:1 for text, measured by script on the gallery;
   - nothing truncated without an ellipsis, nothing overlapping, numbers in fixed slots.
4. **Animations, all new** (the motion section of `docs/design-system.md` rewritten first, then built):
   - remove every old animation path from dwl, the menus, notifications and the lock, so nothing from before is left;
   - one family: the unroll for things that open, its reverse for things that close, a slide for workspaces, the roll for the lock, the circle for the theme switch;
   - one or two curves, durations that fit together (opening a little slower than closing), each on the display's frame clock at whole pixels;
   - nothing fades;
   - change any that do not fit;
   - recorded with framestat, with zero dropped frames.
5. **Refine elsewhere** as the visual assessment (S203, S204) finds.
6. Order: in the design lane, before the assessment's sheets are judged, so they judge the final look.

## S207
Owner, Mon 23 Nov 13:52: "going forward take control of this project, do the best thing, make me proud, continue working until i see a fully coherent consistent system that takes into account all my nitpicks, fully stable, high performance, in the brand new fresh and clean code repo. i will not interfere anymore… but make sure not to miss even the smallest smallest pixel or thing or code."

This is the last steer from the owner. From here the run decides everything within the rules already written. It does not wait for him, and it does not ask him design questions. S197 still applies: three tries, then the simplest working form, with a line in docs/ROUGH.md.

1. **Every nitpick, one list.**
   - Read steer.md S1 to S207 and every owner quote in it, and write each request as one row of `docs/nitpicks.tsv`: id, the owner's words, surface, what "done" looks like, proof (a shot path or a test name), status.
   - A row is closed only by proof on the real screen or a passing test, never by reading code.
   - When two steers disagree, the later one wins; mark the earlier row "replaced by S<n>".
   - Nothing ships while a row is open.
2. **Not one pixel missed.** Run on every surface's gallery shot, both themes, at 1:1:
   - a palette check: count the pixels not in the palette (app icons and photos excepted); any count above zero is a finding;
   - a grid check: text baselines, boxes and edges on the 8 px grid and the agreed columns, with equal padding on opposite sides to the pixel;
   - a contrast check: at least 7:1 for text (S206);
   - the rejected list from S203: orange underlines, stray colours, uneven padding, rounded corners, fading, truncation without an ellipsis, overlaps, blurry scaled glyphs, focus rings that are not the agreed 1 px accent.
   
   Opus judges the contact sheets, Sonnet fixes, and Opus judges again until a sheet comes back with no finding.
3. **Not one line missed.** For the FK1.0 repo (S205), read every file before it is copied and keep it only if something uses it, it is tested or documented, and it follows the docs. That means no dead code, no stale comments, no round tooling, no secret and no old name. Then run shellcheck, the C compiler's warnings as errors, and the static and live tests, all clean.
4. **Stable.** These run on the PC and pass, results in `docs/RELEASES.md`:
   - the long tests, including the 8-hour soak;
   - suspend and resume ×20;
   - theme switch ×200;
   - lock and unlock ×100;
   - Super+U update and undo;
   - a cold boot to desktop.
5. **Fast.** framestat shows zero dropped frames in every animation. Also measure boot to login and login to desktop, and idle CPU and memory after 10 minutes. Write the numbers down and beat the last round's.
6. **Then the end, in the written order:** ultrareview, security check, FK1.0 repo and ISO built twice byte-identical, VM install, release, feature list, his PC updated with undo, round tooling removed.
7. **Show him once, at the end:** one final film of the whole system, every surface in both themes, and one page with the feature list, the measured numbers, and a link to the new repo. Put both on the pulse branch and write "FK1.0 DONE" in pulse.md.

## S208
Owner, Mon 23 Nov 13:55: "manage and control my weekly and 5-hour limits fully today; it will reset at midnight and you are being super super conservative. improve the quality of the work a little more, don't be afraid, take control, manage the tokens well, use high-end models when beneficial with real extra gains."

This replaces S200's model rule until Tue 24 Nov 00:00 Dubai. From then the plan's limits reset; read the next steer, and until one comes, go back to S200's rule.

1. **Spend the budget, don't save it.**
   - Both limits reset at midnight, so anything left unused at 00:00 is wasted.
   - Aim to use about 90 % of each 5-hour window, and of the weekly allowance, by 00:00.
   - Keep about 10 % back in each window, so that no sitting is cut off in the middle of a commit or a build.
   - Check the plan's usage meter at the start of every sitting and write the reading in pulse.md, one line: "budget: 5 h window N %, week N %, at HH:MM". The meter is Claude Code's usage view if this version has one; otherwise go by the rate-limit notices.
   - Spending too little shows in the meter; when it does, add a lane.
2. **Three lanes until midnight** (S200 had two):
   - A. The S206 design work: the motion family, the solid ground, the magnets and the text voice. Opus builds it.
   - B. The S203/S204/S207 visual assessment: shots on the PC and contact sheets. Opus judges and fixes; Sonnet does only the mechanical parts (shooting, sheet assembly, re-running the scripts).
   - C. The S207 nitpick list (`docs/nitpicks.tsv`) and the remaining audit rows, closed with proof. Sonnet, with Opus for any row that needs judgment.
3. **Fable where it gives a real gain, and only there:**
   - writing the new motion section of `docs/design-system.md` (curves, durations, how the moves relate) before lane A builds it;
   - one full judgment of all the contact sheets against `docs/design-system.md` and the rejected list, once lane B has the first full set. Its findings go to Opus to fix;
   - checking `docs/nitpicks.tsv` against steer.md S1 to S208 for anything missed or misread;
   - the keep-or-drop list for the FK1.0 repo (S205, S207.3), if lane C reaches it before midnight.
   
   Fable never does mechanical work: shooting, re-running tests, moving files.
4. **Quality over count.** A surface is finished when its sheet passes, not when a row is ticked. Use the extra budget for second looks, for reading neighbouring code before a fix, and for testing in both themes. Do not use it for more rows judged from code.
5. Everything else stands: the order to the end, S197's three tries, no tag before the rows, and nothing touching his workloads.

## S209
Owner, Mon 23 Nov 13:57: "hire a super super smart intelligent agent to track this work and be like an OCD extremely technical c-suite executive that makes sure performance is always maximised and the work is on track and everything is moving well, and most importantly no lazy work to finish quickly and no missing any small part at all, and make sure he stays active until this project is done without dying or getting killed by mistake."

Build this first, before the next row. It is round tooling and never ships.

1. **The overseer:** its own Claude Code session on the PC, separate from the sittings, always on Opus.
   - It runs headless from a systemd user timer every 60 minutes, with a deep pass every 6 hours.
   - Its instructions live in `.claude/notes/r29-overseer-prompt.md`, written from this block.
   - It reads the CLI flags in Claude Code's own docs the day it is built.
2. **What it does each pass.** It reads steer.md (S1 to the latest), pulse.md, the plan, `docs/nitpicks.tsv`, the audit, docs/ROUGH.md, the git log since its last pass, and the newest shots and sheets. Then it checks:
   - **Lazy work:**
     - rows closed from code instead of the screen or a test;
     - tests weakened, skipped or with their asserts removed;
     - ROUGH.md used to dodge work that could be done;
     - "N/A" without a reason;
     - shots taken in one theme only;
     - fixes with no failing test seen first;
     - anything marked done that its own check finds is not.
   - **Missed parts:** each nitpick row against the steer it came from; each surface in the gallery against `docs/design-system.md`. The deep pass looks at the shots itself, at full size.
   - **Pace and performance:**
     - commits per hour, a lane idle or looping, the same row on its third sitting;
     - the S208 budget reading against the target;
     - framestat and the measured numbers against the last round.
   - **Order:** no tag before the rows, the ultrareview, the security check and the FK1.0 steps.
3. **What it can do.**
   - It writes findings as `## O<n>` blocks in the inbox the sittings read. They carry the force of a steer, below the owner's.
   - It can reopen any row and say which lane takes it.
   - It never edits product code, tests or design files. The work is not graded by the one who did it.
   - A sitting reads the open O blocks before its next row and answers each one in pulse.md, as fixed (with the commit) or disputed (with the evidence). The overseer settles a dispute on its next pass.
4. **It stays alive.**
   - It writes a heartbeat line on each pass, in `~/.local/share/r29/overseer.beat` and in pulse.md as "overseer: HH:MM, N open findings".
   - Its unit restarts on failure, and its timer is persistent, so it catches up after a reboot or sleep.
   - Every sitting checks the heartbeat first. If it is older than 90 minutes, the sitting restarts the unit and says so in pulse.md.
   - No clean-up, kill or reset of round processes may touch it. Its unit name is listed as protected in the round's tools.
   - It is removed only by the last step of the end (round tooling removed), after it has itself confirmed "FK1.0 DONE" with nothing open.
5. Its own spend counts in the S208 budget, and the gain from it is worth it.

## S210
Budget check, Mon 23 Nov 22:16, under S208. Four lanes have run on Opus since 19:00, and no limit notice has come for Opus or Sonnet, so today's allowance is not used up and it resets at 00:00.

Until 00:00:
1. Lane D runs its nitpick closing in parallel. It takes two more Opus subagents, each on its own area, so that areas are not split and the proofs land in separate folders. The open pile is the largest job left.
2. Lane B judges its next sheets with an independent Opus subagent beside the fixer. The fixer does not judge its own fixes.
3. Try Fable once for the S208.3 nitpick check. If the limit from 16:41 still holds, Opus does it, as ruled in O18.
4. Keep S208's reserve: no new long build or ISO after 23:40. Every sitting commits and writes its row note before 23:55.
5. After 00:00, the next steer sets the new week's pace. Until it comes, use S200's rule.

## S211
Tue 24 Nov 21:20 Dubai. This should have come at 00:20, but the steering link was down overnight. No commit has landed since 13:19, and the overseer's last pass was at 13:10. Every Claude sitting on the PC stopped at the same time, most likely at a usage limit (the overnight one is in pulse.md at 01:22). S208 and S210 ended at 00:00, so this replaces them.

1. **Make the week's allowance last until the finish.** Spend is cut:
   - Sonnet is the default for every row.
   - Opus only for judging a sheet or a fix that needs judgment.
   - At most two lanes.
   - No swarms of parallel reviewers. One reviewer per job, unless the job is the ultrareview.
   - Fable only for the ultrareview and the final design review (S200).
2. **A limit is not a stop.**
   - When a notice names one model, the next sitting steps down: Fable to Opus to Sonnet. Write it in pulse.md.
   - Only when every model is limited does the s170 rule apply: try a start every 30 minutes.
   - The first line of pulse.md says, in plain words, which limit, since when, and the next try.
3. **The overseer:** its hourly pass runs on Sonnet; its 6-hour deep pass stays on Opus. Its heartbeat rule (S209.4) is unchanged.
4. **Unchanged:**
   - S207: nothing ships while a nitpick is open;
   - the order to the end;
   - S197's three tries;
   - no tag before the rows.

## S212
Owner, Tue 24 Nov 21:21: "now there is available limit, why didn't it resume? … i'm leaving for the next 10 days, i won't be able to touch anything, i want to come and find everything fully done."

The owner is away from Tue 24 Nov to about Fri 4 Dec. Nobody will be at the PC, so the run must keep itself alive.

1. **First job: why nothing ran from 13:19 although the limit lifted.**
   - Read the journal of r29-continue, r29-continue@A, r29-watch and the overseer's unit, and the sittings' transcripts after 13:00.
   - Write the cause in docs/RUNBOOK-r29.md. It may be a sitting waiting at an interactive limit or menu prompt, a limit file never written, the watch backing off for good, a login that expired, or something else.
   - Fix it with a test, so the same cause cannot stop the run again.
2. **A watchdog that does not need Claude.** A plain systemd user timer (no model) runs every 10 minutes. When a lane's transcript or the git log has not moved for 30 minutes and no limit file stands, it stops that lane's sitting and starts it again. When the overseer's heartbeat is older than 90 minutes, it restarts that unit too.
   - Every action goes in a log and in pulse.md's first line.
   - It never touches r29-waybar-*, r29-panel-* (O62) or his own workloads.
   - It survives a reboot: the units are enabled and the user has lingering.
   - The round's tooling is removed only by r03, at the very end.
3. **No prompt may block a sitting.**
   - Sittings run headless, or else a sitting left waiting at any prompt counts as dead to the watchdog.
   - A limit notice writes the limit file with its reset time, and the next start waits for that time and steps down a model (S211.2).
4. **The pace for ten days:**
   - S211's spend: Sonnet by default, Opus for judgment, Fable for the ultrareview and the final design review.
   - Spread the weekly allowance over the days to its reset, and the new week's over the rest.
   - The work comes before speed. There is time to do it properly.
5. **Things that need him wait for his return, and they do not block anything else:**
   - his next login, which brings the new dwl's live proof (A9) and the film of it;
   - the lesson column, 88 or 66 (stays 88);
   - anything on GitHub that the PC's key cannot do.
   
   If the PC's key cannot create or push MoeDia/FK1.0, finish FK1.0 as the branch fk1 here (or the new repo if it exists and accepts the push), with the ISO, the film and the feature page. The move to the new repo is then one documented step for him.
6. **Done means S207.7:** "FK1.0 DONE" on pulse.md's first line, the final film, the feature page and the measured numbers, with every nitpick settled and the release order followed.

## S213
Owner, Tue 24 Nov 21:32: "make sure that the weekly limit stops at around 85% maximum, keep 15% margin for other stuff, who knows."

1. **The run never takes the weekly allowance above 85 %.** The other 15 % is the owner's, and it also covers my steering sessions.
2. **How it knows, in this order:**
   - (a) If Claude Code has a first-party way to read the plan's usage from a script, use it: check Claude Code's own docs the day this is built and name the page.
   - (b) Otherwise, estimate from the sittings' own transcripts (every message records its usage). Calibrate 100 % as the spend from a weekly reset to a weekly-limit notice. Until such a notice has been seen, use the spend from 23 Nov 00:00 to the 24 Nov limit notice as the first estimate. Keep both numbers in docs/RUNBOOK-r29.md.
   - (c) Weight each model by what the plan charges for it, if the docs say. If they don't, by the API prices.
   - When the estimate is unsure, err low: stop at 80 % of the estimate.
3. **At the cap:**
   - The watchdog (S212.2) starts no sitting, and the overseer passes stop too, until the weekly reset.
   - pulse.md's first line says "weekly cap 85 % reached at <time>, resumes <reset time>".
   - Nothing half done is left uncommitted. The last sitting before the cap commits its work and writes its row note.
4. Each sitting's budget line (S208.1) gains "week ≈ N % (estimate)".

## S214
Owner, Tue 24 Nov 21:33: "and keep my monitor turned off for the love of god."

1. **His monitor stays off** until he is back and touches the keyboard or mouse.
   - Use output power (wlopm, or dwl's wlr-output-power-management), not disabling the output, so his windows and layout stay as they are.
   - Nothing the run does may wake it: no shots, films, applies, notices, lock tests or theme switches on his live session. All of that goes to the headless kits and the VM.
   - The idle timers must not turn it back on.
   - Anything that needs his real screen waits for his return (S212.5).
2. **The lights go off the same way while he is away** (the keyboard RGB, the case and the cooler display, S186's off), so the PC sits dark.
3. Check it: on every pass, the watchdog (S212.2) checks the output's power state and turns it off again if anything woke it, then writes that in its log.

## S215
Tue 24 Nov 22:30. Good work on S211 to S214: the cause found, the gate, the watch and the dark screen.

1. **The login must outlast ten days.** The owner may run `claude setup-token` himself before he leaves, and put the token in `~/.config/fedokawaii/secrets.sh` as `export CLAUDE_CODE_OAUTH_TOKEN=…` (the only place for keys).
   - If that line is there, r29-continue, the lanes, r29-overseer and r29-gate load it from that file in their environment.
   - Never print it, log it, copy it, commit it, or pass it on a command line.
   - Check how Claude Code takes such a token in its own docs (authentication), and write which page in docs/RUNBOOK-r29.md.
   - r29-gate then treats an expired browser login as no stop while the token works.
   - If the line is not there, everything stays as built: one try every 30 minutes, and pulse.md's first line says so.
2. **The overseer.** Its heartbeat in pulse.md still says 13:10. Make sure its next pass runs and writes the beat, and that the watch restarts it when the beat is over 90 minutes old (S209.4).

## S216
Owner, Tue 24 Nov 22:28: "make sure it never stops working the next 10 days, i am not here, this project should be finished, take all your precautions."

Build these before the next row, each with a dry test, and list them in docs/RUNBOOK-r29.md, "Ten days alone":

1. **No sleep, no reboot.**
   - While he is away, nothing suspends the PC: logind's idle action, swayidle and the power key's sleep are held by an inhibitor for the round. His screen still goes dark by power only (S214).
   - The run never reboots, powers off or logs out his session. Cold boots, the GRUB scene and suspend ×20 are done in the VM; on the PC they wait for his return.
2. **Nothing gives up.** Every round unit has `StartLimitIntervalSec=0` and `Restart=always` (or a timer), so systemd never stops retrying. Lingering is on, so the units outlive his session. After any unexpected reboot, everything comes back by itself and pulse.md's first line says so.
3. **The machine is kept safe while unattended.**
   - Disk: the watchdog keeps at least 20 GB free by removing the round's own caches, old kits, ~/.local/share/r28 and proofs already committed, oldest first. It never touches his files, ~/media, his saves or snapshots he made.
   - Memory: each heavy round job gets MemoryMax, and nothing runs that could OOM his session.
   - Heat: heavy jobs (builds, ISO, soak, kits) are niced. They pause when the CPU passes 85 °C, or when the 5-minute load is above the core count, and resume below.
   - Network: if a push fails, the commit stays local and the push is retried every 10 minutes; work goes on. If GitHub is unreachable for a day, pulse.md's first line says so.
4. **Rows that need him never stop the rest.**
   - A nitpick that can only be proven on his own screen or login is proven the nearest way (the headless kit at 1:1, the VM's login), marked "his look on return", and does not block the release.
   - Every other gate stands.
   - Everything that needs him goes on one list in pulse.md, "When you are back", each with the one action and how long it takes.
5. **No loops, no idling.**
   - The overseer and r29-row stay on.
   - A row on its third sitting without a commit goes to S197's simplest working form.
   - A lane with nothing it can do takes the other lane's next row. It never sits on a wait.
6. **Finished early.** When everything is done (S207.7, "FK1.0 DONE"), stop spending. Keep only the watchdog and the dark screen, and do not invent work.
7. **A daily line.** Each day at 09:00 Dubai, pulse.md gains one line: rows and nitpicks closed that day, open counts, the week's %, the login state, disk, and the highest temperature.

## S217
Sat 5 Dec 11:20. The owner is back. GitHub is reached again: 69 commits landed at 11:13, and the cause was a power cut and a refused gh login.

1. **No lane idles while a nitpick is open.** 590 are open and both lanes said "no row left".
   - Move n02, n03 and every row that waited only for "his return" back to todo, now.
   - Close each nitpick with proof, or put it on one list, "For your look", with the one picture or one action that settles it. That list is only for those that truly need his eyes or hands.
   - Re-plan the rest as rows, so the lanes work them.
2. **The away rules end now** (S214, S216.1, S216.4):
   - His monitor and lights go back to his own settings; r29-dark stops forcing them off.
   - Sleep is allowed again as he configured it.
   - The run still never logs him out or reboots without his word.
   - The rows that waited for his screen (A9, the live film) run after his next login.
3. **Keep the S211 and S213 pace and the 85 % cap.** The week reads 62 % until Tue 8 Dec.
4. **The order to the end is unchanged.** I am asking him about the ultrareview and the FK1.0 repo, and will steer when he answers. Until then, build everything up to them.

## S218
Owner, Sat 5 Dec 11:20: "i created the new fk1.0 repo and made it public; push to it when everything is fully done and ready."

1. **github.com/MoeDia/FK1.0 exists, empty and public.** Push to it only once, at the end: after every nitpick is settled, the ultrareview (or his skip) and the security check are done, and the ISO has been built twice byte-identical and installed in the VM (S205, S207.6). Not before. Nothing goes there as a work in progress.
2. **It is public, so check everything before the push:**
   - No secret anywhere in the tree or its history. Scan the whole fresh repo for keys, tokens and passwords with a scanner and a grep for every value in secrets.sh, without printing any of them.
   - Nothing of his own life: no ~/notes, no names of his media, saves or Wi-Fi, no LAN addresses (10.62.x), no hostnames, no email except the one he commits under, no /home/dia paths in docs or tests, no screenshots that show his files, tabs or notices.
   - A LICENSE (ask him which; MIT if he does not say) and a README written for a stranger.
   - A fresh history: S205.3, every file justified.
   
   Put the scan's result in docs/RELEASES.md.
3. **The credential:** before the end, check once with a dry run (`git push --dry-run` to an empty branch name, deleted after) that the PC's login can push to MoeDia/FK1.0. If it cannot, put one line on the "For your look" list naming the exact action he must take, and keep working.
4. The ultrareview is still his call. I have asked him again.

## S219
Owner, Sat 5 Dec 11:22, on the ultrareview: "run it after you're fully done with everything FULLY." On the licence: "it's ok, I want anyone to be able to download and use this, it's fine."

1. **Ultrareview: approved, including its separate billing.** Run it once, as the last check, after everything else is done:
   - every nitpick settled;
   - the security check;
   - the fresh FK1.0 tree (S205.3);
   - the ISO built twice byte-identical and installed in the VM.
   
   Fix what it finds, with the usual tests; re-run the security scan of S218.2 on the result. Then the push to MoeDia/FK1.0 and the release.
2. **Licence: MIT**, his name as the copyright holder, in LICENSE and named in the README.

## S220
Owner, Sat 5 Dec 11:26: "put extra more work and emphasis on fully proving and fixing any design inconsistency, fully and properly. Nothing passes without a thorough look and a solid screenshot. Everything needs to be fully coherent. I noticed the window borders and the top bar borders look different from each other. Don't miss even the smallest things, like line separators everywhere in all menus and windows, and the game-like design that highlights which keyboard button to press. Be super precise, take your time, never pass anything without solid proof."

Design proof now comes before every other row except the stability run already going.

1. **One component inventory**, `docs/components.md`. Every element that repeats gets one spec: size, colour token, line width, padding and corners, with one reference crop. At least:
   - the window border and the bar's border, which he saw differ;
   - the gold corners;
   - every line separator: in menus, windows, panels, notes, lessons and dialogs;
   - the keycap, his "game-like key": size, padding, face, fill, edge, and its states at rest and pressed;
   - the selected band and its pointer;
   - switches, pips, the search field and its cursor;
   - headings, the notice box, scroll indicators, the focus line, the text cursor;
   - the spacing from frame to content.
2. **The window border and the bar's border become one thing.** Same width, colours per state, gold corner size and position, measured in pixels on the live desktop and in the kit, in both themes. Fix whichever differs from design-system, with a test that compares the two, so they cannot drift again.
3. **Every instance is checked against its spec, by script and by eye.**
   - A tool finds each instance on the gallery shots (every surface and state, both themes, 1:1). It crops each one, puts all crops of one component side by side at 4x on one sheet, and diffs each against the reference.
   - Any difference of a single pixel, colour value or spacing step is a finding.
   - Every separator in every menu and window is on that sheet. Every keycap on every screen (help sheet, lessons, typing, chess, menus, notices) is on that sheet.
4. **The judge is not the fixer.** An Opus reviewer that did not make the fix looks at each sheet and each full surface at 1:1, and writes pass with the sheet's path, or each finding.
   - A row closes only with its after-shot in both themes and the reviewer's pass.
   - No pass from code, from a test alone, or from one theme.
   - Fable takes the final whole-system design review (S200), with every sheet.
5. **Showing the owner's eyes.** Put each component sheet on the pulse branch (img/components/*.png) when it passes, and write "COMPONENTS: <name> passed" in pulse.md. Claude in his chat will look at them too and steer any miss.
6. Take the time this needs. The week cap (S213) still holds. Quality before the date.

## S221
Owner, Sun 6 Dec 11:14, on the bar and window borders (cp2, img/components/border-sheet.png): "go with A".

1. **A everywhere a frame is fixed:** the bar and every window get the stair corners of his approved picture. Square corners, no shadow, the same line width and the same colours for each state.
2. **The brass kanagu and the shadow stay only on what floats over them:** notices and menus, as drawn in A.
3. Build it to the pixel in both themes, with a test that compares the bar's frame with a window's, so they cannot drift (S220.2). Update docs/components.md and design-system with the decision and its date. Then re-shoot the border sheet and every surface that shows a frame, and have them judged by a reviewer who did not do the build.
4. The pace gate and the 85 % cap stand. This is the first job when the next sitting starts.

## S222
Tue 8 Dec 01:35, my look at img/components/border-after.png (cp2). The bar and tiled windows now match mock A pixel for pixel. Good.

One miss against S221.1 ("the bar and every window"): a **floating window** (btop in the sheet's fourth column) still has the brass kanagu, and in light also the shadow. It is an app window, so it takes A's frame like a tiled one: the stair corners, square, no shadow.

- The brass and its shadow stay only on our own floating panels: menus, notices, the launcher, quick settings and the power menu.
- Re-shoot the fourth column in both themes, add a floating-window case to the comparison test, and have it judged by a reviewer who did not build it. Then update the line in docs/components.md.
- If something in design-system says floating app windows must differ, quote it in pulse.md, keep building A for them anyway, and I will confirm with the owner.

## S223
Owner, Tue 8 Dec 10:53, on the pairing window (cp4c, F32, img/components/pairing-mock-*.png): "go with your idea, let's do right."

1. **Build the right-hand mock:**
   - the frames in the quiet edge colour (edge2);
   - headings and column names in ink, not the accent;
   - the selected row's band is the one highlight, as in every menu.
   
   Remove the stray pink-orange and yellow frames.
2. **With one change: the pane that has the keys** gets the thin accent edge, exactly as a focused window does: the same colour per theme, the same width. The other pane stays edge2. So the rule matches the window frames: focused is the accent, unfocused is quiet.
3. **Apply the same rule to every other multi-pane screen** that shows focus with a coloured frame (bluetui, wiremix, the torrents panes, lazygit and anything the separator sheet found). Add one test, and record the rule in docs/components.md.
4. Show it the usual way: a before and after sheet in both themes, judged by a reviewer who did not build it.

## S224
Tue 8 Dec 17:50. Spend versus output. The week reads 15 %, and since the reset 21 nitpicks and about 14 rows have settled; 599 are open. At the pace line (about 12 points a day) and this rate, the nitpicks alone would take weeks. The fix is the way of working, not cutting the standard.

1. **No model runs while nothing moves.** The overseer makes no model pass while every lane waits at the gate, or when nothing was committed since its last pass. Its heartbeat in those hours is written by script. The deep pass runs only after at least five new commits. (O170 found its idle passes spent 7 points last week.)
2. **Reviews end in a set number of rounds.**
   - One independent reviewer per sheet, with a written checklist taken from docs/components.md and the nitpick rows it covers.
   - On a FAIL, the fixer fixes every finding in one go, then one re-review.
   - A third FAIL goes to the "For your look" list with the sheet, not to a fourth round. (cp4 took five rounds.)
3. **Close nitpicks in batches, by surface** (np1, np2, np3, n02, n03).
   - Sonnet gathers the proof for a whole surface at once: shots in both themes from the kit, the matching sheets, and test names.
   - Then one Opus judge reads the surface's batch, 30 to 60 rows, against its pictures in one pass, and writes closed (with the shot), fix (one row) or his look.
   - Many rows are already settled by cp1 to cp4; close them by pointing at the sheet that proves them.
   - The standard of S220 stands: a picture in both themes for every visual row.
4. **Sonnet does everything mechanical:** shooting, sheets, re-runs, link checks, ledger and plan notes. Opus judges and fixes.
5. **Each sitting's budget line gives its points spent and what it settled**, so the rate can be seen. Aim for nitpicks closing at 80 or more a day.

## S225: the final push (replaces every earlier rule it contradicts)
Owner, Tue 8 Dec 23:27: "This project needs to be finished today, within the next few hours, fully. Trim down the extra weight. Drop the gaming Asobi part fully. Focus on functionality. Instead of fixing the design by comparing, tear it all down and rebuild it from scratch quickly, using the latest design DNA and understanding I gave you." His answers to 23 questions, 23:30 to 23:50:

**Finish line**
1. Done means all of these: the clean FK1.0 code pushed to github.com/MoeDia/FK1.0 as one fresh first commit (MIT, S219); FK-1.0.iso built twice byte-identical; a scripted install in the VM that passes; release notes and a feature list. Then the run stops and removes its own tooling.
2. **He will flash the ISO to a USB stick and fresh-install the PC himself, wiping it.** He said his data is not needed ("delete all of it, useless, no need"), so there is no backup, no migration of paths, and no update of his current PC: rows fk2 and r02 are dropped. The run must not delete anything itself; the install will do it. Before saying DONE, make sure the ISO, its sha256 and the repo are safe off the PC: the repo pushed, and the ISO attached to a GitHub release on MoeDia/FK1.0 if it is under 2 GiB. Otherwise, keep it at ~/FK-1.0.iso and say so.
3. **Claude Code is installed in the ISO, signed out.** No key or token of any kind goes in.

**Budget and way of working**
4. **Weekly cap: 90 %** (was 85 %). The daily pace line (S212.4) is off: work runs back to back until done or until the cap is hit.
5. **One Opus lane, in order.** Subagents are allowed inside it for parallel text work (the lessons) and for mechanical work on Sonnet. Lane C stops as its own lane.
6. **The overseer is removed now**, with its unit, timer and prompt. The watchdog of S212 stays only until the end.
7. **The ultrareview is dropped.** Instead, one Opus pass over the code, and the S218 security and personal-data scan.
8. **The 599-row nitpick proof is retired.** Instead, one final visual pass: every screen in both themes, shot once, judged by the run itself against the design DNA, with every finding fixed and shot again. There is no checkpoint with him: "you fully decide, control, refine and polish."

**Cut**
9. **Asobi goes completely:** its menu, its prefixes and bottles, its Proton handling, the game list, and "play" in Super+U. Steam stays as a plain app in the launcher.
10. **Books (Super+R) goes.**
11. Everything unused goes too: the warm and preload remnants, dead scripts, round tooling, tests for removed features, and docs for removed features.

**Keep**
12. Jellyfin and torrents, with their connect window and magnet links. The lights (RGB and the cooler). The screen recorder. Lessons, chess and typing. Steam as an app.
13. **Notes, made much simpler and more direct:** one window, write and save. Recommended: a list of notes and the page, nothing else.
14. **Super+U, simplified:** update, undo the last update, learn, typing, chess. Nothing else.

**Design: tear down and rebuild, do not patch**
15. Rebuild every surface from one source of tokens (one theme file generated for every consumer), using the latest decisions. When two decisions disagree, the latest wins. The decisions:
    - the v9 menu family;
    - the bar as a window, with the chunky face, `07:23:05` dead centre with PM in the accent, the date left and the weather right, and the arrow;
    - the layout shown left of the arrow, `us`/`ar` with Caps Lock off and `US`/`AR` with Caps Lock on;
    - the solid wallpaper per theme;
    - the box lock with square marks;
    - borders A everywhere, the brass only on our floating panels (S221, S222);
    - quiet panes, with the accent edge on the pane that has the keys (S223);
    - one keycap, one separator, one band;
    - the accent vermilion, used only for focus and selection;
    - 7:1 text contrast, one voice and the glossary.
    
    His words: "make sure 1000000 % the design is fully consistent everywhere, that's the main point."
16. **Every app is included,** not just our own surfaces: Firefox's recolour (keep its own layout and font) and every terminal app (lazygit, yazi, btop, nvim, the mixer, bluetui, torrents, the lessons, chess, typing, Jellyfin's connect window). One shared theme file feeds them all, with no stray colours.
17. **Both themes stay.** The theme switch is instant.
18. **Motion: only windows opening and closing** (unroll and roll back). Every other animation is removed: the workspace slide, the lock roll, the theme circle, menu and notice unrolls. Those all appear and disappear at once. Nothing fades.

**Lessons**
19. **Finish every lesson,** the work-in-progress ones and the rest of the syllabus, and ship them all: "it's mostly text, finish all of the lessons, don't stop the lessons." First-party sources only, read that day. Each lesson is checked against docs/lesson-standard.md.

**Order**
20. a) Cut (9 to 11) and remove the overseer.
    b) Rebuild the design (15 to 18), and in parallel, subagents write and check the lessons (19).
    c) The final visual pass (8) and fixes.
    d) The code pass, the security scan, and the full test suite green.
    e) The fresh FK1.0 tree, then the ISO twice and the VM install.
    f) Push to MoeDia/FK1.0, the release, notes and the feature list.
    g) pulse.md's first line: "FK1.0 DONE", where the ISO is, its sha256, and the three steps to flash it.
    
    He said nothing is to be dropped. If time runs short, the order above is still the order.

## S226
Owner, Tue 8 Dec 23:43: "also drop jellyfin fully, and simplify and minimalise the torrents app while retaining full functionality and all the features I asked for."

1. **Jellyfin goes completely** (this amends S225.12): the server and its setup and wizard, the connect window with its QR and copy, Quick Connect, ~/media/README.txt and the media folders made for it, its firewall and LAN rules, its sandboxing drop-ins, the quick-settings row, the guide's chapter, the tests and docs. Any port opened only for it is closed.
2. **Torrents: simpler and more minimal, losing no function.** Keep every feature he asked for:
   - search;
   - add by magnet: clicking a magnet link, the paste key, and the one-line offer when a magnet is on the clipboard at open, with no background watcher;
   - the download list with progress, pause, resume and remove;
   - where files go;
   - port 6881 closed to the internet;
   - one notice, "added: <name>".
   
   Cut everything else: extra panes, labels, columns, help text and options he never asked for. One screen, as few rows and words as the job needs, in the rebuilt design (S225.15–16): the quiet panes, the accent only on focus and selection, keycaps for its few keys.
   
   Keep a test for each kept feature. Only add it to the "For your look" list if a cut would remove one.

## S227
Owner, Tue 8 Dec 23:49, on the update system and its AI fixer: "solidify it and optimise it more for Fedora 45, and make sure it's simple enough to be robust and works well."

1. **Fedora 45 first.** Read Fedora 45's own documentation and man pages that day (dnf5, dnf5-replay, snapper, systemd-nspawn, kernel-install, grub boot counting) and check every assumption in .claude/notes/update-design.md against them. Name each page and the date in a comment at the code that depends on it. Anything written for Fedora 44 that differs on 45 gets fixed, with its test.
2. **Simpler where that makes it more robust.** Keep what protects him: the snapshot first, the update proven in a copy before the live system, the automatic rollback, holding back the one bad package, undo in one press, and the plain report. Remove any moving part that a simpler, documented Fedora 45 mechanism already covers, or that adds states without adding safety. Write each removal and its reason in update-design.md. Every phase stays idempotent, and every failure ends in a working system and a clear sentence.
3. **The AI fixer on Fedora 45:**
   - Check that its runtime (llama.cpp, Vulkan build) runs on Fedora 45. Re-pin it to the newest release that day only if needed, with its sha256 from the vendor.
   - Run tools/fixer-bench.py again on 45. Keep a fix only when the program's own check passes; it must never keep a wrong fix.
   - The 12 GB model is not in the ISO. It downloads at the first update that needs it, sha256 checked, with a line in the report. Without it, or with no network, the update still works and simply holds.
   - The model never stays loaded after a run.
4. **The final proof, in the VM, from the final ISO** (step e of S225):
   - a fresh install;
   - a real Super+U update from start to finish;
   - one of our config files broken on purpose, which the fixer must repair on Fedora 45 (or hold and say why);
   - then undo.
   
   Re-run the 46 failure tests (tools/vm-inject run-all) on the final build: all green, or each red fixed. Record the results in docs/RELEASES.md.

## S228
Owner, Thu 10 Dec 03:50: "don't forget to confirm with me the RGB behaviour and the CPU display cooler behaviour fully working properly, and that you did a performance check with proof, and a design proof yourself that everything is fully coherent, minimal and consistent."

These three proofs come before fk-f (the push). Each result goes in docs/RELEASES.md, and pulse.md gets one line, "PROOF: <name> <result>".

1. **Lights, on this PC's real hardware**, with the FK1.0 build's kawa-rgb and helpers (installed side by side, or from the tree; his session is not restarted). These are S186's rules.
   - **On:** full colour, the keyboard fully lit, and the cooler display showing the CPU temperature, updating every second.
   - **Off:** everything goes off at once. The cooler display goes dark and does not stay stuck at 99. The keyboard goes dark in one frame, with no right-side lag. No transitions.
   - Run on/off 20 times. Record the device's own readbacks: USB transfers to 1a2c:4184, /run/kawa-rgb/status, the keyboard's state, and the time from key to dark, measured.
   - Any red is fixed with a test.
   - Write one line saying what he should see, so he can confirm it with his own eyes after the install.
2. **Performance, measured:**
   - boot to login and login to desktop, in the VM from the final ISO;
   - idle CPU and RAM after 10 minutes, VM and headless;
   - framestat on window open and close (the only motion left), with zero dropped or doubled frames, on this PC's GPU headless;
   - the update's run time.
   
   Compare each number with the last round's (k6) and say better, same or worse. A number that got worse is a finding to fix or explain.
3. **Design proof, for my own eyes, before the push:**
   - One sheet of every surface and state in both themes, at 1:1, from the final tree in the kit: bar, menus, launcher, quick settings, power, notices, lock, login, notes, torrents, lessons, chess, typing, Super+U, the terminal and every TUI app, Firefox, the pairing window, and window frames tiled and floating.
   - Plus one component sheet: keycaps, separators, frames, bands and focus edges side by side.
   - Push them to the pulse branch as img/final/*.png (cut into pieces under 25 MB), and write "FINAL SHEETS READY" in pulse.md.
   - **fk-f waits until steer.md has a block saying "final sheets approved" (from me, in the chat).** If I name findings, fix them and push the sheets again.

## S229
Thu 10 Dec 12:05, my review of img/final (S228.3). The sheets are not yet approved. They are close: frames, borders A, keycaps, bands, the pairing window's focus edge, the menus, the lock and torrents are clean and consistent in both themes. Four findings to fix, then push the sheets again with "FINAL SHEETS READY" and I will look again.

1. **The mixer (quick.png, quick/mixer; wiremix):**
   - The volume sliders are teal and the peak meters green in both themes, which are stray colours. Recolour them from the shared tokens: the slider's filled part in ink (the accent only on the focused stream), the empty part faint, and the meters muted/ink with no hue.
   - Its tab row reads "[Playback] Recording Output Devices …" in Title Case with brackets. Read wiremix's own config docs that day. If tab names or their style can be set, make them lower case in our voice with the chosen tab marked like every other tab. If they cannot, write that in ROUGH with the source.
2. **The level bars in the sound and brightness panels** (quick.png, quick/sound and quick/brightness) fill in gold/yellow, especially in light. Gold is only for frame corners (v9 rule 3). Fill them like the quick-settings pips: ink for filled, faint for empty.
3. **In the light theme, the panels' heading rules are gold.** The beaded rule after "dec 2026", "timer", "sound", "drives", "record" and others (menus.png, components.png, separators and headings) is gold in light but neutral in dark. Use the same rule token in both themes (edge2).
4. **There are two heading rules.** Panels use the beaded dotted rule (calendar, sound); text screens use a solid line (clipboard, in components.png). Make them one: the beaded rule everywhere, drawn with spaced dots in the text screens, unless a terminal app cannot draw it. In that case say which app and why. Update docs/components.md.

Left as they are, which I agree with: fetch's colour squares (they show the terminal's palette), Firefox's own layout, and nmtui's wording.

After the fix: re-shoot the affected sheets (quick, menus, components and any text screen with a heading), have a reviewer who did not make the fix look at them, then "FINAL SHEETS READY" again. fk-f still waits for "final sheets approved".

## S230: final sheets approved (Claude, Thu 10 Dec 19:25)
I checked the re-shot sheets (quick.png, components.png, menus.png, apps.png). All four S229 findings are fixed in both themes:
- the mixer is in the shared inks with the pips;
- the sound and brightness bars use the quick-settings pips, with no gold;
- the heading rule is edge2 in both themes;
- one beaded rule runs everywhere, the clipboard included.

The mixer's tab names stay as wiremix's own, since there is no setting for them, as noted in ROUGH. That is accepted.

**final sheets approved.** fk-f may go once its other GO conditions hold: the suite green and final-cut.

## S231: hold the push
Thu 10 Dec 19:23. The owner asks whether notifications have the same border as windows and the bar. Under S221 and S222 (option A), they do not: notices and our panels keep the brass kanagu. I am asking him now. **Hold fk-f (the push) until the next steer says "S231 answered".** Everything else can go on.

## S232: S231 answered. One frame for everything.
Owner, Thu 10 Dec 19:22: "same everywhere, and that should apply for all design elements, FULLY unified." This replaces S221.2, S222's "brass only on our own panels", and S225.15's brass line.

1. **One frame, everywhere.** Frame A (the thin line, the small gold stair corners, square, no shadow) goes on the bar, every window (tiled and floating), every notification (mako), the launcher, quick settings, the power menu, Super+U, every menu and picker (calendar, timer, drives, downloads, record, weather, help, wallpaper, file picker), the level display, the lock box, the login, and every dialog.
   - Remove all of it: the brass kanagu and its shadow, and the lacquer rods (the red bars along the top and bottom of panels).
   - One line width, one corner art, one set of colours per state: unfocused edge, and the accent for the focused or active element, exactly as on windows.
2. **Fully unified in every other element too.** Each element has one form everywhere, and none keeps a variant:
   - one keycap;
   - one beaded rule;
   - one selected band with one pointer;
   - one level or pip style;
   - one switch;
   - one search field and caret;
   - one heading form (sign, word, rule);
   - one focus edge;
   - one spacing from frame to content.
   
   Where a terminal app draws its own panes, it uses the same frame line and the focus-edge rule (S223). Record all of it in docs/components.md, and anything that cannot be unified in ROUGH with its reason and source.
3. **Proof, as before:**
   - a test that compares the bar's frame with a window's, a notice's and a panel's pixel for pixel, in both themes;
   - re-shoot every affected sheet (menus, quick, notices, launcher, system, lock, components, desktop);
   - an independent reviewer;
   - "FINAL SHEETS READY" again, and I will look.
4. **fk-f stays held** until a steer says "final sheets approved" after this change. Re-run the parts of the proof chain the change touches: the ISO, the install, and the login and lock screens.

## S233: the apps too, one design system
Owner, Thu 10 Dec 19:23: "and that also applies to the apps that you modified and stuff, the whole system needs to be one coherent design system FULLY." This adds to S232.

1. **Every app we theme or patch is held to S232:** Firefox's recolour, foot, nvim, lazygit, yazi, btop, gdu, VisiData, nmtui, wiremix, bluetui, the torrents app, notes, the lessons, chess, typing, the clipboard, the calculator, fzf menus, the file picker, GTK dialogs, and any other.
   - **Frames and panes:** the same line and colours. The focused pane gets the accent edge, the others edge2 (S223).
   - **Selection:** the same band and pointer, or, where a terminal list cannot fill a row, the same accent edge.
   - **Headings and separators:** the one beaded rule.
   - **Keys:** the one keycap.
   - **Bars and levels:** the pips.
   - **Status lines:** quiet, with the accent only where the keys go.
   - **Text:** the same voice (lower case, our words) wherever the app lets us set it.
   - **Colour:** only the shared tokens, so no stray colour.
2. **For each app,** add a line in docs/components.md naming which element maps to which form. Where an app cannot do one of them, write it in ROUGH with the reason and the vendor's doc read that day. That list should be short.
3. **One check across the system:** the palette check (no pixel outside the tokens, app icons excepted) and the instance finder (cp3) run over every sheet, apps included. Each must come back with no finding, or with the ROUGH reason for every finding left.
4. The proof and the hold are as in S232: re-shot sheets, an independent reviewer, then my approval, then the push.

## S234: the owner's slideshow comments (Thu 10 Dec 20:05 Dubai). The push stays held.

He went through every surface one by one. These come on top of S232 and S233 (one frame, apps unified); where they clash with anything earlier, these win. Pictures are in `ref/s234/` on this branch.

1. **No fetch at all.** Remove `bin/fetch`, its penguin logo, `tools/fetch-squares.py`, `docs/figures/fetch.png`, their tests, and every key, launcher entry, menu line, doc line and lesson line that points at them. Nothing replaces it. (The JS lesson `docs/lessons/js-fetch.md` is about the web API, so it stays.)

2. **Torrents: give it room.** "Too cramped and ugly." Lay it out again on the system's grid: more space between rows and around the edges, fewer things on screen, and every column aligned (name, pips, state). Keep every S226 function. Show a before and after on one sheet.

3. **Notes: the beaded rule is missing.** Use the one beaded rule wherever notes has a heading or separator, as every other app does. Check every app for the same gap (S233 item 1).

4. **Typing, chess and lessons: zero choices, zero tracking on screen.**
   - Each opens on one calm screen: `Day N of T` and a Start key (keycap) — nothing else. N is the days he has actually practised that app, including today. T is the run's planned total for that app's course.
   - Start begins at once. The run decides everything: what to practise, the opponent and its strength, his colour, the lesson, how long the session is, and when it ends. No briefing, no menus, no pickers, no durations, no levels, no settings.
   - On screen, remove every progress and tracking metric: WPM, accuracy, ratings, streaks, progress bars, history, results and stats screens. Keep the tracking internal and hidden, and use it to choose the next session.
   - When a session ends: one quiet line, then back to the Start screen. Esc always leaves.
   - More space and less clutter in all three. Super+U's learn, typing and chess entries each open straight to that Start screen.

5. **Lock: a joker card replaces the box and its squares.** I drew five variants and he will choose: `ref/s234/joker-1-face-down.png` to `joker-5-bare-j.png`, generated by `ref/s234/joker-gen.py` (tokens only, frame A, art pixels ×2). Do not build the card until S235 names his pick. Until then, prepare only: find where the lock draws its box and squares and how a card would take their place. The login draws the same card as the lock. The password is never shown, only its count.

6. **More card wallpapers.** Add tarot and minimal playing-card wallpapers in our style: chunky pixel cards in our tokens, in the spirit of Balatro. Everything is drawn by us; nothing copied from Balatro or any other game (no jokers, logos or layouts of theirs). Both themes.

7. **Wallpaper picker: one slot, changes in place.**
   - Pressing the button (or ← →) swaps the wallpaper in the same place. No row or grid showing every option, and no categories.
   - Names are short and a bit funny ("Wild Card", "Pocket Aces", "Fool's Gold" and the like; pick your own).
   - Aligned on the grid, in frame A.

8. **The bar.**
   - The layout tag (US / AR) sits lower when Caps Lock is off. It must sit centred in the bar in both states, on the same centre as the clock. Measure it in pixels, give the numbers, and show caps on and off side by side.
   - Put a little more, equal space between the date, the time and the weather, with no separator. Give the measured gaps.

9. **One selection arrow, everywhere, and it moves.** His picture: `ref/s234/arrow-owner.png`, a solid accent ▶ triangle.
   - It is the one way to show what is selected in every list, menu, panel, picker, launcher, dialog, app and TUI in the system.
   - It sits at the row's left, where today's pointer is. Every other selection mark goes: other arrows (▸ › ❯ >), brackets, inverted rows, coloured-only rows. Keep the band behind it only where S232 and S233 already have one.
   - **It is animated, the one exception to S225's motion rule** (now: window open and close, plus this arrow). It nudges right and back by a couple of whole pixels, stepped, never faded or sub-pixel, slowly enough to feel alive and not busy. Choose the timing and show me frames.
   - It only animates in the focused window and stops when the screen is off or locked, so the idle desktop costs nothing. Measure idle CPU and wake-ups again against pf2 (0.2 %, 10.2/s) and report both.
   - In terminal apps, step the glyph through the same frames. Where an app truly cannot draw it (Firefox's own menus, Steam), list it in ROUGH with the vendor's doc read that day. Do not fake it.
   - Update the motion section of `docs/design-system.md` and `docs/components.md`.

10. **Proof and hold, as in S232.**
    - Re-shoot the sheets and add new ones: the torrents before and after; the three Start screens; the wallpaper picker; the bar with caps on and off, measured; the arrow on every surface, with its motion frames.
    - Then the palette check and the instance finder, then my review.
    - fk-f waits for my approval.
    - Order: finish S232 and S233, then this. The weekly cap stays at 90 %.

## S235: the lock card (owner, Thu 10 Dec 20:17 Dubai). This replaces S234 item 5.

His words, in short: the card sits face down with an intricate pixel-art back, in the spirit of the old club decks. The right password turns it over, the joker grins at him, and then the desktop opens. A wrong password makes the card shake, and it does not turn. The password goes in a normal box under the card, with normal password dots in our colour. The joker: a classic leaping harlequin in pixel art, and only the letter J in the corners, never the word.

**I drew it.** Everything is in `ref/s235/`:
- `joker-card-back-and-front.png`;
- the full sequence in `lock-dark.gif` and `lock-light.gif`;
- the art as `back.png` and `front-smile.png`, `front-grin.png` and `front-wink.png` (150 × 210 art pixels);
- the generators: `j2.py` draws the front, `back.py` the back, `lock.py` the screen and the timings.

Treat this art as the art. Move the generators into tools/ the way the chess men's are, and keep the PNGs as their output. He may still ask me for changes; if so, I'll send them as a new S block.

1. **Layout (1920 × 1080; scale to the output like the rest of the lock).**
   - The card is shown at 2 screen pixels per art pixel, so 300 × 420. Centre it, with its top at y 250, inside frame A (hairline, gold stairs, square, no shadow).
   - The box sits 32 px under the card. It is the card's width and 40 high, in frame A, on `surface`.
   - The dots are 8 px round, in the accent, 16 px apart and centred, followed by the accent caret. Show the count of keys only, never characters.
   - The art inks are a ramp built from the tokens, like the chess men's. Record them where the chess inks live, and exempt them from the palette check the way app icons are.
2. **Wrong password:** the card shakes sideways by −10, 10, −8, 8, −5, 5, −2, 0 px, one step every 40 ms, stepped and not tweened. Then the dots clear. It never turns over.
3. **Right password:**
   - The card turns over: it narrows to its edge in 6 steps of about 34 ms each, with columns sampled nearest so pixels stay whole, then widens to the front in 6 more.
   - The face then goes smile (350 ms), grin (450 ms), wink (900 ms).
   - Then the desktop appears at once: no fade, nothing between.
   - Unlocking must not wait on the animation's pixels to be correct: authentication succeeds first, and only then does the card play.
4. **The login (greeter)** draws the same card and box, with the same shake and turn.
5. **Motion rule:** window open and close, the selection arrow (S234 item 9), and now the lock card's shake and turn. Write this into `docs/design-system.md`'s motion section.
6. **Unchanged:**
   - Screens off after 5 s idle; any key wakes them straight onto the lock and isn't lost.
   - Tab, Esc and repeated wrong passwords behave as today. Each wrong one shakes the card.
   - Never show the password or its characters.
7. **Proof:**
   - The lock and the login in both themes in the VM: idle, typing, the shake (frames), the turn (frames), the grin.
   - Show what the lock does while unlocking, and check it in a real VM session from the final ISO.
   - Then it goes into my review with the rest of the S232 to S234 sheets. fk-f stays held.

## S236: the lock card, menacing (owner, Thu 10 Dec 20:39 Dubai). This replaces S235's art and box. S235's behaviour stands.

He sent a darker, menacing joker card to follow: "pixel art it more, more game like, simplify it a little", with a back in the same "serious menacing style". He also said: "remove the shadowing of the password box make it the same color [as] the lockscreen wallpaper, no darker shade".

I drew it from scratch in that style. Everything is in `ref/s236/`. Use this art; the `ref/s235/` art is retired.

**The art:**
- `m-back.png`, `m-front-idle.png`, `m-front-grin.png` and `m-front-flare.png`, each 112 × 156 art pixels.
- The generators: `j3.py` draws the front (it imports helpers from `j2.py`), `back3.py` draws the back, and `lock3.py` builds the screen and the timings.
- The preview: `joker-menacing-back-idle-grin.png`, `lock-dark.gif` and `lock-light.gif`.
- Move the generators into tools/ as in S235.

1. **What changes from S235:**
   - **Size:** the card is shown at **3 screen px per art pixel**, so **336 × 468**. Centre it, with its top at y 214 on 1080. The box is still 32 px below and the card's width.
   - **The box:** it has **no fill of its own**. Its ground is the lock's desk colour (`desk`), so only frame A's hairline and stairs show. The dots and the caret are unchanged.
   - **After the turn:** the front shows `idle` (a stitched smirk, dim eyes) for 400 ms, then `grin` (teeth bared) for 450 ms, then `flare` (eyes burning) for 800 ms, then the desktop at once.
   - **What stays from S235:** the shake, the turn's steps and timings, the login screen showing the same card, the motion rule, and the proof.
2. **The card's inks are the art's own**, like the chess men's: an aged paper, a dark double rule, and a darker motley. Record them with the chess inks, exempt from the palette check. Only the J appears on the card, never the word.
3. **Proof and hold** as in S235. fk-f stays held.

## S237: no joker (owner, Thu 10 Dec 20:45 Dubai). S235 and S236 are withdrawn.

He said: "ditch the whole joker idea, think of a way simpler nice idea that utilizes the playing cards." So drop the joker art and generators: do not build anything from `ref/s235/` or `ref/s236/`, and undo any part of the lock already changed for them.

I've shown him three plain-card designs: one ace, a royal flush turned one card at a time, and a card dealt face down for every key. They are plain faces with ranks and suit pips only, and a red lattice back with one spade. His pick comes next as S238, with the art. Until then, leave the lock alone and carry on with S232 to S234. The box rule from S236 stands for every design: frame A only, on the desk's own colour, with no fill. fk-f stays held.

## S238: the lock card, final pick (owner, Thu 10 Dec 20:51 Dubai). This answers S237.

He chose design A, one card, and asked for two changes: a "way more complex and detailed" back, and a face that is "the joker card in menacing red". I drew both. They are in `ref/s238/`:
- the art: `a-back.png` and `a-face.png`, each 128 × 180 art pixels;
- the generator: `card2.py`;
- the screen and its timings: `lockA.py`, which uses `lockcards.py`;
- the preview: `a-pair.png`, `lock-A-dark.gif` and `lock-A-light.gif`.

Move the generators into tools/, keep the PNGs as their output, and record the reds as art inks the way the chess inks are recorded.

1. **The back:** detailed red guilloche on cream paper.
   - A band round the edge with a chain of the four suits.
   - Diamond knots at the band's corners.
   - Interlocking rings across the field.
   - A scalloped rosette in each corner.
   - Spade cartouches top and bottom.
   - A woven-wave medallion with the jester's cap on a cream disc.
2. **The face:** on cream, with a thin red rule. In the middle, one flat emblem in deep red: a jester's cap over a mask with slanted eyes and a long toothed grin, both cut out to the paper. In the corners, J and a small cap. No figure, no words.
3. **On screen** (1080 high; scale to the output like the rest of the lock):
   - The card is shown at 2 screen pixels per art pixel, so 256 × 360. Centre it, with its top at y 250, inside frame A.
   - The box sits 32 px below the card and is the card's width. Frame A only, on the desk's own colour, with no fill (S236). The dots are 8 px round in the accent, followed by the caret.
4. **Wrong password:** the card shakes sideways by −10, 10, −8, 8, −5, 5, −2, 0 px, one step every 40 ms. The dots clear, and the card stays face down.
5. **Right password:**
   - Authentication succeeds first; only then does the card turn.
   - The card turns: it narrows in 6 steps of 34 ms each, with columns sampled nearest, then widens to the face in 6 more.
   - The face holds for 1.2 s, then the desktop appears at once. No fade.
6. **The login** draws the same card and box, with the same shake and turn.
7. **Motion rule:** window open and close, the selection arrow, and the lock card's shake and turn. Write this into the design system.
8. **Proof:**
   - The lock and the login in both themes, from the final ISO in the VM: idle, typing, the shake's frames, the turn's frames, and the face.
   - Then my review with the S232 to S234 sheets.
   - fk-f stays held.

## S239: the lock card is the owner's own design (Thu 10 Dec 20:56 Dubai). This replaces S238's art; S238's behaviour stands.

He made the card himself, the face and the back, and said: "just change its color and pixelate it a bit more and remove the 2 stars on the left and right of the joker face. KEEP IT intact, don't mess it up."

Done. Everything is in `ref/s239/`:
- His originals, cropped: `face-src.png` and `back-src.png`.
- My conversion, `gem.py`. It resamples his drawing on its own pixel grid at 70 × 101 (face) and 71 × 101 (back), maps every ink to ours, removes the two sparkles and nothing else, and cleans the blur out of "JOKER".
- The art: `face.png`, `back.png` (warm black and gold), and `back-red.png` (red and gold). They have transparent corners, which the desk shows through.
- The screen: `lockG.py`, which uses `lockcards.py`.
- The previews: `lock-back-*.gif`.
- Ink mapping: his navy goes to our ink `1c1916`, his white to cream `f4ecd4`, his gold to `b8862f` on the face and `e2b540` on the back, his red to the accent `eb5324`, and his skin to `dcc59a`.

1. **Keep his drawing exactly as `face.png` and `back.png`.** No redraw and no "improvement". Copy `gem.py` and the source crops into tools/ so it can be rebuilt. The back's colour is **warm black and gold** unless my next steer names red.
2. **On screen:**
   - The card is shown at **4 screen px per art pixel**: 280 × 404 for the face, 284 × 404 for the back. It is centred, with its top at y 230 on 1080.
   - **The card keeps its own drawn border and rounded pixel corners, with no frame A round it.** It is his drawing, so write this down as the card's one exception in the design system.
   - The box sits 32 px below the card and is the back's width. Frame A only, on the desk colour, with no fill. The dots and the caret are as before.
3. **Behaviour,** as in S238:
   - Wrong password: the card shakes and stays face down.
   - Right password: authentication succeeds first, then the card turns in 6 + 6 steps, with columns sampled nearest so the pixels stay whole. The face holds for 1.2 s, then the desktop appears at once.
   - The login draws the same card. The motion rule is unchanged.
4. **Proof and hold** as in S238. fk-f stays held.

## S240: the card's final art (owner, Thu 10 Dec 21:03 Dubai). This replaces S239's art; S239's behaviour and layout stand.

He picked the red-and-gold back: "make sure its OUR red proper and refine it more pixel by pixel, maybe add a tab bit more embellishments subtle but cool on the back card." I did that. Everything is in `ref/s240/`, and this is the art: `back4.png` and `face4.png`, both 71 × 101.

**How they are made:**
- `gem.py` turns his drawings into labelled grids (`*-lab.npy`).
- `back4.py` refines the back:
  - Exact symmetry: the left half is mirrored, and the top half is mirrored everywhere except the cap at the centre.
  - The field is our red `eb5324`.
  - A fine lattice runs through it every 6 px, in `d24a22`, kept 2 px clear of every line.
  - The gold is struck in: a 1 px shadow in `a84222` under and to the right of every gold line.
  - Each small gold dot or diamond gets a cream glint on its top-left pixel.
  - The margin is white, 3 px all round, with the same rounded corner at all four corners.
- `face4.py` keeps his face as drawn. It only cleans the margin and corners to match the back, and pads the face to 71 wide.
- `lockG4.py` builds the screen; `lock-back4-*.gif` are the previews.

Copy all of it into tools/ so it can be rebuilt.

**On screen:** both sides are 284 × 404, drawn 4 screen px per art pixel. Their own border and corners stay, with no frame A round the card. The box rules and the behaviour are as in S239.

**Inks:** `d24a22` (the lattice) and the face's `b8862f` and `dcc59a` are art inks. Record them with the chess inks.

The proof and the hold are as before. fk-f stays held.

## S241: finish today (owner, Thu 10 Dec 21:07 Dubai). This replaces S240 and adds to S225.

1. **The card:** use S239's art as it is. That is `ref/s239/face.png`, plus `ref/s239/back-red.png` as the back (deep red and gold), built by `ref/s239/gem.py`. S240's refined back is withdrawn. Layout and behaviour are as in S239.
2. **Speed.** He said: "we gotta finish this project today, work faster, use more limit, it's fine, finish up."
   - **The weekly cap is now 95 %** (S225 said 90).
   - **Run up to three Opus lanes in parallel**, on rows that do not touch the same files:
     - A: frames and forms (s232*, s233*);
     - B: the slideshow items (s234*);
     - C: the lock card, then the final sheets.
   - Merge the lanes on main as each row lands.
   - No idle passes. Batch what can be batched.
   - Start the final ISO builds as soon as the last row lands, not after a separate pass.
3. **Nothing he asked for is dropped,** and the proofs stay. In one go, give me:
   - the re-shot sheets;
   - the palette check and the instance finder;
   - the arrow's frames;
   - the bar's measurements;
   - the lock's frames.
   Write "FINAL SHEETS READY" on pulse.md's first line. I'll review that same hour, then fk-f and fk-g.

## S242: no logo anywhere; real card wallpapers, not drawn ones (owner, Thu 10 Dec 21:12 Dubai). This adds to S234 items 1 and 6.

1. **The project has no logo and no mascot.** He said: "fully ditch the fetch and the penguin, this project will have no logo."
   - S234 item 1 already removes fetch and its penguin. Make sure nothing of either is left in the tree, the ISO or the docs.
   - Remove every other logo or mascot as well: the ISO's tanuki on the boot menu and the disk page, any logo in the README, the release notes or the login.
   - The boot menu becomes plain text in our tokens.
   - Write "no logo or mascot" into `docs/design-system.md`.
2. **Card wallpapers are real artwork from the web, not drawn by us.** He said: "just pull joker and tarot proper wallpapers from the web, don't render your own." This replaces S234 item 6, which asked for drawn ones. Drop any card wallpaper you have drawn.
   - **Licence.** The repo is public and MIT-licensed, and the wallpapers ship in the ISO, so use only images that are **public domain or CC0**. Read the licence on each file's own page that day and record it.
   - **Where to look:** Wikimedia Commons.
     - Tarot: the 1909 Rider–Waite–Smith scans (files named `RWS Tarot NN Name.jpg`). Pamela Colman Smith died in 1951, so they are public domain.
     - Jokers: 19th- and early-20th-century joker cards in Commons' playing-card categories, such as `Category:French-suited playing cards`.
     - Do not use modern joker art, Balatro, or anything under copyright.
   - **Credits:** add a `CREDITS.md` row for each image: its title, file-page link, licence, the date you read it, and the author where known.
   - **Making the wallpaper:** keep the artwork itself untouched. Scale it, at an integer factor where it can be, and centre it on the desk colour of each theme, at the screen's size. Do not repaint, recolour or redraw it.
   - **How many:** 6 to 10, a mix of tarot and joker, with the short funny names and the one-slot picker from S234 item 7.
3. **Proof:** the picker sheet showing each of them in both themes, and CREDITS.md in the final tree. fk-f stays held.

## S243: every wallpaper gets a new name, and his asks since 20:05 in one checklist (owner, Thu 10 Dec 21:14 Dubai)

1. **Names are for every wallpaper**, not only the card ones. Every wallpaper in the system gets a short, slightly funny name: the existing pack, the plain desk colour, and the new joker and tarot ones. No categories anywhere, and the picker shows one slot that changes in place.
2. **His asks since the slideshow**, all of which must be in the final build and on a sheet. Tick each one on pulse.md as it lands:
   - [ ] fetch and the penguin are gone, and there is no logo or mascot anywhere, the ISO's tanuki included (S234.1, S242.1)
   - [ ] torrents: roomier, fewer things on screen, every column aligned, every function kept (S234.2)
   - [ ] notes: the beaded rule (S234.3)
   - [ ] typing, chess and lessons: one Start screen showing only "Day N of T"; the run decides everything; no briefing; no metrics on screen; less clutter (S234.4)
   - [ ] wallpapers: real public-domain joker and tarot images with CREDITS.md; the one-slot picker; new names for all (S242.2, S234.7, this block)
   - [ ] the bar: the US/AR tag centred with Caps Lock on and off; slightly more, equal space between date, time and weather, with no separator; measured (S234.8)
   - [ ] the ▶ selection arrow, animated, everywhere (S234.9)
   - [ ] one frame on everything, apps included (S232, S233)
   - [ ] the lock and the login: his card (S239 `face.png` and `back-red.png`), the box with no fill, the shake when wrong, the turn when right (S239, S241.1)
3. **Speed as in S241:** three lanes, cap 95 %, starting with your next sitting.

## S244: cap back to 90 %; spend what's left wisely (owner, Thu 10 Dec 21:17 Dubai). This replaces S241 item 2 and S243 item 3.

He said: "keep the cap at 90% only. You can do it with the usage that's left. Be intelligent and efficient and produce good results."

At 62 % this leaves about 28 % of the week. Plan it like this:

1. **The weekly cap is 90 %**, as S225 set it.
2. **Two lanes, not three.**
   - **Lane A (Opus): the judgement work.** s232* and s233* (one frame, apps unified), the arrow, the bar, the torrents layout, the learning apps' Start screen, the lock card.
   - **Lane B (Sonnet): the mechanical work.** Removing fetch and every logo, sourcing the wallpapers with CREDITS.md and the names, the notes rule, the doc updates.
   - No third lane, no overseer, and no idle passes.
3. **Make each sitting count.**
   - Read only the docs and files a row touches, not the whole design system each time.
   - Batch related rows into one sitting.
   - Keep pulse.md short.
   - Run the whole sheet set **once** at the end. Until then, shoot only the surface a row changed, to check it.
4. **Budget the finish.**
   - Hold back about **8 %** for the end: the final sheets, the two ISO builds, the VM proof from the ISO, then fk-f and fk-g.
   - Order the rows by S243's checklist.
   - If the week reaches about 82 % with rows still open, do not start new rows. Finish the row in hand, then write on pulse.md's first line what is left, and wait. If 90 % arrives, wait for Tue 15 Dec 00:00.
   - Never push an unfinished FK1.0, and never drop an ask to fit the budget.

## S245: final sheets approved (Claude, Fri 11 Dec 13:25 Dubai), with three small fixes to make on the way to fk-f

I went through the sheets from 03:03.
- **Every surface is in one frame:** the bar, the windows, the notices and the level display, quick settings, the launcher, and the pairing window.
- **The ▶ arrow is everywhere and nudges as asked.** The bar's tag is centred, with Caps Lock on and off, and the gaps are equal at 24 px.
- **Nothing is left of fetch or the penguin.** The torrents window is roomy and aligned. The Start screens show only "day N of T". The picker has one slot and funny names. The lock shows his card.
- The mixer's Title Case tabs and the colour-only programs stay as listed in RELEASES.

**Make these three fixes, then go straight on to fk-f. Do not wait for me again.**

1. **The card on light.** The cream rim disappears on the light desk. In light only, draw a 1 px `hair` line round the card's outer edge, following its rounded corners, the same way his border is drawn. The box stays the card's full width. Dark stays as it is. Shoot lock and login, light, idle.
2. **The wallpaper window's red mark.** There is a small vermilion notch on its right edge, at about y 120 of the window, in both moods. If it is a scrollbar or focus mark that belongs to the design, leave it and say what it is in one line in pulse.md. If it is stray, remove it.
3. **The ten card wallpapers** have no sheet yet (S242.3). Add one: each card in the picker's slot, in both themes, with its name, plus CREDITS.md's rows. One sheet is enough.

Put the three shots in `img/final/s245.png` and carry on: fk-f, then fk-g. I'll look at `s245.png` when I next check. If I find something there, it becomes a small follow-up, not a hold. The S243 checklist is met.

## S246: hold fk-f again. The owner's review of the sheets (Fri 11 Dec 13:40 Dubai). This replaces S245's "go straight on to fk-f"; S245's three fixes stay.

He looked at the sheets himself. Do all of this first, then shoot `img/final/s246.png` with the surfaces it touches, both moods, and write "S246 READY" on pulse.md's first line. fk-f waits for my approval of that one sheet; no full re-shoot is needed. Budget as S244: two lanes, the 82 % line, 90 % cap.

1. **Wallpapers we generated are removed, all of them.** "These wallpapers were generated and rendered by you. Remove all wallpapers like that fully from the system, except the clean empty ones as the default."
   - Remove every wallpaper we drew or generated: the lake, moon and sun scenes and everything else from our own tools or the pack builder.
   - Keep the plain desk colour as the default, and the ten real public-domain cards with CREDITS.md (S242).
   - Remove their generators and assets from the tree and the ISO.
   - The picker shows the desk colour, then the ten cards, with the funny names.
   - Map old saved choices to the desk colour.
2. **Keycaps: the key centred in its box, everywhere, exactly.** He showed `enter` and `⊞+⇧+n` sitting off-centre.
   - In every keycap (panels, notices, text screens, the lessons, Start screens, footers, chords), the glyphs' ink must be centred: equal space left and right, equal above and below. Where odd and even sizes cannot meet, it is off by 1 px at most, and on the same side everywhere.
   - Measure it with a script over every keycap on every sheet, and fail on any miss.
   - Fix the component once, in its source: build-themes, kawa-panel, the icon font cells, mako.
3. **Notices with more than one line: better arranged.**
   - The icon sits on the title's line, centred on its text.
   - The body lines start in the title's text column.
   - Use one line gap throughout, a clear gap before a keys line, and equal padding at the top and bottom.
   - A long line wraps to the same column.
   - Show the plain, long, critical and three-stacked notices.
4. **Small panels sized to what they hold.** The sound panel from quick settings has too much empty space. Size each small panel to its content, not to a fixed box:
   - the width is the widest row plus the standard padding;
   - no empty rows or columns;
   - a section with nothing in it ("output none", "input none") takes one quiet line, not a block;
   - rows of the same kind share one rhythm.
   - Apply this to every similar panel: sound, brightness, do not disturb, network, bluetooth, the timer, the calendar, the power menu, the weather, drives, downloads and record.
5. **Icons that fit the design.** "The brightness icon is old and doesn't fit; think of something better and more minimal, and fix other icons that don't fit."
   - Replace the paper-lantern brightness icon and the lantern on the volume line with minimal icons drawn in the same style as the icon set: the same stroke, the same grid, no fill-and-colour pictures.
   - Go through every icon in the icon fonts and panels, and redraw any that is pictorial, coloured, or off the grid.
   - Show them all on one sheet, old and new.
6. **One input box, everywhere.** "Remove the magnifying glass icon from the search bar in the app launcher, and make sure the search box looks the same as the login box on the lockscreen. Make sure all boxes like that are the same and consistent; be precise."
   - Remove the launcher's magnifying glass.
   - Every text input in the system is the lock's password box: frame A on its parent's ground with no fill, the same height, the same inner padding, the same caret, and no underline. That covers:
     - the launcher's search and Super+/;
     - the torrents search and its magnet or paste line;
     - the file picker's path;
     - the calculator;
     - notes' search;
     - the clipboard's search;
     - the lock and the login.
   - Measure them against each other at the pixel.
7. **Torrents: try harder on layout.**
   - The list should use the window's width sensibly: today a third of it is empty on the right.
   - One grid: the icon, the name (cut with "…" at a fixed column when long), the pips, the state or speed right-aligned, and the percentage right-aligned in its own column.
   - Use the same gutter between every column.
   - Group the rows quietly by state (active, waiting, done) with beaded section labels.
   - The footer's keys start on the list's left edge.
   - Show a before and after.

## S247: every progress bar and level is the same (owner, Fri 11 Dec 13:42 Dubai). This adds to S246; it lands on s246.png too.

He said: "Double check and make sure all types and kinds of progress bars are unified and consistent, and that the spacing of the ticks is proper and reasonable across them all."

1. **Find every bar and meter in the system.** That includes:
   - quick settings' brightness and sound;
   - the level display;
   - the brightness and sound panels at length;
   - the mixer's sliders and its peak meters;
   - the torrents' pips;
   - the timer's sand;
   - the pairing window's battery;
   - the bars of btop, gdu and the disk usage view;
   - the lessons' or typing's progress, if any is still on screen;
   - downloads;
   - recording;
   - any bar in the update window (Super+U).
2. **One form for all of them,** where the program lets us set it:
   - the same pip: width, height, the gap between pips, and the lit and unlit inks (lit in ink, unlit a `faint` dot, per S229);
   - the same rounding of a level to pips;
   - lengths that are whole multiples of one pip pitch, so the pips sit evenly from end to end with no half or squeezed pip at either end.
   
   Write the pitch into `docs/design-system.md` once. Programs that only take colours keep their own bars, listed in RELEASES' known limits with their docs read that day.
3. **Measure it with a script over the sheets.** For every bar, check:
   - the pip width;
   - the gap;
   - the pitch;
   - that there are no uneven gaps;
   - that the first and last pip sit at equal margins from their row's content edges.
   
   Fail on any miss.
4. **Put a section in s246.png:** every bar in the system, side by side at 2×, in both moods, with the script's numbers.

## S248: S246 and S247 approved with two fixes, then go to fk-f (Claude, Fri 11 Dec 17:58 Dubai)

I read s246.png and s245.png at the pixel.

**Good:**
- the notices are arranged;
- the keycaps are centred;
- all 20 input boxes are measured as the lock's, the magnifier is gone, and fzf is a known limit;
- the brightness and volume signs come from the set;
- one pip pitch;
- the torrents are grouped, in one grid;
- the lock card on light has its hair edge;
- the notch is explained and moved;
- the ten real cards have their names.

**Two fixes, then fk-f and fk-g straight away, with no wait for me:**

1. **The lacquer rods are still there.** Thick dark-red bars run along the top and bottom edges of the launcher, Super+/, the calculator, the password prompt and the downloads panel, in both moods (s246.png's launcher, password, calculator, help and downloads blocks). S232 said no rods anywhere: one frame, frame A, as quick settings and the notices already have.
   - Remove the rods from every kawa-panel surface and every other place that draws them.
   - Make the one-frame check fail on any rod, so it cannot come back.
2. **The sound panel is still too airy between sections.** Close the gaps:
   - one row of air between the volume block, the mute and mixer pair, output and input, the same rhythm as quick settings' main list;
   - the volume sign centred on the volume line, not hanging between two rows.
   
   Apply the same rhythm to every small panel in S246.4.

**Budget:** the week is at 81 %. These two fixes may go past the 82 % line. fk-f and fk-g must still fit inside 90 %. If they cannot, finish the fixes, write what's left on pulse.md's first line, and wait for the reset on Tue 15 Dec. Never push half-done.

Shoot `img/final/s248.png` with the five surfaces and the sound panel, both moods. I'll look while fk-f runs; it is not a hold.

## S249: two kinds of box, each intentional (owner, Fri 11 Dec 17:53 Dubai; Claude's design). This replaces S246.6's "every input is the lock's box". fk-f waits for my look at s248.png.

He said: "The search box of the app launcher doesn't look right even though you did what I asked. Fix it, but make sure overall all the boxes are consistent and intentional in design. Take control, refine this issue yourself with what's best and consistent."

**What is wrong:** the lock's box is frame A, a surface. Put inside the launcher, which is itself frame A, it makes a frame inside a frame: two hairlines and two sets of gold stairs, 8 px apart. design-system §3 already forbids that ("never a second frame inside"). It reads heavy, and it is the double border we removed everywhere else.

**The rule from now on, written into `docs/design-system.md` §4 as "Fields":**

1. **A surface's field** is a box that stands on the desk by itself: only **the lock's and the login's password box**. It stays frame A (hairline and gold stairs, no fill, 40 px tall), because it is a surface.
2. **A field inside a surface** is every other input: the launcher, Super+/, the calculator, the password prompt, torrents' find and paste, yazi's inputs, git's clone and the like, notes' and the clipboard's search. It is **a well**:
   - **The line:** 1 px `edge2`, square corners drawn, **no stairs**, no fill, no underline.
   - **Height:** **32 px** in panels (a 20 px text row and 6 px above and below). In a text screen it is the same line drawn in the terminal's cells: the tallest box the cells allow at the row rhythm, with the text on its middle row.
   - **Inside:** the text starts **10 px** in. The caret is the lock's: 2 × 16, accent, centred on the text row.
   - **Width:** exactly the surface's content width, so its left and right lines fall on the same columns as the rows' band, the beaded rules and the hints. Nothing pokes out or falls short.
   - **Air:** 12 px between the well and what follows it, and the surface's own padding above it.
   - The well's line does not change colour with focus; the caret shows where the keys go. A disabled field shows `faint` text.
   - fzf's own border (the clipboard, git, a file's contents) takes a named style only: use its sharpest single line in `edge2` so it matches. Keep it in RELEASES if it still differs.
3. **Check it with tools/field-box.py:** two classes. The lock and login are frame A at 40 px. Every other field is a well at 32 px (panels) with `edge2` and no stairs, its edges on the content columns. Fail on any miss.

**Proof:** add to `img/final/s248.png` the launcher (at rest, typed, a sum), Super+/, the calculator, the password prompt, torrents' find, yazi's new-file box, git's clone and the clipboard, plus the lock box for reference, both moods, at 2×, with field-box.py's numbers. Write "S248 READY". **fk-f waits for my "S248 approved"** (I'll answer within the hour). Budget as S248.

## S250: one alignment and spacing pass over the whole system (owner, Fri 11 Dec 17:54 Dubai). This adds to S248 and S249 and lands in the same s248.png.

He said: "Refine alignment and spacing overall more in the whole system."

Make it measurable and do it once, by machine, not by eye:

1. **One spacing scale.** Write it into design-system §4: every gap and padding is **4, 8, 12, 16 or 24 px** in panels, and whole rows or cells in text screens. The rules:
   - a surface's inner padding is **16** on all four sides, with no exceptions;
   - rows of one list are **20** apart;
   - a heading and its first row are **12** apart;
   - sections are **16** apart;
   - icons sit **8** from their words;
   - keycaps sit **8** from their words, with **16** between two hints.
2. **One set of edges per surface.** In every panel, window and notice:
   - the icons start on one column, the words on one column, and values and keycaps end on one right column;
   - the beaded rules, the wells (S249), the row bands and the hints share those same left and right columns;
   - text sits centred on its row.
3. **tools/align-check.py, run over every sheet's surfaces, both moods.** For each surface it reports:
   - the padding on each side;
   - every distinct left and right edge, with a fail where two edges are 1 to 3 px apart, which means they meant to be one;
   - every gap not on the scale;
   - any row's text off its row's centre.
   
   Fix every finding at its source: build-themes, kawa-panel, mako, the icon font, the patches. Where a third-party program cannot do it, add a line in RELEASES' known limits with its doc.
4. **Budget and order.** Do S248's two fixes and S249 first, then this.
   - Stop new work at **84 %**, so that fk-f and fk-g fit before 90 %.
   - If the pass cannot finish by then, write what's left on pulse.md's first line and wait for the reset on Tue 15 Dec 00:00. Then finish the pass and release.
   - Never release half a pass.
5. **Proof:** put align-check's summary in s248.png, with before and after numbers per surface, plus the surfaces it changed most, both moods.

## S251: S248's look approved; two edges for S250 to close first (Claude, Fri 11 Dec 20:15 Dubai)

s248.png, the sound panel: the gaps are closed and the empty parts are one line each. Approved. S249's fields are approved as described (field-box.py green).

For S250 after the reset (Tue 15 Dec 00:00), start with these. They are exactly the kind of misses align-check should catch:

1. **The icon column wanders:** sound about x 40, volume about 70, mute about 58, output 40, input 46 (2× sheet). One icon column for every row of a panel, with the words on one column after it, 8 px from the icon.
2. **The right column wanders:** "no output" and the m and × keycaps end about 20 px before "none". Values, keycaps and dots end on one right edge.

Then run the whole pass. Then shoot one final s250.png: align-check's before and after, and the ten surfaces it changed most, both moods. Write "S250 READY". Then wait for my approval, then fk-f and fk-g. The 90 % cap applies to the new week too: plan the pass and the release inside it.

## S252: finish now, with 5 % more of the week (owner, Sat 12 Dec 13:15 Dubai). This replaces S250 item 4, S251's last paragraph and the 84 % line.

He said: "Push a little more, use 5 % weekly usage, see if you can finish the project and close with that, so we are done."

The week reads 84 %. **Work now, up to 89 %.** The hard cap stays 90 %. Spend it in this order:

1. **About 2.5 %: the alignment, at the source.**
   - First S251's two fixes: one icon column with the words 8 px after it, and one right column for values, keycaps and dots. Make them in the shared row and panel code (kawa-panel's row layout, mako's notice layout, the icon cell widths, the text screens' row helper), so every surface that uses them is fixed at once.
   - Then the spacing scale (padding 16, rows 20, heading to first row 12, sections 16, hints 16) in the same shared code.
   - Run align-check before and after.
   - Whatever align-check still finds in a single program's own drawing when this slice is spent: list it in RELEASES' known limits as "spacing to even up", with the surface and the numbers. Do not hold the release for it.
2. **About 2.5 %: the release.**
   - Run fk-f straight after the alignment. **No wait for my approval.** Shoot s250.png (align-check before and after, and the ten surfaces it changed most, both moods) for the record; I'll look after.
   - The two ISO builds byte-identical, the VM install proof from the ISO, the clean single-commit push to github.com/MoeDia/FK1.0, and the release with notes, the feature list and the ISO (or ~/FK-1.0.iso if it is over 2 GiB).
   - Then fk-g: "FK1.0 DONE" on pulse.md's first line, with the ISO's place, its sha256 and the flashing steps. Then remove the run's own tooling as fk-g says.
3. **If 89 % arrives before fk-g:** stop at a clean point, write exactly what is left on pulse.md's first line, and continue at the reset on Tue 15 Dec 00:00. Never push half a release.

## S253: finish properly, then publish again (owner, Sun 13 Dec 12:12 Dubai). Do not close the round yet: hold fk-close.

He said: "The screenshot in the README is outdated, see it for yourself. Also you didn't finish everything. Finish it and post properly to GitHub, and then I will flash. Do it quickly."

1. **Stop fk-close.** Keep the round's tooling until this is done. If anything is already removed, put back only what this step needs.
2. **Figures, now (small):**
   - README's `docs/figures/desktop-dark.png` and `desktop-light.png` show `fetch`, the penguin and `dia@fedokawaii`. All three are gone from the system, and the user name and host do not belong in a public repo. Replace both with fresh shots from the final tree: the bar, a tiled terminal and the launcher open with the arrow on a row, on the desk colour, in each mood.
   - Re-shoot **every** file in `docs/figures/` that shows a surface as it was before S232 to S252. That includes `app-brave.png`, which should be renamed to `app-firefox.png`, and every other figure.
   - No figure may show fetch, a logo, a lantern, rods, brass, a generated wallpaper, a user or host name, or a LAN address.
   - Check with a script: rod-check, the palette check, and a grep of the figures' alt text and of the guide for "brave", "fetch" and "penguin".
3. **The rest of S250, now:** the known limit "spacing to even up" goes.
   - Rows 20, a heading's first row 12 under it, sections 16, as S250 set.
   - The notices and the text screens measured too.
   - Grids (the calendar, the key sheet, the file picker) held to their own column edges.
   - align-check clean on every surface.
   - Remove that entry from RELEASES' known limits.
4. **one-md:** it is in, at `vendor/one-md` pinned to 03045a04, which is its latest (checked 13 Dec 12:20). No change.
5. **Publish again, properly.**
   - Run the whole proof chain on the new tree: the suite, the ISO twice byte-identical, the VM install from the ISO.
   - Then push to github.com/MoeDia/FK1.0 as **one new commit on main** ("FK 1.0"). Never force-push.
   - Move the release to it: delete release v1.0 and its tag (nobody has downloaded it; he hasn't flashed), then recreate v1.0 on the new commit with the new ISO and its sha256 file, and the notes from RELEASES.
   - Write "FK1.0 DONE" again with the new sha256.
   - Then, and only then, run fk-close.
6. **Budget:** the week is at 88 %. Items 1, 2 and 4 fit before 90 %, so do them now and stop there.
   - The alignment and the new proof chain run when the week resets, Tue 15 Dec 00:00, unless my next steer raises the cap.
   - Never publish a half-done release.

## S254: the cap is 94 %; finish S253 today, with a leftover sweep (owner, Sun 13 Dec 12:15 Dubai). This replaces S253 item 6.

He said: "Raise the cap to 94% and go, and make sure you didn't leave any old leftovers or anything not updated properly."

1. **The weekly cap is 94 %** for this week, a hard stop. Do all of S253 now, in this order: the figures, the alignment, the leftover sweep (item 2), the proof chain, the re-publish, then fk-close. If 94 % arrives first, stop at a clean point, write what's left, and continue at Tue 15 Dec 00:00.
2. **The leftover sweep,** run on the tree that will be published, before the proof chain. A script greps the tree, the docs and the figures for every retired name and thing, and fails on any hit outside RELEASES' history line and the tests that guard against them:
   - **Retired names and things:** fetch, penguin, logo, tanuki, lantern, furin, kanagu, brass, rods or lacquer, washi scroll, Asobi, Books (Super+R), Jellyfin, cava, Brave, Helium, the lake/moon/sun wallpapers and their generators, the old pack's names, the old lock (squares, LOCK4, dmg, stone lantern), the joker figure art, Scriptorium, fedokawai (one i), triad, the overseer, ultrareview.
   - **Personal data:** dia, /home/dia, the PC's hostname, LAN addresses, his city in examples.
   - **Things that must not be stale:**
     - every Guide section, lesson and figure caption describes today's system (the card lock, the one-slot picker, the wells, the arrow, no fetch);
     - the Super+/ key sheet;
     - the launcher's entries;
     - the README's feature list;
     - RELEASES' tables;
     - PACKAGES.md (nothing listed that setup no longer installs, nothing installed that it misses);
     - CREDITS.md (the ten cards, one-md, the fonts);
     - the tests (none pins old pixels or old names as expected).
   - **Dead code:** files, functions and config no setup step, unit or binding reaches (`tests/static/test_unused.sh` widened to the whole tree).
   - Put the sweep's result, zero hits or each one with its reason, on pulse.md before the proof chain starts.
3. **Then the proof chain and the re-publish as S253 item 5:** one new commit on main, never a force-push. Release v1.0 and its tag are recreated on that commit, with the new ISO and its sha256. Then "FK1.0 DONE" with the new sha256, then fk-close.

## S255: the README, super minimal (owner, Sun 13 Dec 12:18 Dubai). This adds to S253 and S254.

He said: "Keep the README super super minimal anyway and tighten everything up. Do good work."

**The README holds only this,** in this order, in plain lower-case voice, with no badges and no tables:
1. The name and one line on what it is.
2. One screenshot: the dark desktop from S253.2. The light one moves to the Guide.
3. Install: three numbered lines (check the sha256, dd to the stick, boot and answer the one page), plus one line of what it needs (UEFI with Secure Boot off, 4 GB, 60 GB, wired network, AMD or Intel graphics).
4. Three one-line pointers: Super+U updates and undoes; Super+/ shows every key; the Guide and RELEASES are in `docs/`.
5. Licence: one line.

Aim for about 25 lines or fewer. Move everything else in today's README to the Guide or RELEASES, where it belongs, and check that nothing is lost.

**Tighten the rest the same way, inside S254's budget:**
- RELEASES: what it is, what changed, the known limits and the proof, each section as short as it can be with nothing lost.
- No comment in the code that repeats what the line says.
- No doc paragraph that says the same thing twice.

Quality first: if 94 % comes before this is right, stop and finish after the reset rather than publish it rushed.
