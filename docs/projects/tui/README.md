# habits

A habit tracker for the terminal, built with [Textual](https://textual.textualize.io/). One table: each
habit, its current streak, and the last 14 days as `x` (done) or `.`. Data lives in one JSON file,
`$XDG_DATA_HOME/habits/habits.json` (default `~/.local/share/habits/habits.json`).

![habits: four habits, streaks and the last ten days](docs/screenshot.png)

## Use

```sh
pip install textual
python3 -m habits
```

| Key | Action |
|---|---|
| Up / Down | choose a habit |
| Space | check or uncheck today |
| a | add a habit (Enter keeps, Esc cancels) |
| d | delete the chosen habit |
| q | quit |

A streak counts the days in a row up to today, or up to yesterday while today is still open.

## Tests

```sh
python3 -m unittest discover -s tests -t .
```

The store is tested directly; the app is driven with Textual's `run_test` pilot (no pytest needed).

## Licence

MIT, see `LICENSE`.
