# Learning wording: the rules (S62, s61c)

The owner (9 Nov, 14:15): "put high emphasis on super clear wording and the best language use for a human
to learn; optimise the learning experience to the letter." His own standing preferences come first:
simple, structured examples wherever possible, and every hard word defined in plain, friendly words the
first time it appears. The rules below are drawn only from top-tier sources (S61; the source list is
`docs/research/learning-sources.md`). Written Tue 10 Nov 2026.

**What holds them:** `lib/lessons.py` refuses a lesson that breaks a structural rule (it is the lesson
loader, so a bad lesson never reaches the Learn screen). `tools/lesson-wording.py` holds the word-level
rules the loader does not, and `tests/content/test_lesson_wording.sh` runs it on every lesson. What no
script can judge (is this the plainest word? is this example the clearest?) is held by the fresh-context
review in `docs/lesson-standard.md`.

## Sources, as read

| Source | Read | What it gives |
|---|---|---|
| US Federal plain language guidelines, now digital.gov/guides/plain-language (plainlanguage.gov 301s there, 10 Nov) | /writing, /writing/clear-short, /writing/style | short sentences, one idea each; paragraphs 150 words at most, never over 250; active voice, present tense; no hidden verbs; "for example", not e.g. or i.e.; "to", not "in order to"; positive, no double negatives; define an abbreviation the first time, unless everyone knows it |
| ISO 24495-1:2023, plain language, part 1 | not read: iso.org answers 403 from here; the text is sold | nothing is adopted from it alone; every rule here stands on a source that was read |
| Sweller & Cooper 1985; Renkl & Atkinson 2003 (peer-reviewed) | per learning-sources.md | study a worked example before solving; fade the help step by step |
| Roediger & Karpicke 2006 (peer-reviewed) | per learning-sources.md | recalling from memory teaches more than reading again |
| Cepeda et al. 2006, 2008 (peer-reviewed) | per learning-sources.md | spread practice over days |
| Mayer, *Multimedia Learning* (Cambridge University Press) | per learning-sources.md | cut what does not serve the point; teach the names of parts before the process; small segments |

## The rules

| # | Rule | Source | Held by |
|---|---|---|---|
| 1 | A sentence carries one idea, 25 words at most | digital.gov clear-short ("Express only one idea in each sentence"; it gives no number, 25 is ours) | `lib/lessons.py` SENTENCE |
| 2 | A paragraph is 150 words at most | digital.gov clear-short ("no more than 150 words") | `tools/lesson-wording.py` W4 |
| 3 | Every hard word is a term box (one line, plain words) where it first appears | the owner; Mayer (names of parts first) | `lib/lessons.py` term boxes; review |
| 4 | An abbreviation is defined in a term box in its lesson or an earlier one, unless everyone knows it (PC, USB, GB) or the screen shows it as a word (INSERT, WARN) | digital.gov style ("Always define an abbreviation the first time you use it"; "If everyone knows an abbreviation, use it without explanation") | `tools/lesson-wording.py` W1, its KNOWN list |
| 5 | "for example" or "such as", never e.g., i.e. or etc. | digital.gov style ("Use examples") | W2 |
| 6 | "to", never "in order to" | digital.gov style ("Check your prepositions") | W3 |
| 7 | Say it positively; no double negative | digital.gov style ("Use positive language", "Avoid double negatives") | W5 (the common forms); review |
| 8 | Active voice, present tense, the strong verb ("we analyze", not "we conduct an analysis") | digital.gov writing | review (a script cannot tell a passive from an adjective) |
| 9 | Never "…": cut at a word or fit; "..." only as code (`do ... done`) | the owner's standing rule | `lib/lessons.py` (an ellipsis is refused) |
| 10 | A worked example, with its real output, before the idea and the exercise | Sweller & Cooper 1985 | `lib/lessons.py` (## example is code, then its ```output) |
| 11 | The exercise fades the help: Warm-up, Real, Stretch, two hints before the answer | Renkl & Atkinson 2003 | `lib/lessons.py` LEVELS, hints |
| 12 | Recall, not re-reading: a quiz at the end, a warm-up of the lesson before at the start | Roediger & Karpicke 2006; Cepeda et al. 2006 | `lib/lessons.py` ## quiz, ## remember |
| 13 | Little to read, much to do: reading is a third of the minutes at most, each section has a word cap | Mayer (coherence, segmenting) | `lib/lessons.py` WORDS2, READ_PER_MINUTE |
| 14 | Keys drawn as keys ([[Super+R]]), never typed as text | the design system | `lib/lessons.py` KEYCAP |

## The first run (10 Nov)

`tools/lesson-wording.py` on the 105 lessons found four faults, all W1, all fixed:
backups (SHA-256 and AES-256: term boxes), lua-nvim-autocmds-commands (API: a term box),
lua-project-plugin (CI: the sentence now says "a server can run the same test on every change").
No lesson broke W2 to W5; the longest paragraph is 149 words.

Not held by a script yet: a term box's word used in an earlier lesson's prose. A trial found 53, nearly
all everyday words in their everyday sense (window, send, list); it needs the review's judgement, not a
pattern.
