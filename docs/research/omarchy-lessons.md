# What Omarchy's users hit, and what applies here (S144.B, row s145)

Read Wed 25 Nov 2026 (Dubai) through the GitHub API: https://github.com/basecamp/omarchy issues
(the 300 most recently updated, titles read, the cited ones in full), and the release notes of
v4.5.0-rc3 (https://github.com/basecamp/omarchy/releases/tag/v4.5.0-rc3, published 2 Nov 2026) and v4.5.0 (5 Nov).
Issue numbers are the tracker's. "Inference" is ours. AI-written-project failures are in
`ai-failure-modes.md` (s60); this file is the Omarchy half.

Columns: lesson (source) | applies here? | the test that would catch it | the fix or where it stands.

| # | Lesson (source) | Applies | Test | Fix / state |
|---|---|---|---|---|
| L1 | A config rewritten with `mv "$tmp" "$file"` replaces a symlinked config by a plain copy (#17054). | Yes: `current` theme link and the configs theme.sh installs are links or copied files. | Run each rewriting script with the target a symlink; assert still a symlink. kawa-theme:67 already does `mv -fT` onto a link it made; the `mv -f` sites in kawa-wallpaper write caches, not configs. | State: theme link safe. Row: a test that every script writing a config under `~/.config` resolves the link first (todo, lane C). |
| L2 | A migration aborts the whole update on a file another package now owns (#19995) or stalls ten minutes on a lookup per item (#20030). | Yes: `fedokawaii update` runs steps in sequence. | Step-failure injection: one step fails, the rest report and the run says which step; a step with a time cap. | torture tests exist for setup (218/0); an update-step cap is not proven: row. |
| L3 | A pinned dependency (`hyprland=0.56.2`) makes a package uninstallable after the next upstream bump and blocks a migration (#19262). | Yes: our pins (wlroots 0.20 under /usr/local, dwl 98bea2c, bluetui tag). | `tools/package-audit` re-run against the current repos; a pin names the release that would break it. | Pins are in `lib/upstream.sh`; the upkeep tests (342/0) read them; fine, keep. |
| L4 | A network widget breaks when its API fails (open-meteo 403/failure: weather pill missing or invisible, #20035, #20063). | Checked: kawa-weather keeps a cache and a `.failed` reason (offline / API down), shows "the forecast is coming". | A stub curl returning 403 and timing out: the bar item keeps its width and says why. | bin/kawa-weather:98-168 does this; confirm the 403 case in tests/bar (row). |
| L5 | Floating windows stranded off-screen after a monitor disconnect, no rescue (#18438); workspaces renumbered after a brief dropout (#16328); a wedged output not recovered by reload (#12481). | Partly: one monitor (HDMI-A-1), but a TV or hot-plug dropout on HDMI is real. | Headless: unplug/replug the output (`wlr-randr --off`/`--on`), windows stay inside the new box, workspaces keep their ids. | Row: test in the headless kit (lane A, dwl). |
| L6 | Resume from suspend: lock screen crash flash (#17860), phantom touch contacts (#18718), freezes after idle wake on hybrid GPUs (#18603). | Partly: desktop PC, iGPU plus RX 9060 XT; the lock must survive suspend. | VM or kit: suspend/resume with the lock up; lock still covering, no crash screen. Never on his live session (S214). | Row, headless only; the hardware cases cannot be proven here. |
| L7 | Left-over state on remove: `hibernation remove` leaves `resume.conf`, the next boot has a stale `resume=` (#10037, #13583). | Yes in kind: every `fedokawaii` feature that writes under /etc or the kernel line must remove it again. | A test per installer step: apply, undo, diff the tree against before. | BOOT_ARGS is one list in lib/common.sh; the undo path (r02) covers it; add the diff test (row). |
| L8 | Audio panel shows 0 % / "silenced" after a Bluetooth disconnect (#20040/#20041); quickshell crashes on PipeWire teardown after a Bluetooth failure (#15838). | Yes: our audio and Bluetooth modules read PipeWire state. | Kit: remove the sink while the bar module runs; it shows the default sink's real volume, never 0 by default. | Row: test with a null sink disconnect (the kit has one, O103). |
| L9 | Notifications showed a letter instead of an icon for apps installed after the shell started (#19951). | Yes in kind: any icon cache read once at start. | Install a desktop file while the notifier runs; next notice shows its icon. | Row for kawa notifier/panel icon lookup. |
| L10 | The keyboard-layout widget showed the same label for `us` and `us:intl` (#20051). | Only if two layouts of one language are set; his are not. | Unit test of the label function with two layouts of one language. | Cheap; row. |
| L11 | Menu: search then Enter launched the app under a parked mouse cursor, not the first result (#19687). | Yes in kind: our launcher takes keyboard Enter. | Headless: pointer parked over item 3, type, Enter: item 1 runs. | Row (launcher test). |
| L12 | A scaled monitor (0.75) made the menu layer transparent (#16476); titlebars lost on a shorter scaled monitor (#20029). | No scaling here (1080p at 1x). Not tested. | none | Not applicable; written so the question is not asked again. |
| L13 | TRIM never reaches the SSD on encrypted installs (#16408). | Only with LUKS; ours is not encrypted by default. | `fstrim -v /` on the installed VM; the weekly timer enabled. | Check `fstrim.timer` in verify (row). |
| L14 | No pre-update check that the new boot tooling runs on this CPU (#20006); a package with no source build for older CPUs (#20008). | Low: Ryzen 7 class; Fedora builds for x86-64-v1. | none | Not applicable on his PC; the ISO targets plain x86_64. |
| L15 | 4.5 moved many shortcuts and said so under "Breaking changes", with the old and new key side by side. | Yes: `docs/` and the cheat sheets must change with every binding. | The existing test comparing config.h keys with the Guide (tests/static); keep it, and every moved key goes into the release notes list (r01). | Held by the registry; confirm at r01. |
| L16 | First-boot and installer reports cluster on hardware (Thunderbolt docks, LUKS prompt without image, Broadcom Wi-Fi, ASUS/Apple laptops). | No: fixed hardware. | none | Not applicable; the risk is our own firmware package list (manifest), checked by the package audit. |

## What the pattern says (inference)

1. Most of the tracker is hardware; what applies is **state that outlives its feature** (L1, L7, L9),
   **a failing network or device that a widget does not survive** (L4, L8) and **one step aborting a whole
   update** (L2, L3). Those are the tests worth writing; each is one headless or stub test.
2. Omarchy ships an RC channel for three weeks before a release (rc1 20 Oct, rc3 2 Nov, final 5 Nov) and still
   had users on a regression after 4.5.0-rc3 (#17602, mic silent on M1). Our single owner is the RC channel:
   the undo path (r02) matters more than any test.
3. Rows to add (lane C, after the release, none block it): L1-test, L2-cap, L5, L6, L7-diff, L8, L9, L10, L11, L13.
