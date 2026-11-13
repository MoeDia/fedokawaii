# fedokawaii — full audit and fix round after v2026.11.13 (owner's review, Fri 13 Nov 2026)

The owner applied v2026.11.13 to his PC and found it not good enough. Fix every item below on his live desktop. Check each one visually in both themes (screenshots at 2x, before and after), and test the behaviour, not only the code. Nothing counts as done until a screenshot or a measured number shows it.

## What the owner reported
1. **The bar is too tall and its font too bold.**
   - Make it shorter. Use a light weight for all bar text: clock, tiles, weather.
   - Text and icons must sit in proportion; measure the heights in pixels.
2. **The launcher (scroll) and quick settings (lantern) turn blue when active.** That is wrong. Use the palette's accent (vermilion) or gold for the active state, never blue.
3. **The lantern lacks contrast in dark mode.** Raise it: outline, body and bolt must stand out against the dark bar, with a measured contrast of at least 3:1 against the bar.
4. **Apps and menus are inconsistent.** Every menu, picker, launcher and app window uses the same borders, radius, fonts, spacing and colours. List every surface with a shot of each.
5. **Not all functions work.** Click every bar element, every quick-settings control and every menu entry. Run every app shortcut. Make a table of what works and what does not, then fix the failures.
6. **The lock screen to desktop transition is choppy.**
   - Make it a single smooth fade with no flicker, black frame or bar pop-in.
   - Record it at 60 fps and count the dropped frames; the target is 0.
7. **Window borders change unpredictably, are inconsistent and lag.**
   - One border rule: focused, unfocused, urgent.
   - Instant on focus change, with no animation lag.
   - Record focus changes at 60 fps.
8. **The terminal $ is too big and the bevelled corner is buggy.**
   - Size the $ and # to the agreed mock (prompt-bevel.png: about the x-height of the font, drawn 2x from the 7×10 and 8×8 grids).
   - The corner must render cleanly in foot at every font size and window width, including:
     - after a resize;
     - after clear;
     - in tmux, ssh and sudo -i;
     - with scrollback.
   - If a pixel-exact corner cannot be made reliable in foot, use a clean box-drawing corner instead. Show both and let the owner choose.
9. **The app launcher was not updated and looks bad.** Redesign it to match the bar and menus (same tiles, borders, fonts, colours), then show the owner a mock before building.
11. **The screensaver was not updated at all** (owner, 12:06). Find what the live PC runs against what the repo ships, and why the apply left the old one.
12. **The CPU cooler's display still shows 99** (owner, 12:06). Plan rows c1 and c1b were marked done, but the live fix ran in `r28-cooler`, a round service the teardown removed (row o05). The fix must live in the shipped product (`kawa-rgb` or its own unit), start at boot, and survive suspend and resume. Only the owner's eyes can confirm it: ask him to look.
13. **The fetch icon is not the same as the logo** (owner, 12:07). Fetch must draw the agreed 15×11 logo exactly, pixel for pixel, in both themes. Compare the live output with `logo-1-polished.png`.
14. **The boot progress bar looks bad** (owner, 12:07). Redesign it in the desktop's own style and show the owner a mock before building.
15. **A black box appears after picking a boot entry** (owner, 12:07). The hand-over from the boot menu to the splash must be clean: no black box, no flash, no mode switch. Film the real boot with a camera request to the owner, or capture it in a VM with the same firmware path, and say which.
10. **Everything else ("etc."):** go over every element visually, one by one, and list each flaw with a shot.

## Step 0: reconnect, then a clean slate (owner, 12:06: "nuke everything and make it fresh like a new install… go back to the auto commit")
**Reconnect first.** Work as round 29, the same way as round 28: commit small and often, push progress to the `pulse` branch every few minutes, and read steering from `steer.md` on the `remote` branch. Only numbered blocks count (`## S114` onwards). The round's own services (tracking, pulse) are round tooling: they never ship and are removed at the close. Anything the product needs at runtime must not depend on them (see item 12).

