SHOTS READY 5 (S99+S100: img/hi/s100-{bar,qs,weather,prompt,chess}-{dark,light}.png + -2x: bar 1920 x 40 at rest, quick settings open, weather tile day (sun) over night (moon) from a fixture, prompt whole screen (-2x the top-left quarter), chess game; captions in img/captions.txt)
SHOTS READY 4 (S96+S97: img/hi/s97-bar-{dark,light}.png 1920 x 40 at 1:1 + -2x, img/hi/s97-prompt-{dark,light}.png the whole 1920 x 1080 screen + -2x (top-left quarter at 2x): ls, a failed cat, git status in a repo with changes; captions in img/captions.txt)
SHOTS READY 3b (S94: img/hi/jump-chess-dark-v2, jump-qs-{dark,light}-v2, jump-bar-{dark,light}-v2 (bar identical to v1), each + -2x, captions in img/captions.txt)
SHOTS READY 3 (S91: img/hi/jump-{bar,qs,typing,chess}-{dark,light}.png + -2x, before | after, captions in img/captions.txt; the bar stacked: 1920 wide at 1:1. S90 fixes not in them yet: s90 is next)
## TIME PLAN (S80, posted Tue 10 Nov 01:5x Dubai) · deadline Wed 11 Nov 23:59 (Thu 12 23:59 only if a must needs it)
State: S51 ended (weekly limit reset 00:01); 14 weekly-limit rows unblocked 01:43; two passes at a time (conductor tools/claude-loop.sh, uncommitted, not ours: the monitor reads it from the PC, not from git); model split per S70.1.
Order (S80.3), estimate in pass-hours of work, two lanes in parallel:
1. s47b1 1.5 · s67 3 · s45b 3 · s45c 4 · s53 1 · s46/s47c 2 = 14.5 h (Tue day)
2. s47a 2 · s47b2 2.5 · s47b4 1 · s48a-c 2.5 = 8 h
3. s61 learning TUI 10 h (the biggest block) = 10 h (Tue night to Wed morning)
4. s50 3 · s79a-d lock (LK2, koi pond, typing ripples, measure) 8 · s73a-l 7 = 18 h
5. s57/s58 3 · s60 3 · s68 3 · s69 2 = 11 h; soak 8 h and monkey 4 h run as background units from the first stable build (about Wed 06:00)
6. s59/s66 4 · t02-t04, su11, m01, m02 (ISO twice, VM install) 3 · s45d 0.5 = 7.5 h
Total about 69 h of work over two lanes = about 35 h wall, plus 12 h of background soak/monkey overlapping steps 5-6.
ETA: Wed 11 Nov about 16:00 for the build, about 20:00 with the ISO proof and final report. Margin about 4 h before 23:59. Risk: s61 and s79 (opus, large) and the VM slots (one VM at a time).
Rule: zero defects first; if Wed 18:00 shows s61 or s79 behind, the cut is written up for later, never half-built.
