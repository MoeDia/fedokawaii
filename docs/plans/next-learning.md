# Next learning round (written down only, build after the weekly limit resets)

Source: the owner's idea, via the S51 steer (6 Nov run, 9 Nov 13:41). Nothing here is built.
Build together with S50 (learning polish block, paused). Every fact in a lesson still needs a
first-party source and a date (CLAUDE.md, "Facts").

## 1. Chess and typing as calm and guided as the lessons
- Same shape as a lesson: one small goal per session, said in one line, with a clear end.
- Guided: the next step is always shown; a mistake gets one short reason, not a score wall.
- Calm: no timers by default, no red flashes; a quiet pace he can turn up himself.
- Chess: the ladder (docs/learn/chess/ladder.md) picks the day's exercise; typing: the
  curriculum (docs/learn/typing/curriculum.md) picks the day's drill. Both sit in Super+U's Learning.
- Progress is a single line ("day 12, 3 of 5 done"), never a dashboard.

## 2. A "learn this system" track
- A new Learn track that walks him through every part we wrote: the bar, panel, launcher,
  dwl keys, lock, greeter, notifications, themes, the installer, update and rollback.
- One part per lesson, in the lesson standard (docs/lesson-standard.md): what it is, where its
  files live, what he can change, one thing to try on his own PC.
- Opens the real file or screen beside the lesson, so he navigates by doing.
- Kept correct by a check: a lesson fails when the keys, paths or commands it names change.

## 3. A Balatro-like pixel feel (minimal, satisfying, not noisy)
- Small feedback that feels good: a card-flip on a solved puzzle, a coin-like tick on a
  finished drill, a short bounce on a correct key; each under 200 ms, once, then still.
- Clear rules: the screen says what counts and what you earned; no hidden systems.
- Same world as the desktop (demon dark, angel light), through the theme's tokens;
  checked frame by frame at 144 Hz in both themes.
- A veto switch: one setting turns every flourish off.

## 4. Self-contained, no web search needed
- Every lesson carries what it needs: explanations in place, a glossary entry for each new
  term (one place, linked from where the term first appears), offline references (man pages,
  `--help`, the Guide and Learn PDFs).
- A check fails a lesson whose term has no glossary entry or whose link points off the PC.
- Chess: the openings, endgames and rules he needs ship inside the ladder; typing: the texts
  he types ship in the repo, public domain or ours.

## Order when the limit resets
1. S50 first (learn today, fresh-user walk, report). 2. The glossary and offline-reference
check (section 4), since the other parts lean on it. 3. Guided chess and typing (1).
4. The system track (2), one part per day. 5. The pixel feel (3), last, once the content is steady.
