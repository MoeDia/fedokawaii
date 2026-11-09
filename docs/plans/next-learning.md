# Next learning round: the brief (written down only, nothing built)

Source: the owner's steers S52, S54, S55, S56, S61, S62 (inbox, 9 Nov 2026, 13:40 to 14:15).
It replaces the learning ideas of S50.A and S51.4. Build after the weekly limit resets.
Every fact still needs a first-party source with URL and date (CLAUDE.md, "Facts").

## 1. One program, no choices (S52)
- One program of about 18 months, meant to change and improve him fully.
- He has two controls: "Start learning" (launcher entry and one key) and Close.
- The system decides what comes next across all lesson tracks, chess and typing: the order,
  the form, the length and the sequence of every session; it fills the gaps it finds in him.
- No reminders, no notifications, nothing in his Linux notifications. He clicks Start himself.
  S50's reminder and "light day" choice, and any other choice, are dropped.
- One short weekly report, shown when he finishes the week's last session, nothing in between:
  how he is doing, what changed, what comes next.
- "Learn this system" is an orientation to the learning apps: what the achievements and
  badges are, what to click and why, what the curriculum holds, how to move around.
- Minimal, guided, self-contained (no web search needed), with the calm pixel-art game feel.

## 2. Closing early is normal (S54)
- Close is his usual Super+Q, no separate button. He may close before a session is done.
- The program saves exactly where he was, counts what he did, never punishes it.
- The next Start picks up or re-plans by itself; the weekly report shows it plainly.
- Same theme, palette, fonts (the dot pairing), keycaps, sounds-or-none and keys as the rest
  of fedokawaii: one app, not a patchwork.
- Chess and typing: pleasing retro pixel-art games in the spirit of Balatro: crisp cards and
  boards, small satisfying feedback, clear rules, nothing noisy, in both moods. One setting
  turns every flourish off. Each flourish: under 200 ms, once, then still.

## 3. Crazy tracking, kept on his PC (S55)
- Per exercise and card: time to first answer, attempts, hints, errors and their kind,
  recall after each gap, confidence against result.
- Per session: start and end, length, where he stopped, focus breaks.
- Typing: speed and accuracy per key, finger and bigram, error patterns, fatigue in a session.
- Chess: puzzle themes solved and missed, time per move, blunder kinds, rating by theme.
- Trends over weeks and months. One local database he owns, never sent anywhere.
- The weekly report turns it into a few plain findings and what changes because of them.
- Break-it tests become automatic tests: Super+Q at every moment, power cut mid-write, the
  clock jumping or going back, a corrupt or missing file, weeks or months away, many Starts
  and closes in a row, two Starts at once, a full disk, an update in the middle. It always
  recovers, loses at most the last answer, never punishes him.

## 4. Built on research, not taste (S52.4, S61, S62)
- Before building: a research pass on the science of learning and skill building (spaced and
  interleaved practice, retrieval, deliberate practice, desirable difficulty, cognitive load,
  habit formation, motivation, chess and typing training). First-party papers and their
  findings are cited in docs/research/; the program's rules are derived from them.
- Sources (S61): every source behind a lesson, drill or method gets a written critique in
  docs/research/learning-sources.md (author, version and date, how checked, weaknesses,
  licence, verdict). Only top tier: official manuals and specs, the authors' own books,
  leading universities, standards bodies, FIDE's Laws of Chess, titled chess authors,
  peer-reviewed studies. Blogs, content farms, AI pages, forum answers, older versions and
  anything with no named expert are rejected. No top-tier source: say so, ask him, never fall
  back. Our own words, source named, nothing copied, nothing pirated.
- Wording (S62): rules from top-tier sources only (ISO 24495-1, the US Federal Plain Language
  Guidelines, peer-reviewed work on worked examples and cognitive load), written with their
  sources into docs/research/learning-wording.md.
  - His standing preferences first: simple structured examples, every hard word defined in
    friendly words at first use.
  - Each step: one new idea, an example before the rule, short active sentences, one word per
    idea (one glossary), something to do within the first minute, feedback that says why,
    and after a mistake, what to try next.
  - Checks that fail the build: a word used before it is defined, a term missing from the
    glossary, two words for one idea, an over-long sentence, a step with two new ideas,
    a step with no example.

## 5. Release gates, not wishes (S56)
- Zero false information: every fact checked against a first-party source with URL and date;
  every code example and command run in the dojo by the suite, shown output equal byte for
  byte to the real output; an opus reviewer pass on every lesson.
- Zero visual bugs: every screen (lessons, chess, typing, report, menus, badges) rendered in
  both moods and measured by S45's geometry checks; any failure blocks.
- Zero technical bugs: section 3's break-it tests, plus a never-again row for each report.
- Nothing ships to him while any gate is red.

## Order when the limit resets
1. Research and the source audit (section 4), since every rule leans on them.
2. The data store and its break-it tests (3). 3. The planner and weekly report (1).
4. Chess and typing games (2). 5. The orientation lesson; the gates (5) run throughout.