**Then the clean slate.** Scope confirmed by the owner (13 Nov 2026, 12:09): "nothing on the pc is important, do a clean reset, delete anything you want". It is a clean reset, not a disk wipe, so go ahead without waiting. The backup and the never-touch list below still apply: they cost nothing and his earlier instruction to keep the Blasphemous save backup stands.
1. Back up first, to one dated folder outside the paths being cleaned: every config, cache and state file about to be removed, plus a list of installed packages. Print the undo command.
2. Never touch: his personal files, Steam and its library, `~/blasphemous-save-backup-20261022`, `~/.config/fedokawaii/secrets.sh`, his browser profile and anything not put there by fedokawaii.
3. Remove everything fedokawaii ever installed or wrote, in `~` and system-wide (configs, caches, fonts, themes, units, built binaries), then install again from the repo exactly as the ISO's first boot would. Nothing may survive from an older version.
4. Compare the result with a fresh VM install of the same commit, file by file. Any difference is a bug in the apply and gets a test.
5. Never type, store or repeat a password, and never unlock his lock screen. Stop and ask where one is needed.

## How to work
- Show the owner mocks or shots of every visual change before calling it done. He approves the look.
- Keep the agreed pieces exactly as approved: the logo (15 × 11), the scroll and lantern drawings, the clock format with seconds, the two-line prompt layout.
- Do not ship anything buggy. If something cannot be fixed properly, say so plainly and propose an alternative.
- At the end, a new tagged release and ISO, built twice and byte-identical, installed in a VM. Then update his PC the Super+U way, with an undo path.

## The full audit (owner, 11:36: "lots of things went very wrong, I want everything gone over in detail, fixed right, and checked against the 680+ task list")
The ten points above are only what he noticed first. Treat every "done" in the round-28 plan as unproven.

**The checklist:** `fedokawaii-audit-checklist.tsv` holds all 689 rows of `.claude/notes/r28-plan.tsv` as it stood at d647f960 (Fri 13 Nov 02:34), grouped by area: 665 claimed done, 10 blocked, 13 split, 1 open. S112 and S113 (the live update and the close) came after that copy; check them too.

| Area | Rows |
|---|---|
| bar | 94 |
| quick settings | 12 |
| lock and login | 85 |
| terminal and prompt | 50 |
| launcher and menus | 46 |
| windows and compositor | 49 |
| learning | 112 |
| chess | 4 |
| typing | 3 |
| Helium and apps | 22 |
| installer and ISO | 43 |
| boot and system | 26 |
| performance | 8 |
| hardening and tests | 29 |
| docs and figures | 17 |
| other | 89 |

**Rules for the audit**
1. Go row by row, area by area, on his **live desktop**, not in a VM or a nested session and not from test output alone. For each row fill in: LIVE RESULT (pass / fail / not applicable), the evidence (a 2x screenshot, a measured number, or the command and its output), and later the fix commit.
2. A row passes only if what it says is true on the screen he uses, in both themes. A green test with a wrong screen is a fail. A row whose result was later replaced by a newer decision (S95–S113) is checked against the newer decision.
3. First find out why the release differed from the proofs. Compare what the VM and shot sessions ran with what `fedokawaii apply` put on his PC: stale configs left in `~`, files the apply skips, caches, fonts, the GTK and menu themes, the compositor build. Write the causes down before fixing symptoms; each cause gets a test that fails first.
4. Then a visual sweep that no row covers: open every app, menu, dialog, picker and notification; every bar element in every state (rest, hover, active, urgent); the lock, the unlock, the first login, suspend and resume; two and three tiled windows on each of the 3 workspaces. Screenshot each. List every inconsistency in font, weight, size, border, radius, spacing, colour and alignment against docs' design rules.
5. Fix in the order: broken functions, then glitches and lag (transitions, borders, the prompt corner), then inconsistent looks, then polish. The 10 blocked rows get a real outcome.
6. Report to the owner as a table per area: rows checked, passed, failed, fixed, with the shots. No "done" without evidence. He looks at the result before any release.
