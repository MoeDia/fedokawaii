# Round 29: how the run stays alive (S211–S214; removed with the round's tooling, row r03)

## Why nothing ran on Tue 24 Nov from 13:19 to 22:08

**The Claude login on this PC had ended; it was no usage limit.** Lane A's sitting got Claude Code's own notice
`Login expired · Please run /login` at 13:17:44 (transcript 238d083a), lane C's at 13:19:47 (a2e60a20); the overseer's
passes from 14:00 to 22:00 all ended rc 1 with `OAuth session expired and could not be refreshed` (overseer.log). Claude
Code's words for it: the service rejected the stored refresh token, the saved login is cleared, and every request stops
until someone signs in (<https://code.claude.com/docs/en/errors.md#login-expired>, read 24 Nov 2026). Nobody can do that
but the owner. The PC was also started anew at 21:28; the sign-in was at 22:07:53 (the credentials file's date), the next
sittings at 22:08. Why the token was refused is not known (the docs name a login's own time limit among the reasons; Claude
Code 2.1.318 and later says which and prints the end, `claude auth status --text`; this PC has 2.1.311).

Three faults of the tooling hid it, all fixed and tested:
1. r29-watch read only the words "limit"; a login notice was "silence", started again every 30 min, 34 times.
2. r29-row counted each of them as a sitting that committed nothing, and moved the lanes on through eleven rows, `r03`
   (the removal of the tooling) among them.
3. r29-overseer wrote its heartbeat after a failed pass, so the beat was never old.

## What keeps it alive now

| Part | What it does | Dry test |
|---|---|---|
| `r29-gate` | may a sitting start: login, the week's cap, a usage limit, the pace; no model asked | `rt/gate-test.sh` 36 |
| `r29-watch` (timer, every minute, from 2 min after a boot) | a dead notice, an ended turn, 30 min of silence (transcript, its reviewers', its commits), a dead unit: the lane again; the overseer's beat over 90 min: its unit; every action in continue.log and on pulse.md's first line | `rt/watch-test.sh` 33 (the old watch: 9; the one before S217: 30) |
| `r29-continue` | waits at the gate before any row is read; a sign-in opens it within a minute, a limit its own reset, a login nobody renewed one try each 30 min; a model's own limit: the next model down; every sitting's first job is the inbox's open blocks, steers and O blocks (S217-S220) | the two above, `rt/continue-test.sh` 9 (the one before S217: 2) |
| `r29-row` | a sitting cut by a login, a limit or the cap is no strike; never moves on to r02 r03 r04 s140 s153 | `rt/row-test.sh` 30 |
| `r29-dark`, `r29-presence` | his screen (power only, wlopm) and lights dark after 10 min without a touch, lit by the first key or move; every 10 min the watch looks whether something woke them | `rt/dark-test.sh` 11 |

All in `~/.local/share/r29`; the units are enabled and the user lingers, so a reboot brings them back. The versions before:
`*.before-s212`, `*.before-s216`. Never touched: r29-waybar-*, r29-panel-* (O62), his own programs. To stop everything: remove
`~/.local/share/r29/continue`.

## Ten days alone (S215, S216; Wed 25 Nov 2026)

| What | How | Dry test |
|---|---|---|
| No sleep (S216.1) | `r29-nosleep.service` (systemd-inhibit: sleep, power, suspend and hibernate keys) while nobody is there; `r29-dark back` ends it at the first touch, so sleep is his again | `rt/dark-test.sh` 11; listed by `systemd-inhibit --list` |
| No reboot | nothing of the run reboots, powers off or logs out: cold boots, GRUB and suspend in the VM only; on the PC they wait for his return | (a rule) |
| Nothing gives up (S216.2) | `StartLimitIntervalSec=0` on every round unit, `Restart=always` or a timer; lingering on; a restart is said on the pulse's first line for a day | `rt/keep-test.sh` 23 |
| Disk (S216.3) | `r29-keep`, each minute: under 20 GB free the round's own leftovers of /var/tmp go, oldest first, r28's folder last; never `/var/tmp/c-yazi`, what a unit names, what is younger than 6 h, or anything of his | `rt/keep-test.sh` |
| Memory | `MemoryMax=12G` on both lanes and on every job of `r29-run` (30 GB here) | `systemctl --user show` |
| Heat and load | over 85 °C or a 5-minute load over 7 the jobs of `r29-run` are frozen (cgroup), thawed under 75 °C and 5.6; never a lane, his bar or his panel | `rt/keep-test.sh` |
| Network | a push that fails leaves the commit here, again every 10 min; a day without GitHub stands on the pulse's first line | `rt/keep-test.sh`, `rt/commit-test.sh` |
| Rows that need him (S216.4) | the nearest proof (kit at 1:1, the VM), marked "his look on return"; his list: `back.md`, at the pulse's top | |
| No idling (S216.5, O104) | `r29-row`: no now row → the lane's next todo, none → the other lane's; a note in the model's or lane's cell goes back to the note; `r29-commit` refuses such a plan; a lane with no row takes the open nitpicks (`r29-row idle`: lane A the screens, lane C process, tooling, docs, tests; the other's share when its own is empty); none open, a sitting still reads an inbox changed since its last one; only with neither is it idle, said on the first line, and the watch starts it again the minute a nitpick opens or the inbox changes (S217-S220, 5 Dec: both lanes had idled 03:16-17:30 with 590 nitpicks open and S217-S220 unread) | `rt/row-test.sh` 30, `rt/continue-test.sh` 9, `rt/commit-test.sh` 18, `rt/watch-test.sh` 33 |
| Done (S216.6) | the file `~/.local/share/r29/done`: no sitting, no overseer pass; the watch and the dark screen stay | `rt/gate-test.sh` 36 |
| A daily line (S216.7) | 09:00, the last ten days' on the pulse | `rt/keep-test.sh` |
| The token (S215.1) | `export CLAUDE_CODE_OAUTH_TOKEN=…` in `~/.config/fedokawaii/secrets.sh`: r29-continue and r29-overseer load that line alone, for claude alone (`BASH_ENV=r29-untoken` takes it out of every shell claude starts); never printed or passed as an argument. The gate reads its presence and date only. With it a sitting has no Remote Control (the token only makes model requests). Not there on 25 Nov: built as before, one try each 30 min. Pages: <https://code.claude.com/docs/en/authentication.md#generate-a-long-lived-token>, <https://code.claude.com/docs/en/env-vars.md> (read 25 Nov 2026) | `rt/gate-test.sh` |

## The week's allowance (S213)

- **The reading is first-party:** Claude Code gives a status line script `rate_limits.seven_day.used_percentage` and
  `resets_at` (<https://code.claude.com/docs/en/statusline.md>, read 24 Nov 2026), after the first answer of a session.
  The lanes run with `--settings lane-settings.json` (his own settings untouched); `r29-gate status` keeps it in
  `usage.json`. So no estimate from transcripts and no model weights are needed (S213.2 b and c fall away).
- **First reading: 17 % at Tue 24 Nov 22:13, the week resets Tue 1 Dec 00:00** (the five-hour window 3 %). `claude -p
  --output-format stream-json` gave the same 0.17 and the same reset.
- 83 %: a hook tells the sitting to commit, note its row and end. 84 %: no start. 85 %: the watch stops the sittings, the
  overseer does not start, pulse.md's first line says until when.
- **The pace (S212.4):** a straight line from the window's first reading to 85 % at its reset; a sitting starts while the
  week is at most 4 points above it (17 % and 85 %: about 11 points a day).
- Models (S211): Sonnet by default, Opus for judging a sheet or a fix that needs judgment, Fable only for the ultrareview
  and the last design review; lanes A and C; one reviewer a job. The overseer's hourly pass on Sonnet, the 6-hour one Opus.

## When the login ends again

Only the owner can renew it: `claude`, then `/login`, on the PC. pulse.md's first line says since when; the lanes start
within a minute of it. A login that lasts a year for unattended runs is `claude setup-token`
(<https://code.claude.com/docs/en/authentication.md#generate-a-long-lived-token>): it asks for his browser, so it was not
done for him.

## Why nothing reached GitHub from Wed 25 Nov 04:25 to Sat 05 Dec 11:13
- 25 Nov 04:25:12 the PC lost power: `journalctl -b -1` ends mid-build with no shutdown; the next boot is Fri 04 Dec 21:11.
  The cut came 7 s after a pulse push and left three empty loose objects in `~/.local/share/r29/pulse/.git` (the branch
  pointed at one), so every pulse commit after the boot failed ("loose object … is corrupt").
- After the boot GitHub refused the gh token in `~/.config/gh/hosts.yml` (`gh auth status`: "The token … is invalid";
  `git ls-remote origin`: "Invalid username or token"), so `main` could not push either and no steer could be fetched.
- Fixed 05 Dec: the empty objects removed, the pulse branch set back to its last whole commit (04:20) and merged with
  GitHub's pulse (04:25) after a fetch, nothing lost; r29-pulse no longer falls back to a force push, it fetches and
  merges GitHub's pulse first; the owner signed gh in again (device code, `gh auth login -h github.com -p https -w`);
  `main` went out as a fast-forward, 30c98801..ec234d25 (68 commits). Checked: `gh auth status` ✓, `git fsck` clean.
