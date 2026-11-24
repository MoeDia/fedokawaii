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
| `r29-gate` | may a sitting start: login, the week's cap, a usage limit, the pace; no model asked | `rt/gate-test.sh` 29 |
| `r29-watch` (timer, every minute, from 2 min after a boot) | a dead notice, an ended turn, 30 min of silence (transcript, its reviewers', its commits), a dead unit: the lane again; the overseer's beat over 90 min: its unit; every action in continue.log and on pulse.md's first line | `rt/watch-test.sh` 26 (the old watch: 9) |
| `r29-continue` | waits at the gate before any row is read; a sign-in opens it within a minute, a limit its own reset, a login nobody renewed one try each 30 min; a model's own limit: the next model down | the two above |
| `r29-row` | a sitting cut by a login, a limit or the cap is no strike; never moves on to r02 r03 r04 s140 s153 | `rt/row-test.sh` 12 |
| `r29-dark`, `r29-presence` | his screen (power only, wlopm) and lights dark after 10 min without a touch, lit by the first key or move; every 10 min the watch looks whether something woke them | `rt/dark-test.sh` 10 |

All in `~/.local/share/r29`; the units are enabled and the user lingers, so a reboot brings them back. The versions before:
`*.before-s212`. Never touched: r29-waybar-*, r29-panel-* (O62), his own programs. To stop everything: remove
`~/.local/share/r29/continue`.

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
