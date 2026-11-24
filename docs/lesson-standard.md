# The lesson standard (standard 2)

Every lesson, Part 1 and Part 2, is written to this page. `lib/lessons.py` holds a lesson marked
`standard: 2` to every rule below that a program can check; a fresh-context review (opus) checks the
rest before a lesson ships.

## Who it is for
A slow, careful learner who learns from examples and practice and stops at any word nobody defined.
So: easy to follow, hard to answer. Every step is spelled out; the thinking is the challenge.

## A lesson, in its order
| Section | What it holds | Checked by the parser |
|---|---|---|
| `remember` | a warm-up from a lesson before: 1 or 2 questions | one ```` ```quiz ```` (q:/a:); required when `needs` is set |
| `example` | a small working example first, then what it printed | code fence(s), then ```` ```output ````; 80 words of prose |
| `idea` | the one new idea, explained from the example | 200 words; ```` ```term NAME ```` boxes |
| `exercise` | Warm-up, Real, Stretch: a paragraph each, every step spelled out (which window, which key, what to type, what he sees) | the three in order; exactly two ```` ```hint ```` fences (a nudge, a bigger one: the answer is the third layer); 250 words |
| `check` | what is true when it is learnt (a run or an ask: as standard 1) | as standard 1 |
| `answer` | the steps that make a run check pass | as standard 1 |
| `behind` | Behind the scenes: what really happens, a drawing, a peek with a real tool | a ```` ```picture ```` and a ```` ```peek ````; 150 words |
| `mistakes` | the common mistakes box | 1 to 4 lines, each `- ` |
| `quiz` | the 3-question check | one ```` ```quiz ````, exactly 3 pairs |
| `next` | one line on what comes next | one line, 30 words |
| `checked` | the primary docs it was checked against, with versions | lines `- DOC, VERSION: URL` |

## Rules of the words
- **One idea per lesson.** Tiny steps. Earlier ideas come back in `remember` and in the exercises (interleaving).
- **A day is about 30 minutes** (his S16.4a, S50.A2: a review of 10 minutes at most, a bite, a small practice): a day of two
  lessons is 25 to 30 minutes; a day of Part 2 alone is one lesson of 15 to 30, because its review (five cards, S19.0b)
  opens it: `start` is the review first while cards are due (lib/lessons.py DAY_MINUTES, ALONE_MINUTES).
- **2 parts doing, 1 part reading.** The prose of example, idea, behind and mistakes is read at
  150 words a minute and may take a third of the lesson's minutes at most (13 minutes: 650 words).
- **Short sentences:** 25 words at most each. No jargon chains.
- **Every term defined** the first time it appears in the lesson, in a box: ```` ```term venv ```` with
  one line, "a private folder of Python packages for one project" (100 columns at most). A word has
  one meaning in the whole course: the glossary (`load()["glossary"]`) is collected from the boxes,
  and a second, different definition is refused.
- **Keys are keycaps:** written `[[Super+R]]`, drawn as the keycaps of h2. A bare
  `Super+…`, `Ctrl+…`, `Alt+…`, `Shift+…` in prose is refused.
- **Real, relatable examples:** his folders, his notes, his books, his desktop.
- **Puzzles that make him think:** predict the output before running it, find the bug, fill in the
  missing line, choose between two designs and say why.
- **Never "…"**: cut at a word, or fit (as everywhere).
- **Accurate to the dot:** every fact from the current primary docs (November 2026), named in
  `checked`; every code example is run by the test suite with its expected output (sb04).
- **No top-tier source:** teach from the best one there is. The lesson says plainly, in its
  `checked` section, that the source is not top tier and gives its critique (the verdict *best available*
  in `docs/research/learning-sources.md`). Never drop the lesson, never ask, never hide the gap.

## The page (the terminal alone)
Lessons open in kawa-learn, in the terminal, and nowhere else: no browser, no PDF, no HTML. Nothing
in the page's look may distract:
- a text column of 88 columns at most (kawa-learn's MEASURE), the theme's soft contrast in both moods
  (never pure black on pure white, no glaring accent);
- pictures in the theme's muted inks, one idea each, only where they teach; step-by-step pictures
  advance on [[Space]] (back on [[Backspace]]), never by themselves; a word of a picture is 8 units a
  letter, 3 units or more from its box's sides, on no line and no other word
  (`tests/content/test_lesson_page.sh`) (how the TUI draws them, and why that library: `docs/research/learning-tui.md`);
- the dojo rank and streak (sb03) on kawa-learn's own pages (a, r), never in the lesson's way.

## The learning science it follows
The links are DOIs; each resolves in the DOI registry to that title (read Tue 24 Nov 2026; kawa-learn's week page shows them).
- Worked examples first, then the help fades (Sweller & Cooper 1985, https://doi.org/10.1207/s1532690xci0201_3;
  Renkl & Atkinson 2003, https://doi.org/10.1207/S15326985EP3801_3).
- Retrieval practice: the remember warm-up and the quiz (Roediger & Karpicke 2006, https://doi.org/10.1111/j.1467-9280.2006.01693.x).
- Spaced review after 1, 3, 7 and 14 days (Cepeda et al. 2006, https://doi.org/10.1037/0033-2909.132.3.354): sb03's daily review.
- Words and pictures together, one idea per picture (Mayer, *Multimedia Learning*, 3rd ed. 2020, https://doi.org/10.1017/9781316941355).
