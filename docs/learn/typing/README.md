# Typing

Touch typing, from the first two keys to 100 words a minute and past it. Super+U → typing, or Typing in the
launcher. Twenty minutes a day; it opens on one calm screen, `day N of T` and a Start key, and the run decides the rest.

## What you see

**Start.** `day N of T` and the Enter key: nothing else. N is the days you have practised, today counted; T is the
course's planned length in days (24: every lesson at the pace halfway from its minimum to its goal, over the 17 minutes of
a 20-minute day that the lessons get, the warm-up and the test taking the rest). Enter begins at once. What to practise,
how long, and when it ends are the run's: it reads a hidden record of every key and every run to choose them.

**A lesson.** One calm block: the text you type, and under it ten ring dots in an arc, one for each finger, little to index
on the left hand, the thumbs low and in, then index to little on the right. The next key's finger is filled; wait 0.9 s
without a key and that key's cap appears over its finger. A wrong key puts a thin red line under the letter. No speed, no
accuracy, no clock, no bar: nothing is measured where you can see it.

**The end.** One quiet line, held a moment (or until a key), then Start again with the same day.

## Keys

| key | does |
|---|---|
| Enter | begins (on Start) |
| Esc | out of a lesson (it is kept), back to Start; on Start, out of the app |
| Backspace | takes a letter back (from the sentences on) |
| Tab | answers the eye |

`kawa-typing FILE` types any file of yours: code, notes, whatever you want your hands to know.

## How it teaches

- **Keys come two at a time**, one from each hand, in EdClub's order: the home row, then up, then down, then capitals,
  numbers, symbols. A key's first lesson has no score. Fingers go back home after every key; feel the bumps on f and j.
- **Accuracy first.** Under 97 % a lesson does not pass, however fast. At 97 % it passes, and the speed earns its seals.
  Five seals need the goal and 99 %; the gold one, half as fast again without one slip.
- **Look at the screen.** Now and then, in sentences and passages, an eye opens under the text. Press Tab within 2 s, or the
  text dims and waits. You only miss it by looking at your hands.
- **The first minute** measures you as you type today, whatever way. Touch typing feels slower than that for a long time, and
  it is where most people give up and go back to their old way. The record keeps that number, hidden, until you pass it.
- **Twenty minutes, daily.** Hour for hour, short and often beats long and rare: the most famous study of this, on postmen
  learning to type, found that an hour a day learned more from each hour than four hours a day (which still finished sooner by
  the calendar), and the ones trained best enjoyed it least. A session ends by itself when you have done enough.
- **Then speed**: passages from Okakura, Hearn and Nitobe, the commonest letter patterns, real code, and a pacer: a second caret
  running at the goal. From 30 wpm to 110, five at a time, always at 97 %.

## What it keeps, and never shows

The record chooses the next session; none of it is on screen. Its measures:

- **wpm**: five characters are a word; only what stands correct counts, the clock from the first key to the last. Pauses of
  more than 5 s and time out of the window do not count.
- **accuracy**: right presses ÷ all presses. An error corrected is still an error.
- **consistency**: how even your speed was, second by second (Monkeytype's measure).
- **rollover**: how often a key goes down before the last one comes up. The fast typists of a study of 168,000 people did it on
  half of their keys, the slow ones almost never. Nothing to practise: it comes with speed.
- **each key**: how sure you are of it (its time and errors), which the warm-up and the practice lean on.

Everything it keeps is in `~/.local/state/fedokawaii/typing`. The method and every source: `docs/learn/typing/curriculum.md`,
`SOURCES.md`.
